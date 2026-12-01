-- AV·STUDIO v1 — 0004: clients, internal notes, memberships and deferred lead/client integrity

CREATE TABLE public.clients (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  business_name text NOT NULL,
  contact_name text NOT NULL,
  sector text NOT NULL,
  city text NOT NULL DEFAULT '',
  whatsapp text NOT NULL DEFAULT '',
  email text NOT NULL,
  status text NOT NULL DEFAULT 'activo'
    CONSTRAINT clients_status_check CHECK (status IN ('activo', 'pausa', 'completado')),
  converted_from_lead_id uuid,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT uq_clients_converted_from_lead UNIQUE (converted_from_lead_id)
);

CREATE TRIGGER clients_set_updated_at
  BEFORE UPDATE ON public.clients
  FOR EACH ROW
  EXECUTE FUNCTION private.set_updated_at();

CREATE TABLE public.client_internal_notes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  client_id uuid NOT NULL REFERENCES public.clients(id) ON DELETE CASCADE,
  author_profile_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE RESTRICT,
  note_text text NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_client_internal_notes_client_created
  ON public.client_internal_notes (client_id, created_at DESC);

CREATE TRIGGER client_internal_notes_set_updated_at
  BEFORE UPDATE ON public.client_internal_notes
  FOR EACH ROW
  EXECUTE FUNCTION private.set_updated_at();

CREATE TABLE public.client_memberships (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  client_id uuid NOT NULL REFERENCES public.clients(id) ON DELETE CASCADE,
  profile_id uuid NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  member_role text NOT NULL DEFAULT 'owner'
    CONSTRAINT client_memberships_role_check CHECK (member_role IN ('owner', 'collaborator')),
  is_active boolean NOT NULL DEFAULT true,
  invited_at timestamptz NOT NULL DEFAULT now(),
  accepted_at timestamptz,
  revoked_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT uq_client_memberships_client_profile UNIQUE (client_id, profile_id),
  CONSTRAINT client_memberships_revocation_check CHECK (
    (is_active = true AND revoked_at IS NULL)
    OR
    (is_active = false AND revoked_at IS NOT NULL)
  )
);

CREATE INDEX idx_client_memberships_profile_active
  ON public.client_memberships (profile_id, is_active, accepted_at);
CREATE INDEX idx_client_memberships_client_active
  ON public.client_memberships (client_id, is_active);

CREATE TRIGGER client_memberships_set_updated_at
  BEFORE UPDATE ON public.client_memberships
  FOR EACH ROW
  EXECUTE FUNCTION private.set_updated_at();

ALTER TABLE public.clients
  ADD CONSTRAINT fk_clients_converted_from_lead
  FOREIGN KEY (converted_from_lead_id)
  REFERENCES public.leads(id)
  ON DELETE RESTRICT
  DEFERRABLE INITIALLY DEFERRED;

ALTER TABLE public.leads
  ADD CONSTRAINT uq_leads_converted_client UNIQUE (converted_client_id);

ALTER TABLE public.leads
  ADD CONSTRAINT fk_leads_converted_client
  FOREIGN KEY (converted_client_id)
  REFERENCES public.clients(id)
  ON DELETE RESTRICT
  DEFERRABLE INITIALLY DEFERRED;

CREATE OR REPLACE FUNCTION private.assert_lead_client_conversion_symmetry()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_linked_lead_id uuid;
  v_linked_client_id uuid;
  v_lead_status text;
  v_lead_client_id uuid;
  v_client_lead_id uuid;
BEGIN
  IF TG_TABLE_NAME = 'clients' THEN
    SELECT l.id
      INTO v_linked_lead_id
      FROM public.leads AS l
      WHERE l.converted_client_id = NEW.id;

    IF NEW.converted_from_lead_id IS DISTINCT FROM v_linked_lead_id THEN
      RAISE EXCEPTION 'La conversión lead/cliente debe ser simétrica.'
        USING ERRCODE = '23514';
    END IF;

    IF NEW.converted_from_lead_id IS NOT NULL THEN
      SELECT l.status, l.converted_client_id
        INTO v_lead_status, v_lead_client_id
        FROM public.leads AS l
        WHERE l.id = NEW.converted_from_lead_id;

      IF NOT FOUND
        OR v_lead_status <> 'convertido'
        OR v_lead_client_id IS DISTINCT FROM NEW.id THEN
        RAISE EXCEPTION 'El lead debe apuntar al mismo cliente y estar en estado convertido.'
          USING ERRCODE = '23514';
      END IF;
    END IF;

  ELSIF TG_TABLE_NAME = 'leads' THEN
    SELECT c.id
      INTO v_linked_client_id
      FROM public.clients AS c
      WHERE c.converted_from_lead_id = NEW.id;

    IF NEW.converted_client_id IS DISTINCT FROM v_linked_client_id THEN
      RAISE EXCEPTION 'La conversión lead/cliente debe ser simétrica.'
        USING ERRCODE = '23514';
    END IF;

    IF NEW.converted_client_id IS NOT NULL THEN
      SELECT c.converted_from_lead_id
        INTO v_client_lead_id
        FROM public.clients AS c
        WHERE c.id = NEW.converted_client_id;

      IF NOT FOUND OR v_client_lead_id IS DISTINCT FROM NEW.id OR NEW.status <> 'convertido' THEN
        RAISE EXCEPTION 'El cliente debe apuntar al mismo lead y el lead debe estar convertido.'
          USING ERRCODE = '23514';
      END IF;
    END IF;
  END IF;

  RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION private.assert_lead_client_conversion_symmetry() FROM PUBLIC, anon, authenticated;

CREATE CONSTRAINT TRIGGER clients_conversion_symmetry
  AFTER INSERT OR UPDATE ON public.clients
  DEFERRABLE INITIALLY DEFERRED
  FOR EACH ROW
  EXECUTE FUNCTION private.assert_lead_client_conversion_symmetry();

CREATE CONSTRAINT TRIGGER leads_conversion_symmetry
  AFTER INSERT OR UPDATE ON public.leads
  DEFERRABLE INITIALLY DEFERRED
  FOR EACH ROW
  EXECUTE FUNCTION private.assert_lead_client_conversion_symmetry();
