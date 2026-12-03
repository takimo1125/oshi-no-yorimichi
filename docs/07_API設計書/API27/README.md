# API27 記録の削除

## 処理概要

- `DELETE /records/{record_id}`
- 記録を消す
- 参照：データモデル「記録」「写真」、UIM03

## 対応画面

- UIM03 記録の削除の確認（「削除する」）

## ビジネスロジック

- 行を本当に消す（物理削除）。記録の行を消すと、外部キーの `ON DELETE CASCADE` で DB が次のものも消す。Gin は個別に消さない
  - いいね・コメント・タグ・いっしょのグッズの結び付け
  - 記録が入っていた展示の中の並び（`t_exhibition_record`）。展示自体は残す
  - 書き出しの写しの並び（`t_export_record`）
- 次の 3 つは CASCADE では直らないので、記録の行を消す前に Gin が直す（同じトランザクション）。展示の並びの番号は、消したあとに直す（下の項）
  - 通知：その記録を指す通知（`record_like`）と、その記録のコメントを指す通知（`record_comment`）を消す。理由：通知は対象への外部キーを持たないため。コメントは記録の行を消すと CASCADE で消えるので、コメントを指す通知は、その前に消す（[データモデル：通知](../../08_データモデル/README.md#t_notification)）
  - 展示の表紙：表紙の写真（`t_exhibition.cover_photo_id`）がこの記録の写真の展示は、`cover_photo_id` を NULL に戻す（表示は写真のある最初の記録の写真にフォールバックする）。理由：並びの行が消えて、記録が展示から外れるため
  - 書き出し：その記録を含む書き出しの画像・PDF は、その時点で取り出せなくする。`t_export_record` からその記録を含む書き出しを引き、`t_export.revoked_at` に今の時刻を入れる（すでに入っていれば上書きしない）。理由：記録を消すと `t_export_record` の行も消え、あとから分からなくなるため
- 展示の並びの番号：記録の行を消したあと、その記録が入っていた展示ごとに、残った記録の `t_exhibition_record.position` を、元の順のまま 1 から詰め直す（同じトランザクション）。番号は、いったん 1000 を足してから振り直す。理由：番号を展示ごとの連番に保ち、本人の画面の番号と行の番号をそろえるため。いったん足すのは、振り直しの途中で `uk_t_exhibition_record_position` にぶつからないため（展示の記録は 30 件までなので、足した番号は元の番号と重ならない）。その記録が入っていた展示は、行を消す前に引いておく
- 写真の行には触らない（`t_photo.target_id` は外部キーを持たず、消えた記録を指したまま残る。ID は振り直さないので別の記録を指すことはなく、写真は記録からたどって出すので外には出ない）。写真の行とファイルは毎晩の整理（I-04）に任せる
- 本人の記録でなければ 404 にする（存在を明かさない）

## DB項目

### 取得

- `t_record`
- `t_photo`・`t_exhibition`（表紙の写真がこの記録の写真の展示を引く。`target_type` = `record`・`target_id` = この記録）
- `t_exhibition_record`（削除する記録が入っている展示を引く）
- `t_export_record`（削除する記録を含む書き出しを引く）

### 更新

- `t_record`（行を消す）
- `t_exhibition`（`cover_photo_id` を NULL に戻す）
- `t_exhibition_record`（残った記録の `position` を詰め直す）
- `t_export`（`revoked_at` を入れる）
- `t_notification`（この記録を指す `record_like` と、そのコメントを指す `record_comment` を Gin が消す。通知は対象への外部キーを張らないため）

外部キーの `ON DELETE CASCADE` で DB が消すもの（Gin は更新しない）：

- `t_record_tag`・`t_record_goods`（結び付け）
- `t_exhibition_record`（展示の中の並び）・`t_export_record`（書き出しの写しの並び）
- `t_record_like`・`t_record_comment`

## エラー処理

- 404：対象が見つからない。本人のものでなければ、公開のものも 404
