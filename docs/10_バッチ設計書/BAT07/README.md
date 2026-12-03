# BAT07 登録が途中のまま残った情報を消す

## 処理概要

- 機能 ID：[I-09](../../04_ユーザーストーリー/機能一覧.md#i-決まった時刻に動く処理)。版は初版。ストーリーは [I-09-1](../../04_ユーザーストーリー/ストーリー/I_決まった時刻に動く処理.md#i-09-1-登録の途中の情報が残り続けない)
- 毎日 3:00 に、登録を始めてから 7 日以内に完了しなかった人の、途中の情報を消す
- 7 日は、Cognito に利用者を作った時刻（確認のメールを送った時刻）から数える。`m_user` の行の `created_at` ではない（Google での登録では、`m_user` の行をあとから作る）
- 消すのは、メールアドレス・ユーザー名・パスワード・Google 連携で本人を識別する情報。7 日以内に登録が完了した人の情報は消さない
- Cognito は、確認していない利用者を自動では消さないので、この処理で消す（[API の約束：登録が途中のまま残った情報の削除](../../07_API設計書/README.md#登録が途中のまま残った情報の削除)）

## 起動

| 項目 | 内容 |
| --- | --- |
| 時刻 | 毎日 3:00（日本時間。[機能一覧](../../04_ユーザーストーリー/機能一覧.md#i-決まった時刻に動く処理)） |
| 引数 | `purge-incomplete-signups` |
| 基準の時刻 | `--at`（[README](../README.md#バッチの決まり)）。基準の時刻の 7 日前を、消す境にする |

## 対象の選び方

Cognito に利用者を作った時刻から 7 日たった、次の 3 つ（[API の約束](../../07_API設計書/README.md#登録が途中のまま残った情報の削除)）。

| 対象 | 見つけ方 |
| --- | --- |
| 1. Cognito で UNCONFIRMED（確認前）の利用者 | Cognito の利用者の状態と、作った時刻で選ぶ |
| 2. `sub` が `m_user` にない Cognito の利用者（Google での登録で、UIS03 を完了していない人） | Cognito の利用者の `sub` を、`m_user.cognito_sub` と突き合わせる |
| 3. `registration_completed_at` が空の `m_user` の行と、その Cognito の利用者 | `m_user` の行から、`cognito_sub` で Cognito の利用者を引き、Cognito に作った時刻で判断する |

- 起点は、Cognito に利用者を作った時刻。3 でも、行の `created_at` ではなく、Cognito の時刻を使う。
- Cognito の利用者は、`ListUsers` で全利用者を 60 件ずつ取る（`PaginationToken` で次のページへ送る）。そのうち、Cognito で作られてから 7 日たっていて、`m_user` に登録が完了した行（`registration_completed_at` が NULL でない行）がない利用者を消す。
- `ListUsers` の上限は 1 秒 30 回で、引き上げられない。いまの規模では上限に届かない。利用者が増えたら見直す。
- 7 日以内に登録が完了した人（`registration_completed_at` が入った人）は、対象にしない。

## 処理の流れ

1 回の実行で消すのは、100 人まで。残りの人は、次の実行で消す。利用者 1 人ごとに、次の順で行う。

1. 対象の利用者を見つける。
2. その `sub` に結び付いた、`registration_completed_at` が空の `m_user` の行があれば、DB から消す。1 人分を 1 つのトランザクションで消し、外部キーの向きに従って、子から先に、次の順で消す。
   1. `t_user_legal_consent`・`m_user_profile`（その人の行。`user_id` が `m_user` を参照する）
   2. `m_user`
   - メールでの登録を始めたとき（[API01](../../07_API設計書/API01/README.md)）に作る行は、`m_user`・`m_user_profile`・`t_user_legal_consent` だけ。`ON DELETE CASCADE` で自動で消える表はない
3. Cognito の利用者を、`AdminDeleteUser` で消す。
4. 消した人数と、失敗した人数を、ログに出す。

- 先に DB の行を消し、Cognito を最後に消す。DB の行を先に消して Cognito の削除に失敗しても、次の実行で、2（`sub` が `m_user` にない Cognito の利用者）として見つかる。
- 理由：Cognito を消したあとで DB の行だけが残ると、起点の時刻（Cognito に作った時刻）が分からなくなるため。
- Cognito の利用者をその場で消すときも、結び付いた `m_user` の行（と `m_user_profile` の行）を一緒に消す（[API の約束](../../07_API設計書/README.md#登録が途中のまま残った情報の削除)）。

## 使う表

| 表・サービス | 使い方 |
| --- | --- |
| `m_user` | 取得・削除。`registration_completed_at` が空の行 |
| `t_user_legal_consent`・`m_user_profile` | 途中の行に付いていれば削除 |
| Cognito | 利用者の一覧の取得（`ListUsers`）と、`AdminDeleteUser` |

## 冪等性

- 同じ日をもう一度処理しても、登録が完了した人のデータは消さない。完了した人は `registration_completed_at` が入っているので、3 には当たらない。1・2 でも、`sub` が `m_user` の完了した行と結び付いている利用者は消さない。
- 消した人は、Cognito にも `m_user` にもいないので、次の実行で選ばれない。
- 「利用者がもういない」エラー（Cognito の `UserNotFoundException`）は、成功として扱う。
- 途中で落ちたときは、上の順（DB が先）なので、次の実行で続きから消せる。

## 失敗したとき

- 1 人の失敗で、残りを止めない。失敗した人は、次の実行でまた対象になる。
- 失敗が 1 人でもあれば、最後にバッチを失敗で終え、Batch のジョブの失敗としてアラームで知らせる。

## 関連

- 機能：I-09、A-01（登録・ログイン）
- 画面：[UIS04](../../06_画面設計書/UIS04/README.md)（メールでの登録）、[UIS03](../../06_画面設計書/UIS03/README.md)（Google での登録の完了）
- API：[API の約束：登録の途中](../../07_API設計書/README.md#登録の途中)
- 用語：[ユーザー名](../../GLOSSARY.md)
