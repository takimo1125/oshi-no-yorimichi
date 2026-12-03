# [UIS53] ログイン方法

パス：`/settings/auth-methods`（[画面のパス](../README.md#画面のパス)）

Figma で開く: [`auth_methods` の PC](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-11224)

Figma のフレーム:

| 画面モデル | PC | スマホ | 説明 PC | 説明 スマホ |
| --- | --- | --- | --- | --- |
| `auth_methods` | [49:11224](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-11224) | [49:11315](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-11315) | [49:11282](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-11282) | [49:11383](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-11383) |
| `auth_methods_google_linked` | [55:11762](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=55-11762) | [55:11951](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=55-11951) | [55:11810](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=55-11810) | [55:12009](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=55-12009) |
| `auth_methods_error` | [55:11829](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=55-11829) | [55:12028](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=55-12028) | [55:11882](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=55-11882) | [55:12091](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=55-12091) |
| `auth_methods_google_only` | [2127:24795](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2127-24795) | [2127:24927](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2127-24927) | [2127:24919](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2127-24919) | [2127:24969](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2127-24969) |

## 概要

機能目的:

- ログインに使う方法（メールアドレスとパスワード・Google）を確かめ、追加・解除してもらう

機能概要:

- ログイン方法の一覧と、それぞれの状態の表示
- Google の追加
- メールアドレスとパスワードの追加（パスワード再設定の流れ）
- ログイン方法の解除

関連する機能：A-01

## イベント

| No | イベント | 分類 | 画面モデル | 処理・遷移先 |
| --- | --- | --- | --- | --- |
| 1 | 初期表示 | 初期表示 | — | 本人のログイン方法を表示する |
| 2 | Google を追加する | ボタン押下 | — | Google の認証を経て、同じ利用者に結び付ける |
| 3 | 解除する | ボタン押下 | `auth_methods_google_linked`（Google の行・メールアドレスとパスワードの行のどちらの解除も含む） | [UIM14](../UIM14/README.md)（`auth_method_remove_confirm`）を起動し、確認したうえで、利用できる方法を最低 1 つ残して解除する |
| 4 | 設定へ戻る | ボタン押下 | 全状態 | [UIS31](../UIS31/README.md)（`settings`）へ遷移 |
| 5 | メールアドレスとパスワードを追加する | ボタン押下 | `auth_methods_google_only` | [UIS06](../UIS06/README.md)（`password_reset_request`）へ遷移し、パスワード再設定の流れで追加し直す |

## イベント詳細

### 1. 初期表示

ボタンの並べ方と Google のボタンの見た目は、[認証の画面の並べ方](../README.md#認証の画面の並べ方) に従う。

起動パラメータ：なし

画面表示制御:

- 「メールアドレスとパスワード」と「Google」を並べ、それぞれの状態（メールアドレス・連携していないこと）を表示する
- 連携していない方法には「追加する」、連携している方法には「解除する」を置く
- 解除すると使えるログイン方法が残らない場合は、「解除する」を押せなくし、「最後の 1 つなので解除できません」と理由を添える
- Figma の `auth_methods` はメールアドレスとパスワードだけ、`auth_methods_google_linked` は両方、`auth_methods_google_only` は Google だけを使っている例
- 「設定へ戻る」: [置き場所](../README.md#戻るリンクの置き場所)

### 2. Google を追加する

現在利用しているログイン方法で改めて本人確認し、その後、追加する方式でも認証する。直近 10 分以内にログインしていない場合は、先に [UIS05](../UIS05/README.md)（`login_required`）でログインし直してもらう。両方の確認が成功してから、連携する。確認途中や失敗時には、連携済みとして扱わない。

すでに別々の利用者として登録されている場合、その利用者同士の統合は提供しない。別の利用者に結び付いているログイン方法を追加する操作で、記録・展示・契約を統合したり、結び付きを移し替えたりしない。

画面表示制御:

- Google の認証から戻ったら、この画面を表示し直す
- 追加できたら、登録したメールアドレスへ「Google でのログインを追加しました」のメールを送る。自動で結び付けたときと同じメール（[認証とセッション：結び付けたことを知らせるメール](../../07_API設計書/README.md#結び付けたことを知らせるメール)）
- 追加に失敗した・中断した場合は、「Google を追加できませんでした。もう一度お試しください。」を表示する（`auth_methods_error`）。ほかの利用者に結び付いている Google アカウントの場合も同じ表示にし、別の人が使っていることを画面から読み取れないようにする

### 3. 解除する

解除後も利用できるログイン方法が最低 1 つ残る場合に限り解除できる（サーバー側でも確かめる）。解除は、退会や記録・展示・契約の削除として扱わない。解除の前に、直近 10 分以内のログインを求め、[UIM14](../UIM14/README.md) で確認する。

### 5. メールアドレスとパスワードを追加する

メールアドレスとパスワードを解除していた人が、追加し直す操作。専用の入力欄は置かず、パスワード再設定の流れを使う。確認コードがメールアドレスを確かめることを兼ねる。

画面表示制御:

- [UIS06](../UIS06/README.md) へ遷移する。ログイン中のメールアドレスを入力済みにして渡す（URL には載せない）。呼び出し元は `UIS53` として渡す
- [UIS06](../UIS06/README.md) で確認コードを送ると [UIS07](../UIS07/README.md) へ進み、新しいパスワードを決める。決めたら、メールアドレスとパスワードがまた使えるようになる（[UIS07](../UIS07/README.md) の「パスワードを更新する」）
- 全セッションが失効するので、[UIS05](../UIS05/README.md) でログインし直す。直近 10 分以内のログインは、この操作では求めない（確認コードで本人を確かめるため）
- [UIS06](../UIS06/README.md)・[UIS07](../UIS07/README.md) の「戻る」リンクは、[UIS53](../UIS53/README.md) へ戻す
