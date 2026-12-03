# [UIS37] 退会の受付完了

パス：`/withdrawn`（[画面のパス](../README.md#画面のパス)）

Figma で開く: [`withdraw_complete` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=19-110262)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `withdraw_complete` | [19:110262](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=19-110262) | [19:110298](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=19-110298) | [19:110289](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=19-110289) | [19:110319](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=19-110319) |

## 概要

機能目的:

- 退会を受け付けたことと、データを削除する時期を伝える

機能概要:

- 退会の受付の表示
- トップページへの導線

関連する機能：A-04

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | — |
| 2 | トップページへ | ボタン押下 | 全状態 | [UIS01](../UIS01/README.md)（`lp`）へ遷移 |

## イベント詳細

### 1. 初期表示

起動パラメータ：なし

画面表示制御:

- 未ログインのヘッダーを使う。退会を受け付けたこのブラウザは、[UIM09](../UIM09/README.md) でログアウトと同じ扱いになっているため
- 削除時期は [UIS35 の期間の定義](../UIS35/README.md#退会の期間と公開停止) に従い、「退会から 1 か月後にデータを削除します」と表示する
- 取消しの導線は置かない。退会の取消しは、期間内に再びログインしたときに案内する（[UIS51](../UIS51/README.md)）
