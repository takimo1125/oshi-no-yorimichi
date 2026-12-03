# API31 グッズの登録

## 処理概要

- `POST /goods`
- グッズを新しく登録する
- 参照：データモデル「グッズ」、API18、UIS20・UIM02

## 対応画面

- UIS20 グッズの登録（「登録する」）、UIM02 グッズを選ぶ（その場で「登録する」）

## ビジネスロジック

- 名前は必須で 50 文字まで
- グッズの種類 `goods_type` は任意。値（`acrylic_stand`・`can_badge`・`plush`・`figure`・`bromide`・`keychain`・`towel`・`penlight`・`clothing`・`disc`・`book`・その他は `other`。[ENUM06](../../08_データモデル/区分値/ENUM06/README.md)）で 1 つ
- 推し・作品（タグ）は 10 個まで、1 つは 30 文字まで（NFKC の正規化のあとの長さで数える）
- お迎え日は任意。日本時間で今日より後の日付は入れられない
- お迎えした場所は任意で 50 文字まで、メモは任意で 300 文字まで。どちらも本人だけが見られる
- 公式ページの URL は任意で 2,000 文字まで。`http://` か `https://` で始まるものだけ
- 写真は 10 枚まで。1 枚目を代表の写真にする。写真の確かめ（本人の写真であること・付け先の種類が `goods` グッズであること・失敗でないこと・`target_id` が NULL かこのグッズであること）と、`target_id`・`position` を付ける・外す手順はAPI18のとおり
- 前に登録したグッズの内容を写して登録するとき（UIS20 の `copy_from`）は、写真は写さない
- 応答は 201 と、作ったグッズ（[API32](../API32/README.md) と同じ形）

## DB項目

### 取得

- `t_photo`・`m_tag`（結び付けの確かめ）

### 登録

- `m_goods`
- `t_goods_tag`

### 更新

- `t_photo`（送られた写真に `target_id`・`position` を入れる）

## エラー処理

- 422 `invalid_input`：形は正しいが、中身が決まりに合わない。項目ごとの誤りは `errors` で返す。`code` は `required`（名前）、`too_long`（名前・タグ・お迎えした場所・メモ・URL の文字数）、`too_many`（タグの個数・写真の枚数）、`invalid_format`（グッズの種類の値外れ・URL の形・お迎え日の形式）、`future_date`（お迎え日が日本時間で今日より後）、`photo_unavailable`（写真。API18 の表）
