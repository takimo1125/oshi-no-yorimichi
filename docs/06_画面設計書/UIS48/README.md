# [UIS48] ページが見つかりません

パス：なし（見つからないときに、開いたパスのまま出す）（[画面のパス](../README.md#画面のパス)）

Figma で開く: [`error_404` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91789)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `error_404` | [4:91789](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91789) | [4:91828](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91828) | [4:91817](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91817) | [4:91850](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91850) |

## 概要

機能目的:

- 開こうとしたページがないことを伝え、ほかの画面へ戻ってもらう

機能概要:

- ページがないことの表示
- ホーム・前のページへの導線

関連する機能：なし

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | — |
| 2 | ホームへ戻る | ボタン押下 | 全状態 | [UIS09](../UIS09/README.md)（`home`）へ遷移 |
| 3 | 前のページへ | ボタン押下 | 全状態 | [UIS09](../UIS09/README.md)（`home`）へ遷移（履歴は戻さない） |

## イベント詳細

### 1. 初期表示

起動パラメータ：なし

画面表示制御:

- 「URL が変更されたか、ページが削除された可能性があります。」を表示する
- エラーの番号（404）は画面に出さない

### 2. ホームへ戻る

未ログインの場合も [UIS09](../UIS09/README.md) へ遷移する。

### 3. 前のページへ

ブラウザの履歴を戻す処理にはしない。
