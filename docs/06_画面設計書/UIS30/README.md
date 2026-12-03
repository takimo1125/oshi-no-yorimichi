# [UIS30] 通知一覧

パス：`/me/notifications`（[画面のパス](../README.md#画面のパス)）

Figma で開く: [`notifications` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-87394)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `notifications` | [4:87394](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-87394) | [4:87507](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-87507) | [4:87488](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-87488) | [4:87611](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-87611) |
| `notifications_empty` | [4:97529](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-97529) | [4:97575](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-97575) | [4:97560](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-97560) | [4:97616](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-97616) |
| `notifications_loading` | [2011:18439](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2011-18439) | [2011:18517](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2011-18517) | [2013:31780](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2013-31780) | [2013:31817](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2013-31817) |
| `notifications_unread` | [2001:11215](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2001-11215) | [2001:11355](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2001-11355) | [2013:34252](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2013-34252) | [2013:34290](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2013-34290) |
| `notifications_read` | [2001:11285](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2001-11285) | [2001:11425](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2001-11425) | [2013:34328](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2013-34328) | [2013:34366](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2013-34366) |
| `notifications_unread_99plus` | [2070:18995](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2070-18995) | — | [2070:19030](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2070-19030) | — |

## 概要

機能目的:

- 自分宛ての通知を見て、それぞれの対象へ移動してもらう

機能概要:

- 自分宛ての通知の一覧（すべて・未読・既読で絞り込み）
- 通知の対象の画面への移動と、既読にする処理
- 通知の設定への導線（見出しの行の右上のボタン）

関連する機能：F-01、F-02、F-03、F-04、F-05、F-06、C-06

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | 自分宛ての通知を表示する |
| 2 | すべて・未読・既読 | タブ押下 | `notifications`・`notifications_unread`・`notifications_read` | 同じ画面で通知を絞り込む。「すべて」は `notifications`、「未読」は `notifications_unread`、「既読」は `notifications_read` に切り替える |
| 3 | 通知 | 項目押下 | `notifications` | 通知を既読にし、種類ごとの遷移先（「3. 通知」の表）へ遷移。Figma の遷移先は、フォロー通知が [UIS23](../UIS23/README.md)（`user_posts`）、コメント通知が [UIS14](../UIS14/README.md)（本人の公開の記録 `own_post_detail_public`。理由：通知が指すのは自分の記録で、開いた先で編集や返信ができるため。自分だけの記録への通知は一覧に出さないので、公開の記録として描く）、展示の公開通知が [UIS29](../UIS29/README.md)（`exhibition_detail`）、お迎え記念日が [UIS19](../UIS19/README.md)（`goods_detail`）、書き出し完了が [UIS44](../UIS44/README.md)（`export_pdf_ready`）、月別ページが [UIS17](../UIS17/README.md)（`monthly`）、週刊ギャラリー掲載が [UIS10](../UIS10/README.md)、週末便が [UIS09](../UIS09/README.md)（`home_following`） |
| 4 | 通知の設定へ | ボタン押下 | `notifications` | [UIS33](../UIS33/README.md)（`notification_settings`）へ遷移 |
| 5 | みんなの記録を見る | ボタン押下 | `notifications_empty` | [UIS09](../UIS09/README.md)（`home`）へ遷移 |

## イベント詳細

### 1. 初期表示

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| tab | `unread` または `read` | 「未読」「既読」のタブのとき。省略したら「すべて」 |

画面表示制御:

- 通知ごとに、文章・日時・未読かどうかを表示する
- 「通知の設定へ」は、見出しの行の右上にボタンで置く。見出しの行の置き方は[見出しとボタンの並べ方](../README.md#見出しとボタンの並べ方)に従う。理由：通知が多くても押せるようにするため。いちばん下には置かない
- 見出しの下のタブ「すべて」「未読」「既読」で絞り込む（`notifications_unread`・`notifications_read`）
- 未読の数のバッジは、99 を超えたら「99+」と表示する（PC のサイドバー。スマホは点だけ）
- いいね・コメント・フォローは、1 回ごとに 1 件の通知にする。同じ記録へのいいねなどをまとめない
- 運営者からのお知らせは、初版では表示しない
- 通知が 0 件の場合は「通知はまだありません。」と、ホームへの導線を表示する（`notifications_empty`）。「未読」「既読」のタブで 0 件のときは、「未読の通知はありません」「既読の通知はありません」を出す

### 3. 通知

画面表示制御:

- 通知の行全体を 1 つのリンクにし、押したら通知の種類ごとに次の画面へ遷移する。行の中に「記録を見にいく」「展示を見る」などの別のボタンは置かない
- 自分の記録・展示へのいいね・コメントの通知は、本人の記録・展示として開く。他の利用者の記録・展示の見た目では開かない
- コメントの通知は、遷移先のコメント欄の位置（`#comments`）まで移動して表示する
- 通知の元の記録・展示が削除されている、または見られなくなっているときは、[UIS48](../UIS48/README.md) を表示する

| 通知の種類 | 遷移先 |
| --- | --- |
| フォローされた | [UIS23](../UIS23/README.md)（フォローした人のページ） |
| 自分の記録へのいいね・コメント | [UIS14](../UIS14/README.md)（本人の記録として開く）。コメントは `#comments`。記録を自分だけに変えている間は、この通知を一覧に出さず、未読の数（バッジ）にも数えない（公開に戻すと、未読・既読も元のまま出る。理由：自分だけの間はいいね・コメントを本人にも出さない [業務ルール](../../04_ユーザーストーリー/業務ルール.md)「記録の公開範囲を変えたとき」と、開いた画面が合うため） |
| 自分の展示へのいいね・コメント | [UIS29](../UIS29/README.md)（本人の展示 `exhibition_detail_self`）。コメントは `#comments`。展示を自分だけに変えている間は、この通知を一覧に出さず、未読の数（バッジ）にも数えない（記録と同じ。「展示の公開範囲を変えたとき」） |
| フォローしている人の展示の公開 | [UIS29](../UIS29/README.md)（`exhibition_detail`）。展示がはじめて公開になったときの 1 回だけ（最初から公開で保存した場合も含む）。自分だけに変えてから公開に戻しても、もう一度は通知しない |
| 好きなタグの週末便 | [UIS09](../UIS09/README.md)（`home_following`） |
| お迎え記念日 | [UIS19](../UIS19/README.md) |
| 月別ページの完成 | [UIS17](../UIS17/README.md)（できた月）。毎月 1 日 4:00 の定期処理（I-02）が、本人への通知を作る。前の月に写真が 1 枚もなければ、通知を作らない。通知の設定（[UIS33](../UIS33/README.md)）の種類には入れない（オフにできない） |
| 週刊ギャラリーに載った | [UIS10](../UIS10/README.md)（通知の `dedupe_key` が指す週（前の週）の週刊ギャラリー）。毎週月曜のバッチ（I-07）が、その週に選ばれる写真の持ち主を、見るときと同じ選び方で求めて通知する。1 人に 1 週 1 件。通知の設定の「週刊ギャラリー」がオフの人には作らない。メールでは送らない |
| ストーリーズ用画像の完成 | [UIS43](../UIS43/README.md)（完成した状態） |
| PDF の完成 | [UIS44](../UIS44/README.md)（完成した状態） |
| 書き出しの失敗（ストーリーズ用画像・PDF） | [UIS43](../UIS43/README.md)（`export_image_failed`）・[UIS44](../UIS44/README.md)（`export_pdf_failed`）。種類は「書き出しの完了」と同じ。写真の加工の失敗は通知にせず、記録・グッズの編集の画面の状態（`photo_failed`）で知らせる |

### 補足

週末便は毎週金曜 19:00、週刊ギャラリーに載った通知は毎週月曜 07:00、お迎え記念日は毎朝 08:00（いずれも日本時間）のバッチが対象者を抽出する。

- 週末便は、フォローしているタグの新着（前の週の金曜 19:00 から今週の金曜 19:00 までに記録された公開の記録）をまとめる。自分の記録と、ブロック・ミュートした相手の記録は入れない。新着が 0 件の人には届けない。アプリの中の週末便は、件数を絞らず、押すとホームの「フォロー中」（[UIS09](../UIS09/README.md)）を開く。タグごとに新しい順に並べるのは、メールの本文で、1 つのタグにつき新しい順に 5 件までにする（[業務ルール](../../04_ユーザーストーリー/業務ルール.md) に従う）。タグの数に上限は設けない。退会受付中・利用停止中の人には届けない
- お迎え記念日は、迎えて 1 年後の同じ月日から知らせる（当日は知らせない）。2 月 29 日のグッズは、うるう年は 2 月 29 日に知らせ、2 月 28 日には知らせない。写真がない・準備中のグッズは、写真なしで知らせる。退会受付中・利用停止中の人には届けない
