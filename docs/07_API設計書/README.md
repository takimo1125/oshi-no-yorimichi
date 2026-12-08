# API 仕様書と型の作り方

API の仕様書は、Go のコードに書いた注釈から作ります（コードファースト）。作った仕様書から、フロントエンドの型と API クライアントも作ります。API の形をコードの外に手で書かないので、仕様書とコードがずれにくくなります。

判断の記録：[ADR-0001](../12_ADR/0001-API仕様書はswagv1で作りOpenAPI3に変換する.md)。Web フレームワークは Gin です。

## 全体の流れ

```mermaid
flowchart TD
    A["Go のハンドラー（注釈つき）"] -->|"swag init --requiredByDefault（swag v1.16.6）"| B["backend/api/swagger.json・swagger.yaml・docs.go（Swagger 2.0）"]
    B -->|"swagger2openapi（7.0.8）"| C["backend/api/openapi.json（OpenAPI 3.0）"]
    C -->|"openapi-typescript（7.13.0）"| D["frontend/src/lib/api/schema.d.ts（TypeScript の型）"]
    D -->|"openapi-fetch（0.17.0）"| E["frontend/src/lib/api/ の API クライアント"]
```

`docs.go` は、Swagger UI を配信するために Go のコードへ埋め込まれます。

## 使うバージョン

| 道具               | バージョン | 役割                                                 |
| ------------------ | ------- | ---------------------------------------------------- |
| Gin                | v1.12.0 | Web フレームワーク。swaggo の導入例が Gin を前提にしたものが多く、otelgin でトレースをつなぎやすいため選んだ                       |
| swaggo/swag        | v1.16.6 | 注釈から Swagger 2.0 を作る（正式版。v2 は使わない） |
| gin-swagger        | v1.6.1  | Swagger UI を Gin で配信する                         |
| swaggo/files       | v1.0.1  | Swagger UI の静的ファイル                            |
| swagger2openapi    | 7.0.8   | Swagger 2.0 を OpenAPI 3.0 に変換する                |
| openapi-typescript | 7.13.0  | OpenAPI から TypeScript の型を作る                   |
| openapi-fetch      | 0.17.0  | 型つきの fetch クライアント                          |

- openapi-fetch はバージョンを固定します。
- フロントエンドのパッケージマネージャーは pnpm です。
- openapi-react-query は初版では入れません。サーバー側での取得を基本にします。

## ファイルの置き場所

| ファイル                                                 | 置き場所                    |
| -------------------------------------------------------- | --------------------------- |
| swag の出力（`docs.go`・`swagger.json`・`swagger.yaml`） | `backend/api/`              |
| 変換後の `openapi.json`                                  | `backend/api/`              |
| フロントエンドの型 `schema.d.ts`                         | `frontend/src/lib/api/`     |
| openapi-fetch のクライアント                             | `frontend/src/lib/api/`     |
| 生成コマンド                                             | リポジトリ直下の `Makefile` |

## 生成コマンド

リポジトリ直下で `make gen-api` を実行します。次の 3 つを順に行います。GitHub Actions も同じコマンドを呼びます。

1. `swag init --requiredByDefault`：Go の注釈から `backend/api/` に Swagger 2.0 を作る。
2. `swagger2openapi`：`swagger.json` を `backend/api/openapi.json`（OpenAPI 3.0）に変換する。
3. `openapi-typescript`：`openapi.json` から `frontend/src/lib/api/schema.d.ts` を作る。

swag の CLI は、Go 1.24 以降の `go.mod` の `tool` ディレクティブで版を固定します（`go get -tool github.com/swaggo/swag/cmd/swag@v1.16.6`）。

## CI でのずれの検知

生成物（`swagger.json`・`openapi.json`・`schema.d.ts` など）は、すべてコミットします。CI では、`make gen-api` で生成し直し、`git diff --exit-code` で差分が出たら失敗にします。

## Swagger UI の公開範囲

Swagger UI は、gin-swagger と swaggo/files で配信します。出すのはローカルと開発環境だけです。本番では経路そのものを登録しません。環境変数で切り替えます。

## フロントエンドのクライアントの方針

- openapi-fetch のクライアントは 1 か所（`frontend/src/lib/api/`）で作り、各所はそれを使います。
- `createClient` でメディアタイプを `application/json` に絞りません（`application/problem+json` のエラーを `error` の型に入れるため）。
- フロントエンドのトレースは取りません。トレースは Gin（otelgin）から始まります。
- tsconfig は `noUncheckedIndexedAccess: true`、`moduleResolution: Bundler` にします。

swag v1 の制約と、swag v2 の見直しは [ADR-0001](../12_ADR/0001-API仕様書はswagv1で作りOpenAPI3に変換する.md) にあります。

## API の約束

API の約束は、フューチャー社の「[Web API設計ガイドライン](https://future-architect.github.io/arch-guidelines/documents/forWebAPI/web_api_guidelines.html)」に合わせています。合わせたところと、違うところの記録：[ADR-0013](../12_ADR/0013-WebAPIはフューチャーのガイドラインに合わせ一部を外す.md)。

### パスと版

- パスは kebab-case の複数形にします。大文字と `_` は使いません。
- 1 人に 1 つしかないものは、単数にします（`/profile`・`/billing`・`/withdrawal`・`/auth/session`）。理由：集まりではなく、ログイン中の人で 1 つに決まるため。
- 検索は、`/search` のような操作の名前の下に置かず、探すものの一覧に `q` を付けて読みます（`GET /tags?q=`・`GET /users?q=`）。理由：検索は、その集まりを絞って読む操作だから。
- ネストするのは、親子の結び付きが強いものだけです。親の下の一覧を返すものと、親を消すと一緒に消えるものがこれに当たります。ほかはフラットなパスにします。同じものを、ネストとフラットの両方では作りません。
- パスパラメータは、省略できる形にしません。「最新」を指すときは、`latest` をそのパスパラメータの値として受けます（例：`GET /weekly-galleries/latest`）。理由：Gin のルートにも OpenAPI のパスにも省略できるパスパラメータはなく、省けるようにすると、1 行の API が 2 本のルートに分かれるため。
- 本人だけが書き換えられるものも、1 件の更新・削除は読むときと同じ URI にします（例：`GET`・`PUT`・`DELETE /records/{record_id}`）。認可で本人かどうかを確かめ、本人のものでなければ 404 を返します（[ADR-0023](../12_ADR/0023-自分だけは404を返し一覧はSQLのWHEREで絞る.md)）。理由：1 つのリソースの URI を 1 つにし、読むときと書くときで呼び先を分けないため。
- URI に利用者（`/users/{user_name}`）を入れるのは、ほかの人のものも指せるときだけです。`/me` は、本人用の一覧だけに使います（[ADR-0030](../12_ADR/0030-APIのmeは本人用の一覧だけにし利用者は他人のものを指すときだけURIに入れる.md)）。
  - ほかの人のものも見られる一覧は、利用者の下に置きます（`GET /users/{user_name}/records`・`GET /users/{user_name}/exhibitions`）。
  - 本人しか使わないものは、ログイン中の人で決まる最上位のパスに置きます。下書き・通知・通知の設定・プロフィールの取得と保存・写真のアップロード・契約・退会・書き出し・規約への同意・通報済みかの確認・フォロー・ブロック・ミュート・月別ページがこれに当たります（例：`/drafts`・`/notifications`・`/blocks/{user_name}`）。記録・展示・グッズの作成（`POST /records`・`POST /exhibitions`・`POST /goods`）と自分のグッズの一覧（`GET /goods`）も、ここに置きます。
  - 本人用の一覧が、だれでも見られる一覧と同じパスになるときは、`/me` の下に置きます（`GET /me/records`・`GET /me/exhibitions`）。理由：自分だけのものを含む本人用の一覧と、だれでも見られる一覧（`GET /records`・`GET /exhibitions`）は、返すもの・返し方・並び順が違うため。`/me` なら、ログイン中の人のものだとパスの頭で読めるため。
  - 自分の状態とログイン方法は、`/auth` の下に置きます（`GET /auth/session`・`/auth/methods`）。理由：画面は、ここで自分のユーザー名を知るため。
  - 最上位のパスは、呼ぶ人によって中身が変わります。応答は `Cache-Control: no-store`（[状態コード・ヘッダー](#状態コードヘッダー)）なので、共有のキャッシュで他人のものと混ざりません。
- いいねは、記録・展示の下に置きます（`/records/{record_id}/likes`・`/exhibitions/{exhibition_id}/likes`）。`POST` はログイン中の人のいいねを 1 件付け、`DELETE` はその人のいいねだけを外します（ほかの人のいいねは消せません）。
  - 理由（ネスト）：自分がいいねしたものの一覧はなく、記録・展示を消すと一緒に消えるので、親の下にネストする決まりに当たるため。
  - 理由（複数形の `likes`）：記録・展示ごとのいいねの集まりに 1 件を足す・外すものとして扱い、パスは複数形にする決まりに合わせるため。
- ベースパスは `/api/v1` です。Gin の注釈の `@BasePath` に書きます。
- 版を上げて `/api/v2` にするのは、後方互換を壊す変更のときだけです。パスの変更、項目の削除・改名、振る舞いの変更がこれに当たります。項目を足すだけなら、版は上げません。版はメジャー版だけで、`/api/v1.1` のようなものは作りません。
- 古い版や API を廃止するときは、OpenAPI で `deprecated: true` にし、応答に `Deprecation` ヘッダーを付けます。
- ヘルスチェックは、版の外、`/api` の外（ホストの直下）に置きます。`GET /health` はプロセスが動いているかだけを確かめ、`GET /healthz` は依存先（DB・Redis）も含めて確かめます。アクセスログは出しません。ALB のヘルスチェックが見るのは `/health` だけです（[インフラ設計：API](../11_インフラ設計/README.md#api)）。理由：ALB のヘルスチェックに使うため。

### メソッド

| 操作 | メソッド |
| --- | --- |
| 参照 | GET |
| 作成 | POST（PUT では作らない） |
| 更新 | PUT（PATCH は使わない。使うときは JSON Merge Patch にする） |
| 削除 | DELETE |

- カスタムメソッドは、できるだけ使いません。メソッドとリソースで表せない操作だけ、パスの最後に動詞を 1 つ置き、POST で呼びます（例：`POST /auth/signups/email/confirm`）。動詞は camelCase にし、`:confirm` のような形や `?action=` は使いません。
- 読み返す GET がなく、行も作らない操作は、名詞のパスにしません。動詞にします（例：`POST /billing/checkout/confirm`）。名詞にするのは、操作のたびに行を作るものだけです（例：`POST /exports/{export_id}/retries`・`POST /legal-consents`）。理由：名詞の複数形は、1 件ずつ作られて読めるものと読まれ、実際の動き（既存の行を直すだけ）と合わないため。
- 変えられる値が 1 つで、戻す操作もない更新は、本文なしの PUT で受けます（例：通知を既読にする `PUT /notifications/{notification_id}`）。理由：送る値が決まっていて、本文を決めても毎回同じ値になるため。
- ログイン・ログアウト・トークンの更新は、リソースにせず、`POST /auth/login`・`POST /auth/logout`・`POST /auth/refresh` にします。理由：セッションは DB の表でも GET で読めるものでもなく、Cognito のトークンを Cookie に置いたものなので、作る・消すリソースにすると実体と合わないためです。
- GET 以外では、クエリパラメータを使いません。GET には、本文を付けません。

### 状態コード・ヘッダー

- 状態コードは、[状態コード](#状態コード) の表のとおりです。
- 要求・応答の `Content-Type` は `application/json` です（`charset` は付けません）。エラーは `application/problem+json` です。
- 応答には、`Cache-Control: no-store` を基本として付けます。
- セキュリティのヘッダーとして、`X-Content-Type-Options: nosniff`、`Content-Security-Policy: default-src 'none'`、`Strict-Transport-Security: max-age=63072000; includeSubDomains`（2 年）を付けます。
- Gin の全応答（`/health` を含む）に、`X-Robots-Tag: noindex` を付けます。Gin は Next.js を通らないので、Gin のミドルウェアで付けます（[ADR-0011](../12_ADR/0011-Ginはapiのホストの公開ALBに出しトークンとWAFで守る.md)）。
- 独自のヘッダーの名前は、`x-` で始め、kebab-case にします。
- 認証の情報は、ヘッダー（`Authorization`）に置きます。クエリや本文には置きません。

### 作成・更新の応答

- 作成（POST）と更新（PUT）は、作った・更新した後のリソースを、そのリソースを読む GET と同じ形で返します。状態コードは、作成が 201、更新が 200 です。
- GET と同じ形なので、区分値は 2 つの項目（`{項目}`・`{項目}_display_name`）で返ります。
- 同じリソースを読む GET がない作成（例：通報）は、201 で、本文は返しません。同じく GET がない更新（例：通知を既読にする）は、204 で、本文は返しません。
- 削除（DELETE）は、204 で、本文は返しません。

### 値の形

- 外に出す ID（公開 ID）は、UUID v4 の文字列です。項目の値は、DB の `public_id` です。内部の bigint の `id` は、要求・応答・パス・カーソルのどれにも出しません（[ADR-0018](../12_ADR/0018-APIで外に出すIDはUUIDv4のpublic_idにする.md)）。例：`3f6c2a9e-8b1d-4c57-9e2a-6d0b7f41a3c8`。
- 日時は ISO 8601（RFC 3339 の形。例：`2026-11-14T10:15:00+09:00`）の文字列です。UNIX 時刻は使いません。
- 値がない項目は省き、`null` を返しません（[必須と、値がない項目](#必須と値がない項目)）。
- 一覧は、オブジェクトで包み、`items` に入れます（[一覧の続きの読み込み](#一覧の続きの読み込み)）。

### 区分値

決まった選択肢の値（区分値）は、DB も API も、意味のある小文字の snake_case の文字列（例：`public`）で持ちます。定義は [区分値](../08_データモデル/区分値/README.md) にあります（[ADR-0032](../12_ADR/0032-区分値は意味のある文字列で持ちAPIは値と表示名を返す.md)）。

- 項目名：API の項目名は、DB の列名と同じにします（`{名前}_type`。状態は `status`。例：`visibility_type`・`goods_type`）。
- 応答：区分値の項目ごとに、2 つの項目を返します。`{項目名}` は値（例：`"public"`）、`{項目名}_display_name` は日本語の表示名（例：`"公開"`）です。
- 要求（本文もクエリも）：値だけを送ります。`_display_name` は受け付けません。
- 一覧：`GET /code-values`（[API92](./API92/README.md)）で、区分値の値と表示名の一覧を、ENUM の表の行の順で返します。値は Go の型つき定数から作り、入力の検証と同じ出どころです。
- 区分値でないもの：`content_type`（MIME）、`document_type`（規約・プライバシーポリシー）、Stripe の状態は、区分値にしません。エラーの `type`・`code` も区分値ではなく、文字列の enum です。
- DB に持たない、画面とサーバーの間だけの値も、区分値にしません。次の値は、文字列の enum として、各 API の仕様書に出します。決めた値以外は `invalid_format` にします。
  - API84 の `state`（展示プラスの契約の状態）
  - API28・API68 のクエリ `feed`（`new`・`following`）
  - API72 のクエリ `read_status`（`unread`・`read`）
  - API15 のパスの `{provider}`
  - API79 のクエリ `version`（`upcoming`）
  - API06 の応答の `result`

### ログ

- 400 番台の応答は INFO、500 番台の応答は ERROR で記録します。
- アクセスログに `Cookie` ヘッダーを出しません。Gin は Cookie を読みません（[認証とセッション](#認証とセッション)）。
- トレース（otelgin）の span の名前は、実際の URL ではなく、ルートの型（例：`/api/v1/records/:id`）にします。`/health` と `/healthz` はトレースしません。

### 必須と、値がない項目

- `swag init` に `--requiredByDefault` を付けます。項目は、既定で必須です。
- 値がないことがある項目だけ、Go の `json` タグに `omitempty` を付けて、JSON ではその項目を省きます。`null` は返しません。ポインターにするのは、ゼロ値（`0`・`false`・空の文字列）を値として返したい項目だけで、そのときも `omitempty` を付けます。理由：swag v1.16.6 は `omitempty` のある項目を必須から外す（`--requiredByDefault` でも）ので、仕様書でも任意の項目になり、生成される TypeScript の型が `?` 付き（ないときは `undefined`）になるため。`omitempty` のないポインターは、`nil` のとき `null` を返し、仕様書では必須のままになる
- `x-nullable` と `x-oneOf` は使いません。

### 選択肢のある値

- 区分値は、値を Go の型つき定数で定義し、仕様書に enum として出します（[区分値](#区分値)）。エラーの `type`・`code` は、文字列の Go の型つき定数で定義し、仕様書に enum として出します。swag v1 は、`type X string` と定数から、enum と `x-enum-varnames` を出します。
- openapi-typescript の `--enum` は使わず、ユニオン型のままにします。

### エラーの応答

エラーの応答は、[RFC 9457（Problem Details）](https://www.rfc-editor.org/rfc/rfc9457) に合わせた、共通の形です。`Content-Type` は `application/problem+json` です。

```json
{
  "type": "invalid_input",
  "title": "（開発者向け）",
  "errors": [
    { "code": "photo_too_large", "pointer": "#/photos/3/size", "detail": "（開発者向け）" },
    { "code": "photo_unavailable", "pointer": "#/photo_ids/2", "detail": "（開発者向け）" }
  ]
}
```

| 項目 | 意味 |
| --- | --- |
| `type` | 全体のエラーの種類。snake_case の文字列で、相対 URI として読める形にします。Go の型つき定数で定義し、仕様書に enum として出します |
| `title` | 開発者向けの短い説明。画面に出しません |
| `errors` | 個々のエラーの配列。1 件でも必ず配列にし、1 件以上入れます |
| `errors[].code` | 項目ごとのエラーの種類（enum。RFC 9457 の拡張項目） |
| `errors[].pointer` | エラーが結び付く項目。項目に結び付かないときは省きます |
| `errors[].detail` | 開発者向けの説明。必須です。画面に出しません |

- `status` の項目は入れません。状態コードは、HTTP のものを見ます。
- 全ハンドラーの `@Failure` に、このモデルを書きます。書かないと、openapi-fetch の `error` に型が付きません。
- `title` と `detail` には、切り分けの手がかりを書いてかまいませんが、トークンと個人情報は書きません。
- 画面の文言は、フロントエンドが `type` と `code` から作ります。
- 全体のエラーの種類を `type`、項目ごとの種類を `code` に入れるのは、これまでの `code` の enum の考え方をそのまま残せるためです。

#### 状態コード

| 状態コード | 使うとき |
| --- | --- |
| 200 | 取得・更新に成功した。0 件の一覧も 200。更新の応答は、更新後のリソース（[作成・更新の応答](#作成更新の応答)） |
| 201 | 作成に成功した。応答は、作ったリソース（GET と同じ形）。読む GET がないものは本文なし |
| 204 | 成功したが、返す本文がない（DELETE など） |
| 400 | 依頼の形が壊れている。JSON として読めない、項目の型が違う。`type` は `malformed_request` |
| 400（カーソル） | 一覧の続きを頼む `cursor` が壊れている。`type` は `invalid_cursor`（[一覧の続きの読み込み](#一覧の続きの読み込み)） |
| 422 | 形は正しいが、中身が決まりに合わない（文字数・枚数・大きさ・形式・使えない写真など）。項目ごとの誤りは `errors` で返し、`type` は `invalid_input` |
| 409 | 中身は正しいが、いまの状態とぶつかる。名前は [エラーの名前](#エラーの名前) |
| 401・403 | [認証とセッション](#認証とセッション) のとおり（[拒否したときの応答](#拒否したときの応答)）。展示プラスが要る操作は 403 `plus_required`（[エラーの名前](#エラーの名前)） |
| 404 | 見つからない。他人の「自分だけ」のものも 404（[フロントエンド](../03_開発規約/フロントエンド.md#エラーの表示)）。もう消したものの DELETE も 404 |
| 405 | 決めていないメソッド |
| 429 | レート制限を超えた（`rate_limited`）。`Retry-After` ヘッダーを付ける。ログインの失敗の数え方は [ログイン失敗の回数制限](#ログイン失敗の回数制限) |
| 503 | 利用者の操作の途中で、決済（Stripe）が答えない・失敗した。`type` は `payment_provider_unavailable`（[エラーの名前](#エラーの名前)） |
| 500 番台 | Gin の失敗 |

#### エラーの名前

409・403・422・503 と、認証・拒否で使う `type` と `code` の名前は、次のとおりです。どれも Go の型つき定数で定義し、仕様書に enum として出します。

| 状態コード | 名前 | 使うとき |
| --- | --- | --- |
| 409 | `exhibition_limit_reached` | 無料の展示の上限に達している |
| 409 | `already_subscribed` | 展示プラスをすでに契約中、または申し込みが確認中で同じ Checkout に進ませられないのに、申し込もうとした（API85） |
| 409 | `already_reported` | 同じ対象への 2 回目の通報 |
| 409 | `legal_version_outdated` | 同意しようとした規約の版が、もう現在の版でない（API80） |
| 409 | `export_target_deleted` | 書き出しの対象の展示が削除されたあとに再依頼した（API89） |
| 409 | `last_auth_method` | 使える最後のログイン方法を解除しようとした（API15） |
| 409 | `export_not_retryable` | 失敗していない書き出しを再依頼した（API89） |
| 403 | `plus_required` | 展示プラスが要る操作（PDF の書き出しなど） |
| 401 | `unauthenticated` | トークンがない・使えない（[拒否したときの応答](#拒否したときの応答)） |
| 401 | `invalid_credentials` | ログインで、メールアドレスかパスワードが違う（API07。[拒否したときの応答](#拒否したときの応答)） |
| 401 | `signup_ticket_expired` | Google での登録の途中のトークン（`__Host-signup_ticket`）が切れている・検証できない（API04・API93。[拒否したときの応答](#拒否したときの応答)） |
| 429 | `rate_limited` | レート制限を超えた。ログインの失敗・パスワード再設定の試行が多すぎる（API07・API10・API11。[ログイン失敗の回数制限](#ログイン失敗の回数制限)）ほか、メールでの登録の API01〜03 と、写真のアップロードの発行（API18。1 人が 10 分で 100 枚まで）でも返す |
| 403 | `email_not_confirmed` | 確認コードの確認が済んでいない利用者がログインした（API07） |
| 403 | `account_suspended` | 利用停止（[拒否したときの応答](#拒否したときの応答)） |
| 403 | `withdrawal_pending` | 退会中（[拒否したときの応答](#拒否したときの応答)） |
| 403 | `reconsent_required` | 規約の再同意待ち（[拒否したときの応答](#拒否したときの応答)） |
| 403 | `reauthentication_required` | 直近 10 分以内のログインが要る操作（[拒否したときの応答](#拒否したときの応答)） |
| 503 | `payment_provider_unavailable` | 利用者の操作の途中で、Stripe が答えない・失敗した（API85・API86・API90・API94・API95 など。Stripe を呼ぶ API は [IFS01](../09_IF設計書/IFS01/README.md)） |
| 422 | `required` | 必須の項目が空 |
| 422 | `too_long` | 文字数が上限を超えている |
| 422 | `too_many` | 件数・枚数が上限を超えている（写真の枚数も同じ。API18 の発行は `#/photos`、記録・下書き・グッズの保存は `#/photo_ids`） |
| 422 | `invalid_format` | 形式が合わない |
| 422 | `photo_unavailable` | 送られた写真 ID が使えない（本人の写真でない・付け先の種類が違う・ほかの付け先に付いている・失敗した写真） |
| 422 | `record_unavailable` | 展示に入れようとした記録が使えない（本人の記録でない・下書き・存在しない。API65・API66） |
| 422 | `goods_unavailable` | 記録・下書きのいっしょのグッズに、使えないグッズの ID が来た（本人のグッズでない・消した・存在しない。API21・API22・API25・API26） |
| 422 | `photo_too_large` | 写真 1 枚が 10 MB（10,485,760 バイト）を超えている（API18） |
| 422 | `photo_type_not_allowed` | 写真が JPEG・PNG 以外（API18） |
| 422 | `future_date` | 日付が、日本時間で今日より後 |
| 422 | `username_taken` | ユーザー名がすでに使われている |
| 422 | `code_mismatch` | 確認コードが合わない |
| 422 | `code_expired` | 確認コードの期限が切れている |
| 422 | `password_policy` | パスワードが条件に合わない |
| 422 | `self_target` | 自分自身へのブロック・ミュート・フォロー |

- 409・403 `plus_required`・503 `payment_provider_unavailable`、認証・拒否の 401・403・429 は、全体の `type` がその名前です。`errors` には、`pointer` のない 1 件を入れ、`code` は `type` と同じ値にします。認証・拒否の使い分けは [拒否したときの応答](#拒否したときの応答) にあります。
- 422 の名前は、`errors[].code` です。全体の `type` は `invalid_input` です。
- ブロック関係でできない操作（フォロー・コメント・いいね）は、相手が見えないのと同じ扱いで、404 を返します。

#### 項目ごとのエラー

- `pointer` は、要求の JSON の場所を、RFC 6901 の JSON Pointer の前に `#` を付けた形で書きます（例：`#/age`）。
- 配列の何番目かは、`/` でつないだ数字で書き、0 から数えます（例：`#/photo_ids/2`）。入れ子も `/` でつなぎます（例：`#/photos/3/size`）。
- フロントエンドの React Hook Form は、項目を `photo_ids.2` の形で持ちます。`lib/api` が 1 か所で、`#/photo_ids/2` をこの形に変換します。
- 項目に結び付くエラーは、全体の `type` を `invalid_input` にし、項目ごとの `code`（文字列の enum）を `errors` の各要素に入れます。
- 項目に結び付かないエラー（`rate_limited`・`unauthenticated` など）は、`errors` に 1 件だけ入れます。`pointer` は省き、`code` は `type` と同じ値にします。

```json
{
  "type": "rate_limited",
  "title": "（開発者向け）",
  "errors": [
    { "code": "rate_limited", "detail": "（開発者向け）" }
  ]
}
```

### JSON の項目名

- JSON の項目名は snake_case に統一します。要求・応答・エラーの `pointer` のすべてが対象です。Go では `json` タグで snake_case を指定します。
- フロントエンドでも変換しません。openapi-typescript の型、Zod のスキーマ、React Hook Form の項目名も、snake_case のまま使います。

### 一覧の続きの読み込み

ホーム・タグのページ・ユーザーのページ・みんなの展示・通知一覧など、続きを読む一覧の API は、次の形にそろえます。フロントエンド側の扱いは [フロントエンド](../03_開発規約/フロントエンド.md#一覧の続きの読み込み) にあります。

- 要求：`cursor` は任意です。ないときは、先頭から返します。
- 件数は 20 件で固定します。クライアントからは変えられません（`limit` のような項目は作りません）。検索（API37・API38）も同じです。
- 応答：`{ "items": [...], "next_cursor": "..." }` です。続きがないときは `next_cursor` を省きます。`null` は返しません。
- カーソルは、並びに使う値と公開 ID（`public_id`）を base64url にした文字列です。内部の ID（bigint）は含めません。続きを読むときは、公開 ID から内部の `id` を引いて、続きの位置を決めます（[データモデル：ホームの組み立て方](../08_データモデル/README.md#ホームの組み立て方) と同じ）。公開 ID のない一覧（タグ）は、並びに使う値だけを入れます。同じ時刻のタグはタグの名前の順にし、カーソルには時刻とタグの名前を入れます（タグの名前は一意です）。外からは中身を読まない文字列として扱い、クライアントは作りも解釈もしません。
- 次の一覧は、続きの読み込みにせず、全件を返します。`next_cursor` は返しません。
  - ブロックした人・ミュートした人の一覧（API46・API49。本人だけが増やせる）：ブロック・ミュートした時刻の新しい順。理由：ふつう数人から数十人に収まり、UIS52 が 2 つの一覧を 1 つの画面に並べるため。
  - 自分の展示の一覧（API64。本人だけが増やせる）：展示を作った時刻の新しい順。理由：展示は無料なら 1 つで、展示プラスでも 1 つずつ手で作るので数十件に収まり、UIS25 に続きを読む操作がないため。数百件になると応答は大きくなります。
  - 自分の記録の一覧（API24）：月ごとに全件を返す。理由：UIS16 が 1 か月分を受け取って画面の中で絞るため。
  - グッズに結び付いた記録（API32 の応答に含まれる一覧）：全件を返す。
- 同じ時刻の行があっても、順番が決まる並べ方にするので、続きの読み込みで抜けも重なりも出ません。
- 壊れたカーソル（base64url として読めない、中身の形が違う）は、400 と `invalid_cursor` を返します。`errors` には、`pointer` のない 1 件を入れ、`code` は `invalid_cursor` にします。

```json
{
  "items": [],
  "next_cursor": "OYBvTWpQrjc58u9EgvXJ4TjU6YvDIgEk2Y8ZQEWL"
}
```

### 一覧と詳細から除くもの

一覧・詳細・数を返す API（API28・36・38・40・41・52・54・56・59・68〜73 など）は、次のものを本人以外に返さず、数えません。各 API の README からは、ここへリンクします。

- ブロックした相手と、ブロックされた相手（両方向）。ミュートは、自分の一覧からだけ外します。
- 退会受付中・利用停止中・登録が途中（`registration_completed_at` が NULL）の人の、記録・展示・コメント・いいね。
- 運営者が非表示にした記録・展示・コメント（`hidden_at` があるもの）。本人には「運営が非表示にしました」の印を付けて返します。
- ブロックした人・ミュートした人の一覧（API46・API49）には、退会受付中・利用停止中・登録が途中の人を出しません。行は残るので、退会を取り消すと一覧に戻ります（理由：ほかの一覧と同じ除外にし、退会の受付直後からほかの人から見えなくする決まりに例外を作らないため）。
- 自分だけの記録・展示。本人のページ（API40・API41）でも返しません。自分だけのものは、本人用の一覧（`GET /me/records`・`GET /me/exhibitions`）と 1 件の取得（`GET /records/{record_id}` など）で見ます。
- 下書き（`status` = `draft`）。本人以外にはどの API でも返さず、詳細は 404 にします（理由：下書きは本人のための途中の状態で、公開範囲が入っていても公開扱いにしないため）。

### 文字数などの上限

Go の検証と Zod の両方に書きます。正本は、画面設計書の入力チェックです。フロントエンド側の扱いは [フロントエンド](../03_開発規約/フロントエンド.md) の「Zod と API の型の関係」にあります。

文字数は、Unicode の文字（コードポイント）で数えます。Go は `utf8.RuneCountInString`、Zod は `[...str].length` 相当で、そろえます。いくつかの文字を組み合わせた絵文字は、2 以上と数えます。

- 空白：前後の空白は、パスワード以外のすべての文字の入力（タグを含む）で削ります。削って空になったときは、必須の項目とタグは `required` にします。任意の項目は「入力なし」として保存し、エラーにはしません。パスワードは、空白を削りません。
- ユーザー名：長さ（3〜20 文字）と文字種（半角の英小文字・数字・`_`）の違反は、どちらも `invalid_format` にします。
- タグ：1 つ 30 文字までの長さは、表記をそろえた（NFKC の正規化の）あとの文字数で数えます。画面でも、同じ正規化をしてから数えます。
- メールアドレス：254 文字までです。超えたものは、`invalid_format` にします。メールアドレスを受ける API（API01・API07・API10 など）が対象です。
- 写真の大きさ：1 枚 10 MB は、10,485,760 バイト（10 × 1024 × 1024）です。S3 の `content-length-range` と、画面のチェックを、この値にそろえます。
- 区分値の定義にない値と、日付の形式の違反は、`invalid_format` にします。ただし、URL のパスの値の形の誤りは 400（`malformed_request`）、クエリと本文の値の形の誤りは 422（`invalid_input` の `invalid_format`）にします。パスの値は資源を指す部分で、項目ごとのエラー（`pointer`）で示しにくいためです。
- パスワード：8 文字以上で、英字と数字を両方含みます。条件に合わないときは `password_policy` です。

## 認証とセッション

登録・ログイン・ログアウトで Next.js・Gin・Cognito がどう動くかと、ログインしている状態（[セッション](../GLOSSARY.md)）をどう持つかの正本は、ここに置きます。エンドポイントごとの仕様は API01〜API15 にあります。画面ごとの動きと文言は [画面設計書](../06_画面設計書/README.md) が正本です。

判断の記録：

- [ADR-0002](../12_ADR/0002-CognitoのトークンをHttpOnlyCookieに入れGinが毎回検証する.md)：トークンの持ち方。トークン・Cookie・失効の補足
- [ADR-0003](../12_ADR/0003-ログイン方法の結び付けをCognitoの中でGinが行う.md)：パスワードと Google を同じ利用者にする方法。Google の結び付け・追加・解除
- [ADR-0004](../12_ADR/0004-ブラウザはNextjsとだけ話しGinを呼ばない.md)：この文書の経路の前提
- [ADR-0016](../12_ADR/0016-パスワードはUSER_PASSWORD_AUTHで認証し失敗はGinがIPごとに数える.md)：SRP を使わないこと、ログイン失敗の回数制限
- ADR-0016・[インフラ設計：Cognito](../11_インフラ設計/README.md#cognito)：利用者名・パスワードの条件・ログイン失敗の扱い

用語は [用語集](../GLOSSARY.md) に合わせます。メールアドレスとパスワード、または Google で入る手段を「ログイン方法」、1 つのブラウザでのログインしている状態を「セッション」と呼びます。

### 関係する画面

| 画面 | 認証まわりの役割 |
| --- | --- |
| [UIS03](../06_画面設計書/UIS03/README.md) | Google で登録する人が、ユーザー名・表示名・パスワードを入力して登録を完了する |
| [UIS04](../06_画面設計書/UIS04/README.md) | メールアドレスで登録する。確認コードを入力して登録を完了する |
| [UIS05](../06_画面設計書/UIS05/README.md) | ログイン。Google 認証後の共通分岐もここに書かれている |
| [UIS06](../06_画面設計書/UIS06/README.md) | パスワード再設定の確認コードを送る |
| [UIS07](../06_画面設計書/UIS07/README.md) | 確認コードで新しいパスワードを決める。全セッションを失効させる |
| [UIS51](../06_画面設計書/UIS51/README.md) | 退会中の人が使える唯一の画面 |
| [UIS53](../06_画面設計書/UIS53/README.md) | ログイン方法の追加・解除 |
| [UIM14](../06_画面設計書/UIM14/README.md) | ログイン方法を解除する前の確認 |

規約の再同意は [UIS08](../06_画面設計書/UIS08/README.md) です。全体の決まりは [ログインと再同意の確認](../06_画面設計書/README.md#ログインと再同意の確認) にあります。

### 全体の形

ブラウザが話す相手は Next.js（Amplify Hosting）だけです。Gin は、専用のホスト `api.oshi-no-yorimichi.com`（開発は `api.dev.oshi-no-yorimichi.com`）で受けます。入口は公開 ALB で、WAF を付けます。Gin は、リクエストごとに Cognito のアクセストークンを検証します。Stripe の Webhook は、Gin が Stripe の署名で確かめます。

```mermaid
flowchart TD
    Browser["ブラウザ"] --> Next["Next.js（Amplify Hosting。oshi-no-yorimichi.com）"]
    Next -->|"Authorization: Bearer（Cookie を読み書きするのは Next.js だけ）"| ALB["公開 ALB（WAF。api.oshi-no-yorimichi.com）"]
    Stripe["Stripe"] -->|"Webhook（/api/v1/...）"| ALB
    ALB --> Gin["Gin"]
    Gin --> Cognito["Cognito"]
```

| 役割 | 担当 |
| --- | --- |
| Cookie の読み書き | Next.js だけ（Server Action・Route Handler・middleware） |
| Gin の呼び出し | Next.js の `src/lib/api` だけ |
| トークンの検証、利用者の状態の確認 | Gin |
| 登録・ログイン・確認コード・パスワード再設定・ログアウト・Google の追加と解除で Cognito を呼ぶ | Gin |
| Cognito のアプリクライアントのクライアントシークレット | Gin だけが持つ |

- Gin は Cookie を読みません。アクセスログにも `Cookie` を出しません。`__Host-` の Cookie は `oshi-no-yorimichi.com` にしか送られず、`api.` には届きません。Gin が見るのは、`Authorization: Bearer <アクセストークン>` ヘッダーのトークンだけです。
- ブラウザからの Gin の呼び出しは作りません（Next.js に `app/api` を作らない、ブラウザ側のコードから Gin を呼ばない。oxlint で止めます）。CORS は設定しません。
- Cognito のログイン・登録の画面（マネージドログイン）は、利用者に出しません。登録・ログイン・パスワード再設定の画面は、自前の Next.js で作ります。Cognito のドメインは、Google でのログインのために、OAuth のエンドポイント（`/oauth2/authorize`・`/oauth2/idpresponse`・`/oauth2/token`）だけを使います。
- Cognito のアプリクライアントは、クライアントシークレット付きにします。ブラウザも Next.js も Cognito を直接呼びません。
- Gin の API のパスは `/api/v1/...` で始めます（[ADR-0011](../12_ADR/0011-Ginはapiのホストの公開ALBに出しトークンとWAFで守る.md)）。認証まわりは `/api/v1/auth/*` です。

### Next.js からの Gin の呼び方

| 場面 | 呼び方 |
| --- | --- |
| 画面の初期表示（Server Component） | `lib/api` が、Cookie のアクセストークンを `Authorization: Bearer` に載せて Gin を呼ぶ。`cache: "no-store"` にする |
| Client Component の読み込み（GET） | Route Handler（`/bff/...`）→ `lib/api` → Gin |
| 書き込み・ログイン・ログアウトなど | Server Action → `lib/api` → Gin |

- Cookie を読み書きするのは、Server Action・Route Handler・middleware だけです。
- ブラウザからの GET の窓口になる Route Handler は、`/bff/...` の下に置きます（`app/bff/.../route.ts`）。認証まわりの Route Handler（`/auth/google/start`・`/auth/google/callback`・`/auth/clear`）は、このパスのままです。理由：Gin の `/api` と名前で区別するためです。
- ログインしているかどうかの最終的な判定は Gin が行います。Next.js が見るのは、Cookie の有無です。
- Gin が拒否したときの応答は、`lib/api` の 1 か所で振り分けます（[拒否したときの応答](#拒否したときの応答)）。
- Gin の URL は、環境変数 `API_INTERNAL_URL` で持ちます（[内部 URL](#内部-url)）。

### ログインの流れ

#### メールアドレスとパスワード

1. ブラウザが、ログインの Server Action を呼ぶ。
2. Server Action が、`lib/api` で Gin のログイン API を呼ぶ。
3. Gin が Cognito の `InitiateAuth`（`USER_PASSWORD_AUTH`）を呼ぶ。SRP は使わない。
4. 成功したら、Gin が Cognito のトークンを JSON で Next.js に返す。
5. Server Action が、トークンを Cookie に書く（[Cookie](#cookie)）。

登録、確認コードの入力、パスワード再設定の Cognito の API も、Server Action → `lib/api` → Gin の順に呼びます。

Cognito の Username は、どの利用者もランダムな UUID です。ログインは、Cognito のメールアドレスの別名（alias）で行います。

パスワードの条件は、8 文字以上で、英字と数字を両方含むことです。Cognito のパスワードポリシーは「最小 8 文字・数字を含む」だけで、「英字を含む」は、画面（Zod）と Gin で確かめます。条件に合わないときは、422 `password_policy` を返します（[インフラ設計：Cognito](../11_インフラ設計/README.md#cognito)）。

#### Google

Google ログインは、Cognito の Google 連携（外部 ID プロバイダー）を使います。開始と戻り先は、Next.js の Route Handler です。

| 役割 | パス |
| --- | --- |
| 開始 | `GET /auth/google/start?from=<始めた画面>`（任意で `&return_to=<同じサイト内のパス>`） |
| 戻り先 | `GET /auth/google/callback` |

Cognito のアプリクライアントのコールバック URL には、`https://<ドメイン>/auth/google/callback` を登録します。開発の Cognito には、手元で試すための `https://localhost:3000/auth/google/callback` も登録します（[環境構築：手元で https を使う](../02_環境構築/README.md#手元で-https-を使う)）。

1. ブラウザが、`/auth/google/start` を開く。
2. Route Handler が、`lib/api` で Gin に認可 URL を作らせる。Gin は、`state` と PKCE（認可コードの横取りを防ぐ仕組み）の検証用の値を作って返す。
3. Route Handler が、`state`・PKCE の検証用の値・`return_to`・始めた画面（`from`）を検証用の Cookie `__Host-google_oauth` に入れる。
4. Route Handler が、Cognito の認可エンドポイント（`identity_provider=Google`）へリダイレクトする。
5. Cognito が Google へ移動させ、Google で認証する。
6. Google から Cognito に戻り、Cognito が `/auth/google/callback` へ移動させる。
7. Route Handler が、Cookie の `state` を確かめて、検証用の Cookie を消す。
8. Route Handler が、認可コードと PKCE の検証用の値を、`lib/api` で Gin に渡す。
9. Gin が、クライアントシークレットを使って Cognito で認可コードをトークンに交換する。応答の ID トークンはその場で読むだけで、保存しない。そのうえで、[ログイン方法の結び付け](#ログイン方法の結び付け) の振り分けを行い、結果を JSON で返す。
10. 通常のログインなら、Route Handler がトークンの Cookie を書く。結び付けをした直後なら、トークンは使わず、Google のログインを自動で 1 回やり直させる（[結び付けた直後のやり直し](#結び付けた直後のやり直し)）。

Google の認証後は、[UIS05 の共通分岐](../06_画面設計書/UIS05/README.md#google-認証後の共通分岐) に従います。

失敗したときは、Google での登録やログインを中断した場合も含めて、始めた画面に戻します。どの画面から始めたかは、開始のパラメータ `from` で Route Handler に渡し、検証用の Cookie `__Host-google_oauth` に持たせます。

| `from` の値 | 始めた画面 |
| --- | --- |
| `signup` | [UIS02](../06_画面設計書/UIS02/README.md)（新規登録） |
| `signup_email` | [UIS04](../06_画面設計書/UIS04/README.md)（メールアドレスでの登録の入力） |
| `login` | [UIS05](../06_画面設計書/UIS05/README.md)（ログイン） |
| `auth_methods` | [UIS53](../06_画面設計書/UIS53/README.md)（ログイン中に Google を追加する。この値のときが、追加の目的） |

`return_to` は、ログイン後に進む先で、`from` は、失敗したときに戻る先です。2 つは別のものです。`return_to` を同じサイト内のパスに限るのは、外部の URL へ誘導する踏み台にさせないためです。

| 始めた画面 | 戻り先 |
| --- | --- |
| [UIS02](../06_画面設計書/UIS02/README.md)・[UIS04](../06_画面設計書/UIS04/README.md) | 始めた画面。`google_error=1` を付ける |
| [UIS05](../06_画面設計書/UIS05/README.md) | UIS05。下のパラメータを付ける |
| [UIS53](../06_画面設計書/UIS53/README.md)（Google の追加） | UIS53（`auth_methods_error`。[ログイン中に Google を追加する](#ログイン中に-google-を追加する)） |

UIS05 へ戻すときのパラメータは、次のとおりです。

| パラメータ | どんなとき |
| --- | --- |
| `google_error=1` | 認証を中断した・失敗した |
| `google_not_linked=1` | Google が確認済みとしていないメールアドレスで、メールで登録済みの利用者がいる |
| `suspended=1` | 利用停止の利用者（[拒否したときの応答](#拒否したときの応答)） |

##### 結び付けた直後のやり直し

Gin が、Google で初めてログインした利用者をパスワードの利用者に結び付けたとき（[ログイン方法の結び付け](#ログイン方法の結び付け)）は、そのときのトークンを使いません。フェデレーションの利用者を消したので、そのトークンの `sub` は、もう使えません。Google のログインを、1 回だけ自動でやり直させます。

1. Gin が「結び付けた」ことを Route Handler に返す。
2. Route Handler が、検証用の Cookie を消す前に、同じ `from` と、やり直しの回数＋1 を入れた新しい検証用の Cookie を書く。
3. Route Handler が、開始の処理（`/auth/google/start` と同じ処理）をもう一度通す。
4. やり直しても、結び付けの直後のログインに失敗したら、通常の失敗（`google_error=1`）にする。

2 回目からのログインでは、パスワードの利用者の `sub` が返ります。

### ログイン失敗の回数制限

ログインの失敗は、Gin が Redis で数えます（[ADR-0016](../12_ADR/0016-パスワードはUSER_PASSWORD_AUTHで認証し失敗はGinがIPごとに数える.md)）。

#### Gin が数える制限

- 送り元の IP ごとに、ログインの失敗を数えます。15 分に 10 回の失敗までは通し、10 回を超えたら（11 回目から）、Gin は 429 `rate_limited`（`Retry-After` 付き）を返します。
- 画面は、この `type` のときだけ、[UIS05](../06_画面設計書/UIS05/README.md) の「ログインに続けて失敗したため…」を出します。
- IP で数えるので、そのメールアドレスが登録されているかどうかにかかわらず、同じように止まります。応答からは、利用者が存在するかどうかは分かりません。
- パスワード再設定の試行も、同じ `rate_limited` で数えます（[UIS07](../06_画面設計書/UIS07/README.md)）。
- 数えるのは Redis です（[ADR-0006](../12_ADR/0006-Redisを二重処理の手前の守りとレート制限に使う.md)）。Redis に届かないときは、制限せずに通します。

#### 利用者の IP の渡し方

- 利用者の IP は、Next.js が Gin にヘッダー `x-client-ip` で渡します。Gin は、Cognito にも `ContextData`（`UserContextData`）で渡します。
- Next.js は、利用者の IP を `cloudfront-viewer-address` ヘッダーから読みます。値は「IP:ポート」の形なので、IP の部分を `x-client-ip` に入れます。
- このヘッダーが Amplify で届かないときは、`x-forwarded-for` の末尾（CloudFront が足した値）を使います。

#### Cognito のロック

- Cognito は、同じ利用者が 5 回続けて失敗すると、1 秒から倍々で、最長およそ 15 分まで、その利用者のログインを止めます。設定では変えられません。このときのエラーのメッセージは `Password attempts exceeded` です。
- Gin は、このエラーを「メールアドレスかパスワードが違う」と同じ `type`（`invalid_credentials`）に読み替えます。理由：ロックを見せると、その利用者が存在すると分かるためです。

#### 利用者の存在を隠す設定

- Terraform で、利用者プールのアプリクライアントに `prevent_user_existence_errors = ENABLED` を明示します。
- パスワードの認証は、SRP を使わず、`USER_PASSWORD_AUTH`（Gin のログイン）と `ADMIN_USER_PASSWORD_AUTH` を使います。
- 置き場所は [インフラ設計：Cognito](../11_インフラ設計/README.md#cognito) にもあります。

### トークンと Cookie

Cognito が出すトークンを Cookie に入れ、Gin が毎回検証します。Gin 独自のセッション ID や JWT は発行しません。Cookie を書くのは Next.js です（[ADR-0002](../12_ADR/0002-CognitoのトークンをHttpOnlyCookieに入れGinが毎回検証する.md)）。

#### Cookie

| Cookie | 名前 | Path | 有効期限 |
| --- | --- | --- | --- |
| アクセストークン | `__Host-access_token` | `/` | トークンの有効期限と同じ（1 時間） |
| リフレッシュトークン | `__Host-refresh_token` | `/` | 30 日（ログインから） |
| Google ログインの検証用 | `__Host-google_oauth` | `/` | 10 分 |
| Google での登録の途中（フェデレーションの利用者のアクセストークン） | `__Host-signup_ticket` | `/` | 1 時間（登録を完了したら消す） |

- 全 Cookie に HttpOnly・Secure・SameSite=Lax を付けます。
- `__Host-` は、Secure・Path=`/`・Domain なしの Cookie にだけ付けられる接頭辞です。
- リフレッシュトークンの Path は絞らず、`__Secure-` の接頭辞も使いません。理由：Cookie は Next.js のサーバーにしか届かず、更新も middleware が行うので、絞る理由がないためです。
- 検証用の Cookie には、`state`・PKCE の検証用の値・`return_to`・始めた画面（`from`）・やり直しの回数を、まとめて 1 つの値として入れます。戻ってきたら消します。
- 登録の途中の Cookie には、Cognito が作ったフェデレーションの利用者のアクセストークンだけを入れます。ID トークンなど、Google の情報そのものは入れません（[Google での新規登録](#google-での新規登録)）。
- ID トークンは保存しません。Google の戻り先の処理で、Gin がその場で読むだけです。必要な `sub`（Cognito の利用者の ID）と `auth_time`（ログインした時刻）は、アクセストークンに入っています。
- 「ログイン中の印」の Cookie は作りません。middleware が、リフレッシュトークンの Cookie を直接見ます。

#### 有効期限

| 項目 | 期間 |
| --- | --- |
| アクセストークン | 1 時間（Cognito の初期値） |
| リフレッシュトークン | 30 日 |
| ログインを保つ期間 | ログインから 30 日 |

ログインを保つ期間は、使うたびに延ばしません。30 日たったら、もう一度ログインしてもらいます。

#### リフレッシュトークンのローテーション

リフレッシュトークンのローテーション（更新のたびに新しいトークンに取り替える機能）を有効にします。

- 古いトークンを使える猶予は、上限の 60 秒にします（`RetryGracePeriodSeconds` は 0〜60 秒）。
- 取り替えた新しいトークンの期限は、元のトークンの残りのままで、延びません。
- ローテーションを有効にすると、従来の `InitiateAuth` の `REFRESH_TOKEN_AUTH` は使えません。Gin は、更新に `GetTokensFromRefreshToken` API を使います。アプリクライアントの `ExplicitAuthFlows` からは、`ALLOW_REFRESH_TOKEN_AUTH` を外します。
- 更新のたびに新しいリフレッシュトークンが返ります。Next.js は、それを Cookie に書き直します。Cookie の期限は、元のまま延ばしません。

### Gin がリクエストごとにすること

ログインが必要な API では、次の順に確かめます。

1. `Authorization: Bearer` のアクセストークンの署名を、Cognito の公開鍵で検証する。有効期限・発行元・アプリクライアント・トークンの用途（`access`）も確かめる。
2. `sub` から、サービスの利用者を DB で引く。
3. 利用者の状態を DB で確かめる。確かめる順は、利用停止 → 退会中 → 規約の再同意待ち。
   - 利用停止：使わせない。
   - 退会中：[UIS51](../06_画面設計書/UIS51/README.md) 以外は使わせない。
   - 規約の再同意待ち：[UIS08](../06_画面設計書/UIS08/README.md) を済ませるまで、保護された画面・操作を使わせない。再同意に必要な本文の閲覧は妨げない（[ログインと再同意の確認](../06_画面設計書/README.md#ログインと再同意の確認)）。
4. 利用者の行にある「この時刻より前のログインは無効」の時刻と、アクセストークンの `auth_time` を比べる。`auth_time` が古ければ拒否する。

「直近 10 分以内のログイン」を求める操作は、アクセストークンの `auth_time` で判定します。対象は、Google の追加（[UIS53](../06_画面設計書/UIS53/README.md) の 2）と、すべてのログイン方法の解除（[UIM14](../06_画面設計書/UIM14/README.md)。Google もメールアドレスとパスワードも）です。メールアドレスとパスワードの追加は求めません（UIS53 の 5）。10 分より古ければ、先に [UIS05](../06_画面設計書/UIS05/README.md)（`login_required`）でログインし直してもらいます。

### 拒否したときの応答

Gin が拒否するときの本文は、[エラーの応答](#エラーの応答) の共通の形です。ここで挙げるエラーは、どれも項目に結び付かないので、[項目ごとのエラー](#項目ごとのエラー) の項目に結び付かないエラーと同じく、`errors` に 1 件だけ入れ、`pointer` は省き、`code` は `type` と同じ値にします。

| 状況 | ステータス | `type` | Next.js の動き |
| --- | --- | --- | --- |
| トークンがない・検証に失敗・`auth_time` が「無効」の時刻より古い・削除対象になった利用者 | 401 | `unauthenticated` | Cookie を消して（[Cookie の消し方](#cookie-の消し方)）未ログインとして扱う。ログインが必要な画面なら [UIS05](../06_画面設計書/UIS05/README.md) へ |
| ログインで、メールアドレスかパスワードが違う（API07。削除対象の利用者・Cognito のロック・パスワードを解除した利用者も同じ） | 401 | `invalid_credentials` | Cookie は消さず、ログインのフォームに「メールアドレスまたはパスワードが正しくありません。」を出す（[UIS05](../06_画面設計書/UIS05/README.md)） |
| Google での登録の途中のトークン（`__Host-signup_ticket`）が切れている・検証できない。ヘッダー `x-signup-ticket` の確かめに失敗したときは、すべてこれ（API04・API93） | 401 | `signup_ticket_expired` | ログインの Cookie は消さず、[UIS02](../06_画面設計書/UIS02/README.md)（新規登録）へ `google_error=1` で戻す |
| 利用停止 | 403 | `account_suspended` | Cookie を消して（[Cookie の消し方](#cookie-の消し方)）UIS05（`suspended=1`）へ |
| 退会中（[UIS51](../06_画面設計書/UIS51/README.md) で使う API 以外） | 403 | `withdrawal_pending` | UIS51 へ |
| 規約の再同意待ち | 403 | `reconsent_required` | [UIS08](../06_画面設計書/UIS08/README.md) へ（`return_to` 付き） |
| 直近 10 分以内のログインが要る操作 | 403 | `reauthentication_required` | UIS05（`login_required`）へ |

- 状態にかかわらず通す API は、次のとおりです。
  - 退会中：自分の状態の取得、退会の取り消し、ログアウト、更新。
  - 再同意待ち：自分の状態の取得、規約本文の取得、同意の記録、改定のお知らせの「確認しました」の記録（API81）、ログアウト、更新、未ログインでも見られる公開の読み取り。
- ログインが要る API は、どれも `unauthenticated`・`account_suspended`・`withdrawal_pending`・`reconsent_required` を返すことがあります（状態にかかわらず通す API は、その状態では返しません）。
- 判定の順は、利用停止 → 退会中 → 規約の再同意待ちです。退会中で、再同意も済んでいない人には、`withdrawal_pending` を返します（`reconsent_required` は返しません）。
- `unauthenticated` の 401 は「トークンがない・使えない」の意味に限り、利用者の状態による拒否には使いません。Cookie を消してログインへ戻すのは `unauthenticated` のときだけです。
- 振り分けは、`lib/api` の 1 か所で行います。
- 存在に関わる失敗（メールアドレスかパスワードが違う、削除対象の利用者、Cognito のロックなど）を `invalid_credentials` にまとめるのは、利用者の存在を明かさないためです。

#### Cookie の消し方

Server Component は Cookie を書けません。Server Component で 401（`unauthenticated`）や 403 の `account_suspended` を受けて Cookie を消す必要があるときは、Cookie を消すだけの Route Handler `GET /auth/clear?to=<同じサイト内のパス>` へリダイレクトします。

- この Route Handler が、アクセストークンとリフレッシュトークンの両方の Cookie を消してから、`to` のパス（[UIS05](../06_画面設計書/UIS05/README.md) など。`suspended=1` などのパラメータ付き）へリダイレクトします。`to` は、同じサイト内のパスだけ受け付けます。
- Server Action と Route Handler では、その場で Cookie を消します。
- `/auth/clear` は、別のサイトから開かせると利用者を強制的にログアウトさせられます。`to` を同じサイト内のパスに限るので害は小さく、受け入れます。
- 利用停止の人は、ログインできません。ログインの画面（UIS05）には「利用を停止しています」とだけ出します。停止の理由と問い合わせの方法は画面に出さず、運営者が登録のメールアドレスへ個別に手で知らせます。理由：利用規約 第 7 条の「可能な範囲で案内」に当たるため。停止を解いたら、公開範囲は止める前のままです。
- 利用停止の人がパスワードでログインすると、Cognito では無効化済みなので、Cognito のエラーが先に返ります。Gin は、Cognito が返すエラーを `account_suspended` に読み替えます。

### アクセストークンの更新

アクセストークンの期限が切れたら、リフレッシュトークンで更新します。更新は、Next.js の middleware が行います。

middleware は、すべてのリクエスト（画面・Route Handler・Server Action）の前に、次のことをします。

1. アクセストークンの Cookie を見る。あれば何もしない。
2. なければ（期限切れで消えていれば）、リフレッシュトークンの Cookie を見る。なければ未ログインとして扱う。
3. あれば、サーバー側で `lib/api` から Gin の更新 API を呼ぶ。Gin は Cognito の `GetTokensFromRefreshToken` を呼ぶ。
4. 新しいアクセストークンとリフレッシュトークンを Cookie に書く。その回の処理にも、新しいアクセストークンを使う。ブラウザの移動はしない。
   - その回の処理に新しいアクセストークンを使うには、middleware が `NextResponse.next({ request: { headers } })` で、Next.js に渡すリクエストの `cookie` ヘッダーを新しいトークンに書き換える。
   - ブラウザには、応答の `Set-Cookie` で新しい Cookie を返す。

更新できなければ（期限切れ・無効化済み・`RefreshTokenReuseException`）、アクセストークンとリフレッシュトークンの両方の Cookie を消して、未ログインとして扱います。ログインが必要な画面なら、`return_to` 付きで [UIS05](../06_画面設計書/UIS05/README.md) へ移動させます。`return_to` は、同じサイト内のパスだけ受け付けます。

ブラウザが 401 を受けて更新 API を呼び、操作をやり直す仕組みは作りません。

### CSRF 対策

次の 2 つで防ぎます。

- 書き込みは、Server Action だけで行う。例外は、Google の戻り先などの認証の Route Handler で、`state` と PKCE で守る。Next.js は Server Action で `Origin` ヘッダーと `Host` ヘッダー（`x-forwarded-host` があればそちら）を比べ、別のサイトからの呼び出しを断る。
- Cookie に SameSite=Lax を付ける。

Gin では `Origin` を確かめません。

### 失効とログアウト

| できごと | Cognito | サービスの DB |
| --- | --- | --- |
| パスワード再設定（[UIS07](../06_画面設計書/UIS07/README.md)） | 全サインアウトする（リフレッシュトークンを無効にする） | 「この時刻より前のログインは無効」の時刻を更新する |
| 利用停止 | 利用者を無効にする | 状態を停止にする |
| 退会の受付（[API82](./API82/README.md)） | 受け付けたブラウザのリフレッシュトークンを無効にする（1 つのブラウザのログアウトと同じ） | `withdrawal_requested_at` を入れ、状態で制限する（[UIS51](../06_画面設計書/UIS51/README.md)） |
| 1 つのブラウザのログアウト | リフレッシュトークンを無効にする（`RevokeToken`） | 何もしない |

- パスワード再設定をすると、全セッションが次のリクエストから使えなくなります。
- ログアウトでは、Server Action がリフレッシュトークンの Cookie を読み、Gin 経由で Cognito に無効化を頼みます。Gin は、クライアントシークレットを付けて `RevokeToken` を呼びます。そのあと、Cookie を消します。
- 無効化に失敗しても（Cognito がエラーを返した、トークンが期限切れ・無効化済みだった、Cookie がなかった）、Cookie は消して、ログアウトは成功にします。失敗は Gin がログに残します。理由：ログアウトを押した人が、ログアウトできないままにならないようにするため。
- ローテーションで取り替える前の古いリフレッシュトークンが、猶予（最大 60 秒）のあいだに一緒に無効になるかは、Cognito の文書に書かれていません。この 60 秒は受け入れます。理由：盗まれたアクセストークンが使える最大 1 時間（下）より短いため。
- 退会を受け付けたあと、そのブラウザは、ログアウトと同じにします。API82 が 201 を返したら、Server Action が、ログアウト（[API08](./API08/README.md)）と同じ手順でリフレッシュトークンを無効にして Cookie を消し、[UIS37](../06_画面設計書/UIS37/README.md) へ移ります。ほかのブラウザのセッションは残り、次の操作で 403 `withdrawal_pending` を受けて UIS51 に進みます。理由：既存のログアウトをそのまま使い回せるためです。
- ログアウトの前にアクセストークンが盗まれていた場合は、有効期限（最大 1 時間）まで使えます。止めたトークンの表（`origin_jti` の拒否リスト）は持ちません。
- Cognito の `/logout`（Cognito のドメインに付いたログインの Cookie を消す URL）は、ログアウトでも退会の受付でも通しません。
  - その Cookie が付くのは、ブラウザが Cognito のドメインを通る Google でのログインのときだけです。メールアドレスとパスワードのログインは、Gin が Cognito の API を呼ぶので、付きません。
  - 理由：Google でのログインは毎回 `identity_provider=Google` を付けて始めるので、Cognito は Google の画面へ移します（AWS の文書「Authorize endpoint」）。黙ってログインし直される元は、ブラウザに残った Google 自体のログインで、これは `/logout` を通しても消えません（AWS の文書「Logout endpoint」）。通すと、ログアウトのたびに Cognito のドメインを経由させ、環境ごとにサインアウト URL を登録する手間が増えます。
  - Cognito の Cookie が残っているときにも Google の画面へ移すことは、文書にはっきりとは書かれていません。実装のときに開発環境で確かめます。Google でログインしてからログアウトし、ブラウザで Google からもログアウトしたうえで、もう一度「Google でログイン」を押し、Google のログイン画面が出ることを見ます。出なければ、`/logout` を通すかを決め直します。
- Google でのログインの開始には、`prompt=select_account`（Google のアカウント選択の画面を毎回出す指定）を付けません。理由：選択の画面が出ても 1 回押せばログインできるので、守りにはならないため。

### ログイン方法の結び付け

パスワードの利用者（Cognito のネイティブユーザー）を土台にし、Google をそこに `AdminLinkProviderForUser` で結び付けます。どちらでログインしても、同じ `sub` になります。結び付けは Cognito の中で行い、その処理は Gin が Google の戻り先の処理の中で行います（[ADR-0003](../12_ADR/0003-ログイン方法の結び付けをCognitoの中でGinが行う.md)）。Lambda は使いません。

#### Gin の戻り先の処理での結び付け

Gin が、Google の戻り先の処理（Next.js の Route Handler から認可コードを受けて、トークンに交換する処理）の中で結び付けます。流れは次のとおりです。

1. Google で初めてログインすると、Cognito がフェデレーションの利用者（外部 ID プロバイダーの利用者。ユーザー名は `Google_<Google の sub>`）を作る。
2. Gin は、トークン交換の応答の ID トークンを、その場で読むだけにする。保存はしない。`identities` クレームか、ユーザー名から Google の `sub` を取る。`email` と `email_verified` も見る。
3. Gin は、Cognito の `ListUsers` で、同じメールアドレスのネイティブユーザー（パスワードの利用者。`UserStatus` が `EXTERNAL_PROVIDER` ではないもの）を探す。
4. [UIS05 の共通分岐](../06_画面設計書/UIS05/README.md#google-認証後の共通分岐) に従って、次のように振り分ける。

| 状況 | 動き |
| --- | --- |
| 同じメールアドレスのパスワードの利用者がいて、Google が `email_verified` を true としている | フェデレーションの利用者を `AdminDeleteUser` で消す。`AdminLinkProviderForUser` でパスワードの利用者に結び付ける。Google のログインを自動で 1 回やり直させる。2 回目からは、パスワードの利用者の `sub` が返る。結び付けたことを知らせるメールの依頼を、Gin が SQS に入れる |
| 同じメールアドレスのパスワードの利用者がいて、Google が確認済みとしていない | フェデレーションの利用者を消し、`google_not_linked=1` を付けて UIS05 に戻す |
| 同じメールアドレスの利用者がいない（Google での新規登録） | フェデレーションの利用者のアクセストークンを Cookie `__Host-signup_ticket` に入れて、[UIS03](../06_画面設計書/UIS03/README.md) へ進める。置き方と完了の流れは [Google での新規登録](#google-での新規登録) |
| 同じメールアドレスで、確認コード待ちのパスワードの利用者がいる | ここでは消さずに、新規登録と同じに進める（UIS03 へ）。確認コード待ちのメール登録は、UIS03 で「登録を完了する」を押した時点で取り消す（[Google での新規登録](#google-での新規登録)） |

- 結び付けるのは、Google が `email_verified` を true としたときだけです。
- `AdminLinkProviderForUser` では、`ProviderAttributeName` を `Cognito_Subject`、値を Google の `sub` にします。
- Cognito の属性の対応付けは、`email` と `email_verified` だけにします。
- 複数の Cognito の API 呼び出しは、途中で失敗しても、もう一度同じ処理を通せば正しい状態に戻る作り（冪等）にします。
- やり直しは 1 回だけです。回数は、Google ログインの検証用の Cookie に持ちます。
- Gin の実行ロール（ECS のタスクロール）には、`ListUsers`・`AdminDeleteUser`・`AdminCreateUser`・`AdminSetUserPassword`・`AdminLinkProviderForUser`・`AdminInitiateAuth` などの権限が要ります。
- 振り分けの決まりは `application/user/` のユースケースに置き、Cognito の操作は interface 越しに `infrastructure/cognito` を使います（[ADR-0005](../12_ADR/0005-バックエンドを4層のクリーンアーキテクチャで組む.md) の 4 層）。

##### 結び付けの方式の前提

この方式は、次の 3 点が成り立つことを前提にします。成り立たなければ、Pre sign-up の Lambda で結び付ける方式に戻します（[ADR-0003](../12_ADR/0003-ログイン方法の結び付けをCognitoの中でGinが行う.md)）。

1. 同じメールアドレスのパスワードの利用者とフェデレーションの利用者が、このユーザープールの設定で共存できる（メールアドレスの別名が移らず、`AliasExistsException` が出ない）。
2. 消して結び付けた直後のやり直しのログインが、すぐ通る（`invalid_grant` が続かない）。
3. やり直しで、Google の画面に同意画面やアカウント選択が出ない。

#### Google での新規登録

[UIS03](../06_画面設計書/UIS03/README.md) までは、Cognito にフェデレーションの利用者だけがいます。UIS03 で「登録を完了する」を押したら、Gin が次の順に行います。

1. 同じメールアドレスで確認コード待ちのメール登録があれば、取り消す。Cognito のパスワードの利用者と、`registration_completed_at` が NULL の `m_user` の行（と `m_user_profile`・`t_user_legal_consent` の行）を消す（外部キーが `ON DELETE CASCADE` ではないので、`t_user_legal_consent`・`m_user_profile` を先に、`m_user` を最後に消す。順は [BAT07](../10_バッチ設計書/BAT07/README.md#処理の流れ)と同じ）。Google から戻った時点では消さない。
2. フェデレーションの利用者を消す。
3. `AdminCreateUser` でパスワードの利用者を作る。招待メールは送らない。Google が確認済みなら、`email_verified` を true にする。
4. `AdminSetUserPassword`（Permanent）で、入力されたパスワードを設定する。
5. `AdminLinkProviderForUser` で、Google を結び付ける。
6. `AdminInitiateAuth`（`ADMIN_USER_PASSWORD_AUTH`）でトークンを取る。
7. `m_user` と `m_user_profile` の行を作る。

Google がメールアドレスを確認済みなら、7 の時点で `registration_completed_at` を入れます。確認済みとしていなければ、UIS03 のとおり確認コードを送り、入力が済んだら入れます。確認コードの検証には、`ConfirmSignUp` を使います。`ConfirmSignUp` が `AdminCreateUser` で作った利用者に通らなければ、属性の確認（`VerifyUserAttribute` 系）に切り替えます。

途中で失敗しても、もう一度同じ処理を通せば正しい状態に戻る作り（冪等）にします。

##### 完了までの Google の情報の置き方

ID トークンは保存しません。Cookie に入れるのは、Cognito が作ったフェデレーションの利用者のアクセストークンです。このトークンは Cognito が署名しているので、ブラウザで書き換えると検証に通らず、他人の Google アカウントを結び付けられません。

- Redis には置きません。理由：置き場所が増え、Redis が止まると Google での新規登録だけができなくなるため。
- 401 は `unauthenticated` と分けます。理由：`unauthenticated` は Cookie を消してログインへ戻すので、登録の途中の人を UIS05 へ戻してしまうため。

1. Google から戻ったとき、Gin は認可コードを交換して、フェデレーションの利用者（`Google_<Google の sub>`）のアクセストークンを受け取る。新規登録（同じメールアドレスのパスワードの利用者がいない）と判断したら、Gin はこのアクセストークンを Next.js に返す。
2. Next.js は、通常のログインの Cookie には入れず、HttpOnly の Cookie `__Host-signup_ticket`（Path=`/`、Secure、SameSite=Lax）に入れる。Cookie の有効期限は、アクセストークンの有効期限（1 時間）と同じにする。
3. UIS03 の表示（伏せたメールアドレス。[API93](./API93/README.md)）と「登録を完了する」（API04）では、Next.js がこのトークンを、専用のヘッダー `x-signup-ticket` で Gin に渡す（`Authorization` は使わない）。API93 と API04 だけがこれを確かめ、通常のログインの確かめ（Cognito のトークンの検証・利用者の状態の確かめ）は通さない。確かめに失敗したら、すべて 401 `signup_ticket_expired` を返す。Gin は、トークンの署名を Cognito の公開鍵で検証し、有効期限・発行元・アプリクライアント・用途（access）も確かめる。そのうえで、中の利用者名（`username` クレーム。`Google_<Google の sub>`）から Google の `sub` を取る。
4. メールアドレスと、Google が確認済みとしたかどうかは、Gin がその利用者名で Cognito の `AdminGetUser` を呼んで取る。
5. 登録を完了したら、Gin はフェデレーションの利用者を消し（上の手順の 2）、Next.js は `__Host-signup_ticket` を消す。フェデレーションの利用者が消えたあとは、Gin が `AdminGetUser` で利用者が残っていないことを見て断るので、同じトークンはもう使えない。

- トークンの期限（1 時間）が切れたあとに、[UIS03](../06_画面設計書/UIS03/README.md) を表示した場合（API93）も、「登録を完了する」を押した場合（API04）も、401 `signup_ticket_expired` を返します。画面は、この名前のとき、[UIS02](../06_画面設計書/UIS02/README.md)（新規登録）へ `google_error=1` で戻し、UIS02 の `google_error=1` の表示（「Google での登録を完了できませんでした…」）にします。新しい文言や画面は足しません。

Google で登録した人も UIS03 でパスワードを設定するので、[UIS06](../06_画面設計書/UIS06/README.md)・[UIS07](../06_画面設計書/UIS07/README.md) でパスワードを再設定できます。パスワードを解除した人も再設定できます。断るのは、ログインの API（API07）だけです。

#### Google での登録を途中でやめた人

Cognito の利用者はいますが、サービスの DB に利用者がいない状態です。

- 次に Google でログインしたら、もう一度 UIS03 を表示します。
- 同じメールアドレスでメール登録（[UIS04](../06_画面設計書/UIS04/README.md)）を始めたら、Gin がその途中の Cognito 利用者を消してから、メール登録を進めます。
- 逆に、確認コード待ちのメール登録がある人が Google で登録を始めたときは、UIS03 で「登録を完了する」を押した時点で取り消します（[UIS05 の共通分岐](../06_画面設計書/UIS05/README.md#google-認証後の共通分岐)の 5 行目）。
- Cognito の利用者を消すときは、その `sub` に結び付いた、`registration_completed_at` が NULL の `m_user` の行（と `m_user_profile`・`t_user_legal_consent` の行）も一緒に消します（子の `t_user_legal_consent`・`m_user_profile` を先に、`m_user` を最後に消します）。
- 登録しないまま 7 日たったら、定期処理が消します（[登録の途中](#登録の途中)）。

#### 結び付けたことを知らせるメール

Google を結び付けたら、登録したメールアドレスへ知らせます。同じメールアドレスで自動で結び付けたときも、設定のログイン方法（UIS53）から本人が追加したときも送ります。自動で結び付けたときに送る決まりは、UIS05 と [プライバシーポリシー](../13_規約原稿/privacy.md) にもあります。

- このお知らせは、通知の機能（F-01〜F-06）とは別物として扱い、通知の設定にかかわらず送ります。理由：乗っ取りに気付いてもらうため。
- Amazon SES で送ります。送る依頼（JOB09）は、結び付けた Gin が SQS の仕事用のキューに入れ、ワーカーが SES で送ります。`payload` には、メールの種類（結び付け）と、宛先の利用者の ID と、結び付けた日時（日本時間。[値の形](#値の形)と同じ書き方）を入れます。本文は入れず、ワーカーが種類ごとに DB から組み立てます（[バッチ設計書：メッセージの形](../10_バッチ設計書/README.md#メッセージの形)）。
- 送り元は `no-reply@oshi-no-yorimichi.com` です。開発は `no-reply@dev.oshi-no-yorimichi.com` です（[インフラ設計「メール」](../11_インフラ設計/README.md#メール)）。
- 件名は「Google でのログインを追加しました」です。
- 本文には、次を載せます。
  - Google でのログインを結び付けた日時（日本時間）。Gin が JOB09 を入れるときに `payload` に入れた日時を、ワーカーがそのまま使う。理由：結び付けた時刻はどの表にも残らず、バッチ設計書の決まり（`payload` には表の ID と仕事に要る種類・日付の値だけを入れる）に従って渡すため
  - 心当たりがなければ、パスワードを再設定し、設定のログイン方法（[UIS53](../06_画面設計書/UIS53/README.md)）から Google を外すよう案内する文と、そのページへのリンク
  - お問い合わせ先
  - 通知の設定にかかわらず送っている旨
- IP アドレスや端末の情報は載せません。理由：集めていないため。

#### 公式文書の制約

[Cognito の文書](https://docs.aws.amazon.com/cognito/latest/developerguide/cognito-user-pools-identity-federation-consolidate-users.html) に、次の制約があります。

- 結び付けられる側は、外部 ID プロバイダーの利用者でなければならない。
- サインイン済みの外部 ID プロバイダーの利用者を結び付けるには、先にその利用者を消す必要がある。

#### Google から受け取る項目

- Google 側は、`openid email` のスコープだけで、`sub`・`email`・`email_verified` を受け取れます。
- Cognito の `authorize_scopes` は `openid email` にします。`profile` を外すと動かないときは、`profile` を付けたままにします。その場合も、属性の対応付けで名前・写真は対応付けません。
- [プライバシーポリシー](../13_規約原稿/privacy.md) の Google の項目は、Cognito の属性の対応付け（`email` と `email_verified` だけ）から、表示名・プロフィール画像を保存しないと書いています。

#### ログイン中に Google を追加する

[UIS53](../06_画面設計書/UIS53/README.md) の「Google を追加する」で始めます。ログインしていない人の Google ログイン・登録とは、戻り先の処理（API06）の振り分けが違います。

- 追加するのは、直近 10 分以内にログインした人だけです（[Gin がリクエストごとにすること](#gin-がリクエストごとにすること)）。10 分より古ければ、先に UIS05（`login_required`）でログインし直してもらいます。
- 追加の目的は、検証用の Cookie `__Host-google_oauth` の `from=auth_methods` に持たせます。Gin は、この目的のときは、ログイン中の利用者に Google を結び付けます。
- すでにほかの利用者に結び付いている Google アカウントのときは、結び付けず、同じ失敗の表示にします。
- ほかの人の Google は統合しません。記録・展示・契約の統合も、結び付きの移し替えもしません。
- 戻り先は UIS53 です。成功したら表示し直し、失敗・中断したら `auth_methods_error`（「Google を追加できませんでした。もう一度お試しください。」）を出します。確認の途中や失敗では、連携済みとして扱いません。

#### ログイン方法の追加・解除

| 操作 | 動き |
| --- | --- |
| Google の解除（[UIM14](../06_画面設計書/UIM14/README.md) の `provider=google`） | Gin が Cognito の `AdminDisableProviderForUser` を呼ぶ |
| メールアドレスとパスワードの解除（`provider=email`） | 下の手順のとおり |
| メールアドレスとパスワードの追加（[UIS53](../06_画面設計書/UIS53/README.md) の「追加する」） | パスワード再設定の流れ（[UIS06](../06_画面設計書/UIS06/README.md) → [UIS07](../06_画面設計書/UIS07/README.md)、API10・API11）で行う。確認コードで、メールアドレスも確かめる。新しいパスワードを決めたとき、Gin が `password_login_disabled_at` を空にする |

メールアドレスとパスワードの解除は、次のように扱います。

1. Cognito のパスワードを、誰も知らないランダムな値に変える。
2. `m_user.password_login_disabled_at` に、解除した時刻を入れる。
3. Gin のログイン API は、この列を見て断る。表示は、登録していないメールアドレスと同じにする。

メールアドレスとパスワードを追加し直すときは、次の流れです。

1. [UIS53](../06_画面設計書/UIS53/README.md) の「追加する」から、[UIS06](../06_画面設計書/UIS06/README.md) へ進む（メールアドレスは入力済み）。
2. 確認コードを送り（API10）、[UIS07](../06_画面設計書/UIS07/README.md) で確認コードと新しいパスワードを入力する。確認コードが、メールアドレスを確かめることを兼ねる。
3. Gin は、Cognito で新しいパスワードを設定し（API11）、`password_login_disabled_at` を空にする。
4. 全セッションが失効するので、[UIS05](../06_画面設計書/UIS05/README.md) でログインし直す。

パスワード再設定の API（API10・API11）は、`password_login_disabled_at` が入っている利用者も断りません。断るのはログインの API（API07）だけです。

### 登録の途中

登録を始めてから完了するまでの間は、DB の `m_user` の行と、Cognito の利用者が、途中の状態で残ります。

| 登録の入口 | 途中の状態の作り方 | 完了したとき |
| --- | --- | --- |
| メール登録（[UIS04](../06_画面設計書/UIS04/README.md)） | 登録した時点で、Cognito の利用者と、`m_user` と `m_user_profile` の行（`m_user` の `registration_completed_at` が NULL）を作り、ユーザー名を押さえる | 確認コードの入力が済んだら、`registration_completed_at` を入れる |
| Google 登録（[UIS03](../06_画面設計書/UIS03/README.md)） | 「登録を完了する」を押すまでは、Cognito の利用者だけがいる | 「登録を完了する」で `m_user` と `m_user_profile` の行を作る。Google がメールアドレスを確認済みなら、その時点で `registration_completed_at` を入れる。確認済みでなければ、確認コードの入力が済んだら入れる |

- `registration_completed_at` が NULL の利用者は、ログインしても通常の画面を使わせません。確認コード待ちのままログインしたら、[UIS04](../06_画面設計書/UIS04/README.md) の `signup_email_confirm` へ案内します。確認前の利用者のログインは Cognito の `UserNotConfirmedException` で返るので、Gin はこれを 403 `email_not_confirmed` に読み替えて返します（API07）。確認コードの送り直しは、UIS04 の `signup_email_confirm` を開いたときの API03（Cognito の `ResendConfirmationCode`）だけが行います。
- 確認コードの有効時間は、Cognito の既定の 24 時間です。期限が切れたら、送り直してもらいます。
- やり直したときの途中の利用者の消し方は、入口によって違います（[Google での登録を途中でやめた人](#google-での登録を途中でやめた人)）。
- 理由：確認コード待ちのメール登録を、Google から戻った時点（API06）ではなく UIS03 の「登録を完了する」で取り消すのは、UIS03 で登録をやめた人のメールの登録を消さないためです。取り消しの時点が遅いぶん、UIS03 で止まった人のメール登録は、確認コードの期限（24 時間）まで残ります。

#### 登録済みのメールアドレスで登録が始まったとき

登録が完了しているメールアドレスで、メール登録（[API01](./API01/README.md)）が始まったとき、画面には未登録のときと同じ結果（確認コードを送った）を返します。持ち主には「すでに登録されています」のメールを送ります（[UIS04](../06_画面設計書/UIS04/README.md)）。

- 見分け方：Gin が、`m_user` から、`lower(email)` が、受け取ったメールアドレスを小文字にした値と同じで、`registration_completed_at` が入っている利用者を探します。
  - いたときは、Cognito の `SignUp` を呼びません。Cognito の利用者も `m_user` の行も作らず、持ち主の既存のものも変えません。理由：メールアドレスは Cognito の別名なので、`SignUp` を呼ぶと確認前の利用者ができて持ち主に使えない確認コードが届き、7 日後に I-09 が消すまで残るため。
  - 大文字と小文字を区別しない理由：`Taro@Example.com` で試されたときに登録済みの人を見つけられず、`SignUp` を呼んでしまうのを防ぐため。
  - 保存する値は Cognito の写しのまま変えず、`lower(email)` の式のインデックスで引きます（[データモデル：m_user](../08_データモデル/README.md#m_user)）。
- ユーザー名の重複（422 `username_taken`）は、メールアドレスを調べる前に確かめます。理由：登録済みのときだけ確かめを飛ばすと、応答の違いから登録済みだと分かるためです。
- 送り方：Gin が JOB09 を仕事用のキューに入れ、ワーカーが SES で送ります。`payload` には、メールの種類（登録済み）と、宛先の利用者（登録済みの利用者）の ID だけを入れます。メールアドレスや本文は入れません（[バッチ設計書：JOB 一覧](../10_バッチ設計書/README.md#job-一覧)）。
  - 理由（キューに入れる）：SES を待たないので、応答の時間から登録済みかどうかが分からず、SES が止まっていても登録の画面は止まらないため。
  - 理由（結び付けたことを知らせるメールと同じ経路）：二重送信の防止と送らない相手の確かめ（`t_email_suppression`）をそのまま使えるため。
- このメールは通知の機能（F-01〜F-06）とは別物として扱い、通知の設定にかかわらず送ります。
- 送り元は `no-reply@oshi-no-yorimichi.com` です。開発は `no-reply@dev.oshi-no-yorimichi.com` です（[インフラ設計「メール」](../11_インフラ設計/README.md#メール)）。
- 件名は「すでに登録されています」です。
- 本文には、次を載せます。
  - 登録の手続きがあった日時（日本時間）。仕事の封筒の `occurred_at`（Gin が API01 を受けた時刻）を使う。理由：送るのが遅れたり、DLQ から入れ直したりしても、他人に試された時刻を正しく伝えるため。ワーカーがメールを組み立てた時刻は使わない
  - ログイン（[UIS05](../06_画面設計書/UIS05/README.md)）とパスワード再設定（[UIS06](../06_画面設計書/UIS06/README.md)）へのリンク
  - 心当たりがなければ何もしなくてよく、アカウントは変わっていない旨
  - お問い合わせ先
- IP アドレスや端末の情報は載せません（結び付けたことを知らせるメールと同じ）。
- 本文は、結び付けたことを知らせるメールと同じ型にします。理由：登録を忘れた本人にも、他人に試された本人にも、次に何をすればよいかが伝わり、JOB09 の組み立ても同じ形で書けるため。
- 送る回数：同じ宛先には、24 時間に 1 通までです。
  - Gin が JOB09 をキューに入れる前に、宛先のメールアドレスごとの印を Redis に置いて確かめます。印があるときは入れません。画面の結果は変えず、429 も返しません。
  - 印のキーには、小文字にそろえたメールアドレスの SHA-256 を入れ、メールアドレスそのものは Redis に置きません。理由：Redis の中身は運用の一覧や障害の調べで目に入るので、個人のデータを置かないため。同じアドレスは同じキーになるので、数え方は変わりません。
  - Redis に届かないときは、ほかのレート制限と同じく、制限せずに入れます。
  - 理由：他人のメールアドレスで何度も登録を試されると、そのたびに持ち主へメールが届き、苦情として `t_email_suppression` に載ると、以後その人には週末便などのメールも届かなくなるためです。送り元の IP ごとに数える制限は、IP を変えながら試されると止められません。本人が登録を忘れていた場合は 1 通で足ります。
  - この印は、JOB09 の二重処理の防止の印（封筒の `id`）とは別です。

#### 登録が途中のまま残った情報の削除

定期処理 I-09「登録が途中のまま 7 日たった情報を消す」が、毎晩消します（[機能一覧](../04_ユーザーストーリー/機能一覧.md)。初版）。Cognito に利用者を作った時刻（確認メールを送った時刻）から 7 日たった、次の情報が対象です。

1. Cognito で UNCONFIRMED（確認前）の利用者。`AdminDeleteUser` で消す。
2. `sub` が `m_user` にない Cognito の利用者。Google 登録で UIS03 を完了していない人。
3. `registration_completed_at` が NULL の `m_user` の行（と `m_user_profile`・`t_user_legal_consent` の行）と、その Cognito の利用者。

起点は、Cognito に利用者を作った時刻です（`m_user` の行の `created_at` ではありません）。Cognito の利用者をその場で消すときも、その `sub` に結び付いた、`registration_completed_at` が NULL の `m_user` の行（と `m_user_profile`・`t_user_legal_consent` の行）も一緒に消します（子の `t_user_legal_consent`・`m_user_profile` を先に、`m_user` を最後に消します）。理由：途中の行がユーザー名を押さえたまま残らないようにするため。

### サービスの DB の持ち方

- DB は PostgreSQL です。
- 認証に要る `m_user` の列の定義は、[データモデル](../08_データモデル/README.md#m_user) にあります。
- サービスの利用者 ID は、サービスが自分で振り、主キーにします。Cognito の `sub` は別の列に持ちます。
- 「規約の再同意待ち」は、`m_user` の列にしません。規約の版と同意の記録の表から導きます（[データモデル](../08_データモデル/README.md#規約の版と同意の記録)）。

### 内部 URL

`lib/api` は、環境変数 `API_INTERNAL_URL` で Gin を呼びます。

- `NEXT_PUBLIC_` は付けません。読むのは `src/lib/api` だけです。
- 値はオリジンだけです（スキーム・ホスト・ポート。末尾の `/` とパスは付けません）。Gin 側のパスは `/api/v1/...` で始めます。

| 場面 | 値 |
| --- | --- |
| ローカルで Next.js をホストで動かす | `http://localhost:8080`（`frontend/.env.local`。見本は `.env.example`） |
| docker compose の中 | `http://api:8080` |
| 本番 | `https://api.oshi-no-yorimichi.com` |
| 開発環境 | `https://api.dev.oshi-no-yorimichi.com` |

本番と開発のホスト名は、Gin 専用の `api.` のホストです（[インフラ設計：ドメイン](../11_インフラ設計/README.md#ドメイン)）。

## 個別の API

- 写真（アップロードの発行）：[API18 写真のアップロードの発行](./API18/README.md)
- 写真（応答の写真の形）：[API16 自分のプロフィールの取得](./API16/README.md)。応答に入る写真の形は API16 で定義しています
- プロフィール（保存の要求とエラー、`PUT /profile`）：[API17 プロフィールの保存](./API17/README.md)

## 個別の API 設計書の書き方

- 要求・応答の項目の定義は、OpenAPI（コードから作る）が正本です。個別の API 設計書では繰り返しません。
- 個別の API 設計書とこの文書群のパスは、`/api/v1` を省いて書きます。たとえば `POST /photos` は、実際には `POST /api/v1/photos` です。
- 処理シーケンスの図は、Gin が DB のほかに外部（Cognito・Stripe・S3 など）を呼ぶ API にだけ置きます。利用者・Next.js・Gin・DB だけで済む API には置きません。
- DB項目は、中身のある小見出し（取得・登録・更新）だけを書きます。どれもなければ「なし」とだけ書きます。
- エラー処理には、その API だけのエラーを書きます。応答の形は [エラーの応答](#エラーの応答)、ログインが要る API に共通の 401・403 は [拒否したときの応答](#拒否したときの応答) のとおりで、個別には書きません。[状態コード](#状態コードヘッダー) の表にある 400 `malformed_request`・400 `invalid_cursor`・422 `invalid_input` も、個別には書きません。429 は、その API の制限の数と一緒に書きます。その API だけのエラーがなければ「なし」とだけ書きます。

## 実装の手順

`backend/` と `frontend/` の土台は、その土台作りと一緒に実装します。

1. `backend/` で `go mod init` をし、Gin と swag の CLI（`tool` ディレクティブで版を固定）を入れる。
2. API 全体の注釈（タイトル・版・ベースパス `/api/v1`）と、サンプルのエンドポイントを書き、`swag init --requiredByDefault` で `backend/api/` に出力されることを確かめる。ヘルスチェックは `/api/v1` の下には登録しない。
3. gin-swagger と swaggo/files を入れ、Swagger UI をローカルと開発環境だけで出す。
4. `frontend/` を pnpm で初期化し、swagger2openapi・openapi-typescript・openapi-fetch を入れる（版を固定する）。
5. リポジトリ直下の `Makefile` に `make gen-api` を作り、GitHub Actions に、実行後の `git diff --exit-code` のジョブを足す。
