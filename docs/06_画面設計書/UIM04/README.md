# [UIM04] ユーザー操作メニュー

Figma で開く: [`user_actions` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91509)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `user_actions` | [4:91509](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91509) | [4:91573](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91573) | [4:91558](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91558) | [4:91622](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91622) |
| `user_actions_muted` | [39:8084](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=39-8084) | [39:8158](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=39-8158) | [39:8135](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=39-8135) | [39:8209](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=39-8209) |
| `user_actions_guest` | [2074:24801](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2074-24801) | [2074:24837](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2074-24837) | [2074:24823](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2074-24823) | [2074:24859](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2074-24859) |

## 概要

機能目的:

- 他の利用者に対して、ブロック・ミュート・通報を選んでもらう

機能概要:

- 対象の利用者の表示と、ブロック・ミュート・通報への導線

関連する機能：D-03、H-01

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | 対象の利用者を表示する |
| 2 | ブロックする | ボタン押下 | 全状態 | [UIM05](../UIM05/README.md)（`block_confirm`）を起動 |
| 3 | ミュートする | ボタン押下 | `user_actions` | [UIM06](../UIM06/README.md)（`mute_confirm`）を起動 |
| 4 | 通報する | ボタン押下 | 全状態 | [UIM15](../UIM15/README.md)（`report_form`）を起動 |
| 5 | 閉じる | リンク押下 | — | メニューを閉じる |
| 6 | 対象のプロフィール | 項目押下 | 全状態 | [UIS23](../UIS23/README.md)（`user_posts`）へ遷移 |
| 7 | ミュートを解除する | ボタン押下 | `user_actions_muted` | ミュートを解除し、メニューを閉じて [UIS23](../UIS23/README.md)（`user_posts`）へ遷移。ミュートしている利用者だけ |

## イベント詳細

### 1. 初期表示

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| user_name | 対象の利用者のユーザー名 | |

画面表示制御:

- PC では「その他」のボタンの右側に小さく開くメニュー（ポップオーバー）で表示する
- 未ログインでも「その他」のメニューを出す（`user_actions_guest`）。並べるのは「通報する」だけで、押したら [UIM15](../UIM15/README.md) は開かず [UIS05](../UIS05/README.md)（`login_required`）へ案内する
- ミュートしている利用者の場合は、「ミュートする」の代わりに「ミュートを解除する」を表示する（`user_actions_muted`）

### 4. 通報する

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| target_type | `user`（利用者） | 値は [ENUM07](../../08_データモデル/区分値/ENUM07/README.md) |
| target_id | 対象の利用者の ID | |

### 5. 閉じる

背景の一覧と、見ていた位置は保つ。

### 7. ミュートを解除する

確認を出さずに解除する。
