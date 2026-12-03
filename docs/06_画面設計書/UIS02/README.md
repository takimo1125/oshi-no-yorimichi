# [UIS02] 新規登録

パス：`/signup`（[画面のパス](../README.md#画面のパス)）

Figma で開く: [`signup` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=16-108092)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `signup` | [16:108092](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=16-108092) | [16:108143](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=16-108143) | [16:108128](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=16-108128) | [16:108173](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=16-108173) |

## 概要

機能目的:

- 登録の方法（Google 連携かメールアドレス）を選んでもらう

機能概要:

- Google 連携・メールアドレスでの登録とログインへの導線

関連する機能：A-01

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | |
| 2 | Googleで続ける | ボタン押下 | 全状態 | Google の認証を経て [共通分岐](../UIS05/README.md#google-認証後の共通分岐) に従う。Figma では [UIS03](../UIS03/README.md)（`signup_profile`）へ遷移 |
| 3 | メールアドレスで登録する | リンク押下 | 全状態 | [UIS04](../UIS04/README.md)（`signup_email`）へ遷移 |
| 4 | ログイン | リンク押下 | 全状態 | [UIS05](../UIS05/README.md)（`login`）へ遷移 |
| 5 | 利用規約・プライバシーポリシー | リンク押下 | 全状態 | 利用規約は [UIM01](../UIM01/README.md)（`terms_modal`）、プライバシーポリシーは [UIM01](../UIM01/README.md)（`privacy_modal`）を起動 |

## イベント詳細

### 1. 初期表示

起動パラメータ：なし

並べ方と Google のボタンは [認証の画面の並べ方](../README.md#認証の画面の並べ方) に従う。

### 2. Googleで続ける

Google の認証画面へ移動する。戻ったら、登録の入口からでも [UIS05 の共通分岐](../UIS05/README.md#google-認証後の共通分岐) に従う。

画面表示制御:

- 認証を中断した・失敗した場合は、始めた画面（この画面か [UIS04](../UIS04/README.md)）に、`google_error=1` を付けて戻り、「Google での登録を完了できませんでした。もう一度お試しいただくか、メールアドレスで登録してください。」と表示する。中断と失敗は区別しない
- どの画面から Google を始めたかは、検証用の Cookie `__Host-google_oauth` に持たせる（[API 設計書](../../07_API設計書/README.md#google)）
- Figma のリンクは未登録の利用者が [UIS03](../UIS03/README.md) へ進む例。登録・Google 連携済みの場合に、登録情報を再入力させない

### 5. 利用規約・プライバシーポリシー

[UIM01](../UIM01/README.md) を起動する。

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| document | `terms` または `privacy` | 表示する文書 |
| caller | `UIS02` | 閉じたときの戻り先 |
