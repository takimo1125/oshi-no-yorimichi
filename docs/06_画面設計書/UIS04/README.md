# [UIS04] メールアドレスで新規登録

パス：`/signup/email`（[画面のパス](../README.md#画面のパス)）

Figma で開く: [`signup_email` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=16-108290)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `signup_email` | [16:108290](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=16-108290) | [16:108358](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=16-108358) | [16:108342](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=16-108342) | [16:108404](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=16-108404) |
| `signup_email_confirm` | [49:10790](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-10790) | [49:10870](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-10870) | [49:10843](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-10843) | [49:10917](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-10917) |

## 概要

機能目的:

- メールアドレスとパスワードで登録してもらう

機能概要:

- ユーザー名・メールアドレス・パスワードの入力と、規約への同意
- Google 連携での登録・ログインへの導線

関連する機能：A-01

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | |
| 2 | 登録する | ボタン押下 | `signup_email` | 入力を確かめて登録し、同じ画面で `signup_email_confirm` に切り替える。メール確認の完了後に [UIS09](../UIS09/README.md)（`home`）へ遷移 |
| 3 | Googleで登録する | ボタン押下 | `signup_email` | Google の認証を経て [共通分岐](../UIS05/README.md#google-認証後の共通分岐) に従う。Figma では [UIS03](../UIS03/README.md)（`signup_profile`）へ遷移 |
| 4 | ログイン | リンク押下 | 全状態 | [UIS05](../UIS05/README.md)（`login`）へ遷移 |
| 5 | 利用規約・プライバシーポリシー | リンク押下 | `signup_email` | 利用規約は [UIM01](../UIM01/README.md)（`terms_modal`）、プライバシーポリシーは [UIM01](../UIM01/README.md)（`privacy_modal`）を起動 |
| 6 | 登録を完了する | ボタン押下 | `signup_email_confirm` | 確認コードを確かめて登録を完了し、[UIS09](../UIS09/README.md)（`home`）へ遷移 |
| 7 | 確認コードを送り直す | ボタン押下 | — | 同じメールアドレスに確認コードを送り直す |

## イベント詳細

### 1. 初期表示

起動パラメータ：なし

画面表示制御:

- 同意欄は 1 つだけ置く。文言は「利用規約とプライバシーポリシーに同意する」で、未選択で始める。利用規約とプライバシーポリシーは別のリンクにして [UIM01](../UIM01/README.md) で読めるようにする
- 「Googleで登録する」で始めた認証を中断した・失敗した場合は、`google_error=1` を付けてこの画面に戻る。文言は [UIS02](../UIS02/README.md) と同じ（[API 設計書](../../07_API設計書/README.md#google)）
- ログインしようとして、確認コードの入力が済んでいなかったときも、この画面の `signup_email_confirm` を開く（[UIS05](../UIS05/README.md#2-ログイン)）。メールアドレスは、ログイン画面で入力したものを引き継ぐ（URL には載せない）。開いたときに、確認コードを送り直す

### 2. 登録する

入力チェック:

| 項目 | チェック |
| --- | --- |
| ユーザー名 | 必須。3〜20 文字。半角の英小文字・数字・アンダースコア（_）だけ。長さと文字の違反は、どちらも `invalid_format`。大文字と小文字を区別せずに、ほかの利用者と重複させない |
| メールアドレス | 必須。メールアドレスの形式であること（違反は `invalid_format`）。254 文字まで |
| パスワード | 必須。8 文字以上で、英字と数字を両方含む。違反は `password_policy`（共通の文言の表）。認証基盤 Cognito のパスワードポリシーも、この条件に合わせて設定する（[インフラ設計](../../11_インフラ設計/README.md#cognito)） |
| パスワード（確認用） | 必須。パスワードと一致すること |
| 同意欄 | 選択していること |

画面表示制御:

- 入力チェックに通らない場合は、登録せず、項目ごとに理由を表示する。`rate_limited` は [共通の文言の表](../README.md#入力チェックの共通の文言) を使う
- ユーザー名がすでに使われていたら、登録せず、入力欄の下に「このユーザー名はすでに使われています」と表示する（入力した内容は消さない）
- メールアドレスの確認は、届いた確認コードを入力する方式にする（認証基盤 Cognito の確認コード）
- メールアドレスがすでに登録済みでも、画面には同じ結果を返す。画面は「確認コードを送りました」と表示し、登録済みの人には「すでに登録されています」というメールが届く。登録済みかどうかを画面から読み取れないようにする
- 登録を受け付けたら、同じ画面で `signup_email_confirm` にする。メール確認が完了するまで通常利用を始めず、ホームへ進めない

### 5. 利用規約・プライバシーポリシー

入力中の内容は保ったまま [UIM01](../UIM01/README.md) を起動する。閉じても同意欄は選択しない。

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| document | `terms` または `privacy` | 表示する文書 |
| caller | `UIS04` | 閉じたときの戻り先 |

### 6. 登録を完了する

入力チェック:

| 項目 | チェック |
| --- | --- |
| 確認コード | 必須 |

画面表示制御:

- 確認コードが違う・期限切れの場合は、確認コードの欄の下にエラーを表示する
- 確認コードの有効時間は、認証基盤 Cognito の既定（24 時間）に従う。期限が切れたら、「確認コードを送り直す」で新しいコードを受け取る
- [UIS03](../UIS03/README.md) で Google がメールアドレスを確認済みとしていない人の確認コードも、この表示を使う

### 7. 確認コードを送り直す

画面表示制御:

- 登録済みかどうかで表示を変えない
