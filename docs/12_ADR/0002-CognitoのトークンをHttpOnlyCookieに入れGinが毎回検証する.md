# ADR-0002: Cognito のトークンを HttpOnly Cookie に入れ、Gin が毎回検証する

## 背景
認証基盤は Cognito を使う。ブラウザのログイン状態（セッション）の持たせ方を決める。

- ブラウザが話す相手は Next.js だけで、Gin は呼ばない（[ADR-0004](0004-ブラウザはNextjsとだけ話しGinを呼ばない.md)）。CORS は使わない。
- 利用停止・退会中・規約の再同意待ちの利用者は、DB の状態で止める。Gin はどのみち、リクエストのたびに DB で利用者を引く。
- パスワードの再設定をしたら、その人の全セッションをすぐに使えなくしたい。
- Cognito で失効させたトークンも、署名と有効期限だけを確かめる検証では、期限まで通る（[Cognito の文書](https://docs.aws.amazon.com/cognito/latest/developerguide/token-revocation.html)）。
- IETF の「OAuth 2.0 for Browser-Based Applications」（draft-ietf-oauth-browser-based-apps）は、ブラウザのアプリのトークンの持ち方として、BFF（ブラウザ専用のサーバーを間に置く）構成を扱っている。2026 年 7 月時点で第 27 版で、まだ RFC ではない。

## 決めたこと
- Cognito のトークンを HttpOnly の Cookie に入れ、Gin がリクエストごとに検証する。Cookie を読み書きするのは Next.js だけで、Gin は Cookie を知らず、`Authorization: Bearer` のアクセストークンだけを見る。
- Gin は、署名などの検証のあと、利用者を DB で引いて状態を確かめ、「この時刻より前のログインは無効」の時刻とアクセストークンの `auth_time` を比べる。
- 全 Cookie に HttpOnly・Secure・SameSite=Lax と `__Host-` を付ける。ID トークンは保存しない。
- ログインを保つ期間はログインから 30 日で、使うたびには延ばさない。リフレッシュトークンのローテーションを有効にする。
- アクセストークンの更新は、Next.js の middleware がリクエストの前に済ませる。ブラウザが 401 を受けて更新し、操作をやり直す仕組みは作らない。
- CSRF は、書き込みを Server Action だけにして、Next.js が `Origin` と `Host` を比べ、SameSite=Lax と合わせて防ぐ。Gin では `Origin` を確認しない。
- 1 つのブラウザのログアウトでは、リフレッシュトークンだけを無効にする。ログアウト前に盗まれたアクセストークンは有効期限まで受け入れ、止めたトークンの拒否リストは持たない。パスワード再設定のときは、Cognito を全サインアウトにし、DB の「この時刻より前のログインは無効」の時刻も更新する。
- 細部（Cookie の名前・期限、ローテーションの猶予、middleware の手順、失効の表）：[認証とセッション](../07_API設計書/README.md#認証とセッション)の[トークンと Cookie](../07_API設計書/README.md#トークンと-cookie)・[Gin がリクエストごとにすること](../07_API設計書/README.md#gin-がリクエストごとにすること)・[アクセストークンの更新](../07_API設計書/README.md#アクセストークンの更新)・[CSRF 対策](../07_API設計書/README.md#csrf-対策)・[失効とログアウト](../07_API設計書/README.md#失効とログアウト)

## 理由
- Gin はどのみち毎回 DB で利用者を引く。失効の要件は、DB の時刻比較で満たせる。サーバー側の保存先を足さなくてよい。
- HttpOnly の Cookie なので、XSS（悪意のあるスクリプトの実行）でトークンを盗まれにくい。
- Cookie を Next.js だけが扱うと、Gin の URL もトークンの付け方も `lib/api` の 1 か所にまとまる。
- SameSite を Strict にしないのは、Google ログインから戻る画面遷移で Cookie が送られなくなるため。代わりに、`Origin` と `Host` の比較で守る。
- 有効期限を延ばさないのは、Cognito のリフレッシュトークンの期限がログイン時点から数えられ、ローテーションで取り替えた新しいトークンの期限も延びないため（AWS の Developer Guide「Refresh tokens」に "It doesn't extend the window." とある。[公式文書](https://docs.aws.amazon.com/cognito/latest/developerguide/amazon-cognito-user-pools-using-the-refresh-token.html)）。
- `__Host-` は、ほかのサイトや別のドメインから Cookie を上書きされにくくする。
- ローテーションは Essentials 区分で使える（AWS の What's New、2025-04-22）。古いトークンの猶予を上限の 60 秒にするのは、複数のタブがほぼ同時に更新しても失敗しないようにするため。
- Gin に届くのは Next.js のサーバーからのリクエストで、ブラウザの `Origin` は届かない。Gin で `Origin` を確かめないのはこのため。
- ログアウト前にアクセストークンが盗まれる穴は受け入れる。HttpOnly なので盗まれるのは端末の乗っ取りなどに限られ、拒否リストと掃除の処理を足す手間に見合わない。

## 採らなかった案
- **Go がランダムなセッション ID を発行し、サーバー側の保存先に置く**：すぐに失効でき、使うたびに期限を延ばすこともできる。ただし Cognito のトークンの中で済ませたいと考え、期限を延ばす要件もなくてよいとしたので、採らなかった。失効の要件は DB の時刻比較で満たせる。
- **Go が自前の JWT を発行する**：Cognito のトークンと二重になり、失効のために結局サーバー側の保存先が要る。
- **トークンを localStorage に置く**：XSS で盗まれる。
- **古いやり方**：Cookie を Gin が扱い、ブラウザが Gin を直接呼ぶ形にしていたが、ブラウザは Next.js とだけ話す決まり（[ADR-0004](0004-ブラウザはNextjsとだけ話しGinを呼ばない.md)）にしたため、Cookie を扱う側を Next.js に改めた。
- **ブラウザが 401 を受けて更新し、操作をやり直す仕組み**：更新を middleware が先に済ませる形にしたので作らない。

## 結果
- サーバー側の保存先がなく、Cognito のトークンだけで済む。パスワード再設定で、全セッションをすぐに止められる。
- ログアウト前に盗まれたアクセストークンは、有効期限（最大 1 時間）まで使える。
- 使い続けていても、ログインから 30 日たてばログインし直してもらう。
- リクエストごとに署名の検証と DB の検索が要る。DB の検索は、もともと必要だったものを兼ねる。
- Gin の拒否（401・403）を、`lib/api` の 1 か所で受けて、Cookie の削除や画面の移動に振り分ける必要がある。
- リフレッシュトークンのローテーションのため、Cognito の料金区分は Essentials になる。

## 関連する文書
- [認証とセッション](../07_API設計書/README.md#認証とセッション)
- [ADR-0003](0003-ログイン方法の結び付けをCognitoの中でGinが行う.md)・[ADR-0004](0004-ブラウザはNextjsとだけ話しGinを呼ばない.md)
- [ログインと再同意の確認](../06_画面設計書/README.md#ログインと再同意の確認)
