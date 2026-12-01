-- AV·STUDIO v1 — hardening: privileged RPC implementations remain in private schema

CREATE OR REPLACE FUNCTION private.respond_to_proposal_impl(
  p_proposal_id uuid,
  p_decision text,
  p_message text
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_client_id uuid;
BEGIN
  IF (SELECT auth.uid()) IS NULL THEN
    RAISE EXCEPTION 'Se requiere una sesión autenticada.'
      USING ERRCODE = '42501';
  END IF;

  IF p_decision NOT IN ('aprobada', 'requiere_ajustes') THEN
    RAISE EXCEPTION 'La respuesta debe ser aprobada o requiere_ajustes.'
      USING ERRCODE = '22023';
  END IF;

  IF p_message IS NULL OR pg_catalog.length(p_message) > 2000 THEN
    RAISE EXCEPTION 'El comentario es obligatorio y no puede superar 2000 caracteres.'
      USING ERRCODE = '22023';
  END IF;

  SELECT pr.client_id
    INTO v_client_id
    FROM public.proposals AS pr
    WHERE pr.id = p_proposal_id
      AND pr.status = 'enviada'
    FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'La propuesta no existe o ya no está disponible para responder.'
      USING ERRCODE = 'P0002';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM public.client_memberships AS m
    JOIN public.profiles AS p ON p.id = m.profile_id
    WHERE m.client_id = v_client_id
      AND m.profile_id = (SELECT auth.uid())
      AND m.member_role = 'owner'
      AND m.is_active = true
      AND m.accepted_at IS NOT NULL
      AND p.role = 'client'
      AND p.is_active = true
  ) THEN
    RAISE EXCEPTION 'Solo el propietario de una membresía activa puede responder a esta propuesta.'
      USING ERRCODE = '42501';
  END IF;

  UPDATE public.proposals
    SET status = p_decision,
        responded_at = pg_catalog.now(),
        response_note = pg_catalog.btrim(p_message)
    WHERE id = p_proposal_id
      AND status = 'enviada';
END;
$$;

CREATE OR REPLACE FUNCTION private.convert_lead_to_client_impl(
  p_lead_id uuid,
  p_business_name text,
  p_contact_name text,
  p_sector text,
  p_city text,
  p_whatsapp text,
  p_email text
)
RETURNS uuid
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_lead public.leads%ROWTYPE;
  v_client_id uuid;
BEGIN
  IF NOT private.is_admin() THEN
    RAISE EXCEPTION 'Se requiere un administrador activo con MFA AAL2.'
      USING ERRCODE = '42501';
  END IF;

  SELECT *
    INTO v_lead
    FROM public.leads
    WHERE id = p_lead_id
    FOR UPDATE;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'La solicitud indicada no existe.'
      USING ERRCODE = 'P0002';
  END IF;

  IF v_lead.status = 'convertido' OR v_lead.converted_client_id IS NOT NULL THEN
    RAISE EXCEPTION 'Esta solicitud ya fue convertida.'
      USING ERRCODE = '23505';
  END IF;

  IF v_lead.status = 'archivado' THEN
    RAISE EXCEPTION 'No se puede convertir una solicitud archivada.'
      USING ERRCODE = '23514';
  END IF;

  IF pg_catalog.btrim(coalesce(p_business_name, '')) = ''
    OR pg_catalog.btrim(coalesce(p_contact_name, '')) = ''
    OR pg_catalog.btrim(coalesce(p_sector, '')) = ''
    OR pg_catalog.btrim(coalesce(p_email, '')) = '' THEN
    RAISE EXCEPTION 'Nombre del negocio, contacto, sector y correo son obligatorios.'
      USING ERRCODE = '22023';
  END IF;

  INSERT INTO public.clients (
    business_name, contact_name, sector, city, whatsapp, email, status, converted_from_lead_id
  )
  VALUES (
    pg_catalog.btrim(p_business_name),
    pg_catalog.btrim(p_contact_name),
    pg_catalog.btrim(p_sector),
    coalesce(pg_catalog.btrim(p_city), ''),
    coalesce(pg_catalog.btrim(p_whatsapp), ''),
    pg_catalog.lower(pg_catalog.btrim(p_email)),
    'activo',
    p_lead_id
  )
  RETURNING id INTO v_client_id;

  UPDATE public.leads
    SET status = 'convertido',
        converted_client_id = v_client_id,
        converted_at = pg_catalog.now()
    WHERE id = p_lead_id;

  RETURN v_client_id;
END;
$$;

REVOKE ALL ON FUNCTION private.respond_to_proposal_impl(uuid, text, text) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION private.convert_lead_to_client_impl(uuid, text, text, text, text, text, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION private.respond_to_proposal_impl(uuid, text, text) TO authenticated;
GRANT EXECUTE ON FUNCTION private.convert_lead_to_client_impl(uuid, text, text, text, text, text, text) TO authenticated;

CREATE OR REPLACE FUNCTION public.respond_to_proposal(
  p_proposal_id uuid,
  p_decision text,
  p_message text
)
RETURNS void
LANGUAGE sql
SECURITY INVOKER
SET search_path = ''
AS $$
  SELECT private.respond_to_proposal_impl(p_proposal_id, p_decision, p_message);
$$;

CREATE OR REPLACE FUNCTION public.convert_lead_to_client(
  p_lead_id uuid,
  p_business_name text,
  p_contact_name text,
  p_sector text,
  p_city text,
  p_whatsapp text,
  p_email text
)
RETURNS uuid
LANGUAGE sql
SECURITY INVOKER
SET search_path = ''
AS $$
  SELECT private.convert_lead_to_client_impl(
    p_lead_id, p_business_name, p_contact_name, p_sector, p_city, p_whatsapp, p_email
  );
$$;

REVOKE ALL ON FUNCTION public.respond_to_proposal(uuid, text, text) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.convert_lead_to_client(uuid, text, text, text, text, text, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.respond_to_proposal(uuid, text, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.convert_lead_to_client(uuid, text, text, text, text, text, text) TO authenticated;
