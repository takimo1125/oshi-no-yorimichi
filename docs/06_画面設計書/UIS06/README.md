# [UIS06] パスワード再設定の依頼

パス：`/password-reset`（[画面のパス](../README.md#画面のパス)）

Figma で開く: [`password_reset_request` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-81399)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `password_reset_request` | [4:81399](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-81399) | [4:81442](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-81442) | [4:81428](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-81428) | [4:81465](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-81465) |

## 概要

機能目的:

- パスワードを忘れた利用者に、再設定に使う確認コードをメールで送る
- メールアドレスとパスワードのログイン方法を解除していた利用者が追加し直す入口にもなる（[UIS53](../UIS53/README.md) から開く）

機能概要:

- メールアドレスの入力と、確認コードの送信の依頼

関連する機能：A-01

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | |
| 2 | 確認コードを送る | ボタン押下 | 全状態 | 確認コードの送信を依頼し、[UIS07](../UIS07/README.md)（`password_reset`）へ遷移 |
| 3 | ログイン画面に戻る | リンク押下 | 全状態 | [UIS05](../UIS05/README.md)（`login`）へ遷移。[UIS53](../UIS53/README.md) から開いたときは、[UIS53](../UIS53/README.md)（`auth_methods`）へ遷移 |

## イベント詳細

### 1. 初期表示

並べ方は [認証の画面の並べ方](../README.md#認証の画面の並べ方) に従う。

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| email | ログイン中の利用者のメールアドレス | [UIS53](../UIS53/README.md) の「追加する」から開いたときだけ。メールアドレスの欄に入力済みで表示する。画面の間で引き継ぎ、URL には載せない |
| caller | 呼び出し元の画面 ID | [UIS53](../UIS53/README.md) から開いたときは `UIS53`。ないときは、ログアウト中に [UIS05](../UIS05/README.md) から開いたものとして扱う |

画面表示制御:

- [UIS53](../UIS53/README.md) から開いたときは、ログイン中の利用者が同じ処理で使う。メールアドレスは入力済みだが書き換えられる。「ログイン画面に戻る」は「ログイン方法に戻る」と読み替え、UIS53 へ戻す

### 2. 確認コードを送る

入力チェック:

| 項目 | チェック |
| --- | --- |
| メールアドレス | 必須。メールアドレスの形式であること（違反は `invalid_format`）。254 文字まで |

画面表示制御:

- `rate_limited` は [共通の文言の表](../README.md#入力チェックの共通の文言) を使う
- 受け付けたら、メールアドレスを URL に載せずに引き継いで [UIS07](../UIS07/README.md) へ遷移する
- そのメールアドレスが登録済みかどうか、メールが届いたかどうかで表示を変えない
