# 推しのよりみち

推し活の写真と記録を残して、ほかのファンの記録も眺められる Web サービス

## サービスコンセプト

推し活の写真が、カメラロールや SNS に埋もれず、いつでも見返せる場所を作ります。日常の写真 1 枚とひとことを主役にします。

- 写真や短い文章で記録を残す。記録ごとに「公開」か「自分だけ」を選ぶ
- 公開の記録・展示を、登録しなくても眺められる
- お気に入りの記録を選んで解説を添える「テーマ展示」を作れる
- 週末便・お迎え記念日・月別ページ・週刊ギャラリーで、見返すきっかけを届ける

主な利用者は、声優・VTuber・アニメなどを推しているファンです。くわしくは [サービス概要](docs/01_キャッチアップ/サービス概要.md) と [前提と制約](docs/01_キャッチアップ/前提と制約.md) にあります。

## 技術

バックエンド Go（Gin）／フロントエンド Next.js／DB PostgreSQL／Redis（二重処理の防止・レート制限）／インフラ AWS（Terraform）／CI/CD GitHub Actions／トレース OpenTelemetry／認証・決済 Cognito・Stripe

## フォルダ階層[^md-folder]

```
.
├── backend          # Go のコード
├── frontend         # Next.js のコード
├── infrastructure   # Terraform のコード
├── docs             # 設計書（読む順と使い分けは AGENTS.md の表）
│   ├── 01_キャッチアップ     # 入口、サービス概要、前提と制約
│   ├── 02_環境構築           # 手元の開発環境
│   ├── 03_開発規約           # フロントエンド・バックエンドの作り方
│   ├── 04_ユーザーストーリー # 機能一覧、業務ルール、ペルソナ、ストーリー
│   ├── 05_UI設計             # Figma へのリンク、デザインシステム
│   ├── 06_画面設計書         # 画面ごとの動き・遷移・入力チェック
│   ├── 07_API設計書          # API 仕様書と型の作り方
│   ├── 08_データモデル       # DB の表と列、ER 図
│   ├── 09_IF設計書           # 外部との連携
│   ├── 10_バッチ設計書       # バッチと非同期処理
│   ├── 11_インフラ設計       # AWS の構成・環境・デプロイ
│   ├── 12_ADR                # 設計判断（後から変えにくく、ほかの案があったもの）の理由
│   ├── 13_規約原稿           # 利用規約・プライバシーポリシー・特商法表記
│   ├── agents                # AI エージェント向けの設定
│   └── GLOSSARY.md           # 用語集
├── .agents          # Skill とフック（.claude/skills はここへのリンク）
├── AGENTS.md        # AI エージェント向けの作業ルール
└── CLAUDE.md
```

画面デザインは [Figma「推しのよりみち（最新）」](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF) にあります。API の仕様書（OpenAPI）は、Go のコードの注釈から作ります。

## コード体系

| 種別 | 接頭辞 | 例 |
| --- | --- | --- |
| 標準画面 | UIS | UIS01 |
| モーダル画面 | UIM | UIM01 |
| Web API | API | API01 |
| 外部への送信[^md-if-definition] | IFS | IFS01 |
| 外部からの受信[^md-if-definition] | IFR | IFR01 |
| バッチ[^md-program-design] | BAT | BAT01 |
| 非同期処理（SQS のワーカーの仕事）[^md-program-design] | JOB | JOB01 |
| 区分値[^md-enum] | ENUM | ENUM01 |
| ADR | ADR- | ADR-0001（数字は 4 桁。[12_ADR](docs/12_ADR/README.md)） |
| 機能 | 分類の英字 A〜I ＋ `-` ＋ 2 桁 | A-01（正本は [機能一覧](docs/04_ユーザーストーリー/機能一覧.md)） |
| ストーリー | 機能 ID ＋ `-` ＋ 枝番 | A-01-1（正本は [ストーリー](docs/04_ユーザーストーリー/ストーリー/)） |

- 数字は 2 桁以上。99 の次は 100 にし、桁をそろえるために付け直さない。API はすでに API95 まであり、2 桁では足りなくなるため。足すときは、種別ごとの最大番号の次を付ける。消したら欠番にし、付け直さない（コード・コミット・ほかの設計書から参照された ID が変わらないようにするため）
- 同じ画面の状態違い（0 件・フォロー済みなど）は、1 つの ID にまとめる
- 外部への送信は、AWS の外のサービスを呼ぶもの（Stripe の API・Slack の通知・メールの送信）、外部からの受信は Stripe の Webhook のように外から呼ばれるもの。AWS の中のサービス（S3・SQS・Cognito など）は連携に数えず、[インフラ設計](docs/11_インフラ設計/README.md) に書く。ただし、利用者に届くメールの送信（SES）は IFS に数える
- BAT の番号は、[機能一覧](docs/04_ユーザーストーリー/機能一覧.md#i-決まった時刻に動く処理) の I-01 などとは別に振る。I は機能の ID、BAT は設計書の ID。AWS Batch のジョブは BAT、SQS のワーカーの仕事は JOB
- 画面以外の番号は、API は [URLリソース設計](docs/07_API設計書/URLリソース設計.md)、IFS・IFR は [IF 設計書](docs/09_IF設計書/README.md)、BAT・JOB は [バッチ設計書](docs/10_バッチ設計書/README.md)、ENUM は [データモデル](docs/08_データモデル/README.md) で振る

[^md-folder]: [Markdown設計ドキュメント規約「フォルダ階層の推奨」](https://future-architect.github.io/arch-guidelines/documents/forMarkdown/markdown_design_document.html#フォルダ階層の推奨)
[^md-program-design]: [同「プログラム設計書（バッチ、非同期タスクなど）」](https://future-architect.github.io/arch-guidelines/documents/forMarkdown/markdown_design_document.html#プログラム設計書-バッチ、非同期タスクなど)
[^md-if-definition]: [同「I/F 定義書」](https://future-architect.github.io/arch-guidelines/documents/forMarkdown/markdown_design_document.html#i-f-定義書)
[^md-enum]: [同「区分値」](https://future-architect.github.io/arch-guidelines/documents/forMarkdown/markdown_design_document.html#区分値)
