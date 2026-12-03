# API92 区分値の一覧の取得

## 処理概要

- `GET /code-values`
- API が返す区分値の値と表示名の一覧を返す。クライアント（いまは Web、あとでモバイルアプリ）が、選択肢を作るために使う
- 参照：APIの約束「区分値」、[区分値](../../08_データモデル/区分値/README.md)

## 対応画面

- 区分値の選択肢を出す画面（記録・グッズ・展示の保存、通報、書き出しの申し込み）。Web は、この API で選択肢を作る

## ビジネスロジック

- 応答は、`items` に区分値ごとの要素を入れる。1 つの要素は `enum_id`（例：`ENUM05`）・`field`（API の項目名。例：`visibility_type`）・`values` を持つ。`values` は、ENUM の表の行の順の `value`（値）・`display_name`（表示名）の配列
- 例：`{ "items": [ { "enum_id": "ENUM05", "field": "visibility_type", "values": [ { "value": "public", "display_name": "公開" }, { "value": "private", "display_name": "自分だけ" } ] } ] }`
- 対象は、API が出す区分値だけ。ENUM01（同意の経路）・ENUM09（通報の対応状態）・ENUM14（メールを止めた理由）は出さない
- 値は Go の型つき定数から作る。入力の検証と同じ出どころなので、値の一覧を変えるときは、バックエンドのリリースだけで足りる
- ページングはしない（`cursor` を受け付けない）
- 応答の `Cache-Control` は、共通の決まりのとおり `no-store`
- 未ログインでも見られる

## DB項目

- なし

## エラー処理

- なし（200 のみ）
