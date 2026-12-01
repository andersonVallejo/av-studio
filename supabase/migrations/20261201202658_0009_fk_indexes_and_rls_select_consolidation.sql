-- AV·STUDIO v1 — 0009: FK indexes and consolidated SELECT RLS policies

-- Cover foreign keys not already supported by a matching leading index.
CREATE INDEX IF NOT EXISTS idx_client_internal_notes_author_profile
  ON public.client_internal_notes (author_profile_id);

CREATE INDEX IF NOT EXISTS idx_payments_project_client
  ON public.payments (project_id, client_id);
CREATE INDEX IF NOT EXISTS idx_payments_proposal_client
  ON public.payments (proposal_id, client_id);
CREATE INDEX IF NOT EXISTS idx_payments_verified_by_profile
  ON public.payments (verified_by_profile_id);

CREATE INDEX IF NOT EXISTS idx_project_files_project_client
  ON public.project_files (project_id, client_id);
CREATE INDEX IF NOT EXISTS idx_project_files_uploaded_by_profile
  ON public.project_files (uploaded_by_profile_id);

CREATE INDEX IF NOT EXISTS idx_project_stages_project_client
  ON public.project_stages (project_id, client_id);

CREATE INDEX IF NOT EXISTS idx_project_updates_project_client
  ON public.project_updates (project_id, client_id);
CREATE INDEX IF NOT EXISTS idx_project_updates_author_profile
  ON public.project_updates (author_profile_id);

CREATE INDEX IF NOT EXISTS idx_projects_proposal_client
  ON public.projects (proposal_id, client_id);

CREATE INDEX IF NOT EXISTS idx_proposals_lead_client
  ON public.proposals (lead_id, client_id);
CREATE INDEX IF NOT EXISTS idx_proposals_supersedes_client_group
  ON public.proposals (supersedes_proposal_id, client_id, proposal_group_id);

-- Consolidate same-command permissive SELECT policies into a single OR expression
-- to avoid repeated policy evaluation while preserving admin and membership access.
DROP POLICY IF EXISTS clients_admin_all ON public.clients;
DROP POLICY IF EXISTS clients_member_select ON public.clients;
CREATE POLICY clients_select_admin_or_member
  ON public.clients FOR SELECT TO authenticated
  USING (
    (SELECT private.is_admin())
    OR EXISTS (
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
CREATE POLICY clients_admin_insert
  ON public.clients FOR INSERT TO authenticated
  WITH CHECK ((SELECT private.is_admin()));
CREATE POLICY clients_admin_update
  ON public.clients FOR UPDATE TO authenticated
  USING ((SELECT private.is_admin()))
  WITH CHECK ((SELECT private.is_admin()));
CREATE POLICY clients_admin_delete
  ON public.clients FOR DELETE TO authenticated
  USING ((SELECT private.is_admin()));

DROP POLICY IF EXISTS client_memberships_admin_all ON public.client_memberships;
DROP POLICY IF EXISTS client_memberships_self_select ON public.client_memberships;
CREATE POLICY client_memberships_select_admin_or_self
  ON public.client_memberships FOR SELECT TO authenticated
  USING ((SELECT private.is_admin()) OR profile_id = (SELECT auth.uid()));
CREATE POLICY client_memberships_admin_insert
  ON public.client_memberships FOR INSERT TO authenticated
  WITH CHECK ((SELECT private.is_admin()));
CREATE POLICY client_memberships_admin_update
  ON public.client_memberships FOR UPDATE TO authenticated
  USING ((SELECT private.is_admin()))
  WITH CHECK ((SELECT private.is_admin()));
CREATE POLICY client_memberships_admin_delete
  ON public.client_memberships FOR DELETE TO authenticated
  USING ((SELECT private.is_admin()));

DROP POLICY IF EXISTS proposals_admin_select ON public.proposals;
DROP POLICY IF EXISTS proposals_client_select ON public.proposals;
CREATE POLICY proposals_select_admin_or_member
  ON public.proposals FOR SELECT TO authenticated
  USING (
    (SELECT private.is_admin())
    OR EXISTS (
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

DROP POLICY IF EXISTS proposal_items_admin_select ON public.proposal_items;
DROP POLICY IF EXISTS proposal_items_client_select ON public.proposal_items;
CREATE POLICY proposal_items_select_admin_or_member
  ON public.proposal_items FOR SELECT TO authenticated
  USING (
    (SELECT private.is_admin())
    OR EXISTS (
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

DROP POLICY IF EXISTS projects_admin_all ON public.projects;
DROP POLICY IF EXISTS projects_client_select ON public.projects;
CREATE POLICY projects_select_admin_or_member
  ON public.projects FOR SELECT TO authenticated
  USING (
    (SELECT private.is_admin())
    OR EXISTS (
      SELECT 1 FROM public.client_memberships m
      JOIN public.profiles p ON p.id = m.profile_id
      WHERE m.client_id = projects.client_id
        AND m.profile_id = (SELECT auth.uid())
        AND m.is_active = true AND m.accepted_at IS NOT NULL
        AND p.role = 'client' AND p.is_active = true
    )
  );
CREATE POLICY projects_admin_insert
  ON public.projects FOR INSERT TO authenticated
  WITH CHECK ((SELECT private.is_admin()));
CREATE POLICY projects_admin_update
  ON public.projects FOR UPDATE TO authenticated
  USING ((SELECT private.is_admin()))
  WITH CHECK ((SELECT private.is_admin()));
CREATE POLICY projects_admin_delete
  ON public.projects FOR DELETE TO authenticated
  USING ((SELECT private.is_admin()));

DROP POLICY IF EXISTS project_stages_admin_all ON public.project_stages;
DROP POLICY IF EXISTS project_stages_client_select ON public.project_stages;
CREATE POLICY project_stages_select_admin_or_member
  ON public.project_stages FOR SELECT TO authenticated
  USING (
    (SELECT private.is_admin())
    OR EXISTS (
      SELECT 1 FROM public.client_memberships m
      JOIN public.profiles p ON p.id = m.profile_id
      WHERE m.client_id = project_stages.client_id
        AND m.profile_id = (SELECT auth.uid())
        AND m.is_active = true AND m.accepted_at IS NOT NULL
        AND p.role = 'client' AND p.is_active = true
    )
  );
CREATE POLICY project_stages_admin_insert
  ON public.project_stages FOR INSERT TO authenticated
  WITH CHECK ((SELECT private.is_admin()));
CREATE POLICY project_stages_admin_update
  ON public.project_stages FOR UPDATE TO authenticated
  USING ((SELECT private.is_admin()))
  WITH CHECK ((SELECT private.is_admin()));
CREATE POLICY project_stages_admin_delete
  ON public.project_stages FOR DELETE TO authenticated
  USING ((SELECT private.is_admin()));

DROP POLICY IF EXISTS project_updates_admin_all ON public.project_updates;
DROP POLICY IF EXISTS project_updates_client_select ON public.project_updates;
CREATE POLICY project_updates_select_admin_or_member
  ON public.project_updates FOR SELECT TO authenticated
  USING (
    (SELECT private.is_admin())
    OR EXISTS (
      SELECT 1 FROM public.client_memberships m
      JOIN public.profiles p ON p.id = m.profile_id
      WHERE m.client_id = project_updates.client_id
        AND m.profile_id = (SELECT auth.uid())
        AND m.is_active = true AND m.accepted_at IS NOT NULL
        AND p.role = 'client' AND p.is_active = true
    )
  );
CREATE POLICY project_updates_admin_insert
  ON public.project_updates FOR INSERT TO authenticated
  WITH CHECK ((SELECT private.is_admin()));
CREATE POLICY project_updates_admin_update
  ON public.project_updates FOR UPDATE TO authenticated
  USING ((SELECT private.is_admin()))
  WITH CHECK ((SELECT private.is_admin()));
CREATE POLICY project_updates_admin_delete
  ON public.project_updates FOR DELETE TO authenticated
  USING ((SELECT private.is_admin()));

DROP POLICY IF EXISTS project_files_admin_all ON public.project_files;
DROP POLICY IF EXISTS project_files_client_select ON public.project_files;
CREATE POLICY project_files_select_admin_or_member
  ON public.project_files FOR SELECT TO authenticated
  USING (
    (SELECT private.is_admin())
    OR (
      visibility = 'client'
      AND EXISTS (
        SELECT 1 FROM public.client_memberships m
        JOIN public.profiles p ON p.id = m.profile_id
        WHERE m.client_id = project_files.client_id
          AND m.profile_id = (SELECT auth.uid())
          AND m.is_active = true AND m.accepted_at IS NOT NULL
          AND p.role = 'client' AND p.is_active = true
      )
    )
  );
CREATE POLICY project_files_admin_insert
  ON public.project_files FOR INSERT TO authenticated
  WITH CHECK ((SELECT private.is_admin()));
CREATE POLICY project_files_admin_update
  ON public.project_files FOR UPDATE TO authenticated
  USING ((SELECT private.is_admin()))
  WITH CHECK ((SELECT private.is_admin()));
CREATE POLICY project_files_admin_delete
  ON public.project_files FOR DELETE TO authenticated
  USING ((SELECT private.is_admin()));

DROP POLICY IF EXISTS payments_admin_all ON public.payments;
DROP POLICY IF EXISTS payments_client_select ON public.payments;
CREATE POLICY payments_select_admin_or_member
  ON public.payments FOR SELECT TO authenticated
  USING (
    (SELECT private.is_admin())
    OR EXISTS (
      SELECT 1 FROM public.client_memberships m
      JOIN public.profiles p ON p.id = m.profile_id
      WHERE m.client_id = payments.client_id
        AND m.profile_id = (SELECT auth.uid())
        AND m.is_active = true AND m.accepted_at IS NOT NULL
        AND p.role = 'client' AND p.is_active = true
    )
  );
CREATE POLICY payments_admin_insert
  ON public.payments FOR INSERT TO authenticated
  WITH CHECK ((SELECT private.is_admin()));
CREATE POLICY payments_admin_update
  ON public.payments FOR UPDATE TO authenticated
  USING ((SELECT private.is_admin()))
  WITH CHECK ((SELECT private.is_admin()));
CREATE POLICY payments_admin_delete
  ON public.payments FOR DELETE TO authenticated
  USING ((SELECT private.is_admin()));
