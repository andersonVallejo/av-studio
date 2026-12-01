-- AV·STUDIO v1 — 0003: public leads and private atomic rate limiting

CREATE TABLE public.leads (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  business text NOT NULL,
  sector text NOT NULL,
  page_type text NOT NULL,
  description text NOT NULL,
  budget text NOT NULL DEFAULT '',
  desired_timeline text NOT NULL DEFAULT '',
  contact_channel text NOT NULL
    CONSTRAINT leads_contact_channel_check
    CHECK (contact_channel IN ('WhatsApp', 'Correo electrónico', 'Llamada o WhatsApp')),
  contact_value text NOT NULL,
  source_demo_slug text,
  status text NOT NULL DEFAULT 'nuevo'
    CONSTRAINT leads_status_check
    CHECK (status IN ('nuevo', 'en_revision', 'propuesta_enviada', 'convertido', 'archivado')),
  converted_client_id uuid,
  converted_at timestamptz,
  received_at timestamptz NOT NULL DEFAULT now(),
  internal_notes text NOT NULL DEFAULT '',
  CONSTRAINT leads_converted_state_check CHECK (
    (status = 'convertido' AND converted_client_id IS NOT NULL AND converted_at IS NOT NULL)
    OR
    (status <> 'convertido' AND converted_client_id IS NULL AND converted_at IS NULL)
  )
);

CREATE INDEX idx_leads_status_received_at
  ON public.leads (status, received_at DESC);
CREATE INDEX idx_leads_received_at
  ON public.leads (received_at DESC);

CREATE TABLE private.lead_rate_limits (
  id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  ip_hash text NOT NULL
    CONSTRAINT lead_rate_limits_ip_hash_check
    CHECK (ip_hash ~ '^[0-9a-f]{64}$'),
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX idx_lead_rate_limits_ip_time
  ON private.lead_rate_limits (ip_hash, created_at DESC);

ALTER TABLE public.leads ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.leads FORCE ROW LEVEL SECURITY;
ALTER TABLE private.lead_rate_limits ENABLE ROW LEVEL SECURITY;
ALTER TABLE private.lead_rate_limits FORCE ROW LEVEL SECURITY;

CREATE POLICY leads_admin_select
  ON public.leads
  FOR SELECT TO authenticated
  USING ((SELECT private.is_admin()));

CREATE POLICY leads_admin_update
  ON public.leads
  FOR UPDATE TO authenticated
  USING ((SELECT private.is_admin()))
  WITH CHECK ((SELECT private.is_admin()));

-- Service-only RPC: serializes requests per HMAC-SHA256 IP digest inside the transaction.
CREATE OR REPLACE FUNCTION public.check_and_record_lead_rate_limit(
  p_ip_hash text,
  p_window_seconds integer,
  p_max_requests integer
)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
  v_request_count bigint;
BEGIN
  IF p_ip_hash IS NULL OR p_ip_hash !~ '^[0-9a-f]{64}$' THEN
    RAISE EXCEPTION 'p_ip_hash debe ser un digest HMAC-SHA256 hexadecimal de 64 caracteres.'
      USING ERRCODE = '22023';
  END IF;

  IF p_window_seconds IS NULL OR p_window_seconds NOT BETWEEN 60 AND 86400 THEN
    RAISE EXCEPTION 'p_window_seconds debe estar entre 60 y 86400.'
      USING ERRCODE = '22023';
  END IF;

  IF p_max_requests IS NULL OR p_max_requests NOT BETWEEN 1 AND 20 THEN
    RAISE EXCEPTION 'p_max_requests debe estar entre 1 y 20.'
      USING ERRCODE = '22023';
  END IF;

  PERFORM pg_catalog.pg_advisory_xact_lock(
    pg_catalog.hashtext('av_studio_lead_rl'),
    pg_catalog.hashtext(p_ip_hash)
  );

  SELECT count(*)
    INTO v_request_count
    FROM private.lead_rate_limits AS r
    WHERE r.ip_hash = p_ip_hash
      AND r.created_at >= pg_catalog.now()
        - pg_catalog.make_interval(secs => p_window_seconds);

  IF v_request_count >= p_max_requests THEN
    RETURN false;
  END IF;

  INSERT INTO private.lead_rate_limits (ip_hash)
  VALUES (p_ip_hash);

  RETURN true;
END;
$$;

REVOKE ALL ON FUNCTION public.check_and_record_lead_rate_limit(text, integer, integer)
  FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.check_and_record_lead_rate_limit(text, integer, integer)
  TO service_role;

GRANT SELECT, UPDATE ON public.leads TO authenticated;
