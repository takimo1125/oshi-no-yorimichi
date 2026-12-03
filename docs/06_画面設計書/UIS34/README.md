# [UIS34] 週末便メールの配信停止

パス：`/unsubscribe/{unsubscribe_token}`（[画面のパス](../README.md#画面のパス)）

Figma で開く: [`mail_unsubscribe` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=19-110006)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `mail_unsubscribe` | [19:110006](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=19-110006) | [19:110054](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=19-110054) | [19:110042](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=19-110042) | [19:110084](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=19-110084) |

## 概要

機能目的:

- 週末便メールの配信停止のリンクから来た人に、ログインしなくても配信を止めてもらう

機能概要:

- 週末便メールの配信停止
- 通知の設定への導線

関連する機能：A-03、F-03

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | リンクが有効かを確かめ、停止前の確認を表示する |
| 2 | 配信を停止する | ボタン押下 | — | 週末便メールを停止し、同じ画面で完了の表示に切り替える |
| 3 | 変更しない | ボタン押下 | 全状態 | [UIS01](../UIS01/README.md)（`lp`）へ遷移 |
| 4 | 通知の設定へ | リンク押下 | 全状態 | [UIS33](../UIS33/README.md)（`notification_settings`）へ遷移 |

## イベント詳細

### 1. 初期表示

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| unsubscribe_token | メールのリンクに含まれる値 | 誰の配信を止めるかを特定する値。書き換えられないようにする |

画面表示制御:

- 未ログインのヘッダーを使う
- リンクが使えない場合は、「このリンクは使えません。週末便メールの受け取りは、通知の設定から変えられます。」と表示し、「通知の設定へ」（イベント 4）を置く

### 2. 配信を停止する

画面表示制御:

- アカウントやほかの通知の設定は変えない

### 4. 通知の設定へ

未ログインの場合は [UIS05](../UIS05/README.md) を経由する。
