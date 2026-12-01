-- AV·STUDIO v1 — 0011: conversion link fields can only be changed by the trusted RPC owner

CREATE OR REPLACE FUNCTION private.guard_conversion_link_mutation()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = ''
AS $$
DECLARE
  v_new_link uuid;
  v_old_link uuid;
BEGIN
  IF TG_TABLE_NAME = 'clients' THEN
    v_new_link := NEW.converted_from_lead_id;
    IF TG_OP = 'UPDATE' THEN
      v_old_link := OLD.converted_from_lead_id;
    END IF;
  ELSIF TG_TABLE_NAME = 'leads' THEN
    v_new_link := NEW.converted_client_id;
    IF TG_OP = 'UPDATE' THEN
      v_old_link := OLD.converted_client_id;
    END IF;
  ELSE
    RAISE EXCEPTION 'Tabla no admitida por el guard de conversión.'
      USING ERRCODE = '22023';
  END IF;

  IF current_user <> 'postgres'
    AND (
      (TG_OP = 'INSERT' AND v_new_link IS NOT NULL)
      OR
      (TG_OP = 'UPDATE' AND v_new_link IS DISTINCT FROM v_old_link)
    ) THEN
    RAISE EXCEPTION 'Los enlaces lead/cliente solo pueden modificarse mediante convert_lead_to_client().'
      USING ERRCODE = '42501';
  END IF;

  IF TG_OP = 'DELETE' THEN
    RETURN OLD;
  END IF;
  RETURN NEW;
END;
$$;

REVOKE ALL ON FUNCTION private.guard_conversion_link_mutation() FROM PUBLIC, anon, authenticated;

DROP TRIGGER IF EXISTS clients_guard_conversion_link ON public.clients;
CREATE TRIGGER clients_guard_conversion_link
  BEFORE INSERT OR UPDATE OF converted_from_lead_id ON public.clients
  FOR EACH ROW
  EXECUTE FUNCTION private.guard_conversion_link_mutation();

DROP TRIGGER IF EXISTS leads_guard_conversion_link ON public.leads;
CREATE TRIGGER leads_guard_conversion_link
  BEFORE INSERT OR UPDATE OF converted_client_id ON public.leads
  FOR EACH ROW
  EXECUTE FUNCTION private.guard_conversion_link_mutation();
