# [UIS34] 週末便メールの配信停止

パス：`/unsubscribe`（[画面のパス](../README.md#画面のパス)）

Figma で開く: [`mail_unsubscribe` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=19-110006)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `mail_unsubscribe` | [19:110006](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=19-110006) | [19:110054](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=19-110054) | [19:110042](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=19-110042) | [19:110084](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=19-110084) |

## 概要

機能目的:

- 週末便メールの配信停止のリンクから来た人に、通知の設定を探さずに配信を止めてもらう

機能概要:

- 週末便メールの配信停止
- 通知の設定への導線

関連する機能：A-03、F-03

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | 停止前の確認を表示する |
| 2 | 配信を停止する | ボタン押下 | — | 週末便メールを停止し（[API75](../../07_API設計書/API75/README.md) で今の設定を読み、週末便のメールだけをオフにして [API76](../../07_API設計書/API76/README.md) で保存する）、同じ画面で完了の表示に切り替える |
| 3 | 変更しない | ボタン押下 | 全状態 | [UIS01](../UIS01/README.md)（`lp`）へ遷移 |
| 4 | 通知の設定へ | リンク押下 | 全状態 | [UIS33](../UIS33/README.md)（`notification_settings`）へ遷移 |

## イベント詳細

### 1. 初期表示

画面表示制御:

- ログインが要る。未ログインで開いたら [UIS05](../UIS05/README.md) を経由し、ログインのあとこの画面に戻る。理由：止める人をログインで決めれば、リンクにトークンを入れずに済み、トークンの漏れや書き換えを考えなくてよいため
- ログイン中のヘッダーを使う

### 2. 配信を停止する

画面表示制御:

- アカウントやほかの通知の設定は変えない

### 4. 通知の設定へ

ログインしているので、そのまま [UIS33](../UIS33/README.md) へ進む。
