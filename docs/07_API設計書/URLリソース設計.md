# URLリソース設計

「推しのよりみち」の Web API の URL リソース設計です。リソースごとに、URI と HTTP method を定義します。

## コード体系と採番

- Web API のコードは `API` で、番号は 2 桁の連番にします（リポジトリ直下の README「コード体系」）。この表の行の並び順（リソースごと、上から順）に `API01` から振ります。
- 採番した番号は、あとから変えません。API を消すときは、その番号を欠番にします。
- 各行の個別設計書は、このフォルダの `API01` のような ID 名のフォルダの中の `README.md` です。行とファイルは 1 対 1 に対応し、表の API 番号から個別設計書へリンクで飛べます。
- パスは `/api/v1` を省いて書きます。パスの決まり（kebab-case・複数形・メソッドの使い分け）は [API 設計書の README](./README.md#パスと版) が正本です。
- ヘルスチェック（`GET /health`・`GET /healthz`）は `/api` の外にあり、リソースではないため、この表には入れません。Stripe の Webhook は外部からの受信（IFR）として別に扱い、API には数えません。

## auth（認証）

| API | URI | HTTP method | 説明 |
| --- | --- | --- | --- |
| [API01](./API01/README.md) | /auth/signups/email | POST | メールアドレスで新規登録を始める（確認コードを送る） |
| [API02](./API02/README.md) | /auth/signups/email/confirm | POST | メール登録の確認コードを入力し、登録を完了する |
| [API03](./API03/README.md) | /auth/signups/email/resend | POST | メール登録の確認コードを送り直す |
| [API04](./API04/README.md) | /auth/signups/google/complete | POST | Googleでの新規登録を完了する |
| [API05](./API05/README.md) | /auth/google/authorization-url | GET | Googleログイン用の認可URLを作る |
| [API06](./API06/README.md) | /auth/google/exchange | POST | Googleの認可コードをトークンに交換する（戻り先の処理） |
| [API07](./API07/README.md) | /auth/login | POST | ログインする |
| [API08](./API08/README.md) | /auth/logout | POST | ログアウトする |
| [API09](./API09/README.md) | /auth/refresh | POST | リフレッシュトークンでアクセストークンを更新する |
| [API10](./API10/README.md) | /auth/password-resets | POST | パスワード再設定の確認コードを送る |
| [API11](./API11/README.md) | /auth/password-resets/confirm | POST | 確認コードで新しいパスワードを設定する |
| [API12](./API12/README.md) | /auth/session | GET | ログイン中の自分の状態を取得する |
| [API13](./API13/README.md) | /auth/methods | GET | 自分のログイン方法の一覧を取得する |
| API14 | — | — | 欠番（メールアドレスとパスワードの追加は、パスワード再設定の流れ（API10・API11）で行う） |
| [API15](./API15/README.md) | /auth/methods/{provider} | DELETE | ログイン方法を1つ解除する |
| [API93](./API93/README.md) | /auth/signup-ticket | GET | Googleでの登録の途中の情報（伏せたメールアドレス）を取得する |

## profile（プロフィール）

| API | URI | HTTP method | 説明 |
| --- | --- | --- | --- |
| [API16](./API16/README.md) | /profile | GET | 自分のプロフィールを取得する |
| [API17](./API17/README.md) | /profile | PUT | 自分のプロフィールを保存する（全体を置き換える） |

## photos（写真）

| API | URI | HTTP method | 説明 |
| --- | --- | --- | --- |
| [API18](./API18/README.md) | /photos | POST | 写真のアップロードを発行する（署名付きPOSTを返す） |

## drafts（下書き）

| API | URI | HTTP method | 説明 |
| --- | --- | --- | --- |
| [API19](./API19/README.md) | /drafts | GET | 自分の下書きの一覧を取得する |
| [API20](./API20/README.md) | /drafts/{draft_id} | GET | 自分の下書きを1件取得する |
| [API21](./API21/README.md) | /drafts | POST | 下書きを作成する |
| [API22](./API22/README.md) | /drafts/{draft_id} | PUT | 下書きを更新する |
| [API23](./API23/README.md) | /drafts/{draft_id} | DELETE | 下書きを削除する |

## records（記録）

| API | URI | HTTP method | 説明 |
| --- | --- | --- | --- |
| [API24](./API24/README.md) | /me/records | GET | 自分の記録の一覧を取得する |
| [API25](./API25/README.md) | /records | POST | 記録を作成する |
| [API26](./API26/README.md) | /records/{record_id} | PUT | 自分の記録を更新する |
| [API27](./API27/README.md) | /records/{record_id} | DELETE | 自分の記録を削除する |
| [API28](./API28/README.md) | /records | GET | 公開されている記録の一覧を取得する |
| [API29](./API29/README.md) | /records/{record_id} | GET | 記録を1件取得する |

## goods（グッズ）

| API | URI | HTTP method | 説明 |
| --- | --- | --- | --- |
| [API30](./API30/README.md) | /goods | GET | 自分のグッズの一覧を取得する |
| [API31](./API31/README.md) | /goods | POST | グッズを作成する |
| [API32](./API32/README.md) | /goods/{goods_id} | GET | グッズを1件取得する |
| [API33](./API33/README.md) | /goods/{goods_id} | PUT | 自分のグッズを更新する |
| [API34](./API34/README.md) | /goods/{goods_id} | DELETE | 自分のグッズを削除する |

## tags（タグ）

| API | URI | HTTP method | 説明 |
| --- | --- | --- | --- |
| [API37](./API37/README.md) | /tags | GET | タグを検索する（`q` は必須） |
| [API35](./API35/README.md) | /tags/{tag_name} | GET | タグの情報を取得する |
| [API36](./API36/README.md) | /tags/{tag_name}/records | GET | そのタグが付いた記録の一覧を取得する |

## users（利用者）

| API | URI | HTTP method | 説明 |
| --- | --- | --- | --- |
| [API38](./API38/README.md) | /users | GET | 利用者を検索する（`q` は必須） |
| [API39](./API39/README.md) | /users/{user_name} | GET | 利用者を1人取得する |
| [API40](./API40/README.md) | /users/{user_name}/records | GET | その利用者の記録の一覧を取得する |
| [API41](./API41/README.md) | /users/{user_name}/exhibitions | GET | その利用者の展示の一覧を取得する |

## follows（フォロー）

| API | URI | HTTP method | 説明 |
| --- | --- | --- | --- |
| [API42](./API42/README.md) | /user-follows/{user_name} | POST | 利用者をフォローする |
| [API43](./API43/README.md) | /user-follows/{user_name} | DELETE | 利用者のフォローを外す |
| [API44](./API44/README.md) | /tag-follows/{tag_name} | POST | タグをフォローする |
| [API45](./API45/README.md) | /tag-follows/{tag_name} | DELETE | タグのフォローを外す |
| [API91](./API91/README.md) | /tag-follows | GET | 自分がフォローしているタグの一覧を取得する |

## blocks（ブロック）

| API | URI | HTTP method | 説明 |
| --- | --- | --- | --- |
| [API46](./API46/README.md) | /blocks | GET | ブロックしている利用者の一覧を取得する |
| [API47](./API47/README.md) | /blocks/{user_name} | POST | 利用者をブロックする |
| [API48](./API48/README.md) | /blocks/{user_name} | DELETE | 利用者のブロックを外す |

## mutes（ミュート）

| API | URI | HTTP method | 説明 |
| --- | --- | --- | --- |
| [API49](./API49/README.md) | /mutes | GET | ミュートしている利用者の一覧を取得する |
| [API50](./API50/README.md) | /mutes/{user_name} | POST | 利用者をミュートする |
| [API51](./API51/README.md) | /mutes/{user_name} | DELETE | 利用者のミュートを外す |

## likes（いいね）

| API | URI | HTTP method | 説明 |
| --- | --- | --- | --- |
| [API52](./API52/README.md) | /records/{record_id}/likes | POST | 記録にいいねを付ける |
| [API53](./API53/README.md) | /records/{record_id}/likes | DELETE | 記録のいいねを外す |
| [API54](./API54/README.md) | /exhibitions/{exhibition_id}/likes | POST | 展示にいいねを付ける |
| [API55](./API55/README.md) | /exhibitions/{exhibition_id}/likes | DELETE | 展示のいいねを外す |

## records/{record_id}/comments（記録のコメント）

| API | URI | HTTP method | 説明 |
| --- | --- | --- | --- |
| [API56](./API56/README.md) | /records/{record_id}/comments | GET | 記録のコメントの一覧を取得する |
| [API57](./API57/README.md) | /records/{record_id}/comments | POST | 記録にコメントを投稿する |
| [API58](./API58/README.md) | /records/{record_id}/comments/{comment_id} | DELETE | 記録のコメントを削除する |

## exhibitions/{exhibition_id}/comments（展示のコメント）

| API | URI | HTTP method | 説明 |
| --- | --- | --- | --- |
| [API59](./API59/README.md) | /exhibitions/{exhibition_id}/comments | GET | 展示のコメントの一覧を取得する |
| [API60](./API60/README.md) | /exhibitions/{exhibition_id}/comments | POST | 展示にコメントを投稿する |
| [API61](./API61/README.md) | /exhibitions/{exhibition_id}/comments/{comment_id} | DELETE | 展示のコメントを削除する |

## reports（通報）

| API | URI | HTTP method | 説明 |
| --- | --- | --- | --- |
| [API62](./API62/README.md) | /reports | POST | 通報を投稿する |
| [API63](./API63/README.md) | /reports | GET | 対象への自分の通報を取得する（通報済みなら 1 件、まだなら 0 件の一覧） |

## exhibitions（展示）

| API | URI | HTTP method | 説明 |
| --- | --- | --- | --- |
| [API64](./API64/README.md) | /me/exhibitions | GET | 自分の展示の一覧を取得する |
| [API65](./API65/README.md) | /exhibitions | POST | 展示を作成する |
| [API66](./API66/README.md) | /exhibitions/{exhibition_id} | PUT | 自分の展示を更新する |
| [API67](./API67/README.md) | /exhibitions/{exhibition_id} | DELETE | 自分の展示を削除する |
| [API68](./API68/README.md) | /exhibitions | GET | 公開されている展示の一覧を取得する |
| [API69](./API69/README.md) | /exhibitions/{exhibition_id} | GET | 展示を1件取得する |

## weekly-galleries（週刊ギャラリー）

| API | URI | HTTP method | 説明 |
| --- | --- | --- | --- |
| [API70](./API70/README.md) | /weekly-galleries/{week}（`{week}` に `latest` を渡すと最新の週） | GET | その週の週刊ギャラリーを取得する |

## monthly-pages（月別ページ）

| API | URI | HTTP method | 説明 |
| --- | --- | --- | --- |
| [API71](./API71/README.md) | /monthly-pages/{month}（`{month}` に `latest` を渡すと最新の月） | GET | その月の自分の月別ページを取得する |

## notifications（通知）

| API | URI | HTTP method | 説明 |
| --- | --- | --- | --- |
| [API72](./API72/README.md) | /notifications | GET | 自分の通知の一覧を取得する |
| [API73](./API73/README.md) | /notifications/unread-count | GET | 自分の通知の未読数を取得する |
| [API74](./API74/README.md) | /notifications/{notification_id} | PUT | 通知を1件既読にする |

## notification-settings（通知の設定）

| API | URI | HTTP method | 説明 |
| --- | --- | --- | --- |
| [API75](./API75/README.md) | /notification-settings | GET | 自分の通知の設定を取得する |
| [API76](./API76/README.md) | /notification-settings | PUT | 自分の通知の設定を保存する |

## unsubscriptions（配信停止）

| API | URI | HTTP method | 説明 |
| --- | --- | --- | --- |
| API77 | — | — | 欠番（週末便メールの配信停止は、ログインしてから [API76](./API76/README.md) で行う。理由：トークンをパスや本文に載せず、ほかの API と同じログインの確かめで済ませるため） |
| API78 | — | — | 欠番（週末便メールの配信停止は、ログインしてから [API76](./API76/README.md) で行う。理由：トークンをパスや本文に載せず、ほかの API と同じログインの確かめで済ませるため） |

## legal-documents（規約の本文）

| API | URI | HTTP method | 説明 |
| --- | --- | --- | --- |
| [API79](./API79/README.md) | /legal-documents/{document_type} | GET | 規約の本文を取得する |

## legal-consents（規約への同意）

| API | URI | HTTP method | 説明 |
| --- | --- | --- | --- |
| [API80](./API80/README.md) | /legal-consents | POST | 規約への同意を記録する |

## legal-revision-acknowledgements（規約の改定のお知らせ）

| API | URI | HTTP method | 説明 |
| --- | --- | --- | --- |
| [API81](./API81/README.md) | /legal-revision-acknowledgements | POST | 規約の改定のお知らせを確認したことを記録する |

## withdrawal（退会）

| API | URI | HTTP method | 説明 |
| --- | --- | --- | --- |
| [API82](./API82/README.md) | /withdrawal | POST | 退会を申し込む |
| [API83](./API83/README.md) | /withdrawal | DELETE | 退会を取り消す |

## billing（展示プラスの契約）

| API | URI | HTTP method | 説明 |
| --- | --- | --- | --- |
| [API84](./API84/README.md) | /billing | GET | 自分の展示プラスの契約の状態を取得する |
| [API85](./API85/README.md) | /billing/checkout-sessions | POST | 展示プラスのCheckoutセッションを作成する |
| [API86](./API86/README.md) | /billing/portal-sessions | POST | 展示プラスの顧客ポータルセッションを作成する |
| [API90](./API90/README.md) | /billing/portal/return | POST | 顧客ポータルから戻ったことを記録し、契約を取り直す |
| [API94](./API94/README.md) | /billing/checkout/expire | POST | 申し込みの中断を反映する（前の Checkout のセッションを失効させる） |
| [API95](./API95/README.md) | /billing/checkout/confirm | POST | 24 時間をすぎた申し込みの状況を Stripe に確かめる |

## exports（書き出し）

| API | URI | HTTP method | 説明 |
| --- | --- | --- | --- |
| [API87](./API87/README.md) | /exports | POST | データの書き出しを申し込む |
| [API88](./API88/README.md) | /exports/{export_id} | GET | 書き出しの状態を1件取得する |
| [API89](./API89/README.md) | /exports/{export_id}/retries | POST | 書き出しを再試行する |

## code-values（区分値）

| API | URI | HTTP method | 説明 |
| --- | --- | --- | --- |
| [API92](./API92/README.md) | /code-values | GET | 区分値の一覧を取得する |
