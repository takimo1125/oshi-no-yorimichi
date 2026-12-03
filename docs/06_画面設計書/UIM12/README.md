# [UIM12] フォローの解除の確認

Figma で開く: [`unfollow_confirm` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=39-7136)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `unfollow_confirm` | [39:7136](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=39-7136) | [39:7183](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=39-7183) | [39:7164](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=39-7164) | [39:7211](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=39-7211) |

## 概要

機能目的:

- 「フォロー中」を押したときに、フォローをやめるかを確かめる

機能概要:

- 対象の利用者の表示とフォローの解除

関連する機能：D-02

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | 対象の利用者を表示する |
| 2 | フォローをやめる | ボタン押下 | 全状態 | フォローを解除し、[UIS23](../UIS23/README.md)（`user_posts`）をフォローしていない表示にする |
| 3 | キャンセル・閉じる | ボタン押下 | — | 何もせずにモーダルを閉じる |

## イベント詳細

### 1. 初期表示

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| user_name | 対象の利用者のユーザー名 | |

### 2. フォローをやめる

画面表示制御:

- [UIS23](../UIS23/README.md) をフォローしていない表示にする。記録のタブから開いた場合は `user_posts`、展示のタブから開いた場合は `user_exhibitions`
