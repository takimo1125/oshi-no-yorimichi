# API88 書き出しの取得

## 処理概要

- `GET /exports/{export_id}`
- 書き出しの状態（作成中・完成・失敗）と、完成したときの保存用の URL を返す
- 参照：機能一覧「書き出した画像・PDF」、UIS43・UIS44

## 対応画面

- UIS43 ストーリーズ用画像の書き出し（初期表示）、UIS44 PDF 書き出しの状況（初期表示）、通知から開くとき

## ビジネスロジック

- 応答の書き出しの状態 `status`・書き出しの種類 `export_type`は、値と `_display_name`（表示名）の 2 項目で返す（[APIの約束](../README.md#区分値)）
- 応答に `exhibition_title` を返す。展示を消したあとも、書き出しの行は残り、依頼時のタイトルを返す（展示が消えたあとの再依頼はできない。API89）
- 応答に、書き出しの対象の展示の公開 ID（`exhibition_id`。`t_exhibition.public_id`）を返す。展示が消えていれば（`t_export.exhibition_id` が NULL）、項目を省く。UIS43・UIS44 が「展示に戻る」で使う
- 作成中の「収録する記録の一覧」は、依頼したときの写し（`t_export_record`）から出す。今の展示の内容ではない
- 作ってから 7 日で消す。元の記録を消したときと退会のときは、その時点で取り出せなくする（`t_export.revoked_at` に時刻を入れる）
- 完成の書き出しのうち、`revoked_at` が NULL で、`expires_at` が今より後のものだけ、署名付き URL を返す。それ以外の完成の書き出しは URL を返さず、`expires_at` と `revoked_at` を返す。画面は、`revoked_at` があれば「収録した記録が削除されたため、取り出せません」、なければ（`expires_at` が過ぎている）「保存期間が過ぎたため、取り出せません」を出す。理由：期限切れと取り出せなくした場合は文が違い、画面が `status` だけでは見分けられないため
- 応答に `expires_at`・`revoked_at` を返す。完成のときだけ `expires_at` が入る。`expires_at`・`revoked_at` は、入っていなければ項目を省く（`null` は返さない。[APIの約束：値の形](../README.md#値の形)）
- PDF は、有料権限を確かめた依頼だけを出す

## DB項目

### 取得

- `t_export`・`t_export_record`
- `t_exhibition`（`public_id`。展示が消えていなければ）

## エラー処理

- 404：対象が見つからない。他人の「自分だけ」のものも 404
