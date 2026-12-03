# [UIS49] サーバーエラー

パス：なし（エラーのときに、開いたパスのまま出す）（[画面のパス](../README.md#画面のパス)）

Figma で開く: [`error_500` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91861)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `error_500` | [4:91861](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91861) | [4:91900](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91900) | [4:91889](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91889) | [4:91922](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91922) |

## 概要

機能目的:

- サーバーの障害で表示できないことを伝え、時間をおいて試してもらう

機能概要:

- 障害が起きたことの表示
- 再読み込み・ホームへの導線

関連する機能：なし

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | — |
| 2 | 再読み込み | ボタン押下 | — | 開こうとしたページを読み込み直す |
| 3 | ホームへ戻る | ボタン押下 | 全状態 | [UIS09](../UIS09/README.md)（`home`）へ遷移 |

## イベント詳細

### 1. 初期表示

起動パラメータ：なし

画面表示制御:

- 「時間をおいて、もう一度お試しください。」を表示する
- エラーの番号（500）は画面に出さない

### 2. 再読み込み

成功したら、そのページを表示する。
