# [UIS03] Google 連携後の登録情報の入力

パス：`/signup/profile`（[画面のパス](../README.md#画面のパス)）

Figma で開く: [`signup_profile` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-90677)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `signup_profile` | [4:90677](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-90677) | [4:90739](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-90739) | [4:90723](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-90723) | [4:90779](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-90779) |

## 概要

機能目的:

- Google の認証を終えた人に、ユーザー名などを登録してもらう

機能概要:

- 連携した Google アカウントのメールアドレスの表示（変更不可）
- ユーザー名・表示名・パスワードの入力と、規約への同意

関連する機能：A-01

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | 全状態 | 連携した Google アカウントのメールアドレスを表示する。登録の途中の情報が期限切れなら [UIS02](../UIS02/README.md)（`signup`）（`google_error=1`）へ遷移 |
| 2 | 登録を完了する | ボタン押下 | 全状態 | 入力を確かめて登録し、[UIS09](../UIS09/README.md)（`home`）へ遷移。登録の途中の情報が期限切れなら [UIS02](../UIS02/README.md)（`signup`）（`google_error=1`）へ遷移 |
| 3 | 別のGoogleアカウントを使う | ボタン押下 | 全状態 | [UIS02](../UIS02/README.md)（`signup`）へ遷移 |
| 4 | 利用規約・プライバシーポリシー | リンク押下 | 全状態 | 利用規約は [UIM01](../UIM01/README.md)（`terms_modal`）、プライバシーポリシーは [UIM01](../UIM01/README.md)（`privacy_modal`）を起動 |

## イベント詳細

### 1. 初期表示

起動パラメータ：なし。Google の認証結果は、Cookie `__Host-signup_ticket` から読む（URL に載せない。[API 設計書：完了までの Google の情報の置き方](../../07_API設計書/README.md#完了までの-google-の情報の置き方)）。表示に要る情報（伏せたメールアドレスなど）は、[API93](../../07_API設計書/API93/README.md)（`GET /auth/signup-ticket`。登録の途中の情報の取得）で取る（[API 設計書](../../07_API設計書/README.md#登録の途中)）

画面表示制御:

- メールアドレスは一部を伏せて表示する（例：`yori***@gmail.com`）
- 登録の途中の情報の期限（1 時間）切れ・検証失敗（API93 が 401 `signup_ticket_expired`）のときは、画面を表示せず [UIS02](../UIS02/README.md) へ `google_error=1` で戻す。「登録を完了する」のときも同じ（[API 設計書：完了までの Google の情報の置き方](../../07_API設計書/README.md#完了までの-google-の情報の置き方)）
- 同意欄は 1 つだけ置く。文言は「利用規約とプライバシーポリシーに同意する」で、未選択で始める。利用規約とプライバシーポリシーは別のリンクにして [UIM01](../UIM01/README.md) で読めるようにする
- 「仮登録」という表示は使わない

### 2. 登録を完了する

入力チェック:

| 項目 | チェック |
| --- | --- |
| ユーザー名 | 必須。3〜20 文字。半角の英小文字・数字・アンダースコア（_）だけ。長さと文字の違反は、どちらも `invalid_format`。大文字と小文字を区別せずに、ほかの利用者と重複させない |
| 表示名 | 任意。30 文字まで。あとから変更できる。空のときはユーザー名を表示する |
| パスワード | 必須。8 文字以上で、英字と数字を両方含む。違反は `password_policy`（共通の文言の表）。認証基盤 Cognito のパスワードポリシーも、この条件に合わせて設定する（[インフラ設計](../../11_インフラ設計/README.md#cognito)） |
| パスワード（確認用） | 必須。パスワードと一致すること |
| 同意欄 | 選択していること |

画面表示制御:

- 入力チェックに通らない場合は、登録せず、項目ごとに理由を表示する
- 登録を完了した時点で、同じメールアドレスで確認コード待ちだったメール登録（[UIS04](../UIS04/README.md)）があれば、取り消す。Google から戻った時点では取り消さない（[API 設計書](../../07_API設計書/README.md#登録の途中)）
- Google で登録する人にもパスワードを決めてもらい、メールアドレスとパスワードでもログインできるようにする
- Google がメールアドレスを確認済みとしている場合は、確認コードを送らない。確認済みとしていない場合だけ確認コードを送り、入力が済むまではメールアドレスとパスワードではログインできない。確認コードの入力は [UIS04](../UIS04/README.md) の `signup_email_confirm` と同じ表示を使う
- ユーザー名がすでに使われていたら、登録せず、入力欄の下に「このユーザー名はすでに使われています」と表示する（入力した内容は消さない）
- 期限切れ（API04 が 401 `signup_ticket_expired`）のときは、登録せず [UIS02](../UIS02/README.md) へ `google_error=1` で戻す

### 4. 利用規約・プライバシーポリシー

入力中の内容は保ったまま [UIM01](../UIM01/README.md) を起動する。閉じても同意欄は選択しない。

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| document | `terms` または `privacy` | 表示する文書 |
| caller | `UIS03` | 閉じたときの戻り先 |
