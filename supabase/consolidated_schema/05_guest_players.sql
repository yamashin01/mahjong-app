-- ============================================================================
-- guest_players テーブル
-- ゲストメンバー（Googleログインなしのプレイヤー）
-- ============================================================================

-- テーブル作成
CREATE TABLE IF NOT EXISTS public.guest_players (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  group_id UUID NOT NULL REFERENCES public.groups(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  CONSTRAINT guest_players_name_check CHECK (char_length(name) > 0)
);

-- インデックス作成
CREATE INDEX IF NOT EXISTS idx_guest_players_group_id ON public.guest_players(group_id);

-- RLS有効化
ALTER TABLE public.guest_players ENABLE ROW LEVEL SECURITY;

-- RLSポリシー: 11_rls_policies_with_members.sqlで作成
-- (group_membersテーブルへの依存があるため)

-- コメント追加
COMMENT ON TABLE public.guest_players IS 'Googleログインなしで対局に参加できるゲストメンバー';
COMMENT ON COLUMN public.guest_players.group_id IS '所属グループID';
COMMENT ON COLUMN public.guest_players.name IS 'ゲストメンバー名';
