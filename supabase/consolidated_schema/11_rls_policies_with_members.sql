-- ============================================================================
-- group_membersテーブルに依存するRLSポリシー
--
-- このファイルは04_group_members.sqlの後に実行される必要があります。
-- 各テーブルのRLSポリシーのうち、group_membersテーブルを参照するものを
-- ここで定義しています。
-- ============================================================================

-- ============================================================================
-- groups テーブルのRLSポリシー
-- ============================================================================

-- RLSポリシー: グループメンバーのみ閲覧可能
CREATE POLICY "groups_select_member" ON public.groups
  FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.group_members
      WHERE group_members.group_id = groups.id
        AND group_members.user_id = auth.uid()
    )
  );

-- ============================================================================
-- group_rules テーブルのRLSポリシー
-- ============================================================================

-- RLSポリシー: グループメンバーはルール閲覧可能
CREATE POLICY "group_rules_select_member" ON public.group_rules
  FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.group_members
      WHERE group_members.group_id = group_rules.group_id
        AND group_members.user_id = auth.uid()
    )
  );

-- ============================================================================
-- guest_players テーブルのRLSポリシー
-- ============================================================================

-- RLSポリシー: グループメンバーのみ閲覧可能
CREATE POLICY "Group members can view guest players"
  ON public.guest_players
  FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.group_members
      WHERE group_members.group_id = guest_players.group_id
        AND group_members.user_id = auth.uid()
    )
  );

-- RLSポリシー: グループ管理者のみ追加可能
CREATE POLICY "Group admins can insert guest players"
  ON public.guest_players
  FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.group_members
      WHERE group_members.group_id = guest_players.group_id
        AND group_members.user_id = auth.uid()
        AND group_members.role = 'admin'
    )
  );

-- RLSポリシー: グループ管理者のみ更新可能
CREATE POLICY "Group admins can update guest players"
  ON public.guest_players
  FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM public.group_members
      WHERE group_members.group_id = guest_players.group_id
        AND group_members.user_id = auth.uid()
        AND group_members.role = 'admin'
    )
  );

-- RLSポリシー: グループ管理者のみ削除可能
CREATE POLICY "Group admins can delete guest players"
  ON public.guest_players
  FOR DELETE
  USING (
    EXISTS (
      SELECT 1 FROM public.group_members
      WHERE group_members.group_id = guest_players.group_id
        AND group_members.user_id = auth.uid()
        AND group_members.role = 'admin'
    )
  );

-- ============================================================================
-- events テーブルのRLSポリシー
-- ============================================================================

-- RLSポリシー: グループメンバーはイベントを閲覧可能
CREATE POLICY "events_select_member" ON public.events
  FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.group_members
      WHERE group_members.group_id = events.group_id
        AND group_members.user_id = auth.uid()
    )
  );

-- RLSポリシー: グループメンバーはイベントを作成可能
CREATE POLICY "events_insert_member" ON public.events
  FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.group_members
      WHERE group_members.group_id = events.group_id
        AND group_members.user_id = auth.uid()
    )
  );

-- RLSポリシー: グループ管理者のみイベントを更新可能
CREATE POLICY "events_update_admin" ON public.events
  FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM public.group_members
      WHERE group_members.group_id = events.group_id
        AND group_members.user_id = auth.uid()
        AND group_members.role = 'admin'
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.group_members
      WHERE group_members.group_id = events.group_id
        AND group_members.user_id = auth.uid()
        AND group_members.role = 'admin'
    )
  );

-- RLSポリシー: グループ管理者のみイベントを削除可能
CREATE POLICY "events_delete_admin" ON public.events
  FOR DELETE
  USING (
    EXISTS (
      SELECT 1 FROM public.group_members
      WHERE group_members.group_id = events.group_id
        AND group_members.user_id = auth.uid()
        AND group_members.role = 'admin'
    )
  );

-- ============================================================================
-- games テーブルのRLSポリシー
-- ============================================================================

-- RLSポリシー: グループメンバーは半荘を閲覧可能
CREATE POLICY "games_select_member" ON public.games
  FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.group_members
      WHERE group_members.group_id = games.group_id
        AND group_members.user_id = auth.uid()
    )
  );

-- RLSポリシー: グループメンバーは半荘を作成可能
CREATE POLICY "games_insert_member" ON public.games
  FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.group_members
      WHERE group_members.group_id = games.group_id
        AND group_members.user_id = auth.uid()
    )
  );

-- RLSポリシー: グループメンバーは半荘を更新可能
CREATE POLICY "games_update_member" ON public.games
  FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM public.group_members
      WHERE group_members.group_id = games.group_id
        AND group_members.user_id = auth.uid()
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.group_members
      WHERE group_members.group_id = games.group_id
        AND group_members.user_id = auth.uid()
    )
  );

-- RLSポリシー: グループメンバーは半荘を削除可能
CREATE POLICY "games_delete_member" ON public.games
  FOR DELETE
  USING (
    EXISTS (
      SELECT 1 FROM public.group_members
      WHERE group_members.group_id = games.group_id
        AND group_members.user_id = auth.uid()
    )
  );
