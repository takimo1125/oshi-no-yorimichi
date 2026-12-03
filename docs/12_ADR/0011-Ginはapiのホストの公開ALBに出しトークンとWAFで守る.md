# ADR-0011: Gin は api. のホストの公開 ALB に出し、トークンと WAF で守る

## 背景
Amplify Hosting の SSR は VPC の中で動かず（aws-amplify/amplify-hosting Issue #3362。2026-11-12 確認）、Next.js のサーバーから Gin へはインターネットを通るしかない。ブラウザは Gin を呼ばない（[ADR-0004](./0004-ブラウザはNextjsとだけ話しGinを呼ばない.md)）。Amplify の SSR の送信元の IP アドレスは決まっていない（推測で、公式ドキュメントでは確かめていない）ので、IP アドレスで送信元を絞る方法は当てにしない。利用者に見えるホスト名は、できれば増やしたくない（名前が増えると、証明書・DNS・WAF・検索エンジンの扱いも増える）。

## 決めたこと
- Gin は専用のホスト `api.oshi-no-yorimichi.com`（開発は `api.dev.…`）の公開 ALB で受ける。パスは `/api/v1` のまま。
- 守りは、Gin の Cognito アクセストークンの検証と認可、ALB に付けるリージョンの WAF。秘密のヘッダーは使わない。
- Next.js の前に CloudFront を置かず、Amplify にカスタムドメインを直接付ける。Next.js 側に WAF は付けない。
- 細部（ALB のリスナー・ヘルスチェック・Stripe の Webhook・Cookie と `X-Robots-Tag` の扱い）：[インフラ設計：API](../11_インフラ設計/README.md#api)・[ドメイン](../11_インフラ設計/README.md#ドメイン)・[WAF](../11_インフラ設計/README.md#waf)

## 理由
- 認可は Gin が担い、BFF は守りの層に数えない。Gin の認可が正しければ、公開しても守りの強さは変わらない。API をインターネットに公開し、トークンと WAF で守る構成は一般的である。
- 専用のホストなら、パスで振り分ける必要がなく、Amplify の前に CloudFront を置く理由がなくなる。
- 公開 ALB と WAF の形が、部品がいちばん少ない。
- `/api` を残すと、パスだけで API と分かり、全 API の URL を書き換えずに済む。
- Amplify の WAF は、アプリ 1 つで月 15 ドルかかる（出典：[AWS：Amplify の WAF の料金](https://docs.aws.amazon.com/amplify/latest/userguide/waf-pricing.html)）。守りの中心は Gin にある。

## 採らなかった案
- **秘密のヘッダーで Next.js 以外を断る**：SSM での保管・入れ替えのスクリプト・入れ替え中の新旧 2 つの値の受け付けが要り、重い。ヘッダーの確認を WAF に任せる案、値を Amplify の環境変数に入れる案も検討したが、前者は設定を誤ると守りが Gin だけになり、後者は入れ替えのたびにデプロイが要る。
- **公開ホストの `/api` の下に出し、自前の CloudFront で振り分ける**：Amplify の前に CloudFront を置く構成が公式文書で確かめられず、Server Action の CSRF の確認・`*.amplifyapp.com` の抜け道・VPC オリジンから内部 ALB までの HTTP/HTTPS が残る。
- **`api.` → CloudFront（VPC オリジン）→ 内部 ALB**：ALB を非公開にできるが、部品と決めごとが増える。VPC オリジンは、追加の料金がなく東京に対応しているが、apne1-az3 には対応していない。VPC にはインターネットゲートウェイが要り、CloudFront は従量課金にする（定額プランでは、VPC オリジンは Business 以上でないと使えない）。
- **Amplify の書き換え（rewrite の 200）で、`/api/*` を ALB に中継する**：中継先に、証明書の合う HTTPS のホスト名が要り、名前を増やさない決まりに合わない。POST の本文やヘッダーが渡るかも、文書に書かれていない。
- **`/api` を外して `/v1` にする**：専用のホストなら `/api` は要らないが、本人が `/api` を残すことにした。
- **Next.js も ECS Fargate に移す**：公式文書のある部品だけで組めるが、デプロイの作り直しと、常時の費用がかかる。

## 結果
- 悪い点：ALB が公開され、入口が WAF 頼みになる。ヘルスチェックも外から届く。
- 悪い点：Next.js からの通信も WAF の数に混ざり、送り元 IP では利用者ごとの制限にならない。利用者の IP は `x-client-ip` で渡し、利用者ごとの制限は Redis で行う（[ADR-0006](./0006-Redisを二重処理の手前の守りとレート制限に使う.md)）。
- 悪い点：ホスト名が 4 つ（`oshi-no-yorimichi.com`・`dev.`・`api.`・`api.dev.`）になり、URL に `api` が重なる。
- 守り続けること：Gin は、非公開の項目と本人以外に返してはいけない項目を応答に含めない。ブラウザは Gin を呼ばない作りを保つ（CORS は設定しない）。

## 関連する文書
- [インフラ設計：API](../11_インフラ設計/README.md#api)
- [ADR-0004: ブラウザは Next.js とだけ話し、Gin を呼ばない](./0004-ブラウザはNextjsとだけ話しGinを呼ばない.md)
- [ADR-0006: Redis を二重処理の手前の守りとレート制限に使う](./0006-Redisを二重処理の手前の守りとレート制限に使う.md)
- [ADR-0013: Web API はフューチャーのガイドラインに合わせ、一部を外す](./0013-WebAPIはフューチャーのガイドラインに合わせ一部を外す.md)（`/api` を残すこと）
