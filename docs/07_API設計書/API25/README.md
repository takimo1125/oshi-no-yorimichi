# API25 記録の作成

## 処理概要

- `POST /records`
- 記録を新しく作る
- 参照：データモデル「記録」、API18、UIS11

## 対応画面

- UIS11 記録の作成（「記録する」、下書きを経ないとき）

## ビジネスロジック

- 写真は 10 枚まで。写真の確かめ（本人の写真であること・付け先の種類が `record` 記録であること・失敗でないこと・`target_id` が NULL かこの記録であること）と、`target_id`・`position` を付ける・外す手順はAPI18のとおり
- タグは 10 個まで、1 つは 30 文字まで（NFKC の正規化のあとの長さで数える）。タグの名前は `m_tag.normalized_name` で探し、なければ作る
- いっしょのグッズは 10 個まで
- ひとことは 300 文字まで。写真がない記録では必須
- 記録の日付は必須。今日（日本時間）より後の日付は入れられない
- 記録の種類 `record_type`（`displayed` 飾った・`carried` 連れていった・`welcomed` 迎えた・`attended` 参戦した。[ENUM04](../../08_データモデル/区分値/ENUM04/README.md)）は任意
- 公開範囲 `visibility_type`（`public` 公開・`private` 自分だけ。[ENUM05](../../08_データモデル/区分値/ENUM05/README.md)）は必須
- 応答は 201 と、作った記録（[API29](../API29/README.md) と同じ形）

## DB項目

### 取得

- `t_photo`・`m_tag`・`m_goods`（結び付けの確かめ）

### 登録

- `t_record`（`status` は `recorded`（下書きでない））
- `t_record_tag`・`t_record_goods`

### 更新

- `t_photo`（送られた写真に `target_id`・`position` を入れる）

## エラー処理

- 422 `invalid_input`：形は正しいが、中身が決まりに合わない。項目ごとの誤りは `errors` で返す。`code` は `required`（日付・公開範囲・写真がないときのひとこと）、`future_date`（記録の日付が日本時間で今日より後）、`too_long`（ひとこと・タグの名前の文字数）、`too_many`（タグ・グッズの個数・写真の枚数）、`invalid_format`（記録の種類・公開範囲の値外れ・記録の日付の形式）、`photo_unavailable`（写真。API18 の表）、`goods_unavailable`（いっしょのグッズ。本人のグッズでない・消した・存在しない）
