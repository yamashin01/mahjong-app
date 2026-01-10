-- ============================================================================
-- events テーブル
-- イベント（大会・合宿など）
-- ============================================================================

-- テーブル作成
CREATE TABLE IF NOT EXISTS public.events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  group_id UUID NOT NULL REFERENCES public.groups(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  description TEXT,
  event_date DATE NOT NULL,
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'completed')),
  created_by UUID NOT NULL REFERENCES auth.users(id),
  -- イベント固有のルール設定（NULLの場合はグループのデフォルトルールを使用）
  game_type TEXT CHECK (game_type IN ('tonpuu', 'tonnan')),
  start_points INTEGER,
  return_points INTEGER,
  uma_first INTEGER,
  uma_second INTEGER,
  uma_third INTEGER,
  uma_fourth INTEGER,
  oka_enabled BOOLEAN,
  rate NUMERIC(10, 2),
  tobi_prize INTEGER,
  yakuman_prize INTEGER,
  top_prize INTEGER,
  yakitori_prize INTEGER,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- インデックス作成
CREATE INDEX IF NOT EXISTS idx_events_group_id ON public.events(group_id);
CREATE INDEX IF NOT EXISTS idx_events_status ON public.events(status);
CREATE INDEX IF NOT EXISTS idx_events_event_date ON public.events(event_date);

-- RLS有効化
ALTER TABLE public.events ENABLE ROW LEVEL SECURITY;

-- RLSポリシー: 11_rls_policies_with_members.sqlで作成
-- (group_membersテーブルへの依存があるため)

-- コメント追加
COMMENT ON TABLE public.events IS 'イベント（大会・合宿など）';
COMMENT ON COLUMN public.events.name IS 'イベント名';
COMMENT ON COLUMN public.events.description IS 'イベント説明';
COMMENT ON COLUMN public.events.event_date IS 'イベント開催日';
COMMENT ON COLUMN public.events.status IS 'ステータス（active: 進行中, completed: 完了）';
COMMENT ON COLUMN public.events.created_by IS 'イベント作成者ID';
COMMENT ON COLUMN public.events.game_type IS 'イベントのゲーム種別（NULL = グループルール使用）';
COMMENT ON COLUMN public.events.start_points IS 'イベントの開始持ち点（NULL = グループルール使用）';
COMMENT ON COLUMN public.events.return_points IS 'イベントの返し持ち点（NULL = グループルール使用）';
COMMENT ON COLUMN public.events.uma_first IS 'イベントのウマ1位（NULL = グループルール使用）';
COMMENT ON COLUMN public.events.uma_second IS 'イベントのウマ2位（NULL = グループルール使用）';
COMMENT ON COLUMN public.events.uma_third IS 'イベントのウマ3位（NULL = グループルール使用）';
COMMENT ON COLUMN public.events.uma_fourth IS 'イベントのウマ4位（NULL = グループルール使用）';
COMMENT ON COLUMN public.events.oka_enabled IS 'イベントのオカ有効フラグ（NULL = グループルール使用）';
COMMENT ON COLUMN public.events.rate IS 'イベントのレート（NULL = グループルール使用）';
COMMENT ON COLUMN public.events.tobi_prize IS 'イベントのトビ賞（NULL = グループルール使用）';
COMMENT ON COLUMN public.events.yakuman_prize IS 'イベントの役満賞（NULL = グループルール使用）';
COMMENT ON COLUMN public.events.top_prize IS 'イベントのトップ賞（NULL = グループルール使用）';
COMMENT ON COLUMN public.events.yakitori_prize IS 'ヤキトリ賞（焼き鳥賞）のポイント';
