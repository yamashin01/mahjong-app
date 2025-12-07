-- ============================================================================
-- group_rules テーブル
-- グループのルール設定
-- ============================================================================

-- テーブル作成
CREATE TABLE IF NOT EXISTS public.group_rules (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  group_id UUID UNIQUE NOT NULL REFERENCES public.groups(id) ON DELETE CASCADE,
  game_type TEXT NOT NULL DEFAULT 'tonnan' CHECK (game_type IN ('tonpuu', 'tonnan')),
  start_points INTEGER NOT NULL DEFAULT 25000,
  return_points INTEGER NOT NULL DEFAULT 30000,
  uma_first INTEGER NOT NULL DEFAULT 10000,
  uma_second INTEGER NOT NULL DEFAULT 5000,
  uma_third INTEGER NOT NULL DEFAULT -5000,
  uma_fourth INTEGER NOT NULL DEFAULT -10000,
  oka_enabled BOOLEAN NOT NULL DEFAULT TRUE,
  rate NUMERIC(10,2) NOT NULL DEFAULT 1.0,
  tobi_prize INTEGER DEFAULT 0,
  yakuman_prize INTEGER DEFAULT 0,
  top_prize INTEGER DEFAULT 0,
  yakitori_prize INTEGER,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- インデックス作成
CREATE INDEX IF NOT EXISTS idx_group_rules_group_id ON public.group_rules(group_id);

-- RLS有効化
ALTER TABLE public.group_rules ENABLE ROW LEVEL SECURITY;

-- RLSポリシー: グループメンバーはルール閲覧可能
-- NOTE: このポリシーは11_rls_policies_with_members.sqlで作成
-- (group_membersテーブルへの依存があるため)

-- RLSポリシー: グループ作成者のみルール作成可能
CREATE POLICY "group_rules_insert_admin" ON public.group_rules
  FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.groups
      WHERE groups.id = group_rules.group_id
        AND groups.created_by = auth.uid()
    )
  );

-- RLSポリシー: グループ作成者のみルール更新可能
CREATE POLICY "group_rules_update_admin" ON public.group_rules
  FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM public.groups
      WHERE groups.id = group_rules.group_id
        AND groups.created_by = auth.uid()
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.groups
      WHERE groups.id = group_rules.group_id
        AND groups.created_by = auth.uid()
    )
  );

-- コメント追加
COMMENT ON TABLE public.group_rules IS 'グループのルール設定';
COMMENT ON COLUMN public.group_rules.game_type IS '東風/東南 (tonpuu/tonnan)';
COMMENT ON COLUMN public.group_rules.start_points IS '開始点数';
COMMENT ON COLUMN public.group_rules.return_points IS '返し点';
COMMENT ON COLUMN public.group_rules.uma_first IS 'ウマ1位（点棒単位）デフォルト10000点';
COMMENT ON COLUMN public.group_rules.uma_second IS 'ウマ2位（点棒単位）デフォルト5000点';
COMMENT ON COLUMN public.group_rules.uma_third IS 'ウマ3位（点棒単位）デフォルト-5000点';
COMMENT ON COLUMN public.group_rules.uma_fourth IS 'ウマ4位（点棒単位）デフォルト-10000点';
COMMENT ON COLUMN public.group_rules.oka_enabled IS 'オカ有効フラグ';
COMMENT ON COLUMN public.group_rules.rate IS 'レート（点棒1000点あたりのポイント）';
COMMENT ON COLUMN public.group_rules.tobi_prize IS 'トビ賞';
COMMENT ON COLUMN public.group_rules.yakuman_prize IS '役満賞';
COMMENT ON COLUMN public.group_rules.top_prize IS 'トップ賞';
COMMENT ON COLUMN public.group_rules.yakitori_prize IS 'ヤキトリ賞（焼き鳥賞）のポイント';
