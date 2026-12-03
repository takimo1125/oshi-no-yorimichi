# [UIS31] 設定

パス：`/settings`（[画面のパス](../README.md#画面のパス)）

Figma で開く: [`settings` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=19-109852)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `settings` | [19:109852](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=19-109852) | [19:109924](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=19-109924) | [19:109911](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=19-109911) | [19:109993](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=19-109993) |

## 概要

機能目的:

- アカウントの設定の入口として、各設定の画面へ案内する

機能概要:

- プロフィール・通知・展示プラス・ログイン方法・ブロック・ミュートした人・フォロー中のタグ・退会への導線

関連する機能：A-02、A-03、A-04、G-01

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | — |
| 2 | プロフィール | ボタン押下 | 全状態 | [UIS32](../UIS32/README.md)（`profile_edit`）へ遷移 |
| 3 | 通知 | ボタン押下 | 全状態 | [UIS33](../UIS33/README.md)（`notification_settings`）へ遷移 |
| 4 | 展示プラス | ボタン押下 | 全状態 | [UIS38](../UIS38/README.md)（`plus_inactive`）へ遷移 |
| 5 | 退会について・アカウント | リンク押下 | 全状態 | [UIS35](../UIS35/README.md)（`withdraw`）へ遷移 |
| 6 | ログイン方法 | ボタン押下 | 全状態 | [UIS53](../UIS53/README.md)（`auth_methods`）へ遷移し、ログイン方法を追加・解除する |
| 8 | ブロック・ミュートした人 | ボタン押下 | 全状態 | [UIS52](../UIS52/README.md)（`blocked_muted_users`）へ遷移 |
| 9 | フォロー中のタグ | ボタン押下 | 全状態 | [UIS54](../UIS54/README.md)（`tag_follows`）へ遷移 |

## イベント詳細

### 1. 初期表示

起動パラメータ：なし

### 4. 展示プラス

契約の状態による表示の切り替えは [UIS38](../UIS38/README.md) で行う。申し込みの確認中の場合は [UIS40](../UIS40/README.md) へ遷移する。

### 9. フォロー中のタグ

設定の一覧の「ブロック・ミュートした人」の行の前に、「フォロー中のタグ」の行を置く。
