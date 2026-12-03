# [UIS36] 退会前の展示プラス契約の確認

パス：`/settings/withdraw/plus`（[画面のパス](../README.md#画面のパス)）

Figma で開く: [`billing_withdraw_notice` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-100132)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `billing_withdraw_notice` | [4:100132](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-100132) | [4:100188](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-100188) | [4:100176](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-100176) | [4:100242](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-100242) |

## 概要

機能目的:

- 展示プラスの契約中の人に、退会する前に契約の内容を確かめてもらう

機能概要:

- 契約の管理（Stripe のカスタマーポータル）への導線
- 退会の説明・設定への導線

関連する機能：A-04、G-01

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | — |
| 2 | 展示プラスの契約を確認する | ボタン押下 | 全状態 | [UIS41](../UIS41/README.md)（`billing_portal_handoff`）へ遷移。管理画面を開いただけでは、解約したとはみなさない |
| 3 | 退会の説明へ戻る | ボタン押下 | 全状態 | [UIS35](../UIS35/README.md)（`withdraw`）へ遷移 |
| 4 | 設定へ戻る | リンク押下 | 全状態 | [UIS31](../UIS31/README.md)（`settings`）へ遷移 |

## イベント詳細

### 1. 初期表示

起動パラメータ：なし

画面表示制御:

- 解約を退会の条件にはしない。事前に解約しなくても、退会の受付時に次回の自動更新を停止する（[UIS35](../UIS35/README.md#3-退会する)）
- 「展示プラスの契約について」に、解約しなくても退会できること、退会の受付時に次回の自動更新を停止すること、支払い済み期間の日割り返金はしないこと、退会を取り消しても自動更新は再開しないことを示す
- 「設定へ戻る」: [置き場所](../README.md#戻るリンクの置き場所)
