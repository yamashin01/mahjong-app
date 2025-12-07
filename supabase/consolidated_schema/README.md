# Mahjong App - 統合データベーススキーマ

このディレクトリには、テーブル単位でまとめた統合SQLファイルが含まれています。

## 概要

元の `supabase/migrations` ディレクトリには、修正や追加が混在した複数のマイグレーションファイルがありました。
このディレクトリでは、テーブルごとに必要なカラムや設定をすべて統合したSQLファイルを提供します。

## 適用順序

**重要**: 以下の順序でSQLファイルを実行してください。外部キー制約の関係上、順序が重要です。

1. **01_profiles.sql** - ユーザープロファイルテーブル
   - `auth.users` への外部キー参照あり
   - 他のテーブルより先に作成する必要あり

2. **02_groups.sql** - グループテーブル
   - 招待コード生成関数を含む
   - `profiles` テーブル参照

3. **03_group_rules.sql** - グループルール設定テーブル
   - `groups` テーブルへの外部キー参照
   - グループごとのゲームルール定義

4. **04_group_members.sql** - グループメンバーテーブル
   - `groups` と `profiles` への外部キー参照
   - RLSポリシーで他のテーブルからも参照される

5. **05_guest_players.sql** - ゲストプレイヤーテーブル
   - `groups` への外部キー参照
   - 登録なしでゲームに参加可能なプレイヤー

6. **06_events.sql** - イベントテーブル
   - 大会・合宿などのイベント管理
   - イベント固有のルール設定可能

7. **07_games.sql** - ゲーム（半荘）記録テーブル
   - `groups`, `events`, `guest_players` への外部キー参照
   - カスタムルール設定可能

8. **08_game_results.sql** - ゲーム結果テーブル
   - `games`, `profiles`, `guest_players` への外部キー参照
   - プレイヤーごとの対局結果

9. **09_storage_avatars.sql** - アバター画像用Storageバケット
   - プロフィール画像保存用
   - Storage RLSポリシー含む

10. **10_triggers_and_functions.sql** - トリガーと関数
    - `updated_at` 自動更新トリガー
    - グループ作成時の自動処理
    - ユーザー作成時の自動プロファイル作成

## テーブル構造

### コアテーブル

- **profiles**: ユーザープロファイル情報
- **groups**: 麻雀グループ
- **group_rules**: グループのデフォルトルール設定
- **group_members**: グループメンバー関係

### ゲーム関連テーブル

- **guest_players**: ゲストプレイヤー（非登録ユーザー）
- **events**: イベント（大会・合宿など）
- **games**: 半荘記録
- **game_results**: 各プレイヤーの対局結果

### その他

- **storage.objects (avatars)**: プロフィール画像
- **triggers & functions**: 自動処理用

## 主要機能

### 認証とアクセス制御

- Row Level Security (RLS) による細かいアクセス制御
- グループメンバーのみがグループ情報にアクセス可能
- 管理者のみが特定の操作（グループ設定変更など）を実行可能

### ルール設定の柔軟性

1. **グループレベル**: デフォルトルール (`group_rules`)
2. **イベントレベル**: イベント固有のルール (`events.game_type`, `events.start_points`, ...)
3. **ゲームレベル**: 個別ゲームのカスタムルール (`games.custom_start_points`, ...)

優先順位: ゲームレベル > イベントレベル > グループレベル

### プレイヤー管理

- **登録ユーザー**: `profiles` テーブルで管理
- **ゲストプレイヤー**: `guest_players` テーブルで管理
- ゲスト参加により、アカウントなしでゲームに参加可能

### 統計とランキング

- ランキング機能はアプリケーション側で `game_results` テーブルから集計
- イベントランキング: `getEventRankings()` 関数で実装

## 注意事項

### 外部キー制約

テーブル間に外部キー制約があるため、削除時は以下の順序で行ってください：

1. `game_results`
2. `games`
3. `events`, `guest_players`
4. `group_members`, `group_rules`
5. `groups`
6. `profiles`

### RLSポリシーの依存関係

- `groups` テーブルの `groups_select_member` ポリシーは `group_members` テーブルに依存
- すべてのテーブルを作成してからテストすることを推奨

### デフォルト値の更新

- **ウマのデフォルト値**: 10000点 / 5000点 / -5000点 / -10000点 (028_update_uma_default_values.sql)
- 古いデフォルト値（20/10/-10/-20）からの移行を考慮

## Supabase への適用方法

### 方法1: Supabase CLI を使用

```bash
# 各ファイルを順番に適用
supabase db push --file supabase/consolidated_schema/01_profiles.sql
supabase db push --file supabase/consolidated_schema/02_groups.sql
# ... 以下同様に10まで実行
```

### 方法2: Supabase Dashboard を使用

1. Supabase Dashboard > SQL Editor を開く
2. 01_profiles.sql の内容をコピー&ペーストして実行
3. 順番に10_triggers_and_functions.sql まで実行

### 方法3: 統合ファイルを作成

すべてのSQLファイルを1つに統合して実行することも可能です：

```bash
cat supabase/consolidated_schema/*.sql > supabase/full_schema.sql
```

ただし、エラー発生時のデバッグが難しくなるため、個別適用を推奨します。

## バージョン情報

- 作成日: 2025年11月12日
- 元のマイグレーション範囲: 001 〜 028
- 統合SQLファイル数: 10

## 今後の拡張

新しい機能を追加する場合は、このディレクトリに新しいSQLファイルを追加するか、
既存のファイルを更新してください。その際は、このREADMEも更新してください。
