-- AV·STUDIO v1 — 0007: grants, RLS policies and constrained RPCs

-- Explicitly remove inherited object access from anonymous/public roles.
REVOKE ALL ON ALL TABLES IN SCHEMA public FROM PUBLIC, anon;
REVOKE ALL ON ALL TABLES IN SCHEMA private FROM PUBLIC, anon, authenticated;
REVOKE ALL ON ALL SEQUENCES IN SCHEMA public, private FROM PUBLIC, anon, authenticated;
REVOKE ALL ON ALL FUNCTIONS IN SCHEMA public, private FROM PUBLIC, anon, authenticated;

GRANT USAGE ON SCHEMA public, private TO authenticated;
GRANT USAGE ON SCHEMA public TO service_role;

-- Apply RLS + FORCE RLS to every operational public table.
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.profiles FORCE ROW LEVEL SECURITY;
ALTER TABLE public.leads ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.leads FORCE ROW LEVEL SECURITY;
ALTER TABLE public.clients ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.clients FORCE ROW LEVEL SECURITY;
ALTER TABLE public.client_internal_notes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.client_internal_notes FORCE ROW LEVEL SECURITY;
ALTER TABLE public.client_memberships ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.client_memberships FORCE ROW LEVEL SECURITY;
ALTER TABLE public.proposals ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.proposals FORCE ROW LEVEL SECURITY;
ALTER TABLE public.proposal_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.proposal_items FORCE ROW LEVEL SECURITY;
ALTER TABLE public.projects ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.projects FORCE ROW LEVEL SECURITY;
ALTER TABLE public.project_stages ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.project_stages FORCE ROW LEVEL SECURITY;
ALTER TABLE public.project_updates ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.project_updates FORCE ROW LEVEL SECURITY;
ALTER TABLE public.project_files ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.project_files FORCE ROW LEVEL SECURITY;
ALTER TABLE public.payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payments FORCE ROW LEVEL SECURITY;

-- Private rate-limit table has no direct read/write policy for application roles.
CREATE POLICY lead_rate_limits_deny_direct_access
  ON private.lead_rate_limits
  FOR ALL TO PUBLIC
  USING (false)
  WITH CHECK (false);

-- Remove obsolete policies first so the migration is deterministic if reviewed/replayed manually.
DROP POLICY IF EXISTS profiles_select_own_or_admin ON public.profiles;
DROP POLICY IF EXISTS profiles_update_own_or_admin ON public.profiles;
DROP POLICY IF EXISTS leads_admin_select ON public.leads;
DROP POLICY IF EXISTS leads_admin_update ON public.leads;

-- Profiles: users read/update their own safe profile; admins with AAL2 manage profiles.
CREATE POLICY profiles_select_own_or_admin
  ON public.profiles FOR SELECT TO authenticated
  USING ((SELECT auth.uid()) = id OR (SELECT private.is_admin()));
CREATE POLICY profiles_update_own_or_admin
  ON public.profiles FOR UPDATE TO authenticated
  USING ((SELECT auth.uid()) = id OR (SELECT private.is_admin()))
  WITH CHECK ((SELECT auth.uid()) = id OR (SELECT private.is_admin()));

-- Leads: admin only. New public leads enter through the server-side submit-lead function.
CREATE POLICY leads_admin_select
  ON public.leads FOR SELECT TO authenticated
  USING ((SELECT private.is_admin()));
CREATE POLICY leads_admin_update
  ON public.leads FOR UPDATE TO authenticated
  USING ((SELECT private.is_admin()))
  WITH CHECK ((SELECT private.is_admin()));

-- Clients: admin manages records; active, accepted memberships can only read their client.
CREATE POLICY clients_admin_all
  ON public.clients FOR ALL TO authenticated
  USING ((SELECT private.is_admin()))
  WITH CHECK ((SELECT private.is_admin()));
CREATE POLICY clients_member_select
  ON public.clients FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.client_memberships AS m
      JOIN public.profiles AS p ON p.id = m.profile_id
      WHERE m.client_id = clients.id
        AND m.profile_id = (SELECT auth.uid())
        AND m.is_active = true
        AND m.accepted_at IS NOT NULL
        AND p.role = 'client'
        AND p.is_active = true
    )
  );

-- Internal notes remain invisible to every non-admin client.
CREATE POLICY client_internal_notes_admin_all
  ON public.client_internal_notes FOR ALL TO authenticated
  USING ((SELECT private.is_admin()))
  WITH CHECK ((SELECT private.is_admin()));

-- Membership management is admin-only; a user can inspect only their own membership rows.
CREATE POLICY client_memberships_admin_all
  ON public.client_memberships FOR ALL TO authenticated
  USING ((SELECT private.is_admin()))
  WITH CHECK ((SELECT private.is_admin()));
CREATE POLICY client_memberships_self_select
  ON public.client_memberships FOR SELECT TO authenticated
  USING (profile_id = (SELECT auth.uid()));

-- Proposals: admin manages, active client members read; owner response is only through RPC.
CREATE POLICY proposals_admin_select
  ON public.proposals FOR SELECT TO authenticated
  USING ((SELECT private.is_admin()));
CREATE POLICY proposals_admin_insert
  ON public.proposals FOR INSERT TO authenticated
  WITH CHECK ((SELECT private.is_admin()));
CREATE POLICY proposals_admin_update
  ON public.proposals FOR UPDATE TO authenticated
  USING ((SELECT private.is_admin()))
  WITH CHECK ((SELECT private.is_admin()));
CREATE POLICY proposals_admin_delete_drafts
  ON public.proposals FOR DELETE TO authenticated
  USING ((SELECT private.is_admin()) AND status = 'borrador');
CREATE POLICY proposals_client_select
  ON public.proposals FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.client_memberships AS m
      JOIN public.profiles AS p ON p.id = m.profile_id
      WHERE m.client_id = proposals.client_id
        AND m.profile_id = (SELECT auth.uid())
        AND m.is_active = true
        AND m.accepted_at IS NOT NULL
        AND p.role = 'client'
        AND p.is_active = true
    )
  );

-- Proposal items follow the visibility of their parent; only admins can change draft items.
CREATE POLICY proposal_items_admin_select
  ON public.proposal_items FOR SELECT TO authenticated
  USING ((SELECT private.is_admin()));
CREATE POLICY proposal_items_admin_insert_drafts
  ON public.proposal_items FOR INSERT TO authenticated
  WITH CHECK (
    (SELECT private.is_admin())
    AND EXISTS (SELECT 1 FROM public.proposals p WHERE p.id = proposal_id AND p.status = 'borrador')
  );
CREATE POLICY proposal_items_admin_update_drafts
  ON public.proposal_items FOR UPDATE TO authenticated
  USING (
    (SELECT private.is_admin())
    AND EXISTS (SELECT 1 FROM public.proposals p WHERE p.id = proposal_id AND p.status = 'borrador')
  )
  WITH CHECK (
    (SELECT private.is_admin())
    AND EXISTS (SELECT 1 FROM public.proposals p WHERE p.id = proposal_id AND p.status = 'borrador')
  );
CREATE POLICY proposal_items_admin_delete_drafts
  ON public.proposal_items FOR DELETE TO authenticated
  USING (
    (SELECT private.is_admin())
    AND EXISTS (SELECT 1 FROM public.proposals p WHERE p.id = proposal_id AND p.status = 'borrador')
  );
CREATE POLICY proposal_items_client_select
  ON public.proposal_items FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.proposals AS pr
      JOIN public.client_memberships AS m ON m.client_id = pr.client_id
      JOIN public.profiles AS p ON p.id = m.profile_id
      WHERE pr.id = proposal_items.proposal_id
        AND m.profile_id = (SELECT auth.uid())
        AND m.is_active = true
        AND m.accepted_at IS NOT NULL
        AND p.role = 'client'
        AND p.is_active = true
    )
  );

-- Projects, stages, updates, files and payments: admin writes; active assigned clients read.
CREATE POLICY projects_admin_all
  ON public.projects FOR ALL TO authenticated
  USING ((SELECT private.is_admin()))
  WITH CHECK ((SELECT private.is_admin()));
CREATE POLICY projects_client_select
  ON public.projects FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.client_memberships m
      JOIN public.profiles p ON p.id = m.profile_id
      WHERE m.client_id = projects.client_id
        AND m.profile_id = (SELECT auth.uid())
        AND m.is_active = true AND m.accepted_at IS NOT NULL
        AND p.role = 'client' AND p.is_active = true
    )
  );

CREATE POLICY project_stages_admin_all
  ON public.project_stages FOR ALL TO authenticated
  USING ((SELECT private.is_admin()))
  WITH CHECK ((SELECT private.is_admin()));
CREATE POLICY project_stages_client_select
  ON public.project_stages FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.client_memberships m
      JOIN public.profiles p ON p.id = m.profile_id
      WHERE m.client_id = project_stages.client_id
        AND m.profile_id = (SELECT auth.uid())
        AND m.is_active = true AND m.accepted_at IS NOT NULL
        AND p.role = 'client' AND p.is_active = true
    )
  );

CREATE POLICY project_updates_admin_all
  ON public.project_updates FOR ALL TO authenticated
  USING ((SELECT private.is_admin()))
  WITH CHECK ((SELECT private.is_admin()));
CREATE POLICY project_updates_client_select
  ON public.project_updates FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.client_memberships m
      JOIN public.profiles p ON p.id = m.profile_id
      WHERE m.client_id = project_updates.client_id
        AND m.profile_id = (SELECT auth.uid())
        AND m.is_active = true AND m.accepted_at IS NOT NULL
        AND p.role = 'client' AND p.is_active = true
    )
  );

CREATE POLICY project_files_admin_all
  ON public.project_files FOR ALL TO authenticated
  USING ((SELECT private.is_admin()))
  WITH CHECK ((SELECT private.is_admin()));
CREATE POLICY project_files_client_select
  ON public.project_files FOR SELECT TO authenticated
  USING (
    visibility = 'client'
    AND EXISTS (
      SELECT 1 FROM public.client_memberships m
      JOIN public.profiles p ON p.id = m.profile_id
      WHERE m.client_id = project_files.client_id
        AND m.profile_id = (SELECT auth.uid())
        AND m.is_active = true AND m.accepted_at IS NOT NULL
        AND p.role = 'client' AND p.is_active = true
    )
  );

CREATE POLICY payments_admin_all
  ON public.payments FOR ALL TO authenticated
  USING ((SELECT private.is_admin()))
  WITH CHECK ((SELECT private.is_admin()));
CREATE POLICY payments_client_select
  ON public.payments FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.client_memberships m
      JOIN public.profiles p ON p.id = m.profile_id
      WHERE m.client_id = payments.client_id
        AND m.profile_id = (SELECT auth.uid())
        AND m.is_active = true AND m.accepted_at IS NOT NULL
        AND p.role = 'client' AND p.is_active = true
    )
  );

-- Explicit grants. No anon access; RLS authorizes every authenticated row operation.
GRANT SELECT, UPDATE ON public.profiles TO authenticated;
GRANT SELECT ON public.leads TO authenticated;
GRANT UPDATE (name, business, sector, page_type, description, budget, desired_timeline,
  contact_channel, contact_value, source_demo_slug, status, internal_notes)
  ON public.leads TO authenticated;

GRANT SELECT ON public.clients TO authenticated;
GRANT INSERT (business_name, contact_name, sector, city, whatsapp, email, status)
  ON public.clients TO authenticated;
GRANT UPDATE (business_name, contact_name, sector, city, whatsapp, email, status)
  ON public.clients TO authenticated;

GRANT SELECT, INSERT, UPDATE, DELETE ON public.client_internal_notes TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.client_memberships TO authenticated;

GRANT SELECT, INSERT, UPDATE, DELETE ON public.proposals TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.proposal_items TO authenticated;
GRANT SELECT, INSERT, UPDATE ON public.projects TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.project_stages TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.project_updates TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.project_files TO authenticated;
GRANT SELECT, INSERT, UPDATE ON public.payments TO authenticated;

-- Keep the proposal response as a constrained exception to ordinary table policies.
ALTER TABLE public.proposals
  ADD COLUMN response_note text NOT NULL DEFAULT '';

CREATE OR REPLACE FUNCTION public.respond_to_proposal(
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

REVOKE ALL ON FUNCTION private.is_admin() FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION public.respond_to_proposal(uuid, text, text) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.convert_lead_to_client(uuid, text, text, text, text, text, text) FROM PUBLIC, anon, authenticated;
REVOKE ALL ON FUNCTION public.check_and_record_lead_rate_limit(text, integer, integer) FROM PUBLIC, anon, authenticated;

GRANT EXECUTE ON FUNCTION private.is_admin() TO authenticated;
GRANT EXECUTE ON FUNCTION public.respond_to_proposal(uuid, text, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.convert_lead_to_client(uuid, text, text, text, text, text, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.check_and_record_lead_rate_limit(text, integer, integer) TO service_role;
