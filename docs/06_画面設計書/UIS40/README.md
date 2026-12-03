# [UIS40] 申し込み状況の確認

パス：`/plus/checkout/return`（[画面のパス](../README.md#画面のパス)）

Figma で開く: [`billing_checkout_pending` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-98851)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `billing_checkout_pending` | [4:98851](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-98851) | [4:98910](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-98910) | [4:98893](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-98893) | [4:98943](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-98943) |
| `billing_checkout_success` | [4:98960](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-98960) | [4:99021](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99021) | [4:99007](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99007) | [4:99059](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99059) |
| `billing_checkout_canceled` | [4:99073](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99073) | [4:99123](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99123) | [4:99109](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99109) | [4:99150](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99150) |
| `billing_checkout_error` | [4:99164](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99164) | [4:99215](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99215) | [4:99201](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99201) | [4:99243](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99243) |

## 概要

機能目的:

- Stripe Checkout から戻ってきた人に、申し込みの結果を正しく伝える

機能概要:

- 有料権限が有効になったかの確認
- 確認中・成功・中断・確認できない、の状態の表示

関連する機能：G-01、G-02

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | 申し込みの状態を取得し、状態に合わせた表示にする |
| 2 | 状況を確認する | ボタン押下 | `billing_checkout_pending`・`billing_checkout_error` | 同じ画面で `billing_checkout_pending` に切り替える。前の Checkout のセッションを Stripe に確かめ（[API95](../../07_API設計書/API95/README.md)）、結果に合わせて移る |
| 3 | わたしの展示へ | ボタン押下 | `billing_checkout_success` | [UIS25](../UIS25/README.md)（`exhibitions`）へ遷移 |
| 4 | 契約情報を見る | ボタン押下 | `billing_checkout_success` | [UIS38](../UIS38/README.md)（`plus_active`）へ遷移 |
| 5 | プランの案内へ戻る | ボタン押下 | `billing_checkout_canceled`・`billing_checkout_error` | [UIS38](../UIS38/README.md)（`plus_inactive`）へ遷移 |
| 6 | 記録に戻る | ボタン押下 | `billing_checkout_pending`・`billing_checkout_canceled` | [UIS15](../UIS15/README.md)（`diary`）へ遷移 |

Figma のプレビューでは、[UIS39](../UIS39/README.md) の「同意して申し込む」から `billing_checkout_pending` へ遷移する（Stripe Checkout の画面は描かない）。

## イベント詳細

### 1. 初期表示

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| result | `success` または `canceled` | Stripe Checkout の戻り先の URL に付ける。表示の手がかりにだけ使い、契約の判定には使わない |

画面表示制御：サーバーが持つ状態で表示を変える

| 状態 | 表示 | 画面モデル |
| --- | --- | --- |
| 有料権限をまだ確かめられない（申し込みの確認中、または成功として戻ってきたのに契約がまだ見つからない） | 「ご利用状況を確認中です」・「状況を確認する」・記録に戻る導線 | `billing_checkout_pending` |
| 有料権限が有効になった | 「展示プラスをご利用いただけます」・わたしの展示と契約情報への導線 | `billing_checkout_success` |
| 申し込みを中断して戻った | 「お申し込みを中断しました」・プランの案内と記録に戻る導線 | `billing_checkout_canceled` |
| 支払いの状況を確かめられない | 「お支払いの状況を確認できませんでした」・「状況を確認する」・プランの案内へ戻る導線 | `billing_checkout_error` |

- `result=canceled` で開いたときは、まず [API94](../../07_API設計書/API94/README.md) で前の Checkout のセッションの失効を Stripe に頼む。失効できたら、申し込みの確認中が解け、UIS38 から申し込み直せる（`billing_checkout_canceled`）。支払いが済んでいて失効できなければ、`billing_checkout_pending` に切り替えて Webhook を待つ（ふだんの申し込みの直後と同じ表示で、Webhook の反映が終われば成功に移る）。理由：[ADR-0025](../../12_ADR/0025-Webhookが届かない場面ではAPIからStripeに確かめる.md)。戻ったことだけでは決めず、Stripe の答え（失効できたか）で決める。支払い済みの場面はめったに起きないので、新しい表示は作らず、ふだんの確認中の流れで足りる
- 申し込みから 24 時間をすぎても有効にならないとき（API84 の `checkout_unconfirmed`）は `billing_checkout_error` を出す。支払ったのに Webhook の反映が失敗している人がいるので、「未加入」とは言い切らない
- 有料権限は、Stripe からの決済の知らせをサーバーで処理した結果で有効になる（G-02）。戻ったことだけでは成功とみなさず、成功は有効と確かめられた場合だけ表示する
- 中断して戻った場合でも、有効化の通知と行き違っていることがあるため、サーバーが持つ状態を優先する
- 確認中の表示に、残りの時間や進み具合の割合は出さない
- 確かめられない状態を、「請求なし」「未払い」と言い切って表示しない

### 2. 状況を確認する

前の Checkout のセッションを Stripe から取り直す（[API95](../../07_API設計書/API95/README.md)）。新しい申し込みや決済は作らない。

画面表示制御:

- 支払い情報の確認が必要と分かった場合は、[UIS38](../UIS38/README.md)（支払い情報の確認が必要な状態）へ遷移する
- 申し込みが成立しておらず、有効な契約もないと確かめられた場合（前のセッションが失効している場合）は、申し込みの確認中を解いて、[UIS39](../UIS39/README.md) へ遷移する
- 支払いが済んでいた場合は、契約を Stripe から取り直して反映し、有効になっていれば `billing_checkout_success` を出す
- Stripe が答えない場合は、確かめられないまま `billing_checkout_error` に残す
