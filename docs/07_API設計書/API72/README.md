# API72 通知一覧の取得

## 処理概要

- `GET /notifications`
- 自分の通知の一覧を返す。タブで、すべて・未読・既読に絞れる
- 参照：データモデル「通知」、UIS30

## 対応画面

- UIS30 通知一覧（初期表示、タブの切り替え）

## ビジネスロジック

- 応答の通知の種類 `notification_type`は、値と `_display_name`（表示名）の 2 項目で返す（[APIの約束](../README.md#区分値)）
- 絞り込みは、クエリ `read_status=unread|read` で行う。省いたら「すべて」。すべてを表す値は作らない
- 並び順は、通知を作った時刻（`created_at`）の新しい順
- 続きの読み込みの対象。1 回に 20 件で固定し、`cursor` で続きを頼む
- 除外の決まりは [一覧と詳細から除くもの](../README.md#一覧と詳細から除くもの) のとおり。した人（`actor_user_id`）がブロック関係の相手（両方向）・退会受付中・利用停止・登録が途中の人の通知は、一覧に出さない。対象の記録・展示が運営者の非表示や、他人に見えない状態のときも同じ
- 記録・展示を「自分だけ」にしている間は、それへのいいね・コメントの通知（`record_like`・`record_comment`・`exhibition_like`・`exhibition_comment`）を、一覧に出さない。公開に戻すと、未読・既読も元のまま出る（通知の行は消さず、出すかどうかだけを、対象のいまの公開範囲で決める）。理由：自分だけの間は本人にもいいね・コメントを見せない決まりと、一覧とバッジの数を合わせるため
- いいね・コメント・フォローは、1 回ごとに 1 件の通知にする（まとめない）
- 書き出しの完了・失敗（`export_completed`・`export_failed`）の通知には、`t_export` を結び、書き出しの公開 ID（`export_id`。`target_id` の書き出しの行から出す）と種類（`export_type`。値・`_display_name`。[ENUM11](../../08_データモデル/区分値/ENUM11/README.md)）を返す。押すと、種類が `story_image` なら [UIS43](../../06_画面設計書/UIS43/README.md)、`pdf` なら [UIS44](../../06_画面設計書/UIS44/README.md) を、その書き出しの ID で開く。理由：展示の ID だけでは、再依頼で行が増える書き出しのどれかを決められないため（[データモデル：通知](../../08_データモデル/README.md#t_notification)）
- 通知の対象は、`notification_type` と `target_id` から読む。`record_like` は `t_record`、`exhibition_like`・`exhibition_published` は `t_exhibition`、`record_comment` は `t_record_comment`、`exhibition_comment` は `t_exhibition_comment`、`goods_anniversary` は `m_goods`、`export_completed`・`export_failed` は `t_export` の行を指す。`follow`・`monthly_page`・`weekly_gallery`・`weekend_digest` は対象を持たない。応答の `notification_type` には、展示へのいいね（`exhibition_like`）と展示へのコメント（`exhibition_comment`）も出る
- コメントの通知（`record_comment`・`exhibition_comment`）は、`target_id` のコメントの行（`t_record_comment`・`t_exhibition_comment`）から、記録・展示をたどって遷移先を決める。理由：コメントの通知は記録・展示ではなくコメントを指すため（[データモデル：通知](../../08_データモデル/README.md#t_notification)）
- 通知の種類に、週刊ギャラリーに載った（`notification_type` が `weekly_gallery`）と、月別ページの完成（I-02）がある。対象（`target_id`）は持たない。開く週・月は、通知の `dedupe_key`（`weekly_gallery:2026-11-16`・`monthly:2026-10`）から出す（[ADR-0012](../../12_ADR/0012-1人宛ての通知は同じトランザクションで多数宛てはワーカーで作る.md)）。応答には、開く先の値を持たせる。週刊ギャラリーの通知は `week`（その週の月曜の日付 `YYYY-MM-DD`。API70 の `{week}` と同じ形）、月別ページの通知は `month`（`YYYY-MM`。API71 の `{month}` と同じ形）。押すと、その週の週刊ギャラリー（UIS10・API70）か、その月の月別ページ（UIS17・API71）を開く。`dedupe_key` そのものは応答に出さない

## DB項目

### 取得

- `t_notification`（宛先が自分のもの）
- `m_user`・`m_user_profile`（した人）
- `t_photo`（した人のアイコン。`target_type` = `icon`・`target_id` = `m_user_profile.id`）
- `t_record`・`t_exhibition`・`m_goods`（`target_id` が指す対象。遷移先と、見られるかの判定に使う）
- `t_record_comment`・`t_exhibition_comment`（コメントの通知のコメント。対象の記録・展示をたどる）
- `t_export`（書き出しの完了・失敗の通知の書き出し）

## Web API 応答項目の由来

| Parameter Name | Settings | Note |
| --- | --- | --- |
| 通知の項目 | `t_notification` |  |
| した人 | `m_user`・`m_user_profile` | `actor_user_id`。表示名は `m_user_profile`、アイコンは `t_photo`（`target_type` = `icon`） |
| 対象 | `t_record`・`t_exhibition`・`t_record_comment`・`t_exhibition_comment`・`m_goods`・`t_export` | `target_id`。指す表は `notification_type` で決まる。コメントは、コメントの行から記録・展示をたどる。書き出しは公開 ID と種類を返す |

## エラー処理

- 422 `invalid_format`：`read_status` が決めた値（`unread`・`read`）以外（`read_status` は区分値ではなく、文字列の enum。[API の約束：区分値](../README.md#区分値)）

