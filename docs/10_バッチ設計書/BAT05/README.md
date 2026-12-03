# BAT05 退会から 1 か月たったデータを消す

## 処理概要

- 機能 ID：[I-05](../../04_ユーザーストーリー/機能一覧.md#i-決まった時刻に動く処理)。版は初版。ストーリーは [I-05-1](../../04_ユーザーストーリー/ストーリー/I_決まった時刻に動く処理.md#i-05-1-退会したあとのデータが残り続けない)
- 毎日 3:00 に、退会を受け付けてから 1 か月たった人のデータを消す
- 退会を受け付けたあとは、すぐにほかの人から見えなくなっている。消えるのは、この処理が動いたとき
- 消すもの：利用者本人のデータ、Cognito の利用者、退会した人の写真のファイル（元・一覧用の小さい画像・表示用の画像）、書き出したファイル（S3 の `exports/{利用者の public_id}/` の下。退会の受付の時点で取り出せなくしてあり、ここでは残っていれば消す）、展示プラスの契約の写し（`t_subscription`）、`t_email_suppression` のうち退会した人のメールアドレスの行、退会した人がほかの人の記録・展示に付けたいいね・コメント、その人のフォロー（した・された両方）
- 消さないもの：通報の記録（対応を終えてから 1 年残す）、Stripe にある請求の情報（法令で決められた期間だけ Stripe に残る）

## 起動

| 項目 | 内容 |
| --- | --- |
| 時刻 | 毎日 3:00（日本時間。[機能一覧](../../04_ユーザーストーリー/機能一覧.md#i-決まった時刻に動く処理)） |
| 引数 | `purge-withdrawn-users` |
| 基準の時刻 | `--at`（[README](../README.md#バッチの決まり)） |

## 対象の選び方

- `m_user.withdrawal_requested_at` が空でなく、削除の対象になる時刻が、基準の時刻以前の人
- 削除の対象になる時刻は、「受け付けた時刻の、日本時間で翌月の同じ日の同じ時刻」。翌月に同じ日がなければ、その月の末日の同じ時刻にする（例：1 月 31 日 15:00 に受け付けたなら、平年は 2 月 28 日 15:00）
- 対象の時刻を過ぎたあとの、最初の毎日 3:00 の処理で消す。処理が遅れても、対象の時刻を過ぎたら、退会の取り消しはできない扱いにする（取り消す側の API が断る。[I-05-1](../../04_ユーザーストーリー/ストーリー/I_決まった時刻に動く処理.md#i-05-1-退会したあとのデータが残り続けない)）
- 退会を取り消した人（`withdrawal_requested_at` が空に戻った人）は、対象にならない

## 処理の流れ

1 回の実行で消すのは、100 人まで。残りの人は、次の実行で消す。利用者 1 人ごとに、次の順で行う。

1. Cognito の利用者を、`AdminDeleteUser` で消す。DB の行より先に消す。利用者がもういないときの `UserNotFoundException` は、成功として扱う。
2. その人の写真（`t_photo`）の S3 のファイル（元の写真・一覧用の小さい画像・表示用の画像）を消す。
3. 書き出したファイル（`exports/{利用者の public_id}/` の下）を、まとめて消す。残っていれば消す。
4. 1 人分を 1 つのトランザクションで、DB の行を、外部キーの向きに従って、子から先に消す。同じ番号の中の表は、互いに参照しないので、どの順でもよい。
   - 最初に、その人の記録・展示・コメント・グッズ・書き出しを指す通知を消す（`t_notification`。種類ごとに `target_id` で引く。`record_like` は記録、`exhibition_like`・`exhibition_published` は展示、`record_comment` は `t_record_comment`、`exhibition_comment` は `t_exhibition_comment`、`goods_anniversary` はグッズ、`export_completed`・`export_failed` は書き出し）。理由：通知は対象への外部キーを持たず、対象の行が消えると、どの通知が指していたかを引けなくなるため。コメントは、その人が付けたものと、その人の記録・展示に付いたほかの人のものの両方を引く。以下の番号は、この後に行う
   1. プロフィールの行（`m_user_profile`）を消す（アイコンの写真は `t_photo.target_id` が指すだけで外部キーがないので、順は問わない）
   2. 利用者を直接参照するだけの表（`user_id` などで引いて消す）：`t_record_comment`・`t_exhibition_comment`（その人が付けたコメント）、`t_record_like`・`t_exhibition_like`（その人が付けたいいね）、`t_notification`（宛先 `recipient_user_id` がその人のもの。上で消した対象を指す通知を除いた残り）、`t_user_follow`（`follower_user_id` と `following_user_id` の両方）、`t_tag_follow`、`t_user_block`・`t_user_mute`（`user_id` と相手の列の両方）、`t_user_oshi_tag`、`t_user_legal_consent`、`t_user_legal_revision_ack`、`m_user_notification_setting`、`t_subscription`、`t_export`
   3. 中間表：`t_exhibition_record`（その人の展示のもの）、`t_record_tag`・`t_record_goods`（その人の記録のもの）、`t_goods_tag`（その人のグッズのもの）
   4. `t_exhibition`（`cover_photo_id` が `t_photo` を指すので、`t_photo` より先）
   5. `t_record`
   6. `m_goods`
   7. `t_photo`（その人の写真を `user_id` で消す。写真の付け先（`target_id`）は外部キーではないので、記録・グッズ・プロフィールとの順は問わない。`t_exhibition.cover_photo_id` が指すので、4 のあと）
   8. `t_email_suppression`（その人のメールアドレスの行。外部キーがないので、順は問わない）
   - `ON DELETE CASCADE` で自動で消えるもの（個別には消さない）：その人の記録・展示に、ほかの人が付けたコメント・いいね（`t_record_comment`・`t_exhibition_comment`・`t_record_like`・`t_exhibition_like` の `record_id`・`exhibition_id`。手順 4 の中の 4（`t_exhibition`）・5（`t_record`）で消える）。その人がした通知（`t_notification.actor_user_id`。手順 5 で `m_user` を消すときに消える）。その人の記録・展示・グッズを指す通知は、上で先に消すので、CASCADE には頼らない
   - 書き出しの写し（`t_export_record`）は、`t_export` を消すときに `ON DELETE CASCADE` で消える。書き出しを指す通知（`export_completed`・`export_failed`）は、外部キーがないので、上で先に消す
   - 中間表（手順 4 の中の 3 の表）も、親の記録・展示・グッズを消すときに `ON DELETE CASCADE` で消える
   - `t_export.exhibition_id` は `ON DELETE SET NULL` だが、2 で `t_export` を先に消すので、実際には何も起きない
   - 通報（`t_report`）は消さない
5. 最後に、利用者の行（`m_user`）を消す（4 と同じトランザクション）。
6. 消した人数と、失敗した人数を、ログに出す。

## 使う表

| 表 | 使い方 |
| --- | --- |
| `m_user` | 取得・削除。退会の受付と、利用者の行 |
| `m_user_profile` | 削除。プロフィールの行 |
| `t_photo` | 取得・削除。S3 のファイルのキー（写真の `public_id`）の取得にも使う |
| `t_record`・`t_record_tag`・`t_record_goods` | 削除 |
| `t_exhibition`・`t_exhibition_record` | 削除 |
| `m_goods`・`t_goods_tag` | 削除 |
| `t_record_comment`・`t_exhibition_comment`・`t_record_like`・`t_exhibition_like` | 削除。その人が付けたもの（ほかの人の記録・展示へのものを含む） |
| `t_user_follow`・`t_tag_follow` | 削除 |
| `t_user_block`・`t_user_mute`・`t_user_oshi_tag` | 削除 |
| `t_notification`・`m_user_notification_setting` | 削除。宛先がその人の通知と、その人の記録・展示・コメント・グッズ・書き出しを指す通知を、`target_id` で削除する。その人がした通知は、`actor_user_id` の外部キーの `ON DELETE CASCADE` で消える（理由：した人が消えた通知は意味がないため） |
| `t_user_legal_consent`・`t_user_legal_revision_ack` | 削除 |
| `t_export`・`t_export_record` | 削除。`t_export_record` は `t_export` の `ON DELETE CASCADE` で消える |
| `t_subscription` | 削除 |
| `t_email_suppression` | その人のメールアドレスの行を削除 |
| Cognito・S3（`exports/{利用者の public_id}/`） | Cognito は `AdminDeleteUser`、S3 はまとめて削除 |
| `t_report` | **消さない**（外部キーを張らず、通報した人が消えた状態を許す。[ADR-0015](../../12_ADR/0015-いいねコメントは対象ごとに外部キーを張り通報は張らない.md)） |

## 冪等性

- 同じ日をもう一度処理しても、まだ消えていない人だけが対象になる。消えた人は、利用者の行がないので、選ばれない。
- Cognito と S3 のファイルを先に消し、DB の行を 1 つのトランザクションで消す。Cognito か S3 を消したあとで落ちたときは、DB の行が残るので、次の実行で同じ人が選ばれ、続きから消す。S3 の削除は、ファイルがなくても成功する。Cognito は、`UserNotFoundException` を成功として扱う。
- DB の行は、1 人ぶんをまとめて 1 つのトランザクションで消す。途中までしか消えない状態は残らない。
- 1 人の失敗は、ほかの人を止めない。

## 失敗したとき

- 1 人の失敗で、残りを止めない。失敗した人は、次の実行でまた対象になる。
- 失敗が 1 人でもあれば、最後にバッチを失敗で終え、Batch のジョブの失敗としてアラームで知らせる。
- DB の自動バックアップは 7 日で消える（[インフラ設計](../../11_インフラ設計/README.md)の「RDS の自動バックアップを 7 日保持する」）。退会した人のデータは、消してから最長 7 日で、バックアップからも消える（プライバシーポリシーの「7. 保存期間と削除」。[I-05-1](../../04_ユーザーストーリー/ストーリー/I_決まった時刻に動く処理.md#i-05-1-退会したあとのデータが残り続けない)）。

## 関連

- 機能：I-05、A-04（退会）
- 画面：[UIS35](../../06_画面設計書/UIS35/README.md)・[UIS37](../../06_画面設計書/UIS37/README.md)・[UIS51](../../06_画面設計書/UIS51/README.md)
- 同じ 3:00 に動く：[BAT04](../BAT04/README.md)（使われなかった写真）、[BAT07](../BAT07/README.md)、[BAT09](../BAT09/README.md)。BAT04 が、退会した人の写真を先に消すことはない（BAT05 は 1 人分を 1 つのトランザクションで消すので、コミットされるまで、付け先の記録などの行が残っている）。同じ写真を両方が消そうとしても、どちらも「ないものを消す」だけで済む
- 用語：[退会](../../GLOSSARY.md)
