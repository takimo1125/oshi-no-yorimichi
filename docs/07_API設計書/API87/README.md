# API87 書き出しの依頼

## 処理概要

- `POST /exports`
- 展示の書き出し（ストーリーズ用の画像か PDF）を頼む。種類と対象の展示を送る。作るのはサーバー側（ワーカー）で、できたら通知が届く（F-05）
- 参照：機能一覧 E-04・E-06・F-05、UIS43・UIM07

## 対応画面

- UIS43 ストーリーズ用画像の書き出し（「画像をつくる」）、UIM07 PDF 書き出しの確認（「PDF を作成する」）

## 処理シーケンス

```mermaid
sequenceDiagram
  actor U as 利用者
  participant Next as Next.js
  participant Gin as Gin (API87)
  participant DB as DB
  participant SQS as SQS
  U ->> Next : 操作
  Next ->> Gin : POST /exports
  Gin ->> DB : 取得・登録・更新（「DB項目」のとおり）
  Gin ->> SQS: 書き出しの仕事を入れる（JOB）
  Gin -->> Next : 応答
  Next -->> U : 表示
```

## ビジネスロジック

- 書き出せるのは本人の展示だけ。サーバー側でも、本人以外からの依頼を受け付けない
- 書き出しの種類 `export_type` は、値で送る（`story_image` ストーリーズ用画像・`pdf` PDF。[ENUM11](../../08_データモデル/区分値/ENUM11/README.md)）
- PDF（`pdf`）は展示プラスが必要。受け付けのときに有料権限を確かめ、なければ 403 `plus_required`
- 依頼の時点の展示の内容を、書き出しに写して持つ。タイトル・説明・表紙の写真を `t_export` に、記録の並びと展示用の解説を `t_export_record` に写す（[データモデル：t_export](../../08_データモデル/README.md#t_export)）。ワーカー（JOB02・JOB03）は、展示ではなくこの写しから作る。記録のひとこと・写真は写さず、処理する時点の最新を使う。展示を消しても書き出しの行は残り（`exhibition_id` は NULL になる）、写したタイトルで出せる
- ストーリーズ用の画像は 1080×1920（9:16）。展示の解説は入れない。自分だけの記録の写真も、本人の書き出しには使える
- 同じ内容の書き出しの二重は、防がない（応答が届かなかったときの頼み直しや、画面を開き直しての頼み直しは、別の依頼として受け付ける）。理由：できた 1 件は、ワーカーの処理が 1 回増えるだけで、利用者に追加の料金がかからないため（[ADR-0026](../../12_ADR/0026-二重送信の鍵は持たず送り直しの二重は受け入れる.md)）
- 応答は 201 と、作った書き出し（[API88](../API88/README.md) と同じ形）

## DB項目

### 取得

- `t_exhibition`・`t_exhibition_record`（対象と、写す内容）
- `t_subscription`（展示プラスの権限。PDF のとき）

### 登録

- `t_export`（`export_type`・`status` は `processing`（処理中）・`exhibition_id`・`exhibition_title`・`exhibition_description`・`cover_photo_id`）
- `t_export_record`（展示の記録の並びと解説の写し）

## エラー処理

- 422 `invalid_input`：形は正しいが、中身が決まりに合わない。項目ごとの誤りは `errors` で返す（`code` は `required`・`invalid_format`）
- 404：対象が見つからない。他人の「自分だけ」のものも 404
- 403 `plus_required`：PDF の依頼で、展示プラスの有料権限がない
