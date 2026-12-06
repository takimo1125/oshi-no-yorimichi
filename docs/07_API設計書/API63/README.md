# API63 自分の通報の取得

## 処理概要

- `GET /reports`
- 対象への自分の通報を、一覧の形で返す。通報済みなら 1 件、まだなら 0 件。UIM15 は、1 件あればフォームの代わりに「通報済み」と出す
- 参照：UIM15

## 対応画面

- UIM15 通報（初期表示。対象を通報済みかどうか）

## ビジネスロジック

- 応答の通報の対象の種類 `target_type`・通報の理由 `reason_type`は、値と `_display_name`（表示名）の 2 項目で返す（[APIの約束](../README.md#区分値)）
- 応答は一覧の形（`{ "items": [...] }`）で、まだ通報していないときは空の `items` を 200 で返す。同じ人が同じ対象を通報できるのは 1 回だけなので、`items` は 0 件か 1 件で、`next_cursor` は付けない。理由：`GET /reports` は通報の集まりを読むパスなので、一覧の形で返す。「まだ通報していない」はふつうの状態なので、エラー（404）で表さない
- 対象は `target_type`（値。[ENUM07](../../08_データモデル/区分値/ENUM07/README.md)）と `target_id` で指定する。`target_id` は対象の公開 ID（UUID）で、調べるときに内部の ID に引き直す（[データモデル：t_report](../../08_データモデル/README.md#t_report)）

## DB項目

### 取得

- `t_report`

## エラー処理

- 422 `invalid_input`：`target_type`・`target_id` が足りない・形が違う（`errors[].code` は `required`・`invalid_format`）
- 404：対象が見つからない。他人の「自分だけ」のものも 404
