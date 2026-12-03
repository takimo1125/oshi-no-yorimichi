# [UIS42] 契約情報の確認

パス：`/plus/portal/return`（[画面のパス](../README.md#画面のパス)）

Figma で開く: [`billing_portal_return` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99401)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `billing_portal_return` | [4:99401](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99401) | [4:99458](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99458) | [4:99438](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99438) | [4:99486](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99486) |
| `billing_cancel_pending` | [4:99595](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99595) | [4:99652](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99652) | [4:99637](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99637) | [4:99685](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99685) |
| `billing_cancel_scheduled` | [39:6835](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=39-6835) | [39:6904](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=39-6904) | [39:6878](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=39-6878) | [39:6938](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=39-6938) |

## 概要

機能目的:

- カスタマーポータルから戻ってきた人に、手続きの後の契約の状態を伝える

機能概要:

- 契約の状態の取得と、状態に合わせた画面への振り分け
- 解約の反映を待っている状態と、解約の予約を確認できた状態の表示

関連する機能：G-01、G-02

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | 契約の状態を取得し、状態に合わせて遷移する |
| 2 | 状況を確認する | ボタン押下 | `billing_cancel_pending` | 同じ画面で `billing_portal_return` に切り替える。同じ契約の状態を取得し直す |
| 3 | 設定へ戻る | ボタン押下 | 全状態 | [UIS31](../UIS31/README.md)（`settings`）へ遷移 |
| 4 | 契約管理を開く | ボタン押下 | `billing_cancel_scheduled` | [UIS41](../UIS41/README.md)（`billing_portal_handoff`）へ遷移（解約の予約を確認できた状態） |

## イベント詳細

### 1. 初期表示

起動パラメータ：なし

画面表示制御:

| 契約の状態 | 遷移・表示 |
| --- | --- |
| 契約中（変更しなかった場合を含む） | [UIS38](../UIS38/README.md) へ遷移 |
| 支払い情報の確認が必要 | [UIS38](../UIS38/README.md)（支払い情報の確認が必要な状態）へ遷移 |
| 契約終了 | [UIS38](../UIS38/README.md)（契約終了の状態）へ遷移 |
| 解約の反映を確認中 | 同じ画面で「解約手続きの状況を確認しています」を表示する（`billing_cancel_pending`） |
| 期間末の解約予約を確認済み | 同じ画面で「解約の予約を受け付けました」と、展示プラスを使える最後の日付（「○年○月○日まで展示プラスを使えます」）と、予約を取り消せることを表示する（`billing_cancel_scheduled`）。支払い済み期間の終了までは利用できる状態として、反映確認中と区別する |
| まだ確かめられない | 同じ画面で「契約情報を確認しています」を表示する（`billing_portal_return`） |

- 解約の予約を確認済みの表示には、展示プラスを使える最後の日付を出す。日付は Stripe の契約の期間の終わり（`current_period_end_at`）を日本時間で表し、[UIS38](../UIS38/README.md) の `plus_cancel_scheduled` と同じ文言・日付にする。理由：解約した人がいちばん知りたいのは、いつまで使えるかだから
- 解約の反映を確認中の表示には、終了する日付や残りの日数を出さない。まだ日付が分からない状態で、日付を決めて見せないため
- 解約の効力・返金・予約の取消しの条件は [契約条件](../UIS38/README.md#展示プラスの契約条件) に従う。解約予約だけで有料権限を直ちに終了させない
- 予約の取消しは、カスタマーポータルで行う（[UIS41](../UIS41/README.md)）。取消しを確認できたら、契約中として [UIS38](../UIS38/README.md) へ遷移する
- UIS42 を開いたとき、[API90](../../07_API設計書/API90/README.md) が Stripe から契約を取り直して反映する。何も変えずに戻った人（カードの変更だけの人を含む）は、Webhook を待たずにすぐ UIS38 へ移る。Stripe が答えないときは、「まだ確かめられない」（`billing_portal_return`）を出す。理由：何も変えずに戻ったときは Webhook が届かないことがあり、解約の反映の確認中が終わらなくなるため
- カスタマーポータルから戻ったら、少し時間をおいて契約の状態を確かめ直す
- 「設定へ戻る」: [置き場所](../README.md#戻るリンクの置き場所)

### 2. 状況を確認する

同じ契約の状態を取得し直す。二重に解約を求めたり、新しい申し込みを作ったりしない。
