-- AV·STUDIO v1 — 0012: remove legacy broad UPDATE on leads and re-grant safe columns only

REVOKE UPDATE ON public.leads FROM authenticated;

GRANT UPDATE (
  name,
  business,
  sector,
  page_type,
  description,
  budget,
  desired_timeline,
  contact_channel,
  contact_value,
  source_demo_slug,
  status,
  internal_notes
) ON public.leads TO authenticated;
