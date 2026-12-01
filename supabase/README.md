# AV·STUDIO — Supabase v1

This directory records the database foundation deployed to the dedicated Supabase project:

- Project ref: `azwzdmnjghrwnslmnmow`
- Region: `us-east-1`
- PostgreSQL: `17`
- Exposed API schemas: `public`, `graphql_public`
- The internal `private` schema is intentionally not exposed through the Data API.

## Migration history

The SQL files in `migrations/` mirror the migration history already applied to the hosted AV-STUDIO project. Their timestamp prefixes match `supabase_migrations.schema_migrations.version`.

The history contains the eight baseline architecture steps plus corrective hardening:
- 0007 RPC security boundary: moves SECURITY DEFINER implementations into the private schema.
- 0009 FK indexes and consolidated SELECT policies.
- 0010 prevents clients from reading draft proposals or their line items.
- 0011 protects the lead/client conversion links.
- 0012 removes a legacy broad UPDATE grant on leads.

**Important:** these migrations have already been executed on the hosted project. Do not re-run them against that project from a fresh migration history. Use this branch as the reproducible source record and review it before merging.

## v1 decisions

- 12 operational tables in `public`.
- 1 internal technical table: `private.lead_rate_limits`.
- Catalogue and 16 demos stay static in the repository.
- Client uploads remain disabled in v1.
- `studio-private` is private, 25 MiB per file, limited to PDF/PNG/JPEG/WebP/ZIP/text.
- Client document access must be mediated by server-side authorization and signed URLs with a 120-second lifetime.
- Public lead intake requires the Edge Function, Turnstile and server-derived HMAC IP digest before production use.
- SMTP, DNS sender authentication and the production Turnstile domain remain operational prerequisites.

## Not connected yet

The database foundation is created, but no production browser client, authentication UI, Edge Functions, SMTP provider, first admin profile or real client records have been activated in this branch.
