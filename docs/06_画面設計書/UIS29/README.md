# [UIS29] 展示の詳細

パス：`/exhibitions/{exhibition_id}`（プレビューは `/exhibitions/new/preview`・`/exhibitions/{exhibition_id}/edit/preview`）（[画面のパス](../README.md#画面のパス)）

Figma で開く: [`exhibition_detail` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-86960)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `exhibition_detail` | [4:86960](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-86960) | [4:87084](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-87084) | [4:87061](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-87061) | [4:87195](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-87195) |
| `exhibition_preview` | [49:9970](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-9970) | [49:10100](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-10100) | [49:10071](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-10071) | [49:10211](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-10211) |
| `exhibition_detail_self` | [66:12304](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=66-12304) | [66:12408](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=66-12408) | [2016:25392](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2016-25392) | [2016:25437](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2016-25437) |
| `exhibition_detail_with_private` | [2079:26894](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2079-26894) | [2079:26752](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2079-26752) | [2079:26872](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2079-26872) | [2079:26850](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2079-26850) |
| `exhibition_detail_self_hidden` | [2079:25979](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2079-25979) | [2079:26049](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2079-26049) | [2079:26117](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2079-26117) | [2079:26132](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2079-26132) |
| `exhibition_detail_self_reselect` | [2079:26361](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2079-26361) | [2079:26431](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2079-26431) | [2079:26499](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2079-26499) | [2079:26514](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2079-26514) |

## 概要

機能目的:

- 公開されたテーマ展示を見てもらい、いいね・コメント・共有で反応してもらう

機能概要:

- 展示の表紙・タイトル・説明と、並べた記録と解説の表示
- いいね・コメント・共有・通報
- 所有者のプレビュー
- 本人の展示では、編集・削除と書き出しへの導線

関連する機能：D-01、D-04、E-02、E-04、E-05、E-06、H-01、H-06

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | 展示を表示する |
| 2 | いいね | ボタン押下 | — | いいねの状態を切り替える |
| 3 | 共有 | ボタン押下 | — | 展示の URL を共有する（ボタンの形） |
| 4 | コメントを送る | ボタン押下 | — | コメントを送る（ボタンの文言は「送る」） |
| 5 | 作者・プロフィール欄 | 項目押下 | 全状態 | [UIS23](../UIS23/README.md)（`user_posts`）へ遷移 |
| 6 | 通報 | ボタン押下 | `exhibition_detail` | [UIM15](../UIM15/README.md)（`report_form`）を起動（ボタンの形） |
| 7 | みんなの展示に戻る | リンク押下 | `exhibition_detail` | [UIS50](../UIS50/README.md)（`public_exhibitions`）へ遷移 |
| 8 | 編集に戻る | 操作実行 | `exhibition_preview` | プレビューから入力を保持して [UIS28](../UIS28/README.md)（`exhibition_edit`）へ戻る |
| 9 | 編集 | ボタン押下 | `exhibition_detail_self` | [UIS28](../UIS28/README.md)（`exhibition_edit`）へ遷移（本人の展示だけ。右上に置く） |
| 10 | 削除 | ボタン押下 | `exhibition_detail_self` | [UIM13](../UIM13/README.md)（`exhibition_delete_confirm`）を起動（本人の展示だけ。右上の「編集」の横に置く） |
| 11 | わたしの展示に戻る | リンク押下 | `exhibition_detail_self` | [UIS25](../UIS25/README.md)（`exhibitions`）へ遷移（本人の展示だけ） |
| 12 | Instagram用の画像を書き出す | ボタン押下 | `exhibition_detail_self` | [UIS43](../UIS43/README.md)（`export_image_request`）へ遷移（本人の保存済みの展示だけ） |
| 13 | PDFを書き出す | ボタン押下 | `exhibition_detail_self` | 有料権限を確かめ、[UIM07](../UIM07/README.md)（`export_pdf_request`）または [UIM08](../UIM08/README.md) を起動（本人の保存済みの展示だけ。Instagram 用の画像の横に、アイコン付きのボタンで置く） |
| 14 | コメントの「…」 | ボタン押下 | `exhibition_detail`・`exhibition_detail_self` | 「このコメントを通報する」（自分のコメントと、展示の持ち主が見るほかの人のコメントには「削除」）のメニューを開く（[UIS14](../UIS14/README.md) の `post_detail_comment_menu`） |
| 15 | コメントの「削除」 | ボタン押下 | `exhibition_detail`・`exhibition_detail_self` | [UIM18](../UIM18/README.md)（`comment_delete_confirm`）を起動（自分のコメントと、展示の持ち主が見るほかの人のコメントだけ） |
| 16 | 前のコメントを見る | ボタン押下 | `exhibition_detail`・`exhibition_detail_self` | 同じ画面で、さらに古い 20 件のコメントを一覧の上に足す（[いいねとコメント](../README.md#いいねとコメント)） |

## イベント詳細

### 1. 初期表示

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| exhibition_id | 表示する展示の ID | 通常閲覧では保存済みの展示の ID。プレビューでは作成中の ID（保存前でもよい） |
| preview | `true` | [UIS28](../UIS28/README.md) から所有者のプレビューとして開くときだけ渡す。保存前の入力中の内容を表示する。クエリではなく、パス（`/exhibitions/new/preview`・`/exhibitions/{exhibition_id}/edit/preview`）で表す（[画面のパス](../README.md#画面のパス)）。保存済みの展示やコメントは読み込まない |

画面表示制御:

- 他の利用者の公開された展示の場合は、いいね・共有・コメント・通報を表示する。所有者向けの編集の操作は出さない
- タイトルと説明のすぐ下に、「いいね」・「共有」を横に並べた列を置く。「いいね」「共有」「通報」と「Instagram用の画像を書き出す」「PDFを書き出す」は、文字だけにせず、アイコンと文言を並べたボタンの形にする（いいね＝ハート、共有＝共有のアイコン、通報＝旗、画像の書き出し＝画像のアイコン、PDF の書き出し＝書類のアイコン）。[いいねとコメント](../README.md#いいねとコメント) に従う
- コメントの通知（[UIS30](../UIS30/README.md)）から開いたときは、コメント欄の位置（URL の `#comments`）まで移動して表示する
- [UIS28](../UIS28/README.md) の「プレビューで確認」は `exhibition_preview`、他の利用者の展示（[UIS50](../UIS50/README.md)・[UIS23](../UIS23/README.md)）は `exhibition_detail`、自分の展示（[UIS25](../UIS25/README.md)・[UIS23](../UIS23/README.md)）は `exhibition_detail_self` へ進む。`exhibition_detail` は他者の公開展示で、通報・共有・コメントを表示する。編集中のプレビューとは表示条件を分ける
- `preview=true` の場合は [UIS28 のプレビュー仕様](../UIS28/README.md#4-プレビューで確認) に従い、受け取った入力中の内容を表示する。保存・公開の処理は行わず、新規展示のプレビューに保存済み展示の ID を必須としない。通常閲覧用の展示取得で入力中の内容を上書きしない
- 編集中のプレビュー（`exhibition_preview`）では、画面の上に「プレビュー中」と分かる帯を出し、その中に「プレビューです。まだ保存していません。」と「編集に戻る」を置く。いいね・共有・コメント・通報の表示と操作を出さず、コメント取得も行わない。これらの操作は通常閲覧に対してのみ行う
- 本人の展示の場合（[UIS25](../UIS25/README.md) の「見る」から開いたときなど）は、ほかの人が見るのと同じ見た目で表示する。自分だけの展示には「自分だけ」の印を付ける。右上に「編集」（[UIS28](../UIS28/README.md) へ）と「削除」（[UIM13](../UIM13/README.md) を起動）を並べて置き、通報は出さない。公開の展示には「共有」を出し、自分だけの展示には出さない（理由：展示を SNS に貼るのは主に作った本人で、E-05-1 に合うため。自分だけの展示は、本人以外には返さない）。ストーリーズ用画像の書き出し（[UIS43](../UIS43/README.md)）は、この詳細から始める。「削除」は [削除の操作](../README.md#削除の操作) に従う。公開の展示では、いいねとコメントの一覧は見られ、コメントもできる。「みんなの展示に戻る」の代わりに「わたしの展示に戻る」（[UIS25](../UIS25/README.md) へ）を置く（`exhibition_detail_self`）
- 他の利用者の自分だけの展示・存在しない展示の場合は、[UIS48](../UIS48/README.md) を表示する
- 公開の展示に自分だけの記録が入っているとき、ほかの人（未ログインを含む）には、その記録は最初から入っていないものとして見せる。空の枠は出さない。記録の数に数えない。順番の数字は、見える記録だけで 1 から振り直す。その記録の解説も出さない。本人（`exhibition_detail_self`）には、すべての記録を元の順番のまま見せ、自分だけの記録に「自分だけ」の印を付ける
- 表紙にした写真の記録が自分だけで、展示が公開のときは、ほかの人には、展示の中でいちばん前にある、写真のある公開の記録の写真を表紙として見せる。本人には、選んだ写真をそのまま見せる（表紙の選び方は [UIS28](../UIS28/README.md#9-表紙)）
- 展示の記録が、元の記録の削除で 0 件になっても、展示は消さない。ほかの人に見える記録が 0 件のとき（入れた記録がすべて自分だけの場合を含む）は、公開でもほかの人には見せず、[UIS48](../UIS48/README.md) を表示する。本人には、「記録を選び直してください」と表示し、[UIS28](../UIS28/README.md) への「編集」を案内する
- 展示の中の文字だけの記録（写真のない記録）は、写真の枠を出さず、記録のひとことの文字で見せる。写真のある記録が 1 件もない展示は、表紙を置かない
- 自分だけの展示は、本人にもいいね・コメントを表示しない（[公開範囲](../README.md#公開範囲)）
- 運営者が非表示にした展示は、ほかの人には [UIS48](../UIS48/README.md) を表示し、本人には [公開範囲](../README.md#公開範囲) のとおり印を付け、印の横に問い合わせの窓口（`support@oshi-no-yorimichi.com`）を出して見せる
- ブロックしている・されている利用者の展示は [UIS48](../UIS48/README.md) を表示する。ミュートは表示に影響しない
- 展示の持ち主・作者は、「通報」の代わりに「編集」「削除」を持つ。未ログインの閲覧者にも「通報」のボタンを出し、押したら [UIS05](../UIS05/README.md)（`login_required`）へ案内する（[UIM15](../UIM15/README.md)）
- SNS に URL を貼ったときのカード画像（OGP）は、展示ごとに自動で作る。利用者が選ぶ操作はない。表紙にした写真の記録が自分だけのときは、画面と同じく、展示の中でいちばん前にある、写真のある公開の記録の写真をカード画像に使う。展示を自分だけに変えたら、10 分以内に出なくなる（E-05。作り方は [フロントエンドの開発規約](../../03_開発規約/フロントエンド.md#sns-のカード画像)）

### 3. 共有

この展示の URL を共有する。端末の共有機能を使えるブラウザ（主にスマホ）では、端末の共有の画面を開く。使えないブラウザ（主に PC）では、URL をコピーして「URL をコピーしました」と表示する。

### 4. コメントを送る

入力チェック:

| 項目 | チェック |
| --- | --- |
| コメント | 必須。300 文字まで |

画面表示制御:

- コメント欄は並べた記録の後に置く（[いいねとコメント](../README.md#いいねとコメント) に従う）
- 読むのはログインしなくてもできる。書くにはログインが必要で、未ログインで押したら [UIS05](../UIS05/README.md)（`login_required`）へ案内する
- コメントの削除・通知は [いいねとコメント](../README.md#いいねとコメント) に従う。「…」のメニューは、自分のコメントと持ち主が見るほかの人のコメントには「削除」（[UIM18](../UIM18/README.md)。[UIS14](../UIS14/README.md#コメントの削除)）、ほかの人のコメントには「このコメントを通報する」を出す
- 送信したら、新しい 20 件を取得し直す（[いいねとコメント](../README.md#いいねとコメント)）

### 6. 通報

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| target_type | `exhibition`（展示） | 展示のコメントを通報する場合は `exhibition_comment`（展示のコメント）。値は [ENUM07](../../08_データモデル/区分値/ENUM07/README.md) |
| target_id | exhibition_id またはコメントの ID | |

### 8. 編集に戻る

[共通の入力保持](../README.md#未保存の入力と離脱) に従い、入力内容を保って編集を続ける。

### 10. 削除

削除に成功したら、[UIS25](../UIS25/README.md) を表示する。

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| exhibition_id | 表示中の展示の ID | |

### 12. Instagram用の画像を書き出す

作成中のプレビュー（`exhibition_preview`）には置かない。

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| target_type | `exhibition` | |
| target_id | exhibition_id | |

### 13. PDFを書き出す

画面表示制御:

- 本人の保存済みの展示だけに置く。Instagram 用の画像と同じく、右上近くにアイコン付きのボタンで置く
- 有料権限が有効なら、[UIM07](../UIM07/README.md) を起動する
- 有料権限がなければ、[UIM08](../UIM08/README.md) を起動する（`feature` は `pdf_export`）
- 申し込みの確認中なら、[UIS40](../UIS40/README.md) へ遷移する

起動パラメータ（[UIM07](../UIM07/README.md) へ渡す）:

| Name | Value | Memo |
| --- | --- | --- |
| exhibition_id | 表示中の展示の ID | |
