# [UIS05] ログイン

パス：`/login`（[画面のパス](../README.md#画面のパス)）

Figma で開く: [`login` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=16-108188)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `login` | [16:108188](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=16-108188) | [16:108242](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=16-108242) | [16:108224](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=16-108224) | [16:108272](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=16-108272) |
| `login_required` | [49:8830](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-8830) | [49:8889](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-8889) | [49:8866](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-8866) | [49:8919](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-8919) |
| `login_google_not_linked` | [2068:18413](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2068-18413) | [2068:18442](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2068-18442) | [2068:18436](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2068-18436) | [2068:18460](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2068-18460) |
| `login_suspended` | [49:10666](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-10666) | [49:10731](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-10731) | [49:10708](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-10708) | [49:10767](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-10767) |

## 概要

機能目的:

- 登録済みの利用者にログインしてもらう

機能概要:

- メールアドレスとパスワードでのログイン
- Google 連携でのログイン
- 新規登録・パスワード再設定への導線

関連する機能：A-01

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | |
| 2 | ログイン | ボタン押下 | 全状態 | 認証し、同意の状態を確かめて遷移。Figma では [UIS09](../UIS09/README.md)（`home`）へ遷移 |
| 3 | Googleでログイン | ボタン押下 | 全状態 | Google の認証を経て、同意の状態を確かめて遷移。Figma では [UIS09](../UIS09/README.md)（`home`）へ遷移 |
| 4 | 新規登録する | リンク押下 | 全状態 | [UIS02](../UIS02/README.md)（`signup`）へ遷移 |
| 5 | パスワードを忘れた方 | リンク押下 | 全状態 | [UIS06](../UIS06/README.md)（`password_reset_request`）へ遷移 |

## イベント詳細

### 1. 初期表示

並べ方と Google のボタンは [認証の画面の並べ方](../README.md#認証の画面の並べ方) に従う。

起動パラメータ:

| Name | Value | Memo |
| --- | --- | --- |
| return_to | ログイン後に開く画面のパス（[戻り先](../README.md#戻り先return_to)） | ログインが必要な画面から移動してきた場合だけ渡す |
| suspended | `1` | 利用停止の利用者を、Google のログインやトークンの検証で止めたときに付ける |

### 2. ログイン

入力チェック:

| 項目 | チェック |
| --- | --- |
| メールアドレス | 必須。メールアドレスの形式であること（違反は `invalid_format`。API07 の 422 に合わせる）。254 文字まで |
| パスワード | 必須 |

画面表示制御:

- 認証に失敗した場合は、次の文言を表示する。入力したメールアドレスは残し、パスワードだけを空にする。文言の近くに、パスワード再設定（[UIS06](../UIS06/README.md)）へのリンクを置く

  | どんなとき | 文言 |
  | --- | --- |
  | メールアドレスかパスワードが違う（API は 401 で、エラーの名前は `invalid_credentials`。この名前のときだけ、フォームにこの文言を出す）。登録していない場合・削除対象になった場合も同じ。Cognito の利用者ごとのロックにかかった場合も同じ表示にする（[API 設計書](../../07_API設計書/README.md#拒否したときの応答)） | 「メールアドレスまたはパスワードが正しくありません。」 |
  | 同じ場所（送り元の IP）から続けて失敗し、回数の制限にかかった（`rate_limited`。15 分に 10 回を超えたとき） | 「ログインに続けて失敗したため、しばらくログインできません。時間をおいてから、もう一度お試しください。」 |
- 未ログインで、いいね・コメント・フォローなどログインが必要な操作をしたときは、操作を実行せずにこの画面を開き、「続けるには、ログインしてください。ログインした後は、開いていた画面に戻ります。」を表示する（`login_required`）。ログインした後は `return_to` の画面へ戻る
- ログイン（[API07](../../07_API設計書/API07/README.md)）が 403 `email_not_confirmed`（メールアドレスとパスワードが合っていて、確認コードの入力が済んでいない）を返したら、認証失敗の文言は出さず、[UIS04](../UIS04/README.md) の `signup_email_confirm` へ移る。入力したメールアドレスは引き継ぐ（URL には載せない）。確認コードは、[UIS04](../UIS04/README.md) を開いたときに送り直すので、この画面では送らない。確認が済んだら、以降の判定（退会中・同意確認・元の画面への復帰）に進む
- 認証に成功し、退会を受け付けた後で削除対象になる前の利用者の場合は、同意の確認より先に、[UIS51](../UIS51/README.md) へ遷移する
- 削除対象になった利用者は、通常の認証失敗と同じ表示にする
- 運営者が利用を停止した利用者は、ログインさせず、「利用を停止しています」とだけ表示する（理由・問い合わせ窓口は出さない）（[API 設計書](../../07_API設計書/README.md#拒否したときの応答)）。`suspended=1` で開いたときも同じ文言を表示する。停止を解いたら、公開範囲は止める前のままに戻す（自分だけにしていた記録・展示は自分だけのまま、公開していたものは公開に戻る）
- 認証に成功し、同意していない版の文書がある場合は、[UIS08](../UIS08/README.md) へ遷移する
- 認証に成功し、両方の文書に同意済みの場合は、`return_to` の画面へ遷移する。`return_to` がない場合は [UIS09](../UIS09/README.md) へ遷移する

### 3. Googleでログイン

Google の認証画面へ移動する。戻ったら、次の共通分岐に従う。

画面表示制御:

- Google の認証を中断した・失敗した場合は、`google_error=1` を付けてこの画面に戻り、「Google でのログインを完了できませんでした。もう一度お試しいただくか、メールアドレスでログインしてください。」と表示する。中断と失敗は区別しない
- Google が確認済みとしていないメールアドレスで、メールで登録済みの利用者がいる場合は、`google_not_linked=1` を付けてこの画面に戻り、「Google でログインできませんでした」の案内を表示する（`login_google_not_linked`。共通分岐の 4 行目）
- 運営者が利用を停止した利用者が Google でログインした場合は、`suspended=1` を付けてこの画面に戻し、イベント 2 の利用停止と同じ文言を表示する

### Google 認証後の共通分岐

[UIS02](../UIS02/README.md)・[UIS04](../UIS04/README.md) の登録の入口と、この画面のログインの入口で同じ判定を使う。

| 利用者の状態 | 動き |
| --- | --- |
| サービスに一度も登録していない | [UIS03](../UIS03/README.md) でユーザー名と同意などの登録情報を入力し、登録を完了する |
| サービスへの登録と、その Google アカウントの連携が済んでいる | 登録情報の入力を繰り返さず、イベント 2 と同じ退会中の確認・同意確認・元の画面への復帰に進む |
| メールで登録済み（確認コードの入力済み）で、その Google アカウントは未連携。Google がメールアドレスを確認済みとしている | 止めずに自動で同じ利用者に結び付け、2 行目と同じ流れでログインする。結び付けたことを本人にメールで知らせる |
| メールで登録済み（確認コードの入力済み）で、その Google アカウントは未連携。Google がメールアドレスを確認済みとしていない | ログインも登録もしない。「メールアドレスでログインしてから、設定で Google を追加してください」と案内する（追加は、設定（[UIS31](../UIS31/README.md)）の「ログイン方法」から開く [UIS53](../UIS53/README.md#2-google-を追加する)）。案内は `login_google_not_linked` |
| 同じメールアドレスで、メールでの登録を始めたが確認コードの入力を済ませていない | [UIS03](../UIS03/README.md) の Google での新しい登録に進める。UIS03 で「登録を完了する」を押して Google での登録が完了した時点で、確認コード待ちだった登録を取り消す（Google から戻った時点では取り消さない）。Google がメールアドレスを確認済みとしていない場合は、UIS03 の決まりどおり確認コードを入力してもらう |


