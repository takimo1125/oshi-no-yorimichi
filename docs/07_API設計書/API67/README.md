# API67 展示の削除

## 処理概要

- `DELETE /exhibitions/{exhibition_id}`
- 展示を消す
- 参照：UIM13、データモデル「通知」

## 対応画面

- UIM13 展示の削除の確認（「削除する」）

## ビジネスロジック

- 元の記録は残る
- 書き出し（`t_export`）の行は残す。`exhibition_id` は NULL になり、依頼時の展示のタイトル（`exhibition_title`）は残る。消したあとは、その展示の書き出しを再依頼できない（API89）
- その展示を指す通知（`exhibition_like`・`exhibition_published`）と、そのコメントを指す通知（`exhibition_comment`）も、同じトランザクションで消す。理由：通知は対象への外部キーを持たないため。コメントは展示の行を消すと CASCADE で消えるので、コメントを指す通知は、その前に消す（[データモデル：通知](../../08_データモデル/README.md#t_notification)）
- 本人の展示でなければ 404 にする（存在を明かさない）

## DB項目

### 取得

- `t_exhibition`

### 更新

- `t_exhibition`（行を消す。`t_exhibition_record`・いいね・コメントは、外部キーの `ON DELETE CASCADE` で消える）
- `t_notification`（その展示を指す `exhibition_like`・`exhibition_published` と、そのコメントを指す `exhibition_comment` を Gin が消す。通知は対象への外部キーを張らないため）
- `t_export`（行は消さない。`exhibition_id` が NULL になる）

## エラー処理

- 404：対象が見つからない。本人のものでなければ、公開のものも 404
