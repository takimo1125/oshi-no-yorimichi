# API36 タグの記録一覧の取得

## 処理概要

- `GET /tags/{tag_name}/records`
- そのタグが付いた公開の記録の一覧を返す
- 参照：データモデル「記録」の並び順、UIS22

## 対応画面

- UIS22 タグ（初期表示と続きの読み込み）

## ビジネスロジック

- 並び順は、記録した時刻（`posted_at`）の新しい順
- 続きの読み込みの対象。1 回に 20 件で固定し、`cursor` で続きを頼む。応答の `next_cursor` が、続きの合図（[APIの約束](../README.md#一覧の続きの読み込み)）
- ログインしているときは、ミュートした利用者の記録を自分の一覧から外す
- 共通の除外（ブロックした相手とされた相手・退会受付中と利用停止中と登録が途中の人・運営者が非表示にしたもの・自分だけのもの）を守る。決まりは [一覧と詳細から除くもの](../README.md#一覧と詳細から除くもの)

## DB項目

### 取得

- `t_record_tag`・`t_record`
- `t_photo`（`target_type` = `record`・`target_id` = 記録の `id`。アイコンは `target_type` = `icon`・`target_id` = `m_user_profile.id`）・`m_user`・`m_user_profile`
- `t_user_block`（ブロック関係の人の記録を除くため）
- `t_user_mute`（ミュートした利用者の記録を自分の一覧から外すため）

## Web API 応答項目の由来

| Parameter Name | Settings | Note |
| --- | --- | --- |
| 記録の項目 | t_record |  |
| 写真 | t_photo |  |
| 記録した人 | m_user・m_user_profile | 表示名（`m_user_profile`）・アイコン（`t_photo`。`target_type` = `icon`） |

## エラー処理

- 404：対象が見つからない。他人の「自分だけ」のものも 404
