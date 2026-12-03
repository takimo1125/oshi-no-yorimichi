# [UIM06] ミュートの確認

Figma で開く: [`mute_confirm` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91713)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `mute_confirm` | [4:91713](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91713) | [4:91751](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91751) | [4:91740](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91740) | [4:91778](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91778) |

## 概要

機能目的:

- 他の利用者をミュートする直前に確かめる

機能概要:

- 対象の利用者の表示とミュートの実行

関連する機能：D-03

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | 対象の利用者を表示する |
| 2 | ミュートする | ボタン押下 | 全状態 | ミュートし、[UIS23](../UIS23/README.md)（`user_posts_muted`）へ遷移 |
| 3 | キャンセル | ボタン押下 | — | 何もせずにモーダルを閉じる |

## イベント詳細

### 1. 初期表示

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| user_name | 対象の利用者のユーザー名 | |

### 2. ミュートする

### ミュートの効果

- ミュートした人のホーム（[UIS09](../UIS09/README.md)）・タグのページ（[UIS22](../UIS22/README.md)）・週刊ギャラリー（[UIS10](../UIS10/README.md)）・みんなの展示（[UIS50](../UIS50/README.md)）から、相手の記録・展示を外す。相手からのいいね・コメント・フォローの通知は、止めない。通知を止めたい相手は、ブロックする
- 相手には知らせない。相手からは、自分の記録が見える
- 検索結果（[UIS24](../UIS24/README.md)）には、相手を出す。ミュートが外すのは、自分に流れてくる記録だけ
- 金曜 19:00 の週末便（[UIS30](../UIS30/README.md)）にも、相手の記録を入れない
- 相手のプロフィールを直接開けば、相手の記録を見られる
- 解除は、相手のプロフィール（[UIS23](../UIS23/README.md)）と、ブロック・ミュートした人の一覧（[UIS52](../UIS52/README.md)）で行う
