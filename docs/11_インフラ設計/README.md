# インフラ設計

AWS 上の構成、環境の分け方、デプロイの流れの正本です。機能の仕様と定期処理の時刻は [機能一覧](../04_ユーザーストーリー/機能一覧.md) が正本で、ここには書き写しません。

## 全体の構成（本番）

![AWS 構成図](AWS構成図.png)

編集は `AWS構成図.drawio` を draw.io で開いて行い、PNG に書き出し直します（`drawio -x -f png -o AWS構成図.png AWS構成図.drawio`）。VPC の中に 2 つの AZ を使います。開発は構成を絞ります（NAT は NAT インスタンス、RDS は Single-AZ、ECS は Fargate Spot）。

アプリ用サブネットから AWS の外へ出る経路は、NAT Gateway 1 台だけです。DB 用サブネットには、インターネットへの経路がありません。

## アカウントとリージョン

- AWS Organizations で、管理用・本番・開発の 3 アカウントを作ります。[^aws-multi-account]
- 管理用アカウントは請求をまとめるだけで、サービスは置きません。
- 人のログインは IAM Identity Center で行います。
- リージョンは東京（ap-northeast-1）です。CloudFront に付ける証明書だけは us-east-1 に作ります。
- [ADR-0007](../12_ADR/0007-本番と開発でAWSアカウントを分ける.md)

## ドメイン

- `oshi-no-yorimichi.com` を、本番アカウントの Route 53 で取得します（未取得）。
- `dev.oshi-no-yorimichi.com` は、開発アカウントの Route 53 に委任します。
- 利用者に見えるホスト名は次の 4 つです。ALB 自体の名前は作りません（[ADR-0011](../12_ADR/0011-Ginはapiのホストの公開ALBに出しトークンとWAFで守る.md)）。

| 環境 | Next.js（Amplify Hosting） | Gin（公開 ALB） | DNS を持つ場所 |
| --- | --- | --- | --- |
| 本番 | `oshi-no-yorimichi.com` | `api.oshi-no-yorimichi.com` | 本番アカウントの Route 53 |
| 開発 | `dev.oshi-no-yorimichi.com` | `api.dev.oshi-no-yorimichi.com` | 開発アカウントに委任済みのゾーン |

- 開発の Cognito のドメイン（[Cognito](#cognito)）は、Amazon が持つ `amazoncognito.com` のホスト名なので、この表の 4 つには数えません。
- Next.js のカスタムドメインは Amplify Hosting に直接付けます。前に CloudFront は置きません。
- ALB の証明書は、東京リージョンの ACM で作り、DNS 検証にします。
- Stripe の Webhook は `https://api.oshi-no-yorimichi.com/api/v1/webhooks/stripe` で受けます（[WAF](#waf)）。
- メールの送信元のドメインも同じゾーンで持ち、SES の認証用レコード（DKIM・MAIL FROM・DMARC）を置きます（[メール](#メール)）。

## ネットワーク

- 各環境に VPC を 1 つ作ります。サブネットは次の 3 種類で、それぞれ 2 つの AZ に置きます（開発も 2 つの AZ。中の機械は 1 台ずつ）。理由：RDS のサブネットグループが 2 つの AZ を必要とするため。開発は止めてよいので、中の機械は Single-AZ と Fargate Spot で費用を抑えます。

| 種類 | 置くもの | インターネットへの経路 |
| --- | --- | --- |
| 公開用 | 公開 ALB・NAT・踏み台 | あり（インターネットゲートウェイ） |
| アプリ用 | ECS（API・ワーカー）・AWS Batch・Redis（ElastiCache） | NAT 経由で外へ出るだけ（API のタスクへは公開 ALB からだけ入る） |
| DB 用 | RDS | なし |

- NAT は、API が Stripe の API など AWS の外を呼ぶために置きます。本番は NAT Gateway を 1 台だけ（AZ ごとには置かない）、開発は NAT インスタンス（fck-nat の AMI）を 1 台置きます。
- 本番の NAT Gateway がある AZ が止まると、もう片方の AZ のタスクも外へ出られなくなります。理由：利用者が少ない間は、AZ ごとに NAT を置く固定費より、この止まる影響のほうが小さいと見ているため。開発は止めてよいので、NAT インスタンスで固定費を抑えます。

## フロントエンド

- Next.js は Amplify Hosting（SSR 対応）に置きます。環境ごとに Amplify のアプリを 1 つ作ります。
- カスタムドメインは本番が `oshi-no-yorimichi.com`、開発が `dev.oshi-no-yorimichi.com` です。Next.js 側に WAF は付けません（[ADR-0011](../12_ADR/0011-Ginはapiのホストの公開ALBに出しトークンとWAFで守る.md)）。
- Amplify の既定の名前（`<ブランチ>.<アプリ ID>.amplifyapp.com`）は無効にできません。検索に出さないために次のようにします。
  - 本番の、検索に出す 4 ページ（LP と、規約・プライバシーポリシー・特商法表記）に `https://oshi-no-yorimichi.com/...` の canonical を付けます（[フロントエンド](../03_開発規約/フロントエンド.md#検索エンジン)）。
  - Amplify の redirects で、既定の名前から `https://oshi-no-yorimichi.com` への 301 の転送を入れます。送り元はホスト名だけ（`https://<ブランチ>.<アプリ ID>.amplifyapp.com`。パスは自動で付く）にします。理由：Amplify は、ホスト名とパスを組み合わせた送り元に対応せず、黙って無視するため。公式文書にドメイン間の転送の例はありますが、302 の例だけで 301 の例はありません（2026-11-25 に確認）。この 301 が動かなければ canonical だけにします。
  - 本番以外は全ページを `noindex` にします。環境変数 `SITE_INDEXABLE` は本番のアプリだけ `true` です。
- 開発の Next.js に Basic 認証は付けず、noindex だけにします。理由：robots.txt で止めると、`noindex` がクローラーに読まれないため（[フロントエンド](../03_開発規約/フロントエンド.md#検索エンジン)）。
- ブラウザが話す相手は Next.js だけです（[ADR-0004](../12_ADR/0004-ブラウザはNextjsとだけ話しGinを呼ばない.md)）。
- Amplify Hosting の SSR は VPC の中では動かず、Next.js から API へは `api.` のホストを通ってインターネット経由で届きます（[ADR-0011](../12_ADR/0011-Ginはapiのホストの公開ALBに出しトークンとWAFで守る.md)）。
- Next.js の `src/lib/api` が、API を呼ぶとき `Authorization: Bearer` でアクセストークンを渡します（[認証とセッション](../07_API設計書/README.md#認証とセッション)）。
- `API_INTERNAL_URL` は、本番が `https://api.oshi-no-yorimichi.com`、開発が `https://api.dev.oshi-no-yorimichi.com` です（[内部 URL](../07_API設計書/README.md#内部-url)）。

## API

- Go の API は ECS Fargate で動かし、2 つの AZ に分けます。開発は Fargate Spot を使い、ふだんはタスク数を 0 にします。
- ALB は公開サブネットに置く公開 ALB です。Gin の ECS タスクは非公開のサブネットに置きます。
  - リスナーは HTTPS（443）で、HTTP（80）は HTTPS に転送します。
  - WAF（リージョンの WAF）を付けます（[WAF](#waf)）。
- Gin は専用のホスト `api.oshi-no-yorimichi.com`（開発は `api.dev.oshi-no-yorimichi.com`）で受けます。パスは `/api/v1/...` です（[ADR-0011](../12_ADR/0011-Ginはapiのホストの公開ALBに出しトークンとWAFで守る.md)）。Stripe の Webhook も同じホストで受けます。
- ヘルスチェックは、ホストの直下（`/api` の外）に置きます。ALB が見るのは `/health` だけで、`/healthz`（DB と Redis も確かめる）は ALB に使いません。外から届いてもかまいません。
- Gin は、Cognito のアクセストークンの検証（[認証とセッション](../07_API設計書/README.md#認証とセッション)）と、ALB の WAF の 2 つで守ります。
- ブラウザからは Gin を呼びません（Next.js に `app/api` を作らない、ブラウザ側のコードから Gin を呼ばない。[フロントエンド](../03_開発規約/フロントエンド.md#経路bff)）。CORS は設定しません。
- Gin は Cookie を読まず、アクセスログに `Cookie` を出しません。`__Host-` の Cookie は `api.` には届きません。
- Gin は全応答（`/health` を含む）に `X-Robots-Tag: noindex` を付け、非公開の項目や本人以外に返してはいけない項目は応答に含めません。

## Cognito

- ログインは Cognito の利用者プールで行います（[認証とセッション](../07_API設計書/README.md#認証とセッション)）。
- アプリクライアントに `prevent_user_existence_errors = ENABLED` を Terraform で明示します。
- アプリクライアントのトークンの取り消しを、Terraform で有効にします（`enable_token_revocation = true`）。理由：ログアウトの `RevokeToken` は、取り消しが無効のアプリクライアントでは 400 で失敗するため。新しく作るアプリクライアントでは既定で有効ですが、明示します。
- サインアウト URL（`logout_urls`）は登録しません。Cognito の `/logout` を通さないためです（[失効とログアウト](../07_API設計書/README.md#失効とログアウト)）。
- パスワードの認証は `USER_PASSWORD_AUTH`・`ADMIN_USER_PASSWORD_AUTH` です（[ADR-0016](../12_ADR/0016-パスワードはUSER_PASSWORD_AUTHで認証し失敗はGinがIPごとに数える.md)）。ログイン失敗のレート制限と Cognito のロックの扱いは [認証とセッション](../07_API設計書/README.md#ログイン失敗の回数制限) にあります。
- Cognito の Username は、メールアドレスで登録する人も、Google で登録した人に `AdminCreateUser` で作るパスワードの利用者も、ランダムな UUID にします。ログインはメールアドレスの別名（alias）で行います。理由：Username をユーザー名などに結び付けないため。
- パスワードの条件は、8 文字以上で英字と数字を両方含むことです。Cognito のパスワードポリシーは「最小 8 文字・数字を含む」だけにし、「英字を含む」は画面（Zod）と Gin で確かめます。画面の入力チェック（UIS03・UIS04・UIS07）も同じ条件です。
- Cognito が送るメールの送り方は環境で違います（[メール](#メール)）。
- 開発環境の AWS アカウントには、手元で手動で動かすとき用の利用者プールを、開発環境の利用者プールとは別に Terraform で作ります（[環境構築：AWS のサービス](../02_環境構築/README.md#aws-のサービス)）。理由：開発環境の定期処理（BAT07 は、自分の DB に登録が完了した行がない Cognito の利用者を 7 日後に消す）が、手元のデータと混ざらないようにするため。
- Cognito のドメインは、Google でのログインの入口と戻り先（`/oauth2/idpresponse`）になります。
  - 開発は接頭辞のドメイン（`<接頭辞>.auth.ap-northeast-1.amazoncognito.com`）にします。理由：証明書も DNS も要らず、[ドメイン](#ドメイン)の利用者に見えるホスト名を増やさない（[ADR-0011](../12_ADR/0011-Ginはapiのホストの公開ALBに出しトークンとWAFで守る.md)）ため。開発の Google ログインを使うのは開発者だけなので、`amazoncognito.com` のホスト名が見えても困りません。
  - 本番のドメインは、本番の環境を作るときに、開発で Google の画面にどう出るかを見てから決めます。
  - 版は、マネージドログイン（`managed_login_version = 2`）にします。Cognito のログイン画面は出さないので（[認証とセッション](../07_API設計書/README.md#認証とセッション)）、版で違うのは、Google でのログインの開始に `prompt` を付けられるのが版 2 だけ、という点です。いまは `prompt` を使いませんが、あとで使えるように新しい版にします。

## DB

- RDS for PostgreSQL 18 を使います（手元の docker compose と同じバージョン。[使うバージョン](../02_環境構築/README.md#使うバージョン)）。
- 本番は Multi-AZ、開発は Single-AZ です。
- 自動バックアップを 7 日保持し、Terraform で明示します（指定しないと 1 日になるため。[AWS：Backup retention period](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/USER_WorkingWithAutomatedBackups.BackupRetention.html)）。画面設計書（UIS35）・定期処理（BAT05）・ストーリーにある、消したデータがバックアップに残る「7 日」の出典です。

## Redis

- ElastiCache の Valkey を、最小ノード 1 台で、本番・開発とも、アプリ用サブネットに置きます。レプリカも Multi-AZ も使いません。
- ノードの種類は `cache.t4g.micro` にする予定です（東京で使えるかは作るときに確かめます）。
- 用途は SQS ワーカーの二重処理の防止と、API のレート制限、Stripe の Webhook のイベントの重複判定です（[ADR-0006](../12_ADR/0006-Redisを二重処理の手前の守りとレート制限に使う.md)。Webhook の重複判定は [IFR01](../09_IF設計書/IFR01/README.md#冪等性)・[ADR-0020](../12_ADR/0020-StripeのWebhookは契約を取り直して上書きする.md)）。
- Redis に届かないときの動き（[ADR-0006](../12_ADR/0006-Redisを二重処理の手前の守りとレート制限に使う.md)）：
  - 二重処理の防止は、仕事ごとの冪等で守ります。ただし、メール（JOB09）と Slack（JOB10・運用の知らせ）の二重送信の守りは Redis の印だけなので、届かないときは送らずにメッセージを失敗として扱い、SQS の再試行に任せます。
  - レート制限は、制限せずに通します。
- レート制限のうち決まっているのは次の 3 つです。ほかの API の回数は、その API の設計と一緒に決めます（目安は、書き込みの API で利用者 1 人につき 1 分に 30 回）。利用者ごとの制限は利用者 ID を単位に数えます。

| 制限 | 回数 | 数える単位 | 出典 |
| --- | --- | --- | --- |
| アップロードの発行 | 1 人の利用者につき 10 分で 100 枚まで | 利用者 ID | [写真](#保存とアップロード) |
| ログインの失敗 | 15 分に 10 回までは通し、11 回目から 429 `rate_limited` を返す | 送り元の IP | [認証とセッション](../07_API設計書/README.md#ログイン失敗の回数制限) |
| 「すでに登録されています」のメール | 同じ宛先のメールアドレスに 24 時間に 1 通まで | 宛先のメールアドレス | [認証とセッション](../07_API設計書/README.md#登録済みのメールアドレスで登録が始まったとき) |

## WAF

- Gin の公開 ALB に、リージョンの WAF を 1 つ付けます（本番・開発とも）。Next.js 側（Amplify）と、写真を配る CloudFront には付けません（[ADR-0011](../12_ADR/0011-Ginはapiのホストの公開ALBに出しトークンとWAFで守る.md)、[ADR-0009](../12_ADR/0009-写真はGinが発行するCloudFrontの署名付きURLでだけ見せる.md)）。
- 役割は、粗い制限と AWS のマネージドルールです。Gin に届く通信には Next.js のサーバーからのものが混ざるため、送り元 IP の制限は利用者ごとの制限になりません。利用者ごとの制限は Redis で行います（[ADR-0006](../12_ADR/0006-Redisを二重処理の手前の守りとレート制限に使う.md)）。
- Stripe の Webhook（`/api/v1/webhooks/stripe`）は、WAF の、本文を見るルールから外します。理由：署名の確かめには Stripe が送った本文そのままが要るためです。

### カード画像

- カード画像（`opengraph-image`）のキャッシュのキーから、クエリ文字列を外すことはできません。クエリ文字列が付いたカード画像の URL は、付いていない URL へ 308 で転送します（Next.js の middleware）。
- Amplify は SSR の応答の `Cache-Control` を尊重します。キャッシュの決まりは [フロントエンドの開発規約](../03_開発規約/フロントエンド.md#キャッシュ-1) にあります。

## 踏み台

- 公開用サブネットの EC2 で、DB に手元から入るためだけに使います。
- セキュリティグループの受信ルールは 0 件、SSH の鍵は作りません。
- 手元からは SSM Session Manager のポートフォワーディングで RDS につなぎます。[^aws-bastion]
- 使わないときは停止しておきます。
- [ADR-0008](../12_ADR/0008-踏み台を公開サブネットに置きSSMだけでつなぐ.md)

## 非同期処理

- SQS を使います。[^aws-job-queue]
- メッセージは、ECS Fargate のワーカーサービスが処理します。ワーカーは API と同じ Go のモジュールの別のエントリポイント（`cmd/worker/main.go`）です（[ディレクトリ構成](../03_開発規約/バックエンド.md#ディレクトリ構成)）。
- 各キューに DLQ を付け、3 回失敗したら退避します。[^async-dlq][^async-retry]
- キューは、写真のイベント用・仕事用・書き出し用・メールの結果用の 4 本です（一覧は [バッチ設計書：キュー](../10_バッチ設計書/README.md#キュー)）。書き出し（JOB02・JOB03）は仕事用から分け、見えない時間（visibility timeout）を 900 秒にします。理由：書き出しは最大 30 件の記録から PDF や画像を作るので 60 秒を超えうるが、ほかの仕事の再試行の速さは変えたくないため。
- SQS に入れる仕事の例：
  - 一覧用の小さい画像と表示用の画像を作ることと、位置情報を消すこと（B-07）
  - ストーリーズ用の画像を作ること（E-04）
  - 多くの人に配る通知（展示を公開したときのフォロワーへの通知など。E-03）。1 人に宛てる通知は SQS を通さず、書き込みと同じトランザクションで作ります（[ADR-0012](../12_ADR/0012-1人宛ての通知は同じトランザクションで多数宛てはワーカーで作る.md)）
  - メールの送信
- 二重処理の防止には Redis を使います（[ADR-0006](../12_ADR/0006-Redisを二重処理の手前の守りとレート制限に使う.md)）。
- キューの名前に環境の名前は付けません。理由：アカウントが別なので、名前に環境を入れなくても取り違えないためです（環境の取り違えは、アカウントの切り替えで防ぎます）。
- DLQ のメッセージは、SQS のコンソールの「DLQ redrive」（API は `StartMessageMoveTask`。戻したメッセージは新しいメッセージ ID になる）で元のキューへ戻します。手順は運用の手順書に書きます。[出典](https://docs.aws.amazon.com/AWSSimpleQueueService/latest/SQSDeveloperGuide/sqs-configure-dead-letter-queue-redrive.html)

## 定期処理

- 時刻は [機能一覧](../04_ユーザーストーリー/機能一覧.md) の I 章が正本です。
- EventBridge Scheduler が日本時間（Asia/Tokyo）で起動し、AWS Batch（Fargate）が実行します。[^aws-batch-compute]
- AWS Batch を選んだのは、ジョブの実行の履歴が残り、失敗したジョブをあとから再実行でき、処理する期間を引数で渡せるためです。EventBridge Scheduler から ECS のタスクを直接起動する案は、再実行の手順と実行の履歴を自分で作る必要があるため採りませんでした。
- I-09・I-11 も、ほかの定期処理と同じくバッチで動かします。週末便のように利用者へ送るものは、バッチが送り先を選んで SQS に入れ、ワーカーが送ります。
- AWS Batch のジョブ定義は 1 つで、どの BAT を動かすかはジョブの引数で切り替えます。自動の再試行は 1 回、実行時間の上限は 1 時間です。
  - ジョブを分けるのは、1 つの失敗がほかの処理を巻き込まないようにするため、ジョブ定義を 1 つにするのは、ジョブ定義の管理を 1 つで済ませるためです。毎日 3:00 の 4 つ（BAT04・05・07・09）を同時に動かしても、1 回の実行で消す件数に上限があるので、DB への負荷は問題になりません。
- 基準の時刻は引数 `--at` で渡します。EventBridge Scheduler が予定時刻（`<aws.scheduler.scheduled-time>`）を渡し、省略したときは起動した時刻を分の単位で切り捨てて使います。`--at` は時差付きの RFC 3339 で渡し、バッチが日本時間に直してから日・週・月を出します。理由：予定時刻が UTC の形で届いても、日付がずれないようにするため（AWS の文書は UTC の例を示すだけで、形を決めていません。[Scheduler のコンテキスト属性](https://docs.aws.amazon.com/scheduler/latest/UserGuide/managing-schedule-context-attributes.html)）。
- EventBridge Scheduler の各スケジュールには、配信不能キュー（SQS）を付けます。理由：Batch にジョブを入れられなかったときは、ジョブ自体ができず、Batch のジョブの失敗のアラームなどほかのアラームが鳴らないため、失敗をキューに残し、監視で知るため（[監視](#監視)）。
- 同じ期間をもう一度処理しても、通知やページが二重にできません（機能一覧の決まり）。[^batch-idempotency]

## 写真

### 保存とアップロード

- 写真は S3 に置きます。バケットは、元の写真のバケットと、配信用のバケットの 2 つです。CloudFront には配信用のバケットだけを読ませ、元の写真のバケットを読む権限は与えません。
- 2 つのバケットとも、パブリックアクセスのブロックを有効にします（[ADR-0009](../12_ADR/0009-写真はGinが発行するCloudFrontの署名付きURLでだけ見せる.md)）。
- 署名付き URL（署名付き POST を含む）を発行するのは Gin だけです。経路は「ブラウザ → Server Action → `lib/api` → Gin」で、Next.js は S3 や CloudFront に署名する権限も鍵も持ちません（[ADR-0004](../12_ADR/0004-ブラウザはNextjsとだけ話しGinを呼ばない.md)・[ADR-0010](../12_ADR/0010-写真はブラウザからS3へ署名付きPOSTで直接送る.md)）。
- アップロードは、ブラウザから S3 へ直接、Gin が発行する署名付き POST で行います。条件は、大きさの範囲（`content-length-range`。上限は 1 枚 10 MB = 10,485,760 バイト）と Content-Type（JPEG・PNG）で、UIS11・UIS20 と同じです。大きさの範囲は S3 自身が守ります。
- 置き場所の名前に入れる ID は公開 ID（`public_id`）です（[ADR-0018](../12_ADR/0018-APIで外に出すIDはUUIDv4のpublic_idにする.md)）。写真の行は発行の時点で作るので、写真の公開 ID もそのときに決まります。名前は Gin が写真 1 枚ずつ決めます。

| 置くもの | バケット | 名前 |
| --- | --- | --- |
| 元の写真 | 元の写真のバケット | `{利用者の public_id}/{写真の public_id}` |
| 一覧用の小さい画像 | 配信用のバケット | `photos/{利用者の public_id}/{写真の public_id}/thumbnail` |
| 表示用の画像 | 配信用のバケット | `photos/{利用者の public_id}/{写真の public_id}/display` |
| ストーリーズ用の画像・PDF | 配信用のバケット | `exports/{利用者の public_id}/` の下 |

- バケットの名前は `oshi-no-yorimichi-{環境}-{役割}` です。環境は `dev`・`prod`、役割は `photo-originals`（元の写真）・`photo-delivery`（配信用）です（例：`oshi-no-yorimichi-dev-photo-originals`・`oshi-no-yorimichi-prod-photo-delivery`）。Gin とワーカーは、名前を環境変数で受け取ります。
  - 理由：バケットの名前は全世界の AWS で一意で、本番と開発で同じ名前を使えないので、名前から環境が分かるようにし、アップロードの URL に入るバケットの名前に、アカウント ID を入れないため。ほかの人が先に同じ名前を取っていたときは、apply が失敗して気づけます。
  - Terraform の state を置くバケット（役割は `tfstate`。例：`oshi-no-yorimichi-dev-tfstate`）と、問い合わせのメールを置くバケット（役割は `support-mail`。本番だけ。例：`oshi-no-yorimichi-prod-support-mail`）も、同じ付け方です。理由：名前から環境と役割が分かるという写真のバケットと同じ理由が当てはまり、付け方を 1 つにできるため。
- 写真の API の詳細（発行の要求と応答、エラー）は [写真の API](../07_API設計書/API18/README.md) にあります。
- 発行は、選んだ枚数（最大 10 枚）をまとめて 1 回で頼みます。ブラウザは写真の一覧（種類と大きさ）を送り、写真ごとの署名付き POST（1 枚につき 1 つ）をまとめて受け取ります。
- 署名付き POST の有効期限は 15 分です。期限切れで失敗した写真は、画面がその写真のぶんだけ発行を頼み直します。
- アップロードの発行は、1 人の利用者につき 10 分で 100 枚までです（[Redis](#redis) のレート制限）。表示用の URL には専用の制限を付けません。

### アップロードと加工

1. Gin は、署名付き POST を発行する時点で、写真の行を「アップロード中」で DB に作り、写真の ID を返します。ブラウザは、その ID を下書きや記録に付けます。
2. アップロードが「終わった」と知らせる API は作りません。S3 のイベントで SQS に知らせます。
3. ワーカーが、中身が画像かを確かめ、位置情報などを消し、一覧用の小さい画像と表示用の画像（形式は JPEG）を作ります。作り終えたら行を「使用可」に変えます。SNS のカード画像もこの表示用の JPEG を使います（[フロントエンドの開発規約](../03_開発規約/フロントエンド.md#フォントと絵文字と写真)）。目標は、アップロードしてから終わるまで、95% の写真が 30 秒以内です。
4. 加工に失敗した写真は「失敗」にします。最後の試行（SQS の受け取り回数が DLQ に移る上限に達したとき）でも失敗したら、ワーカーが「失敗」にします。写真の状態は「アップロード中」「使用可」「失敗」の 3 つです（[データモデル](../08_データモデル/README.md#写真)）。
5. 使われなかった写真は、毎晩の整理（I-04）が消します。条件は、「付け先がない（`t_photo.target_id` が NULL か、`target_type` に応じた表（記録・グッズ・プロフィール）に `target_id` の行がない）」かつ「作ってから 7 日たった」です。7 日は写真の行を作った時刻から数えます。消すのは、元の写真と、一覧用の小さい画像と表示用の画像です（[データモデル](../08_データモデル/README.md#写真)）。

アップロード中の写真は、Gin が URL なしで「準備中」と返し、画面は枠だけを出します（本人にも、ほかの人にも同じ）。記録は止めません。加工に失敗した写真は、ほかの人への応答に入れません。本人には「保存できませんでした」の枠を見せ、編集の画面で外せるようにします。

### プロフィールのアイコン

- 写真と同じ仕組みです。発行は `POST /photos` で、付け先の種類（`target_type`）を `icon`（アイコン）にします。ワーカーが加工し位置情報を消し、表示は CloudFront の署名付き URL です。
- アイコンの写真は、`t_photo` の `target_type` = `icon`・`target_id` = `m_user_profile.id` で持ちます（[データモデル](../08_データモデル/README.md#m_user_profile)）。
- 形式と大きさの上限は記録の写真と同じ（JPEG・PNG、1 枚 10 MB まで）で、表示には一覧用の小さい画像（thumbnail）を使います。
- 切り抜きの操作は作らず、表示で中央を丸く切り取ります（`object-fit: cover` と丸い枠）。
- 設定・解除は `PUT /profile` です（[プロフィールの API](../07_API設計書/API17/README.md)）。

### 表示

- 表示は、すべて CloudFront の署名付き URL で行います。CloudFront が配るのは配信用のバケットだけで、Gin が見る権限を確かめてから発行します。手元の開発環境だけ、CloudFront がないので S3 の署名付き GET の URL にします（[環境構築：AWS のサービス](../02_環境構築/README.md#aws-のサービス)）。
- 表示用の URL は、記録・グッズ・展示などを返す応答の中に Gin が入れて返します。URL を発行するだけの API は作りません。
- 発行するのは、ワーカーが作った加工後の画像の URL だけです。元の写真の URL は本人にも発行せず、元の写真を読むのはワーカーだけです。
- 期限は 1 時間の区切りにそろえます（次の正時の 1 時間後。発行から 1〜2 時間有効）。記録を「自分だけ」に変えても、変える前にすでに表示された写真の URL は、期限が切れるまで最長 2 時間見られます。API が自分だけの記録を本人以外に返さないことは変わりません（[機能一覧](../04_ユーザーストーリー/機能一覧.md)に例外として書きます。[ADR-0009](../12_ADR/0009-写真はGinが発行するCloudFrontの署名付きURLでだけ見せる.md)）。
- CloudFront のキャッシュキーには、クエリ文字列を含めません。レスポンスヘッダーポリシーで `X-Robots-Tag: noindex` を付けます。
- 公開用の S3 は置きません（[ADR-0009](../12_ADR/0009-写真はGinが発行するCloudFrontの署名付きURLでだけ見せる.md)）。

### 鍵

- CloudFront の署名の鍵は RSA 2048、署名のハッシュは SHA-256 です。URL に `Hash-Algorithm=SHA256` を付けます。AWS の Go SDK（`aws-sdk-go-v2/feature/cloudfront/sign`）では `HashAlg` に `HashSHA256` を指定します（[ADR-0009](../12_ADR/0009-写真はGinが発行するCloudFrontの署名付きURLでだけ見せる.md)）。
- 秘密鍵は SSM Parameter Store の SecureString に置き、Gin が起動時に読みます（[秘密の値](#秘密の値)）。
- CloudFront 側はキーグループを使います。
- 鍵の入れ替えは、決まった周期では行わず、漏れた疑いがあるときに手で行います。理由：キーグループには公開鍵を 5 つまで入れられるので、古い鍵と新しい鍵を同時に有効にできるため。

### 書き出した画像と PDF

- ストーリーズ用の画像（E-04）と PDF は、配信用のバケットの `exports/{利用者の public_id}/` の下に置きます。非公開で、署名付き URL でだけ見せます。理由：「自分だけ」の記録の写真も使うので、署名なしで取れる場所には置かないため。
- Gin が、書き出しの状態を返す応答の中に署名付き URL を入れます。返す相手は依頼した本人だけで、期限は表示用の URL と同じ 1 時間の区切りです。
- 保存期間は作ってから 7 日で、S3 のライフサイクルで消します。
- 元の記録を削除したとき、退会を受け付けたときは、7 日を待たず、その記録を含むファイルを取り出せなくします（`t_export.revoked_at` に時刻を入れて API88 が署名付き URL を返さなくし、ファイルも消します）。退会を受け付けた時点で、`exports/{利用者の public_id}/` の下をまとめて消します。BAT05 は、残っていれば消します。記録を「自分だけ」に変えただけでは消しません。
- 「保存」を押したときは、Web Share API にファイルを渡せる（`navigator.canShare({ files })` が true）なら共有の画面を開き、使えないときはダウンロードさせます。
- SNS のカード画像（E-05）は、Next.js が開かれるたびに作り、S3 には置きません（[フロントエンドの開発規約](../03_開発規約/フロントエンド.md#sns-のカード画像)）。

## メール

- SES を使います。このサービスが送るメールは、本番も開発も SES から送ります。
- Cognito が送るメール（確認コード・パスワード再設定）は、本番は SES から送り、開発は Cognito 自身の送信（`COGNITO_DEFAULT`。1 日 50 通まで）です。開発の Cognito のメールは手元の Mailpit には届きません（[環境構築](../02_環境構築/README.md#メールと-slack-と-stripe)）。

| 環境 | 送信元のアドレス | MAIL FROM ドメイン（例） |
| --- | --- | --- |
| 本番 | `no-reply@oshi-no-yorimichi.com` | `mail.oshi-no-yorimichi.com` |
| 開発 | `no-reply@dev.oshi-no-yorimichi.com` | `mail.dev.oshi-no-yorimichi.com` |

- それぞれのドメインを SES で認証します（Easy DKIM、カスタムの MAIL FROM ドメイン）。DMARC は `p=none` から始めます。
- 本番は SES のサンドボックスの解除を申請し、開発はサンドボックスのままにします。
- バウンスと苦情は、SNS から SQS に流して受け、その相手への送信は止めます。通知の中身は [IFS02](../09_IF設計書/IFS02/README.md#ses-の通知の中身) にあります。SNS の購読には raw message delivery を有効にします。
- 送る権限は、SESv2 の `SendEmail` の IAM のアクション `ses:SendEmail` です。運営者のコマンド（`admin`）から問い合わせへ返信するときにも使います。
- 問い合わせの窓口は `support@oshi-no-yorimichi.com` です。個人データの開示などの請求もここで受けます。理由：個人データを預ける先を増やさず（受信箱への転送・外の転送サービス・Google Workspace を採らない）、運営者の個人のアドレスも出さないため。受け方は次のとおりです。
  - SES のメールの受信のルールで、このアドレス宛てのメールを S3 に置く（東京リージョンで使えます）。
  - 運営者は `admin` コマンドで、S3 の問い合わせを一覧・表示し、返信する。返信は SES で `support@oshi-no-yorimichi.com` から送り、元のメールの Message-ID を In-Reply-To に入れる。
- 問い合わせのメールは 1 年残し（通報の記録と同じ長さ）、S3 のライフサイクルで 1 年後に消します。置くバケットの名前は [写真の「保存とアップロード」](#保存とアップロード) の付け方です。

## Slack への知らせ

- 通報の知らせは、通報だけを流す専用のチャンネル（本番 `#oshi-reports`、開発 `#oshi-reports-dev`）に送ります。
- Slack の Incoming Webhook で、ワーカーから送ります。Gin は Slack を直接呼びません。Webhook の URL は SSM Parameter Store の SecureString に置きます（[秘密の値](#秘密の値)）。
- 運用の知らせは、別のチャンネル `#oshi-ops`（開発は `#oshi-ops-dev`）に送ります。対象は、API82 の自動更新の停止をやり直す JOB12 が最後の試行でも失敗したときと、Stripe の契約が DB に見つからないときです。後者は、Gin が仕事用のキューに JOB13「運用の知らせ」を入れ、ワーカーが送ります。本文は、通報も運用もテキストです。
- アラーム（[監視](#監視)）はメールで知らせ、Slack には流しません。
- [ADR-0019](../12_ADR/0019-運営者へのSlackの知らせはワーカーだけが送り個人データを載せない.md)

## トレース

- OpenTelemetry を使います。フロントエンドのトレースは取りません。Gin から SQS、ワーカーまでを 1 本のトレースでつなぎます。バッチはトレースの根になり、写真のイベントとメールの結果のキューでは新しいトレースを始めて、ID で結びます（[バッチ設計書：トレースのつなぎ方](../10_バッチ設計書/README.md#トレースのつなぎ方)）。
- ECS の各タスクに ADOT コレクターをサイドカーとして付け、X-Ray へ送ります。理由：アプリは localhost に送るだけで済み、コレクターのサービスを 1 つ増やさないため。
- AWS Batch のジョブ（Fargate を含む）にも、multi-container jobs（1〜10 個）で ADOT コレクターのサイドカーを付けます（[出典](https://docs.aws.amazon.com/batch/latest/userguide/multi-container-jobs.html)）。

## ログ

- アプリのログ（Gin・ワーカー・バッチ・Next.js）とアクセスログは、90 日残して自動で消します（CloudWatch Logs のロググループの retention）。
- ALB のアクセスログは出しません。理由：障害や不正なアクセスを 3 か月さかのぼって調べられる長さにとどめ、通信の記録は Gin のアクセスログで足りるため。

## 監視

- CloudWatch アラームで、ALB の 5xx[^wa-monitoring]、DLQ（書き出し用を含む、すべてのキューの DLQ）にメッセージが入ったこと[^async-dlq-monitoring]、Batch のジョブの失敗、EventBridge Scheduler がジョブを入れられなかったこと、SES の送信の評価を見ます。
- Scheduler の失敗は、Scheduler の配信不能キュー（[定期処理](#定期処理)）にメッセージが入ったことで見ます。理由は定期処理に書いたとおり、ジョブを入れられないと Batch のジョブ自体ができず、Batch のジョブの失敗のアラームも鳴らないためです。
- SES の評価は、バウンス率と苦情率で見ます。理由：評価が下がると、SES に送信を止められることがあるため。
- アラームは SNS を通して、メールで知らせます。アラームと予算の通知は、運営者のふだんの受信箱に送ります。
  - 受信箱のアドレスは SSM Parameter Store の `/oshi/ops/alert-email` に置き、Terraform が読みます（[秘密の値](#秘密の値)）。本番と開発の各アカウントに、人が値を入れます。理由：リポジトリは公開しているので、アドレスをコードに書かないため。SES や Lambda を通さないので、アラームがそれらの障害に左右されないため。
  - SNS のメールの購読は、届いた確認のメールのリンクを人が押すまで有効になりません。
- AWS Budgets で、予算の通知を出します。額は米ドルで、開発が 50 USD・本番が 100 USD です。通知は、実額が 80% と 100% に達したときと、月末の予測が 100% を超えたときの 3 つです。理由：ポートフォリオが主な目的で、使う量が少ないため。使いすぎにいちばん早く気づける額にします。見積もりがないので、常に動く部品だけで額を超えて、通知が毎月届くことがあります。

## 秘密の値

- DB のパスワードは、RDS に管理させ、Secrets Manager に置きます。
- ほかの値は SSM Parameter Store の SecureString に置きます。名前は `/oshi/<種類>/<名前>`（例：`/oshi/stripe/price-id`）で、環境の名前は付けません（理由：アカウントが別なので、取り違えないため）。環境変数の名前は `STRIPE_PRICE_ID` のような大文字の snake_case です。
- 置く値には、CloudFront の署名の秘密鍵、Slack の Webhook の URL、Next.js の Server Actions の暗号化キー（`NEXT_SERVER_ACTIONS_ENCRYPTION_KEY`。[フロントエンド](../03_開発規約/フロントエンド.md)）、アラームと予算の通知を送る受信箱のアドレス（`/oshi/ops/alert-email`。[監視](#監視)）があります。

## Terraform

- state は各アカウントの S3（バケットの名前は [写真の「保存とアップロード」](#保存とアップロード) の付け方）に置き、環境ごとに分けます。ロックは S3 の `use_lockfile` です。[^tf-state-storage][^tf-env-separation]

## CI/CD

- GitHub Actions は、OIDC で各アカウントのロールを受け取ります。アクセスキーは置きません。
- ブランチは git flow です。[^git-branch-strategy]
- 初期セットアップまでは `main` に直接入れ、そのあと `develop` と提出用の `release` を作ります。でき上がったら、`main` から `release` へプルリクエストでマージします（[ADR-0033](../12_ADR/0033-提出用のreleaseブランチを置きmainからPRでマージする.md)）。
- `develop` にマージしたら開発へ自動でデプロイし、`main` にマージしたら GitHub Environments の承認を挟んで本番へデプロイします。
- Go のコンテナイメージは 1 回だけビルドし、同じものを開発と本番の ECR に入れます。
- Amplify は、開発のアプリが `develop`、本番のアプリが `main` を見ます。
- DB のマイグレーションは、デプロイの前に、ECS の単発タスクで実行します。

[^aws-multi-account]: [AWS設計ガイドライン「マルチアカウントを利用した環境分離パターン」](https://future-architect.github.io/arch-guidelines/documents/forAWS/aws_guidelines.html#multi-account-patterns)
[^aws-bastion]: [AWS設計ガイドライン「踏み台サーバー」](https://future-architect.github.io/arch-guidelines/documents/forAWS/aws_guidelines.html#踏み台サーバー)
[^aws-job-queue]: [AWS設計ガイドライン「ジョブキュー選定」](https://future-architect.github.io/arch-guidelines/documents/forAWS/aws_guidelines.html#ジョブキュー選定)
[^async-dlq]: [非同期設計ガイドライン「DLQ」](https://future-architect.github.io/arch-guidelines/documents/forAsync/async_guidelines.html#dlq)
[^async-retry]: [非同期設計ガイドライン「リトライ」](https://future-architect.github.io/arch-guidelines/documents/forAsync/async_guidelines.html#リトライ)
[^aws-batch-compute]: [AWS設計ガイドライン「バッチコンピューティング選定」](https://future-architect.github.io/arch-guidelines/documents/forAWS/aws_guidelines.html#バッチコンピューティング選定)
[^batch-idempotency]: [バッチ設計ガイドライン「冪等性」](https://future-architect.github.io/arch-guidelines/documents/forBatch/batch_guidelines.html#冪等性)
[^wa-monitoring]: [Web API設計ガイドライン「監視と通知」](https://future-architect.github.io/arch-guidelines/documents/forWebAPI/web_api_guidelines.html#監視と通知)
[^async-dlq-monitoring]: [非同期設計ガイドライン「DLQ監視」](https://future-architect.github.io/arch-guidelines/documents/forAsync/async_guidelines.html#dlq監視)
[^tf-state-storage]: [Terraform設計ガイドライン「ステート保管方法」](https://future-architect.github.io/arch-guidelines/documents/forTerraform/terraform_guidelines.html#ステート保管方法)
[^tf-env-separation]: [Terraform設計ガイドライン「環境分離」](https://future-architect.github.io/arch-guidelines/documents/forTerraform/terraform_guidelines.html#環境分離)
[^git-branch-strategy]: [Gitブランチフローガイドライン「ブランチ戦略とデプロイメント環境」](https://future-architect.github.io/arch-guidelines/documents/forGitBranch/git_branch_standards.html#ブランチ戦略とデプロイメント環境)
