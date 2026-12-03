# [UIS41] 契約管理の案内

パス：`/plus/portal`（[画面のパス](../README.md#画面のパス)）

Figma で開く: [`billing_portal_handoff` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99257)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `billing_portal_handoff` | [4:99257](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99257) | [4:99324](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99324) | [4:99310](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99310) | [4:99387](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99387) |
| `billing_portal_handoff_error` | [2193:26180](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2193-26180) | [2193:26208](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2193-26208) | [2193:26195](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2193-26195) | [2193:26221](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2193-26221) |

## 概要

機能目的:

- 契約中の人を、Stripe のカスタマーポータル（契約者向けの管理画面）へ案内する

機能概要:

- カスタマーポータルでできることの案内（契約の内容・支払い情報の変更・請求情報の確認）
- カスタマーポータルへの移動

関連する機能：G-01

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | — |
| 2 | Stripeの契約管理画面へ | ボタン押下 | — | カスタマーポータルへ移動（[API86](../../07_API設計書/API86/README.md) を呼ぶ。呼んでいる間は、ボタンを押せない） |
| 3 | 契約情報へ戻る | ボタン押下 | 全状態 | [UIS38](../UIS38/README.md)（契約の状態に応じて `plus_active`・`billing_payment_attention`）へ遷移 |

## イベント詳細

### 1. 初期表示

起動パラメータ：なし

### 2. Stripeの契約管理画面へ

画面表示制御:

- 作ったセッションの URL へ移動する
- カスタマーポータルの開始（[API86](../../07_API設計書/API86/README.md)）が 503 `payment_provider_unavailable` を返したら、Stripe に移動せず同じ画面にとどまり、契約管理画面につなげなかったことを伝える失敗の表示（`billing_portal_handoff_error`。「契約管理の画面につなげませんでした。少し時間をおいて、もう一度「Stripeの契約管理画面へ」を押してください。」の囲みを、見出しのすぐ下に出す）を出して、「Stripeの契約管理画面へ」を押し直せるようにする（[UIS40](../UIS40/README.md) の `billing_checkout_error`・[UIS42](../UIS42/README.md) の `billing_portal_return` と同じ）。理由：Stripe が答えないだけで、契約は何も変わっていないため
- 解約・解約予約の取消し・カードの変更・請求書の閲覧は、カスタマーポータルで行う（請求書は Stripe の設定で見られるようにする）。自サービスに帳票の画面は作らない
- カスタマーポータルから戻ってきたら [UIS42](../UIS42/README.md) を表示する。戻っただけでは、契約の変更や解約が済んだとはみなさない
