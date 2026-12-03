# [UIS47] 特定商取引法に基づく表記

パス：`/commerce`（[画面のパス](../README.md#画面のパス)）

Figma で開く: [`commerce` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-90457)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `commerce` | [4:90457](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-90457) | [4:90570](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-90570) | [4:90558](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-90558) | [4:90665](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-90665) |

## 概要

機能目的:

- 有料プラン（展示プラス）の販売に必要な、特定商取引法に基づく表記を公開する

機能概要:

- 販売事業者・料金・支払い方法・解約などの表記
- 展示プラスの案内への導線

関連する機能：H-05、G-01

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | 表記を表示する |
| 2 | 展示プラスの案内へ | リンク押下 | 全状態 | [UIS38](../UIS38/README.md)（`plus_inactive`）へ遷移 |
| 3 | トップページへ | リンク押下 | 全状態 | [UIS01](../UIS01/README.md)（`lp`）へ遷移 |
| 4 | ログイン | リンク押下 | 全状態 | [UIS05](../UIS05/README.md)（`login`）へ遷移 |

## イベント詳細

### 1. 初期表示

起動パラメータ：なし

画面表示制御:

- 未ログインのヘッダーを使う
- PC では項目と内容を 2 列に置く。スマホでは項目の下に内容を置く
- 本文の正本は、[特定商取引法に基づく表記の原稿](../../13_規約原稿/commerce.md)。販売事業者の氏名・所在地・電話番号は載せず、請求があれば遅滞なく開示する形にする（[ADR-0021](../../12_ADR/0021-運営者の氏名住所は載せず請求があれば開示する.md)）。利用できるカードの種類は、Visa・Mastercard・American Express・Diners Club／Discover・JCB を原稿どおりに出す
- 料金・契約期間・支払方法・解約・通常返金の条件は [UIS38](../UIS38/README.md#展示プラスの契約条件) と一致させる

### 2. 展示プラスの案内へ

未ログインの場合は [UIS05](../UIS05/README.md) を経由する。
