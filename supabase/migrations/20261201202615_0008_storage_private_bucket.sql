-- AV·STUDIO v1 — 0008: private Storage bucket and admin-only object policies

INSERT INTO storage.buckets (
  id,
  name,
  public,
  file_size_limit,
  allowed_mime_types
)
VALUES (
  'studio-private',
  'studio-private',
  false,
  26214400,
  ARRAY[
    'application/pdf',
    'image/png',
    'image/jpeg',
    'image/webp',
    'application/zip',
    'text/plain'
  ]::text[]
)
ON CONFLICT (id) DO UPDATE
SET
  name = EXCLUDED.name,
  public = false,
  file_size_limit = EXCLUDED.file_size_limit,
  allowed_mime_types = EXCLUDED.allowed_mime_types;

-- Only an authenticated admin session with MFA AAL2 can operate directly on this bucket.
-- Client access will be mediated by server-generated short-lived signed URLs after
-- the Edge Function checks active membership and project_files.visibility.
DROP POLICY IF EXISTS studio_private_admin_select ON storage.objects;
DROP POLICY IF EXISTS studio_private_admin_insert ON storage.objects;
DROP POLICY IF EXISTS studio_private_admin_update ON storage.objects;
DROP POLICY IF EXISTS studio_private_admin_delete ON storage.objects;

CREATE POLICY studio_private_admin_select
  ON storage.objects
  FOR SELECT
  TO authenticated
  USING (
    bucket_id = 'studio-private'
    AND (SELECT private.is_admin())
  );

CREATE POLICY studio_private_admin_insert
  ON storage.objects
  FOR INSERT
  TO authenticated
  WITH CHECK (
    bucket_id = 'studio-private'
    AND (SELECT private.is_admin())
  );

CREATE POLICY studio_private_admin_update
  ON storage.objects
  FOR UPDATE
  TO authenticated
  USING (
    bucket_id = 'studio-private'
    AND (SELECT private.is_admin())
  )
  WITH CHECK (
    bucket_id = 'studio-private'
    AND (SELECT private.is_admin())
  );

CREATE POLICY studio_private_admin_delete
  ON storage.objects
  FOR DELETE
  TO authenticated
  USING (
    bucket_id = 'studio-private'
    AND (SELECT private.is_admin())
  );
