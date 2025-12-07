-- ============================================================================
-- games テーブル
-- 半荘記録
-- ============================================================================

-- テーブル作成
CREATE TABLE IF NOT EXISTS public.games (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  group_id UUID NOT NULL REFERENCES public.groups(id) ON DELETE CASCADE,
  event_id UUID REFERENCES public.events(id) ON DELETE SET NULL,
  game_type TEXT NOT NULL CHECK (game_type IN ('tonpuu', 'tonnan')),
  game_number INTEGER NOT NULL,
  played_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  recorded_by UUID NOT NULL REFERENCES auth.users(id),
  tobi_player_id UUID REFERENCES auth.users(id),
  tobi_guest_player_id UUID REFERENCES public.guest_players(id) ON DELETE SET NULL,
  yakuman_count INTEGER DEFAULT 0,
  -- カスタムルール設定（NULLの場合はグループのデフォルトルールを使用）
  custom_start_points INTEGER,
  custom_return_points INTEGER,
  custom_uma_first INTEGER,
  custom_uma_second INTEGER,
  custom_uma_third INTEGER,
  custom_uma_fourth INTEGER,
  custom_rate NUMERIC(10, 2),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- インデックス作成
CREATE INDEX IF NOT EXISTS idx_games_group_id ON public.games(group_id);
CREATE INDEX IF NOT EXISTS idx_games_event_id ON public.games(event_id);
CREATE INDEX IF NOT EXISTS idx_games_played_at ON public.games(played_at);
CREATE INDEX IF NOT EXISTS idx_games_recorded_by ON public.games(recorded_by);
CREATE INDEX IF NOT EXISTS idx_games_tobi_guest_player_id ON public.games(tobi_guest_player_id);

-- RLS有効化
ALTER TABLE public.games ENABLE ROW LEVEL SECURITY;

-- RLSポリシー: 11_rls_policies_with_members.sqlで作成
-- (group_membersテーブルへの依存があるため)

-- コメント追加
COMMENT ON TABLE public.games IS '半荘記録';
COMMENT ON COLUMN public.games.event_id IS 'イベントID（NULL = 通常対局）';
COMMENT ON COLUMN public.games.game_type IS '東風/東南 (tonpuu/tonnan)';
COMMENT ON COLUMN public.games.game_number IS 'その日の何回戦目か';
COMMENT ON COLUMN public.games.recorded_by IS '記録者ID';
COMMENT ON COLUMN public.games.tobi_player_id IS 'トビしたプレイヤーID';
COMMENT ON COLUMN public.games.tobi_guest_player_id IS 'トビしたゲストメンバーID（tobi_player_idまたはtobi_guest_player_idのどちらか一方または両方nullも可能）';
COMMENT ON COLUMN public.games.yakuman_count IS '役満の回数';
COMMENT ON COLUMN public.games.custom_start_points IS 'カスタム開始持ち点（NULL = グループルール使用）';
COMMENT ON COLUMN public.games.custom_return_points IS 'カスタム返し持ち点（NULL = グループルール使用）';
COMMENT ON COLUMN public.games.custom_uma_first IS 'カスタムウマ1位（NULL = グループルール使用）';
COMMENT ON COLUMN public.games.custom_uma_second IS 'カスタムウマ2位（NULL = グループルール使用）';
COMMENT ON COLUMN public.games.custom_uma_third IS 'カスタムウマ3位（NULL = グループルール使用）';
COMMENT ON COLUMN public.games.custom_uma_fourth IS 'カスタムウマ4位（NULL = グループルール使用）';
COMMENT ON COLUMN public.games.custom_rate IS 'カスタムレート（NULL = グループルール使用）';
