# [UIS39] 展示プラスの申し込み内容の確認

パス：`/plus/checkout`（[画面のパス](../README.md#画面のパス)）

Figma で開く: [`billing_checkout_handoff` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-98659)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `billing_checkout_handoff` | [4:98659](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-98659) | [4:98750](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-98750) | [4:98730](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-98730) | [4:98831](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-98831) |
| `billing_checkout_handoff_error` | [2193:25992](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2193-25992) | [2193:26029](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2193-26029) | [2193:26010](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2193-26010) | [2193:26045](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2193-26045) |

## 概要

機能目的:

- 申し込む前にプランの内容を確かめてもらい、Stripe の申し込み画面（Stripe Checkout）へ進んでもらう

機能概要:

- 展示プラスの料金と機能の表示
- 契約の条件（特定商取引法に基づく表記・利用規約）への導線
- Stripe Checkout への移動

関連する機能：G-01

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | — |
| 2 | 同意して申し込む | ボタン押下 | 全状態 | Stripe（米国）への提供に同意を得て、申し込みを始め、Stripe Checkout へ移動する（[API85](../../07_API設計書/API85/README.md) を呼ぶ。呼んでいる間は、ボタンを押せない）。Figma のプレビューだけ、[UIS40](../UIS40/README.md)（`billing_checkout_pending`）へ遷移する |
| 3 | プランの案内へ戻る | ボタン押下 | 全状態 | [UIS38](../UIS38/README.md)（`plus_inactive`）へ遷移 |
| 4 | 契約の条件（特定商取引法に基づく表記・利用規約） | リンク押下 | 全状態 | [UIS47](../UIS47/README.md)（`commerce`）・[UIS45](../UIS45/README.md)（`terms`）へ遷移 |

## イベント詳細

### 1. 初期表示

起動パラメータ：なし

画面表示制御:

- 「プランの案内へ戻る」: [置き場所](../README.md#戻るリンクの置き場所)
- 申し込みのボタンの上に、「お申し込みの決済のため、Stripe（米国）に、利用者を識別する情報を提供します。提供先の国の制度などは、プライバシーポリシーの「5. 第三者提供と外国での取扱い」をご確認ください。」の一文を出す。「プライバシーポリシーの「5. 第三者提供と外国での取扱い」」は [UIS46](../UIS46/README.md) の 5 へのリンクにする
- 申し込みのボタンの文言は「同意して申し込む」にする。このボタンを押すことを、Stripe（米国）への提供（外国にある第三者への提供）への本人の同意とする（[ADR-0022](../../12_ADR/0022-AWSは個人データの提供に当たらないとしStripeには申し込みで同意を得る.md)）。あわせて、このボタンを押したことを、プライバシーポリシーの現在の版への同意として記録する（[API85](../../07_API設計書/API85/README.md) が `t_user_legal_consent` に `plus_checkout` 展示プラスの申し込み で残す）。理由：Stripe への提供の同意を、どの版のプライバシーポリシーに対するものか後から確かめられるようにするため
- カードの入力欄は作らない。支払い方法は Stripe の画面で入力してもらう
- [展示プラスの契約条件](../UIS38/README.md#展示プラスの契約条件) を、規約の原稿と Stripe の設定にそろえて表示する

### 2. 同意して申し込む

画面表示制御:

- 作ったセッションの URL へ移動する
- 確認中の申し込みの Checkout のセッションが Stripe でまだ開いているときは、API85 が同じセッションの URL を返すので、そのまま同じ Checkout へ移動する（二度押し・送り直しでも、エラーを見せない）
- 申し込みの開始（[API85](../../07_API設計書/API85/README.md)）が 409 `already_subscribed` を返したら、[API84](../../07_API設計書/API84/README.md) で契約の状態を取り直して振り分ける。有効な契約があれば [UIS38](../UIS38/README.md)、確認中の申し込みで同じ Checkout に進めなければ [UIS40](../UIS40/README.md) へ遷移し、二重に申し込ませない
- 申し込みの開始（[API85](../../07_API設計書/API85/README.md)）が 503 `payment_provider_unavailable` を返したら、Stripe に移動せず同じ画面にとどまり、決済につなげなかったことを伝える失敗の表示（`billing_checkout_handoff_error`。「決済の画面につなげませんでした。少し時間をおいて、もう一度「同意して申し込む」を押してください。」の囲みを、見出しのすぐ下に出す）を出して、「同意して申し込む」を押し直せるようにする（[UIS40](../UIS40/README.md) の `billing_checkout_error`・[UIS42](../UIS42/README.md) の `billing_portal_return` と同じ。「状況を確認する」を押し直せる）。理由：Stripe が答えないだけで、申し込みは始まっていないため
- Stripe で申し込みを終えて戻ってきたら [UIS40](../UIS40/README.md) を表示する。申し込みを中断して戻ってきた場合も [UIS40](../UIS40/README.md)（中断した状態）を表示する
