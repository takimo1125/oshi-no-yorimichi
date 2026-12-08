# ADR-0004: ブラウザは Next.js とだけ話し、Gin を呼ばない

## 背景
ブラウザから Gin を直接呼ぶと、Gin の生の応答が開発者ツールの Network にすべて見え、画面に使わない項目も利用者の手元に届く。

フロントエンドは Next.js の App Router で作る（[前提と制約](../01_キャッチアップ/前提と制約.md)）。Server Component と Server Action があり、サーバー側で Gin を呼べる。

## 決めたこと
- ブラウザは Next.js とだけ話す。Gin はブラウザから呼ばない。
- Gin を呼ぶのは `src/lib/api` だけにする。Next.js に `app/api` を作らず、ブラウザ側のコードから Gin を呼ばない（oxlint で止める）。CORS は設定しない。
- Cookie は Next.js が扱い、Gin へは `Authorization: Bearer` で渡す（[ADR-0002](0002-CognitoのトークンをHttpOnlyCookieに入れGinが毎回検証する.md)）。
- 例外は写真のアップロードで、ブラウザが S3 へ直接送る（[ADR-0010](0010-写真はブラウザからS3へ署名付きPOSTで直接送る.md)）。
- Gin の公開の仕方は [ADR-0011](0011-Ginはapiのホストの公開ALBに出しトークンとWAFで守る.md) で決める。
- 経路の表（Server Component・Client Component ごとの呼び方）・`/bff`：[フロントエンド：経路（BFF）](../03_開発規約/フロントエンド.md#経路bff)

## 理由
- Gin の生の応答をブラウザに出さず、画面に要る項目だけに絞れる。
- Gin の URL、ログインの情報の付与、エラー code の日本語への置き換えを、`lib/api` の 1 か所にまとめられる。
- 認可は Gin が担い、Next.js（BFF）は守りの層に数えない。

## 採らなかった案
- **ブラウザから Gin を直接呼ぶ**：CORS の設定、Cookie を `oshi-no-yorimichi.com` 全体に広げること（`__Host-` の接頭辞が使えなくなる）、Gin での CSRF（なりすましの送信）の確認、認証の設計とフロントエンドの経路の大きな書き直しが要る。得られるのは、Next.js を 1 段通らない分の速さだけである。
- **古いやり方**：「Gin を外に出さない」まで決めに含めていたが、Gin の認可が正しければ公開しても守りの強さは変わらないため（[ADR-0011](0011-Ginはapiのホストの公開ALBに出しトークンとWAFで守る.md)）、「ブラウザは Next.js とだけ話す」だけを残した。
- **すべての GET を Route Handler に通す**：Server Component から自分自身への HTTP 通信になり、無駄が出る。

## 結果
- Gin は公開されているので、`api.` のホストを直接呼べば、画面に使わない項目を含む生の応答も見える。そのため Gin は、非公開の項目と、本人以外に返してはいけない項目を、応答に含めない。これはもともと Gin の責任である。
- 公開されている記録などは、誰でも Gin から直接読める。もともと公開の情報なので、問題にしない。
- Next.js が常に動くサーバーになる。静的書き出しは使えず、SSR を動かせる Amplify Hosting に置く。
- Client Component に props で渡した値と、Route Handler の応答は、ブラウザから見える。完全には隠せないので、表示に要る項目だけ渡す。
- Next.js が 1 段増える分、応答は少し遅くなる。

## 関連する文書
- [フロントエンド：経路（BFF）](../03_開発規約/フロントエンド.md#経路bff)
- [認証とセッション](../07_API設計書/README.md#認証とセッション)
- [ADR-0002](0002-CognitoのトークンをHttpOnlyCookieに入れGinが毎回検証する.md)・[ADR-0010](0010-写真はブラウザからS3へ署名付きPOSTで直接送る.md)・[ADR-0011](0011-Ginはapiのホストの公開ALBに出しトークンとWAFで守る.md)
