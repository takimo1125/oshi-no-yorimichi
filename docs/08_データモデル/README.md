# データモデル

サービスの DB（PostgreSQL）の表と列の正本です。表と関係の全体は [ER 図](ER図.md)、ユニークインデックス・インデックス・Go で検証する決まりの細部はこの README が正本です。

設計の基準は [フューチャー「PostgreSQL設計ガイドライン」](https://future-architect.github.io/arch-guidelines/documents/forDB/postgresql_guidelines.html) です。

## 共通の決まり

### 主キーと公開 ID

- 主キーは、全表 `bigint GENERATED ALWAYS AS IDENTITY` の `id`（ガイドラインに合わせるため）。`serial` は使わない。中間表も同じで、列の組の一意はユニークインデックスで表す。
- API で外に出す ID は、内部の `id` とは別の列 `public_id` に持つ（[ADR-0018](../12_ADR/0018-APIで外に出すIDはUUIDv4のpublic_idにする.md)）。

  | 項目 | 決まり |
  | --- | --- |
  | 型 | `uuid`、NOT NULL、既定は `gen_random_uuid()`（UUID v4） |
  | ユニークインデックス | `uk_{表名}_public_id` |
  | 付ける表 | API でリソースとして外に出す `m_user`・`m_legal_document_version`・`t_record`・`t_photo`・`t_exhibition`・`m_goods`・`t_record_comment`・`t_exhibition_comment`・`t_notification`・`t_export`・`t_report` だけ |
  | 内部の `id` | 外に出さず、一覧の続きのカーソルにも入れない。外部キーは内部の `id` で張る |
  | S3 のキー | 公開 ID でつくる（`photos/{利用者の public_id}/{写真の public_id}/...`、`exports/{利用者の public_id}/...`。元の写真のバケットのキーは `{利用者の public_id}/{写真の public_id}`） |

- タグは公開 ID を持たず、タグの名前（`tag_name`）で指す。理由：画面と API が `tag_name` でタグを受け渡し、タグは改名しない（前提）ので、名前で指しても指し先が変わるおそれがないため。
- 展示の ID は、最初の保存（API65）で発行する。詳しくは [UIS26](../06_画面設計書/UIS26/README.md)・[UIS28](../06_画面設計書/UIS28/README.md)。

### テーブル名

種別の接頭辞＋単数形。

| 種別 | 接頭辞 | 入れるもの |
| --- | --- | --- |
| マスタ | `m_` | 投稿や行為から指される台帳と設定（人・タグ・持ち物・規約の版） |
| トランザクション | `t_` | 利用者が投稿して見せ合う中身（記録・展示・写真・コメント）、行為（いいね・フォロー・通報など）、出来事（通知・書き出し）、外部の状態の写し（契約） |
| ワーク・ビュー・サマリ | `w_`・`v_`・`s_` | |

- `m_goods` は利用者が作る行だが、記録から「いっしょのグッズ」として指される持ち物の台帳なので、マスタにする。

### 型

| 値 | 使う型 | 使わない型 |
| --- | --- | --- |
| 文字列 | 長さ付きの `varchar(n)` | `text`・`char` |
| 日時・日付 | `timestamptz`・`date` | |
| 整数 | `integer`・`bigint` | `smallint` |
| フラグ | `boolean`。`NOT NULL`＋既定 `false`、名前は `is_`・`has_` | |
| 小数 | `numeric` | `float`・`money` |
| JSON | | `jsonb` |

- 長文の例外は、規約本文 `body_markdown` の `varchar(100000)`。

### 区分値

- 値は、意味のある小文字の snake_case の文字列（例：`public`）。
- 列は `varchar(32)` で、許す値は Go で検証する（[ADR-0031](../12_ADR/0031-CHECK制約は使わず値の決まりはGoで検証する.md)）。
- 列名は `{名前}_type`、状態の列は `status` で、API の項目名と同じにする。理由：DB と API で名前を揃え、`_typ` と `_type` が混ざらないようにするため（ADR-0032）。
- 定義は [区分値](./区分値/README.md) に 1 区分値 1 ファイルで書き、同じ内容を Go の定数で持つ。表示順は ENUM の表の行の順。DB には区分値マスタを作らない（[ADR-0032](../12_ADR/0032-区分値は意味のある文字列で持ちAPIは値と表示名を返す.md)）。
- 区分値にしない列は、次の 3 つ。
  - `t_photo.content_type`（MIME 型）
  - `m_legal_document_version.document_type`（URL のパスに使う `terms`・`privacy`）
  - `t_subscription.status`（Stripe の値の写し）

### 共通カラム

- 全表に `created_at` を、行を更新する表には `updated_at` も置く（どちらも `timestamptz NOT NULL`）。
- 追記専用・編集不可の表（同意、コメント、通知など）は `updated_at` を置かない。
- 作成者・更新者・パッチ系の列は置かない。理由：行の行為者は `user_id` などの業務の列で分かり、一人開発では列数と容量の負担が大きいため。
- パッチ適用時は `updated_at` を進めない。

### インデックス

- B-tree のみ。
- 一意は、一意制約ではなく**ユニークインデックス**で表す。
- 名前は、主キー `pk_{表名}`、ユニーク `uk_{表名}`、通常 `idx_{連番}_{表名}`。
- 外部キーの子側の列には、その列が先頭のインデックスを張る（一意インデックス・主キーの先頭で足りるものは除く）。理由：PostgreSQL は子側にインデックスを自動で作らず、親を消すときの CASCADE や、親から子を引く一覧が表を全部読むため。
- 式インデックス・部分インデックスは使わない。例外は次の 6 つだけ。

  | 例外 | インデックス | 種類 |
  | --- | --- | --- |
  | 1 | ホームの `idx_1_t_record_public`（[ホームの組み立て方](#ホームの組み立て方)） | 部分 |
  | 2 | 通知の一意 `uk_t_notification_once`（[t_notification](#t_notification)） | 部分・式（`COALESCE`） |
  | 3 | 通知の一意 `uk_t_notification_dedupe`（[t_notification](#t_notification)） | 部分 |
  | 4 | 未読の `idx_2_t_notification_unread`（[t_notification](#t_notification)） | 部分 |
  | 5 | `m_user` のメールアドレスの `idx_1_m_user`（[m_user](#m_user)） | 式 |
  | 6 | 写真の付け先の `uk_t_photo_target`（[t_photo](#t_photo)） | 部分 |

### 削除

- 物理削除が基本。削除フラグは作らず、状態は業務的な時刻列（`suspended_at`、`withdrawal_requested_at`、`hidden_at` など）で表す。
- 外部キーの ON DELETE は、次のとおり。

  | 外部キー | ON DELETE | 理由 |
  | --- | --- | --- |
  | 親がなければ意味のない子（記録・展示・グッズを親にする中間表・いいね・コメント・書き出しの写しの記録の並び） | CASCADE | 親を消すときに、Gin が子を消し忘れても、DB が子を残さないため |
  | 写しが指す参照（書き出しの展示・表紙、展示の表紙） | SET NULL | 参照先が消えても、写しの行は残すため |
  | 利用者（`m_user`）を指すもの。通知の `actor_user_id` を除く | CASCADE にしない | 退会のデータ削除（[BAT05](../10_バッチ設計書/BAT05/README.md)）が順に消すため |
  | タグ（`m_tag`）を指すもの | 付けない | 初版ではタグを消す仕組みを作らないため（[m_tag](#m_tag)） |

- 次の参照には、外部キーを張らない。
  - 通知の対象（[ADR-0028](../12_ADR/0028-通知の対象を通知の種類と1つのIDで持つ.md)）。対象を消す所で、Gin がその対象を指す通知を同じトランザクションで消す（[通知](#通知)）。
  - 証跡（通報）の対象（[ADR-0015](../12_ADR/0015-いいねコメントは対象ごとに外部キーを張り通報は張らない.md)）。
  - 写真（`t_photo`）を指す参照（上の表紙を除く）と、写真が付け先を指す `target_id`（[ADR-0029](../12_ADR/0029-写真は付け先の種類とIDを自分で持つ.md)）。

### 正規化

- 第 3 正規形を基本とする。導出値（いいね数・フォロー数など）は列に持たず、数える。

### 時刻

- 表示と施行日時などの入力は日本時間で扱い、保存は `timestamptz`。

## テーブル一覧

| 表 | 種別 | 役割 |
| --- | --- | --- |
| `m_user` | マスタ | 利用者（認証の写しと状態） |
| `m_user_profile` | マスタ | プロフィール（利用者 1 人に 1 行） |
| `m_legal_document_version` | マスタ | 規約の版と本文 |
| `t_user_legal_consent` | トラン | 規約への同意の記録 |
| `t_user_legal_revision_ack` | トラン | 規約の改定のお知らせを見たことの記録 |
| `m_tag` | マスタ | タグ |
| `m_goods` | マスタ | グッズ |
| `t_photo` | トラン | 写真 |
| `t_record` | トラン | 記録（下書きを含む） |
| `t_exhibition` | トラン | 展示 |
| `t_record_comment` / `t_exhibition_comment` | トラン | コメント |
| `t_record_like` / `t_exhibition_like` | トラン | いいね |
| `t_user_follow` / `t_tag_follow` | トラン | フォロー |
| `t_user_block` / `t_user_mute` | トラン | ブロック / ミュート |
| `t_report` | トラン | 通報 |
| `t_notification` | トラン | 通知 |
| `m_user_notification_setting` | マスタ | 通知の設定（利用者 1 人に 1 行） |
| `t_subscription` | トラン | 展示プラスの契約（Stripe の写し） |
| `t_export` | トラン | 書き出しの依頼と結果（依頼したときの展示の写しを含む） |
| `t_export_record` | トラン | 書き出しを依頼したときの、記録の並びと展示用の解説の写し |
| `t_email_suppression` | トラン | メールを送らないアドレス（永続的なバウンス・苦情） |
| 中間表 5 つ | トラン | `t_record_tag`、`t_goods_tag`、`t_record_goods`、`t_user_oshi_tag`、`t_exhibition_record` |

月別ページと週刊ギャラリーは表を持ちません（月別ページは記録と写真から組み立て、週刊ギャラリーは対象週の公開写真をその都度選ぶ。機能一覧 C-06・C-07）。集計を保存する必要が出たら `s_` のサマリ表を足します。

## m_user

認証と登録に要る列と、利用者の状態の列です。プロフィールは [m_user_profile](#m_user_profile) に持ちます。

| 列 | 意味 | 型 | 制約 |
| --- | --- | --- | --- |
| `id` | サービスが振る利用者 ID。内部だけで使う | `bigint` | 主キー、IDENTITY ALWAYS |
| `public_id` | API で外に出す利用者の ID。Stripe の `client_reference_id` にも使う | `uuid` | NOT NULL、既定 `gen_random_uuid()` |
| `cognito_sub` | Cognito の `sub` | `varchar(36)` | NOT NULL |
| `username` | ユーザー名 | `varchar(20)` | NOT NULL、Go で検証（3〜20 文字の英小文字・数字・`_`） |
| `email` | Cognito にあるメールアドレスの写し | `varchar(254)` | NOT NULL |
| `registration_completed_at` | 登録が完了した時刻。NULL は確認待ち（[登録の途中](../07_API設計書/README.md#登録の途中)） | `timestamptz` | NULL 可 |
| `sessions_invalid_before` | この時刻より前のログインは無効。NULL は制限なし | `timestamptz` | NULL 可 |
| `password_login_disabled_at` | パスワードでのログインを解除した時刻。NULL は使える | `timestamptz` | NULL 可 |
| `suspended_at` | 利用停止にした時刻 | `timestamptz` | NULL 可 |
| `withdrawal_requested_at` | 退会を受け付けた時刻 | `timestamptz` | NULL 可 |
| `created_at`・`updated_at` | | `timestamptz` | NOT NULL |

インデックス：

- `uk_m_user_public_id`（`public_id`）
- `uk_m_user_cognito_sub`（`cognito_sub`）
- `uk_m_user_username`（`username`）
- `idx_1_m_user`（`lower(email)` の式インデックス。**例外 5**）

- 利用者 ID はサービスが振り、Cognito の `sub` は別の列に持ちます。理由：利用者プールを作り直すと `sub` が変わり全表の結び付きが切れるが、ID を分けておけば `cognito_sub` の列を直すだけで済むため。
- 大文字は文字種のチェックではじきます（API の `invalid_format`）。保存される値は小文字だけなので、`uk_m_user_username` で [UIS03](../06_画面設計書/UIS03/README.md)・[UIS04](../06_画面設計書/UIS04/README.md) の「大文字と小文字を区別せずに重複させない」条件も満たします。
- `email` は週末便などのメールを送るための写しで、メール登録（API01）で登録が完了した利用者を探すのにも使います。メールアドレスを変える画面はありません。
  - 探すときは `lower(email)` で比べます（式インデックス `idx_1_m_user`）。列の値は Cognito の写しのまま変えません。理由：`Taro@Example.com` で試されても登録済みの人を見つけるため。
- 状態は区分列ではなく時刻の列で表します。退会の時刻は、UIS51 の削除予定日時と I-05 にも使います。
- 利用停止の人はログインできません（[認証とセッション](../07_API設計書/README.md#拒否したときの応答)）。停止中も、記録・展示の公開範囲は書き換えず、停止を解くと止める前のまま戻ります（退会と同じ）。
- 「規約の再同意待ち」は列にせず、[判定](#判定)で導きます。

## m_user_profile

プロフィールの列（[UIS32](../06_画面設計書/UIS32/README.md) の入力欄の分だけ）の表です。

| 列 | 意味 | 型 | 制約 |
| --- | --- | --- | --- |
| `id` | | `bigint` | 主キー、IDENTITY ALWAYS |
| `user_id` | 利用者 | `bigint` | NOT NULL、`m_user(id)` を参照 |
| `display_name` | 表示名。空の文字列は表示名なしで、そのときはユーザー名を表示する | `varchar(30)` | NOT NULL、既定 `''` |
| `bio` | 自己紹介。空の文字列は自己紹介なし | `varchar(160)` | NOT NULL、既定 `''` |
| `created_at`・`updated_at` | | `timestamptz` | NOT NULL |

インデックス：

- `uk_m_user_profile`（`user_id`）

- `m_user` と分けます。理由：`m_user` は認証の写しと状態（利用停止・退会など）で、`m_user_profile` はほかの人に見せる情報のため。見せてよい範囲と、変わる頻度が違います。`username` はほかの人にも見せますが、登録やページの URL で使う一意の識別子なので、`m_user` に持ちます。
- 利用者 1 人に 1 行です。`m_user` の行と同じトランザクションで作り、`m_user` の行を消すときに一緒に消します。
- 推しは `t_user_oshi_tag` に持ちます。
- アイコンは写真と同じ仕組みです（[写真](#写真)）。
  - `t_photo` の行を持ち主の `user_id`・付け先の種類 `icon`（アイコン）で作り、保存したときに `target_id` へこの行の `id` を入れます。アイコンは常に 1 枚なので `position` は 1 です。引くときは `target_type` = `icon`・`target_id` = プロフィールの `id` を使います。
  - 形式と大きさの上限は記録の写真と同じです。切り抜きの操作はなく、表示で中央を丸く切り取ります。表示には一覧用の小さい画像（thumbnail）を使います。
- アイコンを `t_photo` に持つ理由：アイコンにも「アップロード中・使用可・失敗」の状態、保存するまで前のアイコンと別に持つこと、使われなくなった画像を毎晩の整理で消すことが要り、どれも `t_photo` と BAT04 がすでに持っているため。`m_user_profile` だけで持つと、これらを作り直すことになります（[ADR-0029](../12_ADR/0029-写真は付け先の種類とIDを自分で持つ.md)）。

## 規約の版と同意の記録

利用規約とプライバシーポリシーの版・本文・同意を DB の表で持ちます（[ADR-0014](../12_ADR/0014-規約の版をDBに持ちlegalpublishで足してその場で知らせる.md)）。

- 版は、管理者用のコマンド `legal publish` で 1 行足します（最初の版もあとの改訂も同じ）。管理画面は第 2 版です。
- コマンドは、開発者の手元から [踏み台](../11_インフラ設計/README.md#踏み台)を通して RDS につなぎ、手元の [規約原稿](../13_規約原稿/) のファイルを読みます。

```text
legal publish --document terms --file docs/13_規約原稿/terms.md --effective-at 2027-04-01T00:00+09:00 --requires-reconsent --change-summary-file <変更点の要約のファイル>
```

- 変更点の要約（`change_summary`）は、`--change-summary-file <パス>` でファイルを渡します。再同意を求める版（`--requires-reconsent`）では必須で、ファイルがない・空のときはコマンドが断ります。
  - 理由：複数行の箇条を、シェルの引用の誤りなく渡せ、流す前に読み直せるため。ファイルをリポジトリに置けば、何を知らせたかが git に残る（リポジトリは公開だが、利用者にメールで送る内容である）。

### m_legal_document_version

規約の版の表です。行を足すだけで、UPDATE も DELETE もしません。直すときは、新しい版を足します。

| 列 | 意味 | 型 | 制約 |
| --- | --- | --- | --- |
| `id` | | `bigint` | 主キー、IDENTITY ALWAYS |
| `public_id` | API で外に出す規約の版の ID（API12 の `legal_document_version_id`） | `uuid` | NOT NULL、既定 `gen_random_uuid()` |
| `document_type` | 文書の識別子 | `varchar(16)` | NOT NULL、Go で検証（`terms`・`privacy`） |
| `version` | 文書ごとの連番 | `integer` | NOT NULL |
| `is_reconsent_required` | true は再同意を求める。false は軽い修正 | `boolean` | NOT NULL、既定 false |
| `body_markdown` | その版の本文 | `varchar(100000)` | NOT NULL |
| `body_sha256` | 本文が変わっていないことの証拠 | `varchar(64)` | NOT NULL |
| `change_summary` | 変更点の要約。再同意を求める版では、`legal publish` が空を断る（規約の改定のお知らせのメールに差し込む。[IFS02](../09_IF設計書/IFS02/README.md)）。軽い修正の版は空でかまわない | `varchar(1000)` | NULL 可 |
| `enacted_on` | 制定日 | `date` | NOT NULL |
| `announced_at` | 周知を始めた日時 | `timestamptz` | NOT NULL |
| `effective_at` | 施行日時（日本時間で入れる） | `timestamptz` | NOT NULL |
| `created_at` | | `timestamptz` | NOT NULL |
| `created_by` | 足した運営者。この表の業務列。だれが公開した版かの証跡になる | `varchar(64)` | NOT NULL |

インデックス：

- `uk_m_legal_document_version`（`document_type`, `version`）
- `uk_m_legal_document_version_public_id`（`public_id`）

### t_user_legal_consent

同意の記録の表です。行を足すだけです。

| 列 | 意味 | 型 | 制約 |
| --- | --- | --- | --- |
| `id` | | `bigint` | 主キー、IDENTITY ALWAYS |
| `user_id` | 利用者 | `bigint` | NOT NULL、`m_user(id)` を参照 |
| `legal_document_version_id` | 同意した版 | `bigint` | NOT NULL、`m_legal_document_version(id)` を参照 |
| `consented_at` | 同意した日時 | `timestamptz` | NOT NULL |
| `consent_source_type` | どの画面で同意したか | `varchar(32)` | NOT NULL、Go で検証（`signup_email`・`signup_google`・`reconsent`・`plus_checkout`。[ENUM01](./区分値/ENUM01/README.md)） |
| `created_at` | `consented_at` と同じ値 | `timestamptz` | NOT NULL |

インデックス：

- `uk_t_user_legal_consent`（`user_id`, `legal_document_version_id`, `consent_source_type`）。理由：登録のときに同意した版と同じ版に、展示プラスの申し込み（`plus_checkout`）でもう一度同意するため
- `idx_1_t_user_legal_consent_version`（`legal_document_version_id`）

- IP アドレスと User-Agent は残しません。
- 退会から 1 か月のデータ削除（I-05。[BAT05](../10_バッチ設計書/BAT05/README.md)）で、利用者のほかのデータと一緒に消します。通報の記録は消しません（[t_report](#t_report)）。

### t_user_legal_revision_ack

規約の改定のお知らせ（[UIM19](../06_画面設計書/UIM19/README.md)）を、その利用者に見せたことの記録の表です。行を足すだけです。

| 列 | 意味 | 型 | 制約 |
| --- | --- | --- | --- |
| `id` | | `bigint` | 主キー、IDENTITY ALWAYS |
| `user_id` | 利用者 | `bigint` | NOT NULL、`m_user(id)` を参照 |
| `legal_document_version_id` | お知らせを見せた版 | `bigint` | NOT NULL、`m_legal_document_version(id)` を参照 |
| `acknowledged_at` | 「確認しました」を押した日時 | `timestamptz` | NOT NULL |
| `created_at` | `acknowledged_at` と同じ値 | `timestamptz` | NOT NULL |

インデックス：

- `uk_t_user_legal_revision_ack`（`user_id`, `legal_document_version_id`）
- `idx_1_t_user_legal_revision_ack_version`（`legal_document_version_id`）

- 同じ版は、利用者ごとに 1 行だけです。2 回目の記録は何も変えません（[API81](../07_API設計書/API81/README.md)）。
- 同意の記録とは別の表です。見せたことは同意ではなく、再同意待ちの判定には使いません。
- 外部キーに ON DELETE は付けません（`t_user_legal_consent` と同じ）。I-05 で消します。
- UIM19 を出すかの判定：周知を始めて（`announced_at` が現在以前）、まだ施行していない（`effective_at` が現在より後）版のうち、この表にその利用者の行がないもの。[API12](../07_API設計書/API12/README.md) が返します。

### 判定

- 現在の版：`effective_at` が現在以前の版のうち、`version` が最大のもの。文書ごとに決めます。[UIS45](../06_画面設計書/UIS45/README.md)・[UIS46](../06_画面設計書/UIS46/README.md)・[UIM01](../06_画面設計書/UIM01/README.md) は、これを表示します。
- 再同意待ち：文書ごとに、「`is_reconsent_required` が true で施行済みの最新の版」以上の版への同意が 1 件もない状態。片方の文書だけが待ちなら、[UIS08](../06_画面設計書/UIS08/README.md) の `legal_reconsent_terms_only`・`legal_reconsent_privacy_only` の状態になります。
- UIS08 の「同意して続ける」：表示した版の `public_id` を送ります。Gin は、それが現在の版でなければ断ります。断られたら、Next.js は最新の内容を表示し直します。
- 登録時：[UIS03](../06_画面設計書/UIS03/README.md)（`signup_profile`）と [UIS04](../06_画面設計書/UIS04/README.md)（`signup_email`）の完了でも、同じ表に 2 行（利用規約とプライバシーポリシー）入れます。

## 写真

`t_photo` は、写真そのものの持ち主・状態と、付け先（記録・下書き・グッズ・プロフィールのアイコン）を持ちます。付け先は、付け先の種類 `target_type` と、付け先の内部 ID `target_id`、付け先の中での順番 `position` で持ちます（[ADR-0029](../12_ADR/0029-写真は付け先の種類とIDを自分で持つ.md)）。アップロードと表示の流れは [インフラ設計の写真](../11_インフラ設計/README.md#写真)、応答に入る写真の形は [API16](../07_API設計書/API16/README.md)、アップロードの発行は [API18](../07_API設計書/API18/README.md) にあります。

### t_photo

| 列 | 意味 | 型 | 制約 |
| --- | --- | --- | --- |
| `id` | 写真の内部 ID。S3 のキーには使わない（キーは `public_id` でつくる） | `bigint` | 主キー、IDENTITY ALWAYS |
| `public_id` | API で外に出す写真の ID | `uuid` | NOT NULL、既定 `gen_random_uuid()` |
| `user_id` | 持ち主 | `bigint` | NOT NULL、`m_user(id)` を参照 |
| `status` | 状態。`processing` はアップロード中、`ready` は使用可、`failed` は失敗 | `varchar(32)` | NOT NULL、Go で検証（`processing`・`ready`・`failed`。[ENUM02](./区分値/ENUM02/README.md)） |
| `target_type` | 付け先の種類。発行のときに決め、あとから変えない。`record` は記録（下書きを含む）、`goods` はグッズ、`icon` はプロフィールのアイコン | `varchar(32)` | NOT NULL、Go で検証（`record`・`goods`・`icon`。[ENUM15](./区分値/ENUM15/README.md)） |
| `target_id` | 付け先の内部 ID。`target_type` が `record` なら `t_record.id`、`goods` なら `m_goods.id`、`icon` なら `m_user_profile.id`。保存（記録・下書き・グッズ・プロフィール）するまでは NULL。外部キーは張らない | `bigint` | NULL 可 |
| `position` | 付け先の中での順番（1 から）。アイコンは常に 1。`target_id` が NULL のときは NULL | `integer` | NULL 可、Go で検証（下記） |
| `content_type` | アップロードを頼んだときの種類 | `varchar(32)` | NOT NULL、Go で検証（`image/jpeg`・`image/png`） |
| `byte_size` | アップロードを頼んだときの大きさ（バイト） | `bigint` | NOT NULL |
| `width`・`height` | 表示用の画像の幅と高さ。ワーカーが加工を終えたときに入れる。それまでは値なし | `integer` | NULL 可 |
| `created_at`・`updated_at` | `created_at` は発行の時点 | `timestamptz` | NOT NULL |

Go で検証する決まり（表の制約）：

- `target_id` と `position` は、両方 NULL か、両方 NULL でないかのどちらか
- `position` は 1〜10（1 つの記録・グッズに載せられる写真は 10 枚まで。[業務ルール](../04_ユーザーストーリー/業務ルール.md)）
- `target_type` が `icon` のとき、`position` は NULL か 1

インデックス：

- `uk_t_photo_public_id`（`public_id`）
- `idx_1_t_photo_user`（`user_id`）。退会のデータ削除（BAT05）が、その人の写真を引くため
- `uk_t_photo_target`（ユニークインデックス、部分インデックス。**例外 6**）：（`target_type`, `target_id`, `position`）、条件は `target_id` が NULL でない。付け先の中で順番が重ならないようにします。アイコンは `position` が 1 だけなので、プロフィール 1 つにアイコン 1 枚であることも守ります。付け先の写真を順に引くのにも使います

- 行は、アップロードの発行の時点で `status` を `processing`、`target_type` を頼まれた付け先の種類にして作ります。`target_id` と `position` は NULL です。付け先の種類は、あとから変えません。
- 加工が最後の試行でも失敗したとき（SQS の受け取り回数が DLQ に移る上限に達したとき）は、ワーカーが `failed` にします。失敗の理由は表に持たず、ログにだけ残します（[バッチ設計書：キュー](../10_バッチ設計書/README.md#キュー)）。
- 写真の付け先を、中間表や `m_user_profile` の列ではなく `t_photo` の列に持ちます。理由：写真は 1 か所にしか付かないので、付け先を写真が持てば、1 枚の写真が 2 か所に付くことが形のうえで起きず、記録・グッズ・アイコンごとの表や列が要らないため（[ADR-0029](../12_ADR/0029-写真は付け先の種類とIDを自分で持つ.md)）。
- 保存のとき（記録・下書き・グッズ・プロフィール）、Gin は同じトランザクションで、送られた写真に `target_id` と `position` を入れます。
  - 受け付ける写真は、本人の写真・`target_type` が付け先に合う（記録・下書きは `record`、グッズは `goods`、プロフィールは `icon`）・失敗（`status` が `failed`）でない・`target_id` が NULL かこの付け先、のものです。
  - 付ける UPDATE は条件（`target_id IS NULL OR target_id` = この付け先）付きで行い、更新できた行数が送った枚数に足りなければ `photo_unavailable`（422）で断ります。理由：ほぼ同時の 2 つの保存が同じ写真を別の記録に付けようとしても、後の方が断られ、写真を奪い合わないため。
- 付け先から外した写真（アイコンを変えた・消したときの古いアイコンも）は、同じトランザクションで `target_id` と `position` を NULL に戻します。
- 前に登録したグッズの内容を写して登録するとき（B-04）は、写真は写しません。
- 展示の表紙（`t_exhibition.cover_photo_id`）と書き出しの表紙（`t_export.cover_photo_id`）は、写真を指すだけで、写真の持ち主にはなりません。表紙の写真は、`target_type` が `record` で、`target_id` が展示に入れた記録である写真でなければなりません（Gin が確かめる）。
- `position` は追加した順に振ります。初版では並べ替えを作りません。1 枚目（`position` = 1）が代表の写真で、記録では一覧の小さい画像と詳細で最初に出す写真に使います。
- 記録・グッズを消す API は、写真に触りません。写真の `target_id` は、消えた行を指したまま残ります。ID は IDENTITY で振り直さないので、別の行を指すことはありません。写真は付け先からたどって出すので、外には出ません。
- 使われなかった写真の整理（I-04。[BAT04](../10_バッチ設計書/BAT04/README.md)）が、「付け先がない（`target_id` が NULL か、`target_type` に応じた表（記録なら `t_record`、グッズなら `m_goods`、アイコンなら `m_user_profile`）に `target_id` の行がない）」かつ「作ってから 7 日たった」写真を、行と S3 のファイルごと毎晩消します。展示・書き出しの表紙から指されている写真も、付け先がなければ消し、表紙は ON DELETE SET NULL で未選択に戻ります。

## 記録

下書きと記録は、1 つの表 `t_record` に持ち、`status`（`draft` 下書き・`recorded` 記録。[ENUM03](./区分値/ENUM03/README.md)）で分けます。記録することは `status` を変えるだけなので、ID も、写真・タグ・グッズの結び付き（同じ表を使う）もそのまま残り、記録に必要な列は Go で検証します。理由：下書きは記録の状態の 1 つで、別のものではないため。

### t_record

| 列 | 意味 | 型 | 制約 |
| --- | --- | --- | --- |
| `id` | 記録の内部 ID | `bigint` | 主キー、IDENTITY ALWAYS |
| `public_id` | API で外に出す記録の ID。下書きも同じ（記録しても変わらない） | `uuid` | NOT NULL、既定 `gen_random_uuid()` |
| `user_id` | 持ち主 | `bigint` | NOT NULL、`m_user(id)` を参照 |
| `status` | 下書きか、下書きでない記録か | `varchar(32)` | NOT NULL、Go で検証（`draft`・`recorded`。[ENUM03](./区分値/ENUM03/README.md)） |
| `recorded_on` | 記録の日付。下書きでは空を許す | `date` | NULL 可 |
| `body` | ひとこと | `varchar(300)` | NOT NULL、空の文字列を許す |
| `record_type` | 記録の種類。`displayed` は飾った、`carried` は連れていった、`welcomed` は迎えた、`attended` は参戦した。選ばないときは空 | `varchar(32)` | NULL 可、Go で検証（`displayed`・`carried`・`welcomed`・`attended`。[ENUM04](./区分値/ENUM04/README.md)） |
| `visibility_type` | 公開か自分だけか。下書きでは空を許す | `varchar(32)` | NULL 可、Go で検証（`public`・`private`。[ENUM05](./区分値/ENUM05/README.md)） |
| `posted_at` | 記録した時刻（下書きから記録にした時刻）。公開範囲を変えても変わらない。下書きでは空 | `timestamptz` | NULL 可 |
| `hidden_at` | 運営者が非表示にした時刻。NULL は非表示でない | `timestamptz` | NULL 可 |
| `created_at` | | `timestamptz` | NOT NULL |
| `updated_at` | 最後に保存した時刻 | `timestamptz` | NOT NULL |
| | 下書きでない記録に必須の列 | | Go で検証（`status` が `recorded`（下書きでない）のとき、`recorded_on`・`visibility_type`・`posted_at` が NULL でない） |

インデックス：

- `uk_t_record_public_id`（`public_id`）
- `idx_1_t_record_public`（部分インデックス。後述）
- `idx_2_t_record_user_recorded`（`user_id`, `recorded_on` DESC, `posted_at` DESC, `id` DESC）。わたしの記録・カレンダー・月別ページ用（月別ページは逆向きにたどる）
- `idx_3_t_record_user_posted`（`user_id`, `posted_at` DESC, `id` DESC）。ユーザーのページの記録用
- `idx_4_t_record_user_updated`（`user_id`, `updated_at` DESC, `id` DESC）。下書き一覧用

- 下書きにタイトルの列はありません。下書き一覧（[UIS13](../06_画面設計書/UIS13/README.md)）と削除の確認（[UIM10](../06_画面設計書/UIM10/README.md)）は、記録の日付を出します。日付が空の下書きは「日付なし」と出します。
- `posted_at` は公開範囲とは関係ないので、`t_exhibition.first_published_at`（はじめて公開になった時刻）と取り違えないよう、公開を表す名前にしません。
- 写真もひとこともない記録を作れないことは、DB の制約では守れないので、Gin が確かめます。
- 記録の日付は、今日（日本時間）より後を入れられません。確かめるのは Gin です。いちばん古い日付に制限はありません。
- 公開から自分だけに変えても、いいね・コメントは消さず残します。自分だけの間は、ほかの人には記録ごと見えず（詳細は 404）、本人の画面にも出しません（[UIS14](../06_画面設計書/UIS14/README.md)）。もう一度公開すれば元のまま出ます。
- 記録は物理削除します。
  - いいね・コメント・タグ・グッズの結び付き・展示の中の並び・書き出しの写しの並びは、外部キーの ON DELETE CASCADE で DB が一緒に消します。
  - その記録とそのコメントを指す通知は外部キーがないので、Gin が先に消します（[t_notification](#t_notification)）。
  - 写真は `t_photo.target_id` が外部キーを持たないので触りません。写真の行とファイルは毎晩の整理（I-04）に任せます（[写真](#写真)）。
  - 展示の表紙（`cover_photo_id`）と書き出しの `revoked_at` は、Gin が直します（[API27](../07_API設計書/API27/README.md)）。
  - 通報は対象の ID だけを持つので、記録を消しても残ります（[t_report](#t_report)）。
- 退会は、利用者の状態で見えなくする別の仕組みです（[m_user](#m_user)）。

並び順は、一覧ごとに次のとおりです。

| 一覧 | 並び順 | 日付の見出し |
| --- | --- | --- |
| みんなの記録（[UIS09](../06_画面設計書/UIS09/README.md)）・タグのページ（[UIS22](../06_画面設計書/UIS22/README.md)）・グッズの詳細の記録（[UIS19](../06_画面設計書/UIS19/README.md)） | 記録した時刻（`posted_at`）の新しい順 | 記録した日 |
| わたしの記録（[UIS15](../06_画面設計書/UIS15/README.md)）・カレンダー（[UIS16](../06_画面設計書/UIS16/README.md)） | 記録の日付（`recorded_on`）の新しい順。同じ日の中は記録した時刻（`posted_at`）の新しい順 | 記録の日付 |
| 月別ページ（[UIS17](../06_画面設計書/UIS17/README.md)） | 記録の日付（`recorded_on`）の古い順。同じ日の中は記録した時刻（`posted_at`）の古い順 | 記録の日付 |
| 下書き一覧（[UIS13](../06_画面設計書/UIS13/README.md)） | 最後に保存した時刻（`updated_at`）の新しい順 | 最後に保存した日 |
#### ホームの組み立て方

- ホーム（C-01。[UIS09](../06_画面設計書/UIS09/README.md)）は、開くたびに、公開で下書きでない記録を `posted_at` の新しい順に DB から取ります。ホームに並ぶのはフォローした人の記録ではなくみんなの公開の記録で、利用者ごとに前もって配る先がなく、初版の規模なら開くたびに DB から取っても足りるため、各利用者のホームへ配る仕組み（ファンアウト）は作りません。
- 公開で下書きでない記録だけを対象にした部分インデックス（**例外 1**）を使います。

```sql
CREATE INDEX idx_1_t_record_public
  ON t_record (posted_at DESC, id DESC)
  WHERE status = 'recorded' AND visibility_type = 'public' AND hidden_at IS NULL;
```

- 並びは `posted_at` と内部の `id` で決めます。カーソルには `posted_at` と記録の `public_id` を入れ、続きを読むときは `public_id` から内部の `id` を引きます（[API の約束：一覧の続きの読み込み](../07_API設計書/README.md#一覧の続きの読み込み)）。

### t_record_tag

記録に付いたタグの表です。下書きのタグもこの表に持ちます。

| 列 | 意味 | 型 | 制約 |
| --- | --- | --- | --- |
| `id` | | `bigint` | 主キー、IDENTITY ALWAYS |
| `record_id` | 記録（下書きを含む） | `bigint` | NOT NULL、`t_record(id)` を参照、ON DELETE CASCADE |
| `tag_id` | タグ | `bigint` | NOT NULL、`m_tag(id)` を参照 |
| `position` | 選んだ順 | `integer` | NOT NULL、Go で検証（1〜10） |
| `created_at` | | `timestamptz` | NOT NULL |

インデックス：

- `uk_t_record_tag`（`record_id`, `tag_id`）
- `uk_t_record_tag_position`（`record_id`, `position`）
- `idx_1_t_record_tag_tag`（`tag_id`, `record_id`）。タグのページ（UIS22）が、そのタグの記録を引くため

- 1 件の記録に 10 個までです。

### t_record_goods

記録のいっしょのグッズの表です。下書きのグッズもこの表に持ちます。

| 列 | 意味 | 型 | 制約 |
| --- | --- | --- | --- |
| `id` | | `bigint` | 主キー、IDENTITY ALWAYS |
| `record_id` | 記録（下書きを含む） | `bigint` | NOT NULL、`t_record(id)` を参照、ON DELETE CASCADE |
| `goods_id` | グッズ | `bigint` | NOT NULL、`m_goods(id)` を参照、ON DELETE CASCADE |
| `position` | 選んだ順 | `integer` | NOT NULL、Go で検証（1〜10） |
| `created_at` | | `timestamptz` | NOT NULL |

インデックス：

- `uk_t_record_goods`（`record_id`, `goods_id`）
- `uk_t_record_goods_position`（`record_id`, `position`）
- `idx_1_t_record_goods_goods`（`goods_id`）。グッズの詳細（UIS19）が、そのグッズの記録を引くため

- 1 件の記録に 10 個までです。
- わたしのグッズ（[UIS18](../06_画面設計書/UIS18/README.md)）とグッズを選ぶ（[UIM02](../06_画面設計書/UIM02/README.md)）は、`m_goods.created_at` の新しい順で、`position` とは別です。

## グッズ

### m_goods

| 列 | 意味 | 型 | 制約 |
| --- | --- | --- | --- |
| `id` | グッズの内部 ID | `bigint` | 主キー、IDENTITY ALWAYS |
| `public_id` | API で外に出すグッズの ID | `uuid` | NOT NULL、既定 `gen_random_uuid()` |
| `user_id` | 持ち主 | `bigint` | NOT NULL、`m_user(id)` を参照 |
| `goods_name` | グッズの名前 | `varchar(50)` | NOT NULL |
| `goods_type` | グッズの種類。選ばないときは空 | `varchar(32)` | NULL 可、Go で検証（下の 12 個。[ENUM06](./区分値/ENUM06/README.md)） |
| `welcomed_on` | お迎え日 | `date` | NULL 可 |
| `welcomed_place` | お迎えした場所。本人だけが見られる | `varchar(50)` | NULL 可 |
| `official_url` | 公式ページの URL。`http://` か `https://` で始まるものだけ（Gin で確かめる） | `varchar(2000)` | NULL 可 |
| `memo` | メモ。本人だけが見られる | `varchar(300)` | NULL 可 |
| `created_at`・`updated_at` | | `timestamptz` | NOT NULL |

インデックス：

- `uk_m_goods_public_id`（`public_id`）
- `idx_1_m_goods_user`（`user_id`, `created_at` DESC, `id` DESC）。わたしのグッズ（UIS18）とグッズを選ぶ（UIM02）の一覧用

グッズの種類の値（12 個）は [ENUM06](./区分値/ENUM06/README.md) にあります。

- お迎えした場所とメモは、本人以外には返しません（[UIS19](../06_画面設計書/UIS19/README.md)）。
- ほかの人がグッズを見られるのは、本人の公開の記録（`status` = `recorded`、`visibility_type` = `public`）に 1 件以上付いているときだけです。付いていなければ 404 にします。
- グッズは物理削除します。`t_record_goods`・`t_goods_tag` の行も消します。そのグッズを指す通知（`goods_anniversary`）は外部キーがないので、Gin が先に消します（[t_notification](#t_notification)）。写真は `t_photo.target_id` が外部キーを持たないので触らず、写真の行とファイルは毎晩の整理（I-04）に任せます。

### t_goods_tag

グッズの推し・作品の表です。

| 列 | 意味 | 型 | 制約 |
| --- | --- | --- | --- |
| `id` | | `bigint` | 主キー、IDENTITY ALWAYS |
| `goods_id` | グッズ | `bigint` | NOT NULL、`m_goods(id)` を参照、ON DELETE CASCADE |
| `tag_id` | タグ | `bigint` | NOT NULL、`m_tag(id)` を参照 |
| `position` | 選んだ順 | `integer` | NOT NULL、Go で検証（1〜10） |
| `created_at` | | `timestamptz` | NOT NULL |

インデックス：

- `uk_t_goods_tag`（`goods_id`, `tag_id`）
- `uk_t_goods_tag_position`（`goods_id`, `position`）
- `idx_1_t_goods_tag_tag`（`tag_id`）。タグから、そのタグのグッズを引くため

- 推し・作品は 10 個までです（[UIS20](../06_画面設計書/UIS20/README.md)）。

## タグ

記録のタグ（`t_record_tag`）・グッズの推し・作品（`t_goods_tag`）・プロフィールの推し（`t_user_oshi_tag`）は、同じ `m_tag` を使います。

### m_tag

| 列 | 意味 | 型 | 制約 |
| --- | --- | --- | --- |
| `id` | タグの ID | `bigint` | 主キー、IDENTITY ALWAYS |
| `tag_name` | 表示に使うタグの名前。表記をそろえた（NFKC の正規化の）値で、最初に作った人の書き方 | `varchar(30)` | NOT NULL |
| `normalized_name` | 同じタグかどうかを判定する名前 | `varchar(30)` | NOT NULL |
| `description` | 運営者が付ける説明。書く・消すのは、管理者用のコマンド「タグの説明を書く」（[バックエンド：cmd](../03_開発規約/バックエンド.md#cmd)）だけ | `varchar(500)` | NULL 可 |
| `created_at`・`updated_at` | | `timestamptz` | NOT NULL |

インデックス：

- `uk_m_tag_normalized_name`（`normalized_name`）

- `normalized_name` は、`tag_name` を ① Unicode の NFKC で整える（`tag_name` は保存の時点で整えてあるので、ここでは変わらない）、② 英字を小文字にする、③ 前後の空白を消す、④ 続く空白を 1 つにする、の順で整えたものです。ひらがなとカタカナは別の名前のままです。
- 表示には、最初に作った人の書き方の `tag_name` を使います。`tag_name` にも NFKC の正規化をかけるのは、正規化で文字数が減る入力（半角カナの濁点など）でも `varchar(30)` に必ず入れるためです。
- どこにも使われなくなったタグも消しません（初版では、タグを消す仕組みを作りません）。

### t_user_oshi_tag

プロフィールの推し（A-02）の表です。

| 列 | 意味 | 型 | 制約 |
| --- | --- | --- | --- |
| `id` | | `bigint` | 主キー、IDENTITY ALWAYS |
| `user_id` | 利用者 | `bigint` | NOT NULL、`m_user(id)` を参照 |
| `tag_id` | 推しのタグ | `bigint` | NOT NULL、`m_tag(id)` を参照 |
| `position` | 選んだ順 | `integer` | NOT NULL、Go で検証（1〜10） |
| `created_at` | | `timestamptz` | NOT NULL |

インデックス：

- `uk_t_user_oshi_tag`（`user_id`, `tag_id`）
- `uk_t_user_oshi_tag_position`（`user_id`, `position`）
- `idx_1_t_user_oshi_tag_tag`（`tag_id`）。タグから、そのタグを推しにしている人を引くため

- 10 個までです（[UIS32](../06_画面設計書/UIS32/README.md)）。
- 外部キーに ON DELETE は付けません。利用者は I-05 が順に消し、タグは消さないためです。

## 展示

### t_exhibition

テーマ展示（E-01・E-02）の表です。

| 列 | 意味 | 型 | 制約 |
| --- | --- | --- | --- |
| `id` | 展示の内部 ID | `bigint` | 主キー、IDENTITY ALWAYS |
| `public_id` | API で外に出す展示の ID | `uuid` | NOT NULL、既定 `gen_random_uuid()` |
| `user_id` | 持ち主 | `bigint` | NOT NULL、`m_user(id)` を参照 |
| `title` | 展示のタイトル（[UIS26](../06_画面設計書/UIS26/README.md)） | `varchar(40)` | NOT NULL |
| `description` | 展示の説明 | `varchar(200)` | NULL 可 |
| `visibility_type` | 公開か自分だけか | `varchar(32)` | NOT NULL、Go で検証（`public`・`private`。[ENUM05](./区分値/ENUM05/README.md)） |
| `cover_photo_id` | 表紙の写真。NULL は未選択（写真のある最初の記録の写真を使う。写真のある記録が 1 つもなければ表紙はなし） | `bigint` | NULL 可、`t_photo(id)` を参照、ON DELETE SET NULL |
| `first_published_at` | はじめて公開になった時刻。NULL はまだ公開したことがない。フォロワーへの公開通知（E-03）を 1 回だけにするための列 | `timestamptz` | NULL 可 |
| `hidden_at` | 運営者が非表示にした時刻。NULL は非表示でない | `timestamptz` | NULL 可 |
| `created_at`・`updated_at` | | `timestamptz` | NOT NULL |

インデックス：

- `uk_t_exhibition_public_id`（`public_id`）
- `idx_1_t_exhibition_user`（`user_id`, `created_at` DESC, `id` DESC）。わたしの展示の一覧用
- `idx_2_t_exhibition_public`（`first_published_at` DESC, `id` DESC）。みんなの展示用。絞り込みは `visibility_type` と `first_published_at` で行い、並びは公開順（`created_at` 順ではない）
- `idx_3_t_exhibition_cover_photo`（`cover_photo_id`）。写真の整理（BAT04）が写真の行を消すとき、表紙を NULL に戻す相手を引くため

- 無料で持てる展示は 1 つまで（展示プラスで無制限）。数えるのは今持っている展示の行数で、保存時に Gin が確かめます。同時作成で上限を超えないよう、作成は利用者単位で直列化します（`m_user` の行ロック）。
- 表紙の写真は、展示に入れた記録に付いた写真（`t_photo` の `target_type` が `record` で、`target_id` が展示に入れた記録）でなければなりません。外部キーでは守れないので、保存時に Gin が確かめます。
  - 表紙の記録を展示から外した・削除したときと、表紙の写真を記録から外したときは、`cover_photo_id` を NULL に戻し、表示側で写真のある最初の記録の写真にフォールバックします。文字だけの記録も展示に入れられるので、写真のある記録が 1 つもなければ `cover_photo_id` は NULL のままで、表紙はなしです。
  - 外部キーを ON DELETE SET NULL にした理由：Gin が戻し損ねても、写真の整理（BAT04）が写真の行を消すときに DB が表紙を未選択に戻し、整理が止まらないようにするため。
- 展示を自分だけに変えても、いいね・コメントは消さず、本人にも出しません。公開に戻せば元のまま出ます（記録と同じ）。
- 展示の中の自分だけの記録は、ほかの人には最初から入っていないものとして見せます（枠なし・記録の数に数えない・順番は見える記録だけで 1 から振り直す・解説も出さない）。
- 展示の記録が削除で 0 件になっても、展示は消しません。公開でも、ほかの人には見せません。
- 展示は物理削除します。`t_exhibition_record`・いいね・コメントは、外部キーの ON DELETE CASCADE で DB が一緒に消します。その展示とそのコメントを指す通知は外部キーがないので、Gin が先に消します（[t_notification](#t_notification)）。

### t_exhibition_record

展示に入れた記録と、その順番・展示用の解説の表です。

| 列 | 意味 | 型 | 制約 |
| --- | --- | --- | --- |
| `id` | | `bigint` | 主キー、IDENTITY ALWAYS |
| `exhibition_id` | 展示 | `bigint` | NOT NULL、`t_exhibition(id)` を参照、ON DELETE CASCADE |
| `record_id` | 記録 | `bigint` | NOT NULL、`t_record(id)` を参照、ON DELETE CASCADE |
| `position` | 並び順。展示ごとに 1 からの連番。記録を消して欠けた番号は、API27 が詰め直す | `integer` | NOT NULL、Go で検証（1 以上） |
| `commentary` | 展示用の解説（[UIS28](../06_画面設計書/UIS28/README.md)）。元の記録のひとこととは別に持つ | `varchar(200)` | NULL 可 |
| `created_at`・`updated_at` | | `timestamptz` | NOT NULL |

インデックス：

- `uk_t_exhibition_record`（`exhibition_id`, `record_id`）
- `uk_t_exhibition_record_position`（`exhibition_id`, `position`）
- `idx_1_t_exhibition_record_record`（`record_id`）。記録を消すときの CASCADE と、その記録が入っている展示を引くため

- 本人の記録だけを入れられます。他人の記録や下書きを入れられないことと、1 つの展示に入れられる記録が 1〜30 件であること（[業務ルール](../04_ユーザーストーリー/業務ルール.md#展示)）は、DB の制約では守れないので Gin が確かめます。
- 解説を変えても、元の記録は変わりません。

## コメント

コメント（D-04）は対象ごとに表を分けます（[ADR-0015](../12_ADR/0015-いいねコメントは対象ごとに外部キーを張り通報は張らない.md)）。記録へのコメントと展示へのコメントは別のものとして扱うためです。

### t_record_comment

記録へのコメントの表です。

| 列 | 意味 | 型 | 制約 |
| --- | --- | --- | --- |
| `id` | コメントの内部 ID | `bigint` | 主キー、IDENTITY ALWAYS |
| `public_id` | API で外に出すコメントの ID | `uuid` | NOT NULL、既定 `gen_random_uuid()` |
| `user_id` | 書いた人 | `bigint` | NOT NULL、`m_user(id)` を参照 |
| `record_id` | 対象の記録 | `bigint` | NOT NULL、`t_record(id)` を参照、ON DELETE CASCADE |
| `body` | コメントの本文（[UIS14](../06_画面設計書/UIS14/README.md) の 300 文字まで） | `varchar(300)` | NOT NULL |
| `hidden_at` | 運営者が非表示にした時刻 | `timestamptz` | NULL 可 |
| `created_at` | API は新しい順で取り、画面で古い順に並べ替える（[API56](../07_API設計書/API56/README.md)）。インデックスは逆向きにもたどれるので、そのまま使える | `timestamptz` | NOT NULL |

インデックス：

- `uk_t_record_comment_public_id`（`public_id`）
- `idx_1_t_record_comment_record`（`record_id`, `created_at`, `id`）
- `idx_2_t_record_comment_user`（`user_id`）。退会のデータ削除（BAT05）が、その人のコメントを引くため

### t_exhibition_comment

展示へのコメントの表です。

| 列 | 意味 | 型 | 制約 |
| --- | --- | --- | --- |
| `id` | コメントの内部 ID | `bigint` | 主キー、IDENTITY ALWAYS |
| `public_id` | API で外に出すコメントの ID | `uuid` | NOT NULL、既定 `gen_random_uuid()` |
| `user_id` | 書いた人 | `bigint` | NOT NULL、`m_user(id)` を参照 |
| `exhibition_id` | 対象の展示 | `bigint` | NOT NULL、`t_exhibition(id)` を参照、ON DELETE CASCADE |
| `body` | コメントの本文（[UIS29](../06_画面設計書/UIS29/README.md) の 300 文字まで） | `varchar(300)` | NOT NULL |
| `hidden_at` | 運営者が非表示にした時刻 | `timestamptz` | NULL 可 |
| `created_at` | API は新しい順で取り、画面で古い順に並べ替える（[API59](../07_API設計書/API59/README.md)）。インデックスは逆向きにもたどれるので、そのまま使える | `timestamptz` | NOT NULL |

インデックス：

- `uk_t_exhibition_comment_public_id`（`public_id`）
- `idx_1_t_exhibition_comment_exhibition`（`exhibition_id`, `created_at`, `id`）
- `idx_2_t_exhibition_comment_user`（`user_id`）。退会のデータ削除（BAT05）が、その人のコメントを引くため

- 自分のコメントは消せるが直せないので、`updated_at` は置きません。記録・展示の持ち主は、付いたほかの人のコメントを消せます。消すときは物理削除で、そのコメントの通知も Gin が同じトランザクションで消します（[t_notification](#t_notification)）。
- 自分の記録・展示への自分のコメントは、通知を作りません。
- ブロック関係の相手のコメントは、消さずにお互いに見えなくします（数にも入れません）。ミュートは影響しません。

## いいね

いいね（D-01）は対象ごとに表を分けます（[ADR-0015](../12_ADR/0015-いいねコメントは対象ごとに外部キーを張り通報は張らない.md)）。行があることが「いいねしている」ことで、取り消しは行の削除です。

### t_record_like

| 列 | 意味 | 型 | 制約 |
| --- | --- | --- | --- |
| `id` | | `bigint` | 主キー、IDENTITY ALWAYS |
| `user_id` | いいねした人 | `bigint` | NOT NULL、`m_user(id)` を参照 |
| `record_id` | 対象の記録 | `bigint` | NOT NULL、`t_record(id)` を参照、ON DELETE CASCADE |
| `created_at` | | `timestamptz` | NOT NULL |

インデックス：

- `uk_t_record_like`（`user_id`, `record_id`）
- `idx_1_t_record_like_record`（`record_id`, `created_at`）。記録ごとのいいねの数と、週刊ギャラリー（その週の終わりまでに付いたいいねの数）用

### t_exhibition_like

| 列 | 意味 | 型 | 制約 |
| --- | --- | --- | --- |
| `id` | | `bigint` | 主キー、IDENTITY ALWAYS |
| `user_id` | いいねした人 | `bigint` | NOT NULL、`m_user(id)` を参照 |
| `exhibition_id` | 対象の展示 | `bigint` | NOT NULL、`t_exhibition(id)` を参照、ON DELETE CASCADE |
| `created_at` | | `timestamptz` | NOT NULL |

インデックス：

- `uk_t_exhibition_like`（`user_id`, `exhibition_id`）
- `idx_1_t_exhibition_like_exhibition`（`exhibition_id`）。展示ごとのいいねの数用

- いいねの数は行を数えて出します。ブロック関係の相手のいいねは数に入れません。退会受付・利用停止の人のいいねは、表示側で相手の状態を見て除きます。
- 自分の記録・展示への自分のいいねは、通知を作りません。取り消したら、その通知も Gin が同じトランザクションで消します。

## フォロー

### t_user_follow

人のフォロー（D-02）の表です。

| 列 | 意味 | 型 | 制約 |
| --- | --- | --- | --- |
| `id` | | `bigint` | 主キー、IDENTITY ALWAYS |
| `follower_user_id` | フォローする人 | `bigint` | NOT NULL、`m_user(id)` を参照 |
| `following_user_id` | フォローされる人 | `bigint` | NOT NULL、`m_user(id)` を参照 |
| `created_at` | | `timestamptz` | NOT NULL |
| | 自分はフォローできない | | Go で検証（`follower_user_id` <> `following_user_id`） |

インデックス：

- `uk_t_user_follow`（`follower_user_id`, `following_user_id`）
- `idx_1_t_user_follow_following`（`following_user_id`, `created_at` DESC）。フォロワー一覧とフォロワー数のため

- フォロー数・フォロワー数は行を数えて出します。退会受付中・利用停止中・登録が途中の人と、ブロック関係の人（自分がブロックしている人・自分をブロックしている人）は数えません（[API39](../07_API設計書/API39/README.md)）。フォロー数は人のフォローだけです（タグのフォローは数えません）。
- フォローを外したら、その行とフォローの通知を消します。

### t_tag_follow

タグのフォロー（C-03）の表です。週末便（F-03）の宛先はこの表から選びます。

| 列 | 意味 | 型 | 制約 |
| --- | --- | --- | --- |
| `id` | | `bigint` | 主キー、IDENTITY ALWAYS |
| `user_id` | フォローする人 | `bigint` | NOT NULL、`m_user(id)` を参照 |
| `tag_id` | フォローするタグ | `bigint` | NOT NULL、`m_tag(id)` を参照 |
| `created_at` | | `timestamptz` | NOT NULL |

インデックス：

- `uk_t_tag_follow`（`user_id`, `tag_id`）
- `idx_1_t_tag_follow_tag`（`tag_id`）。週末便（F-03）が、そのタグをフォローしている人を引くため

## ブロック・ミュート

### t_user_block

ブロック（D-03）の表です。行がある間、お互いに相手の記録・展示・プロフィール・コメントが見えません。

| 列 | 意味 | 型 | 制約 |
| --- | --- | --- | --- |
| `id` | | `bigint` | 主キー、IDENTITY ALWAYS |
| `user_id` | ブロックした人 | `bigint` | NOT NULL、`m_user(id)` を参照 |
| `blocked_user_id` | ブロックされた人 | `bigint` | NOT NULL、`m_user(id)` を参照 |
| `created_at` | | `timestamptz` | NOT NULL |
| | | | Go で検証（`user_id` <> `blocked_user_id`） |

インデックス：

- `uk_t_user_block`（`user_id`, `blocked_user_id`）
- `idx_1_t_user_block_blocked`（`blocked_user_id`）。「相手からブロックされている」側の判定のため

- ブロックした相手の過去のいいね・コメントは消さず、お互いに見えなくするだけです（いいねの数にも入れません）。解くと戻ります。
- ブロックしたら、お互いのフォローの行（`t_user_follow`）を両方向とも消します。解いても戻りません。

### t_user_mute

ミュート（D-03）の表です。

| 列 | 意味 | 型 | 制約 |
| --- | --- | --- | --- |
| `id` | | `bigint` | 主キー、IDENTITY ALWAYS |
| `user_id` | ミュートした人 | `bigint` | NOT NULL、`m_user(id)` を参照 |
| `muted_user_id` | ミュートされた人 | `bigint` | NOT NULL、`m_user(id)` を参照 |
| `created_at` | | `timestamptz` | NOT NULL |
| | | | Go で検証（`user_id` <> `muted_user_id`） |

インデックス：

- `uk_t_user_mute`（`user_id`, `muted_user_id`）
- `idx_1_t_user_mute_muted`（`muted_user_id`）。退会のデータ削除（BAT05）が、その人をミュートした行を引くため

- ミュートした人の記録・展示は、ホーム（新着・フォロー中）・タグのページ・週刊ギャラリー・みんなの展示・週末便から隠します。検索結果には出し、相手からの通知（いいね・コメント・フォロー）も止めません。通知を止めたい相手はブロックします。理由：API50 と各一覧の API と画面がすでにこの範囲で、「目に入らないようにしたい」というミュートの目的に合うため。

## 通報

### t_report

通報（H-01）の表です。対象は `target_type` と `target_id` の組で持ち、外部キーは張りません。対象の存在と種類の対応は、受け付け時に Gin が確かめます（[ADR-0015](../12_ADR/0015-いいねコメントは対象ごとに外部キーを張り通報は張らない.md)）。

| 列 | 意味 | 型 | 制約 |
| --- | --- | --- | --- |
| `id` | 通報の内部 ID | `bigint` | 主キー、IDENTITY ALWAYS |
| `public_id` | API で外に出す通報の ID | `uuid` | NOT NULL、既定 `gen_random_uuid()` |
| `reporter_user_id` | 通報した人 | `bigint` | NOT NULL（外部キーは張らない。下の注記参照） |
| `target_type` | 対象の種類。API62 の `target_type` と同じ値で、`record` は記録を指す（[UIM15](../06_画面設計書/UIM15/README.md) の `target_type` に対応） | `varchar(32)` | NOT NULL、Go で検証（`record`・`record_comment`・`exhibition`・`user`・`exhibition_comment`。[ENUM07](./区分値/ENUM07/README.md)） |
| `target_id` | 対象の内部 ID。種類ごとの表の主キー。API では対象の公開 ID（`public_id`）で受け、保存のときに内部 ID に引き直す | `bigint` | NOT NULL |
| `reason_type` | 通報の理由。画面の「不適切と感じる内容」「迷惑な内容」「個人情報が含まれる」「その他」に対応する | `varchar(32)` | NOT NULL、Go で検証（`inappropriate`・`nuisance`・`privacy`・`other`。[ENUM08](./区分値/ENUM08/README.md)） |
| `detail` | 詳しい内容 | `varchar(500)` | NULL 可 |
| `status` | 対応の状態 | `varchar(32)` | NOT NULL、既定 `pending`、Go で検証（`pending`・`resolved`。[ENUM09](./区分値/ENUM09/README.md)） |
| `resolved_at` | 対応を終えた時刻。保持期限（対応終了から 1 年）はこの列から数える。入れるのは、管理者用のコマンド「通報の対応を終える」だけ（`status` を `resolved` にするのと同時） | `timestamptz` | NULL 可 |
| `created_at`・`updated_at` | | `timestamptz` | NOT NULL |

インデックス：

- `uk_t_report_public_id`（`public_id`）
- `uk_t_report_target`（`reporter_user_id`, `target_type`, `target_id`）。同じ人が同じ対象を通報できるのは 1 回だけ
- `idx_1_t_report_status`（`status`, `created_at`）。運営者の対応待ちを引くため

- 通報の表には、通報があった事実（対象の種類と ID・理由・詳しい内容）だけを残し、通報された記録やコメントの中身は写しません。理由：[ADR-0015](../12_ADR/0015-いいねコメントは対象ごとに外部キーを張り通報は張らない.md)。
- 通報された人には知らせません。Slack の知らせには、通報の公開 ID・対象の種類・理由だけを載せ、通報した人は載せません。
- 対応を終えてから 1 年残して、定期処理（I-11。[BAT09](../10_バッチ設計書/BAT09/README.md)）が消します。I-05 の対象外で、通報した人の退会後は `reporter_user_id` が指す行がない状態を許します。

## 通知

通知の一覧（F-01。[UIS30](../06_画面設計書/UIS30/README.md)）、いいね・フォローなどの通知（F-02）、週末便（F-03）、お迎え記念日（F-04）の表です。だれがいつ作るかは [ADR-0012](../12_ADR/0012-1人宛ての通知は同じトランザクションで多数宛てはワーカーで作る.md)、対象の持ち方は [ADR-0028](../12_ADR/0028-通知の対象を通知の種類と1つのIDで持つ.md) にあります。

### t_notification

| 列 | 意味 | 型 | 制約 |
| --- | --- | --- | --- |
| `id` | 通知の内部 ID | `bigint` | 主キー、IDENTITY ALWAYS |
| `public_id` | API で外に出す通知の ID | `uuid` | NOT NULL、既定 `gen_random_uuid()` |
| `recipient_user_id` | 宛先の利用者 | `bigint` | NOT NULL、`m_user(id)` を参照 |
| `notification_type` | 通知の種類。`record_like`（記録へのいいね）・`follow`（フォロー）・`record_comment`（記録へのコメント）・`exhibition_published`（フォローしている人の展示の公開。E-03）・`export_completed`（書き出しの完了）・`export_failed`（書き出しの失敗）・`monthly_page`（月別ページの完成）・`weekly_gallery`（週刊ギャラリーに載った）・`weekend_digest`（週末便）・`goods_anniversary`（お迎え記念日）・`exhibition_like`（展示へのいいね）・`exhibition_comment`（展示へのコメント） | `varchar(32)` | NOT NULL、Go で検証（`record_like`・`follow`・`record_comment`・`exhibition_published`・`export_completed`・`export_failed`・`monthly_page`・`weekly_gallery`・`weekend_digest`・`goods_anniversary`・`exhibition_like`・`exhibition_comment`。[ENUM10](./区分値/ENUM10/README.md)） |
| `actor_user_id` | した人。`record_like`・`follow`・`record_comment`・`exhibition_published`・`exhibition_like`・`exhibition_comment` で必ず入る。`exhibition_published`（展示の公開）では展示の持ち主。書き出しや定期処理が作る通知など、した人がいない種類では空。理由：`exhibition_published` も `uk_t_notification_once` に入るので、した人が NULL だと、PostgreSQL は NULL どうしを別の値として扱い、一意が効かず二重にできるため。した人が消えた通知は意味がないので、した人を消すと通知も消える | `bigint` | NULL 可、`m_user(id)` を参照、ON DELETE CASCADE |
| `target_id` | 対象の内部 ID。何を指すかは `notification_type` で決まる（下の表）。外部キーは張らない。理由：指す表が種類で変わり、1 つの外部キーでは表せないため（[ADR-0028](../12_ADR/0028-通知の対象を通知の種類と1つのIDで持つ.md)）。対象を持たない種類では空 | `bigint` | NULL 可 |
| `dedupe_key` | 定期処理が作る通知（`monthly_page`・`weekly_gallery`・`weekend_digest`・`goods_anniversary`）の二重を防ぐ鍵。期間を書いた文字列を入れる（下の「二重を防ぐ鍵」）。それ以外の通知では空 | `varchar(64)` | NULL 可 |
| `created_at` | 通知を作った時刻。一覧は、この新しい順 | `timestamptz` | NOT NULL |
| `read_at` | 既読にした時刻。NULL は未読 | `timestamptz` | NULL 可 |

制約・インデックス：

- Go で検証する（種類ごとに入る列を決める。入る列以外の `actor_user_id`・`target_id`・`dedupe_key` は NULL）

  | 種類 | 入る列 | `target_id` が指すもの |
  | --- | --- | --- |
  | `record_like` 記録へのいいね | `actor_user_id` ＋ `target_id` | `t_record.id` |
  | `exhibition_like` 展示へのいいね | `actor_user_id` ＋ `target_id` | `t_exhibition.id` |
  | `follow` フォロー | `actor_user_id` だけ | なし |
  | `record_comment` 記録へのコメント | `actor_user_id` ＋ `target_id` | `t_record_comment.id` |
  | `exhibition_comment` 展示へのコメント | `actor_user_id` ＋ `target_id` | `t_exhibition_comment.id` |
  | `exhibition_published` 展示の公開 | `actor_user_id`（展示の持ち主）＋ `target_id` | `t_exhibition.id` |
  | `export_completed`・`export_failed` 書き出しの完了・失敗 | `target_id` だけ（`actor_user_id` は NULL） | `t_export.id` |
  | `monthly_page`・`weekly_gallery`・`weekend_digest` 月別ページ・週刊ギャラリー・週末便 | `dedupe_key` だけ | なし |
  | `goods_anniversary` お迎え記念日 | `target_id` ＋ `dedupe_key` | `m_goods.id` |

- `uk_t_notification_public_id`（`public_id`）
- `uk_t_notification_once`（ユニークインデックス、部分インデックス、`COALESCE` を使うので式インデックスでもある。**例外 2**）：（`recipient_user_id`, `notification_type`, `actor_user_id`, `COALESCE(target_id, 0)`）、条件は `notification_type` が `record_like`（記録へのいいね）・`exhibition_like`（展示へのいいね）・`follow`（フォロー）・`exhibition_published`（展示の公開）。同じ宛先・種類・相手・対象の通知は 1 件だけ。種類が対象の表を決めるので、種類と `target_id` の組で対象が 1 つに決まる
- `uk_t_notification_dedupe`（ユニークインデックス、部分インデックス。**例外 3**）：（`recipient_user_id`, `dedupe_key`）、条件は `dedupe_key` が NULL でない。定期処理が同じ期間をもう一度処理しても、同じ宛先に通知が二重にできないようにする
- `idx_1_t_notification_list`（`recipient_user_id`, `created_at` DESC, `id` DESC）。一覧用
- `idx_2_t_notification_unread`（部分インデックス。**例外 4**）：（`recipient_user_id`）、条件は `read_at` が NULL。未読の数を数えるため
- `idx_3_t_notification_actor`（`actor_user_id`）。した人を消すときの CASCADE 用
- `idx_4_t_notification_target`（`target_id`）。対象を消すときに、その対象を指す通知を引くため

- 自分への通知は作りません（自分の記録・展示へのいいね・コメント、自分へのフォロー）。いいね（記録・展示とも）・フォローを取り消したら、その通知も消します。取り消して付け直したときは、新しい通知として未読で出ます。一意インデックスがあるので、付け外しを繰り返しても増えません。
- 通知の設定（A-03）でオフにした種類は、行を作りません。`monthly_page`（月別ページの完成）は設定の種類に入れないので、オフにできません。`weekly_gallery` は `is_weekly_gallery_enabled` がオフの人には作りません。
- コメント（`record_comment`・`exhibition_comment`）は、記録・展示の持ち主に作ります。同じ人が続けて書いても 1 回ごとに 1 件です。`target_id` には、記録・展示ではなく作ったコメント（記録のコメントは `record_comment`、展示のコメントは `exhibition_comment`）を入れ、どの記録・展示かは、コメントの行からたどります。コメントを消すと（持ち主による削除も含む）、その通知も消します。理由：いいねを取り消したら通知も消すのと同じく、消したコメントの通知を残さないため。
- 展示の公開（`exhibition_published`）は、`t_exhibition.first_published_at` が NULL から値に変わるときだけ、フォロワーに 1 回作ります。`actor_user_id` には展示の持ち主を入れます（最初から公開で保存したときも含む。公開と自分だけを行き来しても作らない）。念のため、上の一意インデックスの条件にも含めます。
- 書き出しの完了・失敗（`export_completed`・`export_failed`）は、依頼した本人に、書き出しの状態の更新と同じトランザクションで作るので、一意制約は要りません（`dedupe_key` は空）。`target_id` に、その書き出しを入れます。
  - 通知から開く書き出しの画面（[UIS43](../06_画面設計書/UIS43/README.md)・[UIS44](../06_画面設計書/UIS44/README.md)）は、`target_id` の書き出しの公開 ID で決め、画像か PDF かは `t_export.export_type` で分けます。理由：書き出しは再依頼のたびに行が増え、展示の ID だけでは、どの書き出しの通知かを決められないため。
  - 通知の設定の種類は、2 つで「書き出しの完了」の 1 つです。写真の加工の失敗は通知にせず、[`t_photo.status`](#t_photo) = `failed` で知らせます。
- 定期処理が作る通知（`monthly_page`・`weekly_gallery`・`weekend_digest`・`goods_anniversary`）は、`dedupe_key` に期間を書いた文字列を入れ、（`recipient_user_id`, `dedupe_key`）を `uk_t_notification_dedupe` で 1 件だけにします。同じ期間をもう一度処理しても二重にできません。どの月・週・日かは `dedupe_key` と基準の時刻から出し、`created_at` から逆算しません（[ADR-0012](../12_ADR/0012-1人宛ての通知は同じトランザクションで多数宛てはワーカーで作る.md)）。
  - `monthly_page` 月別ページの完成：本人にだけ作ります。対象は持ちません（`target_id` は空）。作る条件は [BAT02](../10_バッチ設計書/BAT02/README.md)。開く先は [UIS17](../06_画面設計書/UIS17/README.md) の該当月です。
  - `weekly_gallery` 週刊ギャラリーに載った：対象は持ちません（`target_id` は空）。宛先の選び方は [BAT06](../10_バッチ設計書/BAT06/README.md)（[ADR-0012](../12_ADR/0012-1人宛ての通知は同じトランザクションで多数宛てはワーカーで作る.md)）。開く先は、その週の [UIS10](../06_画面設計書/UIS10/README.md) です。メールでは送りません。
  - `weekend_digest` 週末便：対象は持ちません（`target_id` は空）。文言の「〇月〇日号」は `dedupe_key` の日付から出します。開く先は、ホームのフォロー中（[UIS09](../06_画面設計書/UIS09/README.md) `home_following`）です。宛先の選び方は [BAT01](../10_バッチ設計書/BAT01/README.md)。
  - `goods_anniversary` お迎え記念日：`target_id` に記念日のグッズを入れます。宛先の選び方は [BAT03](../10_バッチ設計書/BAT03/README.md)。
- 既読は 1 件ずつ `read_at` に時刻を入れます（通知の項目を押すと既読。UIS30）。未読の数は `read_at` が NULL の行を数えます。
- 記録・展示を「自分だけ」にしている間は、それへのいいね・コメントの通知（`record_like`・`record_comment`・`exhibition_like`・`exhibition_comment`）を、通知の一覧に出さず、未読の数にも数えません。行は消さないので、公開に戻すと、未読・既読も元のまま出ます。理由：自分だけの間は本人にもいいね・コメントを見せない決まりと、一覧とバッジの数を合わせるため。

#### 対象を消したときの通知

通知は対象への外部キーを持たないので、対象を消す所で、Gin がその対象を指す通知を、同じトランザクションで消します。消し忘れると、行き先のない通知が一覧に出ます。運営者の非表示（`hidden_at`）では消しません。

| 消す所 | 消す通知 |
| --- | --- |
| いいねの取り消し | `record_like`・`exhibition_like`（そのいいねの通知） |
| コメントの削除（書いた人・記録や展示の持ち主による削除とも） | `record_comment`・`exhibition_comment`（そのコメントの通知） |
| 記録の削除 | その記録を指す `record_like`、その記録のコメントを指す `record_comment`。コメントは記録の削除で CASCADE で消えるので、その前に消す |
| 展示の削除 | その展示を指す `exhibition_like`・`exhibition_published`、その展示のコメントを指す `exhibition_comment`。コメントは展示の削除で CASCADE で消えるので、その前に消す |
| グッズの削除 | そのグッズを指す `goods_anniversary` |
| 退会のデータ削除（[BAT05](../10_バッチ設計書/BAT05/README.md)） | 本人の記録・展示・コメント・グッズ・書き出しを指す通知。宛先・した人が本人の通知は、今までどおり（宛先で消す。した人は `actor_user_id` の CASCADE） |

- 書き出し（`t_export`）の行は、退会のデータ削除（BAT05）でしか消しません。展示・記録の削除や 7 日の期限切れでは行を残し（期限切れで消すのは S3 のファイルだけ）、`export_completed`・`export_failed` も消えません（退会の BAT05 では消す）。

`dedupe_key` の形は次のとおりです。

| 種類 | `dedupe_key` の形 | 例 |
| --- | --- | --- |
| `monthly_page` 月別ページの完成 | `monthly:{年-月}`（対象の月） | `monthly:2026-10` |
| `weekly_gallery` 週刊ギャラリーに載った | `weekly_gallery:{週の月曜の日付}` | `weekly_gallery:2026-11-16` |
| `weekend_digest` 週末便 | `weekend_digest:{日付}` | `weekend_digest:2026-11-27` |
| `goods_anniversary` お迎え記念日 | `anniversary:{グッズの内部 ID}:{日付}` | `anniversary:1024:2026-11-25` |

### m_user_notification_setting

通知の設定（A-03。[UIS33](../06_画面設計書/UIS33/README.md)）の表です。利用者 1 人に 1 行で、種類ごとのオン・オフをフラグ列で持ちます。行がない利用者は初期値（アプリ内はすべてオン、週末便メールはオフ）として扱います。

| 列 | 意味 | 型 | 制約 |
| --- | --- | --- | --- |
| `id` | | `bigint` | 主キー、IDENTITY ALWAYS |
| `user_id` | 利用者 | `bigint` | NOT NULL、`m_user(id)` を参照 |
| `is_social_enabled` | フォロー・いいね・コメントの通知（`record_like`・`follow`・`record_comment`・`exhibition_like`・`exhibition_comment`） | `boolean` | NOT NULL、既定 true |
| `is_weekend_digest_enabled` | 週末便（アプリ内） | `boolean` | NOT NULL、既定 true |
| `is_goods_anniversary_enabled` | お迎え記念日 | `boolean` | NOT NULL、既定 true |
| `is_exhibition_published_enabled` | フォローしている人の展示の公開 | `boolean` | NOT NULL、既定 true |
| `is_export_enabled` | 書き出しの完了・失敗 | `boolean` | NOT NULL、既定 true |
| `is_weekly_gallery_enabled` | 週刊ギャラリーに載った通知（アプリ内のみ。メールはない） | `boolean` | NOT NULL、既定 true |
| `is_weekend_digest_email_enabled` | 週末便メール。本人がオンにしたときだけ送る。アプリ内の `is_weekend_digest_enabled` とは別に効く（アプリ内がオフでも、メールがオンなら送る。[バッチ設計書：メールを止めた相手](../10_バッチ設計書/README.md#メールを止めた相手)） | `boolean` | NOT NULL、既定 false |
| `unsubscribe_token` | 週末便メールの配信停止リンク（API77・API78）に入れる文字列。暗号論的な乱数 32 バイトを base64url（パディングなし）にした 43 文字。初めてメールを送るときに作り、作り直さない | `varchar(64)` | NULL 可 |
| `created_at`・`updated_at` | | `timestamptz` | NOT NULL |

インデックス：

- `uk_m_user_notification_setting`（`user_id`）
- `uk_m_user_notification_setting_unsubscribe_token`（`unsubscribe_token`）。リンクから行を引くため

- 通知を作る側は、種類から対応するフラグを引き（対応は API 側のコードで持つ）、`false` なら行を作りません。月別ページの完成は設定の種類に入れません。

## 展示プラスの契約

### t_subscription

展示プラス（G-01・G-02）の契約の写しです。契約と支払いの正本は Stripe で、この表は有料権限の判定と契約情報の表示のために持ちます。Webhook を受けたら、知らせの中身ではなく Stripe から最新の契約を取り直して上書きします。Stripe のイベント ID は DB に記録せず、同じイベントの二重処理は Redis の印（3 日で消す）で防ぎます（[IFR01](../09_IF設計書/IFR01/README.md)、[ADR-0020](../12_ADR/0020-StripeのWebhookは契約を取り直して上書きする.md)）。

| 列 | 意味 | 型 | 制約 |
| --- | --- | --- | --- |
| `id` | | `bigint` | 主キー、IDENTITY ALWAYS |
| `user_id` | 契約した利用者。1 人 1 行（更新していく） | `bigint` | NOT NULL、`m_user(id)` を参照 |
| `stripe_customer_id` | Stripe の顧客 ID。Checkout の開始（API85）で、Customer がなければ先に作って入れる。利用者と Customer は 1 対 1（[ADR-0020](../12_ADR/0020-StripeのWebhookは契約を取り直して上書きする.md)） | `varchar(255)` | NULL 可 |
| `stripe_subscription_id` | Stripe の契約 ID | `varchar(255)` | NULL 可 |
| `status` | Stripe の契約状態の写し（例：`active`・`past_due`・`canceled`・`incomplete`）。Checkout の開始（API85）で行を作った時点では、写す契約がまだないので NULL。Stripe に契約ができ、Webhook を反映したら入る。有料権限があるのは、支払い済みの期間内で状態が有効なときだけ。理由：列の意味（Stripe の写し）を保ち、サービス独自の値を混ぜないため | `varchar(32)` | NULL 可 |
| `current_period_end_at` | 支払い済みの期間の終わり。解約しても、この時刻までは有料機能を使える | `timestamptz` | NULL 可 |
| `is_cancel_scheduled` | 次回の自動更新を止める予約が入っているか | `boolean` | NOT NULL、既定 false |
| `stripe_checkout_session_id` | 最後に作った Checkout のセッションの Stripe の ID（API85 が入れる）。中断して戻ったときの失効（[API94](../07_API設計書/API94/README.md)）と、24 時間たっても有効にならないときの確かめ（[API95](../07_API設計書/API95/README.md)）で、Stripe に頼む相手の特定に使う。次の API85 で上書きする | `varchar(255)` | NULL 可 |
| `checkout_started_at` | Checkout を始めた時刻（API85）。Webhook で有効になったら NULL に戻す。中断して戻ったとき、前のセッションを失効できたら（API94）、確かめて失効していたら（API95）も NULL に戻す | `timestamptz` | NULL 可 |
| `portal_returned_at` | カスタマーポータルから戻った時刻（[API90](../07_API設計書/API90/README.md) が入れる） | `timestamptz` | NULL 可 |
| `stripe_synced_at` | 最後に Stripe の契約を取り直して反映した時刻（Webhook・[API90](../07_API設計書/API90/README.md)・[API95](../07_API設計書/API95/README.md)） | `timestamptz` | NULL 可 |
| `created_at`・`updated_at` | Webhook の受信で更新する | `timestamptz` | NOT NULL |

インデックス：

- `uk_t_subscription_user`（`user_id`）
- `uk_t_subscription_stripe_customer`（`stripe_customer_id`。ユニークインデックス。NULL は重複してよい）。Webhook から Customer の ID で利用者を引く
- `uk_t_subscription_stripe_subscription`（`stripe_subscription_id`）

- 画面の状態（API84 が `state` として返す）は、次の順で出します。
  - 申し込みの確認中：`checkout_started_at` があり、まだ有効でない。24 時間をすぎたら、確認できない状態（API84 の `checkout_unconfirmed`）にする
  - 解約の反映の確認中：`portal_returned_at` が `stripe_synced_at` より新しい
  - 解約の予約を確認済み：`is_cancel_scheduled` が true
  - それ以外は `status` と `current_period_end_at` から（契約中・支払い情報の確認が必要・終了）
  - 未加入：行がない、または `stripe_subscription_id` が NULL（Checkout を始めただけで、Stripe に契約ができていない）で、確認中でもない。一度でも契約した人は `stripe_subscription_id` が残るので、未加入にならず「終了」になる。理由：未加入と終了を、契約 ID の有無という 1 つの事実で分けるため
- 支払いに失敗したときは、猶予を設けず、支払い済みの期間が終わったら有料機能を止めます（機能一覧 G）。
- 退会を受け付けたら自動更新を止めます。退会を取り消しても再開しません。
- 退会から 1 か月後のデータ削除（I-05）で消します。お金の記録は Stripe 側に残ります。

## 書き出し

### t_export

ストーリーズ用の画像と PDF の書き出し（E-04・E-06、F-05）の依頼と結果の表です。作ったファイルは S3 に置き、7 日で消します。

| 列 | 意味 | 型 | 制約 |
| --- | --- | --- | --- |
| `id` | 書き出しの内部 ID | `bigint` | 主キー、IDENTITY ALWAYS |
| `public_id` | API で外に出す書き出しの ID | `uuid` | NOT NULL、既定 `gen_random_uuid()` |
| `user_id` | 依頼した利用者 | `bigint` | NOT NULL、`m_user(id)` を参照 |
| `exhibition_id` | 対象の展示。依頼時は必須（展示が消えたら NULL になる） | `bigint` | NULL 可、`t_exhibition(id)` を参照、ON DELETE SET NULL |
| `exhibition_title` | 依頼時の展示のタイトルの写し。依頼時に必ず写す。展示が消えたあとも、書き出しの一覧に出すため | `varchar(40)` | NOT NULL |
| `exhibition_description` | 依頼時の展示の説明の写し。展示の説明は任意なので、空のときは NULL | `varchar(200)` | NULL 可 |
| `cover_photo_id` | 依頼時の展示の表紙の写真の写し。NULL は未選択（写真のある最初の記録の写真を使う。写真のある記録が 1 つもなければ表紙はなし）。写真が消えたら NULL に戻る | `bigint` | NULL 可、`t_photo(id)` を参照、ON DELETE SET NULL |
| `export_type` | 書き出しの種類。第 2 版の一括ダウンロード（G-03）は展示を持たないので、この表には入れず別の表にする（第 2 版で決める）。理由：種類によって使う列が違う形（展示の写しの列が空になる）を避けるため | `varchar(32)` | NOT NULL、Go で検証（`story_image`・`pdf`。[ENUM11](./区分値/ENUM11/README.md)） |
| `status` | 状態 | `varchar(32)` | NOT NULL、既定 `processing`、Go で検証（`processing`・`completed`・`failed`。[ENUM12](./区分値/ENUM12/README.md)） |
| `file_key` | できたファイルの S3 キー（`exports/{利用者の public_id}/` の下）。完了のときだけ入る | `varchar(512)` | NULL 可 |
| `expires_at` | ファイルを消す時刻（作ってから 7 日）。完了のときだけ入る | `timestamptz` | NULL 可 |
| `revoked_at` | 取り出せなくした時刻。元の記録を削除したとき・退会を受け付けたときに入れる。NULL は取り出せなくしていない。7 日の期限切れでは入れない（`expires_at` で分かる） | `timestamptz` | NULL 可 |
| `created_at`・`updated_at` | | `timestamptz` | NOT NULL |
| | 完了の書き出しに必須の列 | | Go で検証（`status` が `completed`（完了）のとき、`file_key`・`expires_at` が NULL でない。`completed` でないとき、どちらも NULL） |

インデックス：

- `uk_t_export_public_id`（`public_id`）
- `idx_1_t_export_user`（`user_id`）。退会のデータ削除（BAT05）が、その人の書き出しを引くため
- `idx_2_t_export_exhibition`（`exhibition_id`）。展示を消すときの SET NULL 用
- `idx_3_t_export_cover_photo`（`cover_photo_id`）。写真の行を消すときの SET NULL 用

- 書き出しは、依頼したときの展示の内容から作ります。API87 が `exhibition_title`・`exhibition_description`・`cover_photo_id` と、記録の並びと解説（[t_export_record](#t_export_record)）を写し、ワーカー（JOB02・JOB03）は最初の依頼も再依頼も、展示ではなくこの写しを読みます。再依頼（API89）は、失敗した書き出しの写しを新しい行に引き継ぎます。理由：[ADR-0024](../12_ADR/0024-書き出しは依頼したときの展示の写しから作る.md)。
- 記録のひとこと・日付・写真は写さず、処理する時点の最新を使います。記録を削除したときは、その記録を含むファイルを取り出せなくします（[t_export_record](#t_export_record) から、その記録を含む書き出しを引き、`revoked_at` に今の時刻を入れる）。
- 依頼してからファイルができるまでのあいだに記録を削除したときは、その記録の行だけが写しから消え（`ON DELETE CASCADE`）、ワーカーは残りの記録で作ります。依頼は止めず、残りが 0 件になったときだけ、書き出しを失敗にします。理由：記録を消すのは本人で、残りの記録の書き出しまで止める理由がなく、消した記録はファイルに入らないので「取り出せなくする」も守れるため。
- 完了・失敗のどちらでも、本人に通知を作ります（`t_notification` の `export_completed`・`export_failed`）。
- 元の記録の削除と退会のときは、その記録を含むファイルを取り出せなくします。`revoked_at` に時刻を入れ（すでに入っていれば上書きしない）、API88 は `revoked_at` が入った書き出しに署名付き URL を返しません。理由：記録を削除すると `t_export_record` の行が `ON DELETE CASCADE` で消え、あとから「取り出せなくした」と分からなくなるため、`t_export` に時刻で残します。
- 展示が削除されても、この行は残します（`exhibition_id` が NULL になり、`exhibition_title` で何の書き出しかが分かる）。削除後の再依頼はできません（画面は「対象が削除されたため、書き出せません」）。

### t_export_record

書き出しを依頼したときの、展示に入っていた記録の並びと展示用の解説の写しです（`t_exhibition_record` の、依頼の時点の姿）。記録の中身（ひとこと・日付・写真）は写しません。

| 列 | 意味 | 型 | 制約 |
| --- | --- | --- | --- |
| `id` | | `bigint` | 主キー、IDENTITY ALWAYS |
| `export_id` | 書き出し | `bigint` | NOT NULL、`t_export(id)` を参照、ON DELETE CASCADE |
| `record_id` | 記録 | `bigint` | NOT NULL、`t_record(id)` を参照、ON DELETE CASCADE |
| `position` | 依頼時の並び順。書き出しごとに 1 から振る。記録を消して欠けた番号は詰め直さない（その記録を含む書き出しは、その時点で取り出せなくなるため） | `integer` | NOT NULL、Go で検証（1 以上） |
| `commentary` | 依頼時の展示用の解説 | `varchar(200)` | NULL 可 |
| `created_at` | | `timestamptz` | NOT NULL |

インデックス：

- `uk_t_export_record`（`export_id`, `record_id`）
- `uk_t_export_record_position`（`export_id`, `position`）
- `idx_1_t_export_record_record`（`record_id`）。記録を削除するとき、その記録を含む書き出しを引くため

- 追記専用です（`updated_at` は置きません）。
- 記録を削除するときは、記録の行を消す前にこの表から、その記録を含む書き出しを引き、`t_export.revoked_at` に今の時刻を入れて取り出せなくします（[業務ルール：書き出した画像・PDF](../04_ユーザーストーリー/業務ルール.md)、[インフラ設計：書き出した画像と PDF](../11_インフラ設計/README.md)）。記録の行を消すと、この表の行も `ON DELETE CASCADE` で消えます。

## メールの送信停止

### t_email_suppression

メールを送らないアドレスの表です。SES が知らせる永続的なバウンス（Permanent）と苦情のアドレスだけを入れ、一時的なバウンス（Transient）では入れません。書くのはバウンス・苦情の反映（JOB11）、見るのはメールの送信（JOB09。載っているアドレスには送らない）です。

| 列 | 意味 | 型 | 制約 |
| --- | --- | --- | --- |
| `id` | | `bigint` | 主キー、IDENTITY ALWAYS |
| `email` | 送らないメールアドレス | `varchar(254)` | NOT NULL |
| `reason_type` | 止めた理由。`permanent_bounce` は永続的なバウンス、`complaint` は苦情 | `varchar(32)` | NOT NULL、Go で検証（`permanent_bounce`・`complaint`。[ENUM14](./区分値/ENUM14/README.md)） |
| `created_at` | 止めた時刻 | `timestamptz` | NOT NULL |

インデックス：

- `uk_t_email_suppression`（`email`）

- `m_user` への外部キーは張りません。利用者を指す列を持たず、メールアドレスだけで引く表で、退会した人の行はアドレスで消すためです。
- 同じアドレスを何度止めても結果は同じです（JOB11）。行は足すだけで更新しません。
- 退会から 1 か月のデータ削除（I-05）で、退会した人のメールアドレスの行を消します。理由：「1 か月たったらデータを消す」という約束とそろえるため。退会した人にはメールを送らないので、止める記録も要らない（[バッチ設計書：メールを止めた相手](../10_バッチ設計書/README.md#メールを止めた相手)）。
