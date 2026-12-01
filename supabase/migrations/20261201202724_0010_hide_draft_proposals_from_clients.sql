-- AV·STUDIO v1 — 0010: prevent client access to draft proposals and their line items

DROP POLICY IF EXISTS proposals_select_admin_or_member ON public.proposals;
CREATE POLICY proposals_select_admin_or_member
  ON public.proposals FOR SELECT TO authenticated
  USING (
    (SELECT private.is_admin())
    OR (
      status IN ('enviada', 'aprobada', 'requiere_ajustes')
      AND EXISTS (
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
    )
  );

DROP POLICY IF EXISTS proposal_items_select_admin_or_member ON public.proposal_items;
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
        AND pr.status IN ('enviada', 'aprobada', 'requiere_ajustes')
        AND m.profile_id = (SELECT auth.uid())
        AND m.is_active = true
        AND m.accepted_at IS NOT NULL
        AND p.role = 'client'
        AND p.is_active = true
    )
  );
