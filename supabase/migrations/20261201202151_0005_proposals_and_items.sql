-- AV·STUDIO v1 — 0005: proposal versions and normalized line items

ALTER TABLE public.leads
  ADD CONSTRAINT uq_leads_id_converted_client UNIQUE (id, converted_client_id);

CREATE TABLE public.proposals (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text NOT NULL UNIQUE,
  client_id uuid NOT NULL REFERENCES public.clients(id) ON DELETE RESTRICT,
  lead_id uuid,
  proposal_group_id uuid NOT NULL DEFAULT gen_random_uuid(),
  version_number integer NOT NULL DEFAULT 1
    CONSTRAINT proposals_version_number_check CHECK (version_number >= 1),
  supersedes_proposal_id uuid,
  title text NOT NULL,
  sector text NOT NULL,
  deposit_percent numeric(5,2) NOT NULL DEFAULT 50
    CONSTRAINT proposals_deposit_percent_check CHECK (deposit_percent BETWEEN 0 AND 100),
  valid_until date,
  estimated_weeks text NOT NULL DEFAULT '',
  conditions text NOT NULL DEFAULT '',
  status text NOT NULL DEFAULT 'borrador'
    CONSTRAINT proposals_status_check
    CHECK (status IN ('borrador', 'enviada', 'aprobada', 'requiere_ajustes')),
  issued_at timestamptz NOT NULL DEFAULT now(),
  responded_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT proposals_version_root_check CHECK (
    (version_number = 1 AND supersedes_proposal_id IS NULL)
    OR
    (version_number > 1 AND supersedes_proposal_id IS NOT NULL)
  ),
  CONSTRAINT proposals_no_self_supersede_check
    CHECK (supersedes_proposal_id IS NULL OR supersedes_proposal_id <> id),
  CONSTRAINT uq_proposals_id_client_group UNIQUE (id, client_id, proposal_group_id),
  CONSTRAINT fk_proposals_supersedes
    FOREIGN KEY (supersedes_proposal_id, client_id, proposal_group_id)
    REFERENCES public.proposals (id, client_id, proposal_group_id)
    ON DELETE RESTRICT,
  CONSTRAINT fk_proposals_lead_client
    FOREIGN KEY (lead_id, client_id)
    REFERENCES public.leads (id, converted_client_id)
    ON DELETE RESTRICT
);

CREATE UNIQUE INDEX uq_proposals_one_root_per_group
  ON public.proposals (proposal_group_id)
  WHERE supersedes_proposal_id IS NULL;

CREATE UNIQUE INDEX uq_proposals_supersedes_once
  ON public.proposals (supersedes_proposal_id)
  WHERE supersedes_proposal_id IS NOT NULL;

CREATE INDEX idx_proposals_client_issued
  ON public.proposals (client_id, issued_at DESC);
CREATE INDEX idx_proposals_status_issued
  ON public.proposals (status, issued_at DESC);

CREATE TRIGGER proposals_set_updated_at
  BEFORE UPDATE ON public.proposals
  FOR EACH ROW
  EXECUTE FUNCTION private.set_updated_at();

CREATE OR REPLACE FUNCTION private.assign_proposal_code()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  IF NEW.code IS NULL OR pg_catalog.btrim(NEW.code) = '' THEN
    NEW.code := 'PROP-' || pg_catalog.lpad(
      pg_catalog.nextval('private.seq_proposal_code'::regclass)::text,
      6,
      '0'
    );
  END IF;
  RETURN NEW;
END;
$$;
REVOKE ALL ON FUNCTION private.assign_proposal_code() FROM PUBLIC, anon, authenticated;

CREATE TRIGGER proposals_assign_code
  BEFORE INSERT ON public.proposals
  FOR EACH ROW
  EXECUTE FUNCTION private.assign_proposal_code();

CREATE OR REPLACE FUNCTION private.validate_proposal_version_chain()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = ''
AS $$
DECLARE
  v_previous_version integer;
BEGIN
  IF TG_OP = 'UPDATE' THEN
    IF NEW.client_id IS DISTINCT FROM OLD.client_id
      OR NEW.proposal_group_id IS DISTINCT FROM OLD.proposal_group_id
      OR NEW.version_number IS DISTINCT FROM OLD.version_number
      OR NEW.supersedes_proposal_id IS DISTINCT FROM OLD.supersedes_proposal_id THEN
      RAISE EXCEPTION 'La identidad y la cadena de versiones de una propuesta son inmutables.'
        USING ERRCODE = '23514';
    END IF;
  END IF;

  IF NEW.supersedes_proposal_id IS NULL THEN
    IF NEW.version_number <> 1 THEN
      RAISE EXCEPTION 'La propuesta raíz debe ser la versión 1.'
        USING ERRCODE = '23514';
    END IF;
  ELSE
    SELECT p.version_number
      INTO v_previous_version
      FROM public.proposals AS p
      WHERE p.id = NEW.supersedes_proposal_id
        AND p.client_id = NEW.client_id
        AND p.proposal_group_id = NEW.proposal_group_id;

    IF NOT FOUND OR v_previous_version <> NEW.version_number - 1 THEN
      RAISE EXCEPTION 'Cada versión debe suceder exactamente a la versión inmediatamente anterior del mismo cliente y grupo.'
        USING ERRCODE = '23514';
    END IF;
  END IF;

  RETURN NEW;
END;
$$;
REVOKE ALL ON FUNCTION private.validate_proposal_version_chain() FROM PUBLIC, anon, authenticated;

CREATE TRIGGER proposals_validate_version_chain
  BEFORE INSERT OR UPDATE ON public.proposals
  FOR EACH ROW
  EXECUTE FUNCTION private.validate_proposal_version_chain();

CREATE TABLE public.proposal_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  proposal_id uuid NOT NULL REFERENCES public.proposals(id) ON DELETE CASCADE,
  position integer NOT NULL DEFAULT 1 CHECK (position > 0),
  title text NOT NULL,
  detail text NOT NULL DEFAULT '',
  amount_usd numeric(12,2) NOT NULL
    CONSTRAINT proposal_items_amount_nonnegative CHECK (amount_usd >= 0),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT uq_proposal_items_position UNIQUE (proposal_id, position)
);

CREATE INDEX idx_proposal_items_proposal
  ON public.proposal_items (proposal_id, position);

CREATE TRIGGER proposal_items_set_updated_at
  BEFORE UPDATE ON public.proposal_items
  FOR EACH ROW
  EXECUTE FUNCTION private.set_updated_at();

CREATE OR REPLACE FUNCTION private.guard_proposal_item_mutation()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = ''
AS $$
DECLARE
  v_proposal_id uuid;
  v_status text;
BEGIN
  v_proposal_id := CASE WHEN TG_OP = 'DELETE' THEN OLD.proposal_id ELSE NEW.proposal_id END;

  IF TG_OP = 'UPDATE' AND NEW.proposal_id IS DISTINCT FROM OLD.proposal_id THEN
    RAISE EXCEPTION 'No se puede mover una partida entre propuestas.'
      USING ERRCODE = '23514';
  END IF;

  SELECT p.status
    INTO v_status
    FROM public.proposals AS p
    WHERE p.id = v_proposal_id
    FOR UPDATE;

  IF NOT FOUND OR v_status <> 'borrador' THEN
    RAISE EXCEPTION 'Las partidas solo se pueden modificar mientras la propuesta está en borrador.'
      USING ERRCODE = '23514';
  END IF;

  IF TG_OP = 'DELETE' THEN
    RETURN OLD;
  END IF;
  RETURN NEW;
END;
$$;
REVOKE ALL ON FUNCTION private.guard_proposal_item_mutation() FROM PUBLIC, anon, authenticated;

CREATE TRIGGER proposal_items_guard_mutation
  BEFORE INSERT OR UPDATE OR DELETE ON public.proposal_items
  FOR EACH ROW
  EXECUTE FUNCTION private.guard_proposal_item_mutation();

CREATE OR REPLACE FUNCTION private.validate_proposal_before_issue()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = ''
AS $$
DECLARE
  v_has_positive_item boolean;
BEGIN
  IF TG_OP = 'INSERT' AND NEW.status <> 'borrador' THEN
    RAISE EXCEPTION 'Las propuestas se crean como borrador; después se agregan partidas y se emiten.'
      USING ERRCODE = '23514';
  END IF;

  IF TG_OP = 'UPDATE' AND NEW.status = 'enviada' AND OLD.status IS DISTINCT FROM 'enviada' THEN
    SELECT EXISTS (
      SELECT 1
      FROM public.proposal_items AS i
      WHERE i.proposal_id = NEW.id
        AND i.amount_usd > 0
    )
    INTO v_has_positive_item;

    IF NOT v_has_positive_item THEN
      RAISE EXCEPTION 'Para emitir una propuesta debe existir al menos una partida con importe mayor que cero.'
        USING ERRCODE = '23514';
    END IF;
  END IF;

  RETURN NEW;
END;
$$;
REVOKE ALL ON FUNCTION private.validate_proposal_before_issue() FROM PUBLIC, anon, authenticated;

CREATE TRIGGER proposals_validate_before_issue
  BEFORE INSERT OR UPDATE OF status ON public.proposals
  FOR EACH ROW
  EXECUTE FUNCTION private.validate_proposal_before_issue();
