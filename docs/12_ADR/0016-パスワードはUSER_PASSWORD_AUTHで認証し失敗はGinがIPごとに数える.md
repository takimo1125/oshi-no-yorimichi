# ADR-0016: パスワードは USER_PASSWORD_AUTH で認証し、失敗は Gin が IP ごとに数える

## 背景
ログインは Cognito の利用者プールで行い、メールアドレスを別名（alias）にしている。ログインの画面では、そのメールアドレスが登録されているかどうかを、外から分からないようにしたい。

Cognito には、同じ利用者が 5 回続けて失敗すると、1 秒から倍々で最長およそ 15 分まで、その利用者のログインを止める仕組みがある。設定では変えられない（出典：[AWS：Things to know](https://docs.aws.amazon.com/cognito/latest/developerguide/authentication-flow-things-to-know.html)）。Redis の用途にログインの失敗の回数制限があることは [ADR-0006](0006-Redisを二重処理の手前の守りとレート制限に使う.md) にある。

## 決めたこと
- パスワードの認証は SRP を使わず、`USER_PASSWORD_AUTH`（Gin のログイン）と `ADMIN_USER_PASSWORD_AUTH` を使う。
- ログインの失敗は、Cognito の利用者ごとのロックだけに頼らず、Gin が送り元の IP ごとに Redis で数える。15 分に 10 回を超えたら 429 `rate_limited` を返す。
- Terraform で、アプリクライアントに `prevent_user_existence_errors = ENABLED` を明示する。
- 細部：[認証とセッション：ログイン失敗の回数制限](../07_API設計書/README.md#ログイン失敗の回数制限)（利用者の IP の渡し方・Cognito のロックの扱いを含む）

## 理由
- SRP を使わないのは、メールアドレスを別名にする利用者プールでは、SRP で存在が隠れきらないため。
- Gin が数えるのは、Cognito のロックだけに頼ると、ロックが利用者の存在を明かしかねず、設定でも変えられないため。IP で数えれば、メールアドレスが登録されているかにかかわらず同じように止まる。
- `prevent_user_existence_errors` を `ENABLED` にするのは、既定の `LEGACY` では存在しない利用者に別のエラーが返るため（出典：[AWS：Managing error responses](https://docs.aws.amazon.com/cognito/latest/developerguide/cognito-user-pool-managing-errors.html)）。
- 利用者の IP の出典：`cloudfront-viewer-address` は [AWS：CloudFront のヘッダー](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/adding-cloudfront-headers.html)、`x-forwarded-for` は [AWS：リクエストとレスポンスの動作](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/RequestAndResponseBehaviorCustomOrigin.html)。

## 採らなかった案
- **SRP を使う**：上の理由で、存在を隠せない。
- **Cognito の利用者ごとのロックだけに頼る**：上の理由で、存在を明かしかねず、設定も変えられない。

## 結果
- Redis に届かないときは、[ADR-0006](0006-Redisを二重処理の手前の守りとレート制限に使う.md) の方針どおり、制限せずに通す。そのときも Cognito のロックと ALB の WAF が残る。
- IP をばらした攻撃を受けると、本物の利用者が正しいパスワードを入れても、最長 15 分、失敗と出ることがある。これは受け入れる。
- 利用者の IP は Next.js が Gin に渡す。直接叩く人は偽れるが、ALB の WAF と Cognito の利用者ごとのロックで守る。

## 関連する文書
- [認証とセッション：ログイン失敗の回数制限](../07_API設計書/README.md#ログイン失敗の回数制限)
- [インフラ設計：Cognito](../11_インフラ設計/README.md#cognito)
- [API07](../07_API設計書/API07/README.md)
- [ADR-0006](0006-Redisを二重処理の手前の守りとレート制限に使う.md)
