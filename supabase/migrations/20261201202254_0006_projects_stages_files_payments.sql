-- AV·STUDIO v1 — 0006: projects, normalized stages, updates, private file metadata and payments

ALTER TABLE public.proposals
  ADD CONSTRAINT uq_proposals_id_client UNIQUE (id, client_id);

CREATE TABLE public.projects (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  code text NOT NULL UNIQUE,
  client_id uuid NOT NULL REFERENCES public.clients(id) ON DELETE RESTRICT,
  proposal_id uuid,
  name text NOT NULL,
  sector text NOT NULL,
  summary text NOT NULL DEFAULT '',
  status text NOT NULL DEFAULT 'diagnostico'
    CONSTRAINT projects_status_check
    CHECK (status IN ('diagnostico', 'diseno_visual', 'desarrollo', 'revision_cliente', 'publicado')),
  start_date date NOT NULL DEFAULT CURRENT_DATE,
  estimated_launch_date date,
  preview_url text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT uq_projects_id_client UNIQUE (id, client_id),
  CONSTRAINT fk_projects_proposal_client
    FOREIGN KEY (proposal_id, client_id)
    REFERENCES public.proposals (id, client_id)
    ON DELETE RESTRICT
);

CREATE INDEX idx_projects_client_created
  ON public.projects (client_id, created_at DESC);
CREATE INDEX idx_projects_status
  ON public.projects (status);

CREATE TRIGGER projects_set_updated_at
  BEFORE UPDATE ON public.projects
  FOR EACH ROW
  EXECUTE FUNCTION private.set_updated_at();

CREATE OR REPLACE FUNCTION private.assign_project_code()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  IF NEW.code IS NULL OR pg_catalog.btrim(NEW.code) = '' THEN
    NEW.code := 'PROJ-' || pg_catalog.lpad(
      pg_catalog.nextval('private.seq_project_code'::regclass)::text,
      6,
      '0'
    );
  END IF;
  RETURN NEW;
END;
$$;
REVOKE ALL ON FUNCTION private.assign_project_code() FROM PUBLIC, anon, authenticated;

CREATE TRIGGER projects_assign_code
  BEFORE INSERT ON public.projects
  FOR EACH ROW
  EXECUTE FUNCTION private.assign_project_code();

CREATE TABLE public.project_stages (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id uuid NOT NULL,
  client_id uuid NOT NULL,
  position integer NOT NULL CHECK (position > 0),
  title text NOT NULL,
  description text NOT NULL DEFAULT '',
  is_completed boolean NOT NULL DEFAULT false,
  target_date date,
  completed_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT uq_project_stages_position UNIQUE (project_id, position),
  CONSTRAINT fk_project_stages_project_client
    FOREIGN KEY (project_id, client_id)
    REFERENCES public.projects (id, client_id)
    ON DELETE CASCADE,
  CONSTRAINT project_stage_completion_check CHECK (
    (is_completed = false AND completed_at IS NULL)
    OR
    (is_completed = true AND completed_at IS NOT NULL)
  )
);

CREATE INDEX idx_project_stages_project
  ON public.project_stages (project_id, position);

CREATE TRIGGER project_stages_set_updated_at
  BEFORE UPDATE ON public.project_stages
  FOR EACH ROW
  EXECUTE FUNCTION private.set_updated_at();

CREATE TABLE public.project_updates (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id uuid NOT NULL,
  client_id uuid NOT NULL,
  title text NOT NULL,
  message text NOT NULL,
  stage_label text NOT NULL DEFAULT '',
  author_profile_id uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  published_at timestamptz NOT NULL DEFAULT now(),
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT fk_project_updates_project_client
    FOREIGN KEY (project_id, client_id)
    REFERENCES public.projects (id, client_id)
    ON DELETE CASCADE
);

CREATE INDEX idx_project_updates_project_published
  ON public.project_updates (project_id, published_at DESC);

CREATE TABLE public.project_files (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  project_id uuid NOT NULL,
  client_id uuid NOT NULL,
  uploaded_by_profile_id uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  visibility text NOT NULL DEFAULT 'client'
    CONSTRAINT project_files_visibility_check CHECK (visibility IN ('client', 'admin_only')),
  file_name text NOT NULL,
  category text NOT NULL
    CONSTRAINT project_files_category_check CHECK (category IN ('propuesta', 'diseno', 'activos', 'entrega')),
  mime_type text NOT NULL
    CONSTRAINT project_files_mime_check
    CHECK (mime_type IN ('application/pdf', 'image/png', 'image/jpeg', 'image/webp', 'application/zip', 'text/plain')),
  size_bytes bigint NOT NULL
    CONSTRAINT project_files_size_check CHECK (size_bytes BETWEEN 1 AND 26214400),
  storage_path text NOT NULL UNIQUE
    CONSTRAINT project_files_storage_path_check
    CHECK (
      storage_path !~ '^/'
      AND storage_path !~ '(^|/)\.\.(/|$)'
      AND storage_path !~ '[<>]'
    ),
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT fk_project_files_project_client
    FOREIGN KEY (project_id, client_id)
    REFERENCES public.projects (id, client_id)
    ON DELETE CASCADE
);

CREATE INDEX idx_project_files_project_created
  ON public.project_files (project_id, created_at DESC);
CREATE INDEX idx_project_files_client_visibility
  ON public.project_files (client_id, visibility);

CREATE TABLE public.payments (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  client_id uuid NOT NULL REFERENCES public.clients(id) ON DELETE RESTRICT,
  project_id uuid NOT NULL,
  proposal_id uuid,
  kind text NOT NULL
    CONSTRAINT payments_kind_check CHECK (kind IN ('anticipo', 'saldo', 'adicional')),
  concept text NOT NULL,
  amount_usd numeric(12,2) NOT NULL
    CONSTRAINT payments_amount_positive CHECK (amount_usd > 0),
  method text NOT NULL DEFAULT '',
  reference_code text NOT NULL DEFAULT '',
  receipt_file_name text,
  receipt_storage_path text,
  recorded_at timestamptz NOT NULL DEFAULT now(),
  status text NOT NULL DEFAULT 'pendiente_verificacion'
    CONSTRAINT payments_status_check
    CHECK (status IN ('pendiente_verificacion', 'verificado', 'observado')),
  verification_note text NOT NULL DEFAULT '',
  verified_by_profile_id uuid REFERENCES public.profiles(id) ON DELETE SET NULL,
  verified_at timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT fk_payments_project_client
    FOREIGN KEY (project_id, client_id)
    REFERENCES public.projects (id, client_id)
    ON DELETE RESTRICT,
  CONSTRAINT fk_payments_proposal_client
    FOREIGN KEY (proposal_id, client_id)
    REFERENCES public.proposals (id, client_id)
    ON DELETE RESTRICT,
  CONSTRAINT payments_receipt_path_check CHECK (
    receipt_storage_path IS NULL
    OR (
      receipt_storage_path !~ '^/'
      AND receipt_storage_path !~ '(^|/)\.\.(/|$)'
      AND receipt_storage_path !~ '[<>]'
    )
  ),
  CONSTRAINT payments_verification_consistency_check CHECK (
    (status = 'verificado' AND verified_at IS NOT NULL AND verified_by_profile_id IS NOT NULL)
    OR
    (status <> 'verificado')
  )
);

CREATE UNIQUE INDEX uq_payments_receipt_storage_path
  ON public.payments (receipt_storage_path)
  WHERE receipt_storage_path IS NOT NULL;
CREATE INDEX idx_payments_client_recorded
  ON public.payments (client_id, recorded_at DESC);
CREATE INDEX idx_payments_project_recorded
  ON public.payments (project_id, recorded_at DESC);

CREATE TRIGGER payments_set_updated_at
  BEFORE UPDATE ON public.payments
  FOR EACH ROW
  EXECUTE FUNCTION private.set_updated_at();
