# [UIM15] 通報

Figma で開く: [`report_form` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-89784)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `report_form` | [4:89784](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-89784) | [4:89868](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-89868) | [4:89853](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-89853) | [4:89947](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-89947) |
| `report_sent` | [4:89962](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-89962) | [4:90013](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-90013) | [4:90002](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-90002) | [4:90044](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-90044) |
| `report_already_sent` | [2068:18535](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2068-18535) | [2068:18552](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2068-18552) | [2068:18542](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2068-18542) | [2068:18559](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2068-18559) |

## 概要

機能目的:

- 問題のある記録・コメント・展示・利用者を運営者に知らせてもらう

機能概要:

- 通報の対象の表示、理由と詳しい内容の入力、受け付けたことの表示

関連する機能：H-01

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | 通報の対象を表示する |
| 2 | 通報する | ボタン押下 | `report_form` | 通報を送り、同じモーダルで `report_sent` に切り替える |
| 3 | キャンセル・閉じる | ボタン押下 | `report_form`・`report_sent` | モーダルを閉じて、開いた元の画面に戻る |

## イベント詳細

### 1. 初期表示

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| target_type | `record`（記録）・`record_comment`（記録のコメント）・`exhibition`（展示）・`user`（利用者）・`exhibition_comment`（展示のコメント）のどれか | 値は [ENUM07](../../08_データモデル/区分値/ENUM07/README.md) |
| target_id | 対象の ID | |

画面表示制御:

- 開いた元の画面に重ねる。位置は [モーダルの位置](../README.md#モーダルの位置) に従う
- 対象の種類に合わせて、説明の文言を変える（例：「この記録について」）
- ログインしていない人には、このモーダルを開かない。「通報」を押したら [UIS05](../UIS05/README.md)（`login_required`）へ案内する
- 同じ人が同じ対象を通報できるのは 1 回だけ。2 回目からは、このモーダルを開いたときに、フォームの代わりに「通報済み」と表示し、送れないようにする（閉じるだけ置く）。「通報済み」かどうかは、通報の取得（[API63](../../07_API設計書/API63/README.md)）が返したかで決める。404 が返ったら、まだ通報していないと読む。理由：このモーダルを開けるのは対象が見えているときなので、404 を「対象がない」と区別しなくてよいため。コメントを通報した場合の対象はそのコメントで、記録とは別に数える

### 2. 通報する

入力チェック:

| 項目 | チェック |
| --- | --- |
| 通報の理由 | 「不適切と感じる内容」「迷惑な内容」「個人情報が含まれる」「その他」から選ぶ。1 つだけ選ぶ |
| 詳しい内容 | 任意。500 文字まで |

画面表示制御:

- 送れたら、同じモーダルの中で `report_sent` に切り替える。送る前には受け付けたと表示しない
- 通報の送信（[API62](../../07_API設計書/API62/README.md)）が 409 `already_reported` を返したら、同じモーダルの中で `report_already_sent` に切り替える
- 対応の結果や期限は約束しない
- 通報された人には知らせない

### 3. キャンセル・閉じる

開いた元の画面にそのまま戻る。送る前にキャンセルしたら何も送らない。送ったあとは「閉じる」だけを置く。

### 補足

通報が届いたら Slack に知らせ、運営者が管理者用のコマンドで対応する。Slack の知らせには、通報の公開 ID・対象の種類・通報の理由だけを載せる。通報した人は載せない。チャンネルはインフラ設計で決める。通報の記録は、対応を終えてから 1 年残して消す。退会のバッチ（I-05）では消さない。運営者は、記録・コメントに加えて展示も非表示にできる。非表示にされたものは、本人には「運営が非表示にしました」の印を付けて見せ、本人への通知はしない（[UIS14](../UIS14/README.md)・[UIS29](../UIS29/README.md)）。
