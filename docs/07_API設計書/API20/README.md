# API20 下書きの取得

## 処理概要

- `GET /drafts/{draft_id}`
- 下書きを 1 件返す。UIS11 では入力の復元に、UIM10 では削除対象の表示に使う
- 参照：データモデル「記録」、UIS11・UIM10

## 対応画面

- UIS11 記録の作成（初期表示、`draft_id` ありのとき）、UIM10 下書きの削除の確認（初期表示）

## ビジネスロジック

- 応答の記録の状態 `status`・記録の種類 `record_type`・公開範囲 `visibility_type` は、値と `_display_name`（表示名）の 2 項目で返す（[APIの約束](../README.md#区分値)）
- 下書きの公開範囲を復元しても、公開扱いにしない
- 下書きと記録は同じ表 `t_record` に持ち、`status` で分ける。下書きを記録すると同じ ID の記録になる
- 下書きは必須項目なし。全項目が空でも保存できる。日付を入れる場合は、今日（日本時間）より後の日付は入れられない

## DB項目

### 取得

- `t_record`
- `t_photo`（`target_type` = `record`・`target_id` = 下書きの `id`）・`t_record_tag`・`t_record_goods`

## Web API 応答項目の由来

| Parameter Name | Settings | Note |
| --- | --- | --- |
| 写真 | t_photo | 応答に入れる写真の形 |
| タグ | t_record_tag・m_tag |  |
| いっしょのグッズ | t_record_goods・m_goods |  |

## エラー処理

- 404：対象が見つからない。他人の「自分だけ」のものも 404
