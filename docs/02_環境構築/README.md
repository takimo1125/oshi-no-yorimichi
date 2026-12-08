# 環境構築

手元で推しのよりみちを動かすための環境です。`backend/`・`frontend/`・`infrastructure/` の土台はまだないので、手順のコマンドは土台を作るときに足します。

## 手元に入れるもの

mise、Docker（docker compose を含む）、AWS CLI（開発環境の Cognito 用）、psqldef、Stripe CLI。Go・Node.js・pnpm・Terraform・oxlint・oxfmt は mise で入れる（[mise で入れる道具](#mise-で入れる道具)）。

## mise で入れる道具

リポジトリ直下の `mise.toml` で、Go・Node.js・pnpm・Terraform・oxlint・oxfmt の版を固定する。理由：道具の版を 1 つのファイルにまとめ、手元と GitHub Actions（`jdx/mise-action`）で同じ版を使うため。

初めて clone したら、リポジトリ直下で次を打つ。

```bash
mise trust
```

```bash
mise install
```

- 版は `mise.toml` にだけ書く。`.nvmrc`・`.terraform-version`・`package.json` の `packageManager`・`go.mod` の `toolchain` は作らない。
- `backend/go.mod` の `go` の行（言語の版）は、`mise.toml` の Go に合わせる。

## 手元で動かすもの

| もの | 動かし方 | 備考 |
| --- | --- | --- |
| PostgreSQL | docker compose | バージョンは [使うバージョン](#使うバージョン) |
| Redis | docker compose | 本番・開発は Redis 互換の Valkey（[インフラ設計：Redis](../11_インフラ設計/README.md#redis)）。用途は [ADR-0006](../12_ADR/0006-Redisを二重処理の手前の守りとレート制限に使う.md) |
| S3・SQS | docker compose の AWS Emulator | [AWS のサービス](#aws-のサービス) |
| 写真のイベントの見張り（手元だけ） | docker compose | AWS Emulator がイベント通知を届けないときだけ足す（[AWS のサービス](#aws-のサービス)） |
| Mailpit | docker compose（`axllent/mailpit`） | SMTP でメールを受け、ブラウザで見せる。SMTP 1025・Web 8025 |
| Stripe CLI | ホストで `stripe listen --forward-to` | Webhook を手元の Gin に転送する（[メールと Slack と Stripe](#メールと-slack-と-stripe)） |
| Gin（`cmd/api`） | docker compose | ポートは仮で 8080（[内部 URL](../07_API設計書/README.md#内部-url)） |
| ワーカー（`cmd/worker`） | docker compose | SQS のメッセージを AWS Emulator から受ける |
| バッチ（`cmd/batch`） | 必要なときに手で動かす | 決まった時刻には動かさない。処理は引数で選ぶ |
| Next.js | ホストで `pnpm dev`（https。[手元で https を使う](#手元で-https-を使う)）、または docker compose | 環境変数は下の表 |
| Cognito | 手で動かすときは手元用の利用者プール、Playwright では AWS Emulator | [AWS のサービス](#aws-のサービス) |

| 環境変数 | 値 |
| --- | --- |
| `API_INTERNAL_URL` | ホストの Next.js は `http://localhost:8080`、compose の中は `http://api:8080`。AWS は `https://api.oshi-no-yorimichi.com`（本番）・`https://api.dev.oshi-no-yorimichi.com`（開発）（[内部 URL](../07_API設計書/README.md#内部-url)） |
| `SITE_INDEXABLE` | 本番のアプリだけ `true`。手元では未設定にし、全ページを `noindex` にする（[検索エンジン](../03_開発規約/フロントエンド.md#検索エンジン)） |
| `MAIL_TRANSPORT` | `smtp`（手元）か `ses`（AWS）（[バックエンド：ディレクトリ構成](../03_開発規約/バックエンド.md#internal)） |
| `SMTP_HOST`・`SMTP_PORT` | 手元で Mailpit に送る |

## AWS のサービス

S3・SQS は [AWS Emulator](https://docs.aws.amazon.com/emulator) を docker compose で動かし、Go の AWS SDK のエンドポイントを環境変数で向ける。理由：AWS アカウントもお金も要らず、コードを本番と変えずに済むため。AWS Emulator が 501（`NotImplemented`）を返す操作だけ、開発環境の AWS を使う（[忠実度の報告](https://docs.aws.amazon.com/emulator/latest/userguide/fidelity.html)）。

### Cognito

- **手で動かすとき**：本物を使う。開発環境の AWS アカウントに、手元用の利用者プールを Terraform で別に作る（[インフラ設計：Cognito](../11_インフラ設計/README.md#cognito)）。理由：ログイン方法の結び付けの 3 つの前提（[ADR-0003](../12_ADR/0003-ログイン方法の結び付けをCognitoの中でGinが行う.md)）を本物で確かめ、開発環境の BAT07（登録が完了した行がない Cognito の利用者を 7 日後に消す）に手元の利用者を消されないため。送るメール（確認コード・パスワード再設定）は Mailpit に届かない。
- **Playwright（`pnpm test:e2e`。GitHub Actions も同じ）**：Gin の Cognito の宛先・アクセストークンの発行元・JWKS の URL を、環境変数で AWS Emulator の Cognito（cognito-idp）に向ける。理由：S3・SQS と同じコンテナで済み、Cognito の模造品の自作も、CI に AWS の資格情報を持たせることも要らないため。このサービスが使う操作と JWKS での検証は、AWS の評価で通っている（[aws-emulator-evaluation-suite](https://github.com/aws/aws-emulator-evaluation-suite)）。
  - 確認コード（6 桁）を読む手段が AWS Emulator の文書にないので、その手順は管理者の操作（`AdminConfirmSignUp` など）で飛ばす。確認コードを入れる画面（UIS04 の `signup_email_confirm`・UIS07）は Vitest で確かめる。
  - ロック（Cognito の失敗回数）と ID トークンには頼らない（[ADR-0016](../12_ADR/0016-パスワードはUSER_PASSWORD_AUTHで認証し失敗はGinがIPごとに数える.md)）。
  - Google でのログインと結び付けは試さず、人が本物の Google で確かめる。

### 写真

- **表示用の URL**：手元には CloudFront がないので、配信用のバケットの S3 の署名付き GET の URL にする。URL を発行する部品は interface にし、環境変数で CloudFront の実装（AWS）と S3 の実装（手元）を選ぶ（`MAIL_TRANSPORT` と同じ形）。理由：AWS アカウントを要らないままにし、AWS 側の作り（[ADR-0009](../12_ADR/0009-写真はGinが発行するCloudFrontの署名付きURLでだけ見せる.md)）を変えないため。CloudFront の期限の区切りとキャッシュは、手元では試せない。
- **加工（JOB01）**：手元でも、元の写真のバケットの S3 のイベント通知で `photo-events` に入れて起こす（S3 から SQS への通知は、AWS の評価で通っている。[aws-emulator-evaluation-suite](https://github.com/aws/aws-emulator-evaluation-suite)）。届かないと分かったら、手元だけの見張りのコンテナを docker compose に足し、増えたファイルのイベントを `photo-events` に入れる。ワーカーとアプリのコードは変えない。理由：人の手が要らず、Playwright でも通せるため。

## メールと Slack と Stripe

- メールは、手元は SMTP で Mailpit に、AWS は SES の API で送る。
- Slack は、手元では送らず、送る内容をログに出す。
- Stripe は、テストモードの鍵を使う。手元では、Stripe CLI の `stripe listen --forward-to` で Webhook を手元の Gin に届け、開発環境の Webhook の宛先とは分ける。理由：開発環境の Webhook が手元のデータと混ざらないようにするため。

## 手元で https を使う

Next.js を `next dev --experimental-https` で動かす。手元用の Cognito のアプリクライアントのコールバック URL に `https://localhost:3000/auth/google/callback` を登録する。

理由：手元でも Google ログインを試すため。Safari は http の localhost で `__Host-` の Cookie（Secure が必須）を受け付けず（[WebKit Bugzilla 232088](https://bugs.webkit.org/show_bug.cgi?id=232088)）、Cognito もコールバック URL に https を求める（http はループバックだけ。[AWS：App client settings](https://docs.aws.amazon.com/cognito/latest/developerguide/cognito-user-pools-app-idp-settings.html)）。

## DB の表

- 表の形は、1 つの SQL（`backend/internal/infrastructure/postgres/schema/`）に書き、psqldef で DB との差分を当てる。マイグレーションのファイルは積み上げない。
- sqlc は同じ SQL から Go のコードを作る。出力は `backend/internal/infrastructure/postgres/dbgen`（[バックエンド：ディレクトリ構成](../03_開発規約/バックエンド.md#ディレクトリ構成)）。
- 本番と開発では、デプロイの前に ECS の単発タスクで当てる（[インフラ設計](../11_インフラ設計/README.md)）。

## テストの実行

コンテナは `docker compose up -d` で立てる。`docker-compose.yml` の置き場所とコマンドが動くかは、土台を作るときに決め、確かめる。

| 対象 | 何を試すか | 打つ場所 | コマンド |
| --- | --- | --- | --- |
| バックエンド | ふつうのテスト | `backend/` | `go test ./...` |
| バックエンド | API のテスト（ビルドタグ `integration`）。先にコンテナを立てる | `backend/` | `go test -tags integration ./...` |
| フロントエンド | Vitest（部品と関数） | `frontend/` | `pnpm test` |
| フロントエンド | Playwright（主な流れ） | `frontend/` | `pnpm test:e2e` |
| フロントエンド | リント（oxlint） | `frontend/` | `oxlint` |
| フロントエンド | 整形の確認（oxfmt）。直すときは `oxfmt` | `frontend/` | `oxfmt --check` |
| API の型の生成 | `swagger.json`・`openapi.json`・`schema.d.ts` を作り直す。GitHub Actions も同じ | リポジトリ直下（`Makefile`。[API の約束](../07_API設計書/README.md)） | `make gen-api` |

テストの分け方は [バックエンド：テストと生成物の置き場所](../03_開発規約/バックエンド.md#テストと生成物の置き場所) と [フロントエンド：テスト](../03_開発規約/フロントエンド.md#テスト) にある。

## 使うバージョン

2026-12-09 時点の最新で固定した。GitHub Actions も同じファイルを読む。

| 道具 | バージョン | 固定する場所 |
| --- | --- | --- |
| Go | 1.27.4 | `mise.toml`（`backend/go.mod` の `go` も合わせる） |
| swag・sqlc などの Go の CLI | [API 仕様書と型の作り方](../07_API設計書/README.md#使うバージョン) | `backend/go.mod` の `tool` ディレクティブ |
| Node.js | 26.14.0（LTS） | `mise.toml` |
| pnpm | 12.26.0 | `mise.toml` |
| Terraform | 1.17.3 | `mise.toml` |
| oxlint | 1.97.0 | `mise.toml` |
| oxfmt | 0.82.0 | `mise.toml` |
| PostgreSQL | 18 | Terraform（RDS）と docker compose の両方 |
