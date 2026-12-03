# API12 自分の状態の取得

## 処理概要

- `GET /auth/session`
- ログイン中の利用者の状態（退会中・規約の再同意待ち・削除予定日時など）と、まだ見ていない規約の改定のお知らせ（`legal_revision_notices`）を返す。規約の再同意待ちのときは、どの文書の再同意が要るか（`reconsent_document_types`）も返す。利用停止の人には状態を返さず、403 `account_suspended` で拒否する。理由：[拒否したときの応答](../README.md#拒否したときの応答)の「状態にかかわらず通す API」が通すのは退会中と再同意待ちだけで、利用停止には通す API がないため。退会中の利用者には、展示プラスの契約が終わっていないか（`has_ongoing_subscription`）も返す。Next.js と Gin が、進める画面を決めるために使う
- 参照：READMEの認証とセッション「Gin がリクエストごとにすること」「拒否したときの応答」、データモデル「m_user」「判定」「t_user_legal_revision_ack」

## 対応画面

- 全画面共通（ログインと再同意の確認）、UIS51 退会の取消し（初期表示）、UIS01 トップページ（ログイン済みならホームへ）、UIM19 規約の改定のお知らせ（ログインした直後に出すかの判定）

## ビジネスロジック

- 利用者の状態は `m_user` の時刻の列（`suspended_at`・`withdrawal_requested_at`）と、規約の版と同意の記録の表から導く。「規約の再同意待ち」は `m_user` の列にしない
- この API は、退会中でも再同意待ちでも通す
- 再同意が要る文書（`reconsent_document_types`）：再同意待ちの文書の種類（`document_type`。`terms`・`privacy`）の配列。文書ごとに、「`is_reconsent_required` が true で施行済みの最新の版」以上の版への同意が 1 件もなければ、その文書を入れる（[データモデル：判定](../../08_データモデル/README.md#判定)）。片方だけなら 1 件、両方なら 2 件になる。UIS08 は、この配列で `legal_reconsent_terms_only`・`legal_reconsent_privacy_only` と、両方の再同意の表示を振り分ける。再同意待ちでないときは省く
- 展示プラスの契約が終わっていないか（`has_ongoing_subscription`。退会中の利用者にだけ返し、それ以外は省く）：その利用者の `t_subscription` の行があり、`status` が終わった状態（`canceled`・`incomplete_expired`）でも NULL でもなければ true、それ以外は false。退会の受付の時点の契約ではなく、いまの状態で判断する。理由：`t_subscription` はいまの状態の写しだけを持ち、受付の時点の契約はあとから分からないため。判断の基準は、取り直す契約の選び方（[IFR01](../../09_IF設計書/IFR01/README.md)）が終わった状態としている値に合わせる。UIS51 が、退会を取り消しても自動更新は止まったままであることの案内を出すかの判断に使う
- 規約の改定のお知らせ（`legal_revision_notices`）：周知中（周知を始めた日時 `announced_at` が現在以前。重要な変更は原則として施行の 14 日前から。[ADR-0014](../../12_ADR/0014-規約の版をDBに持ちlegalpublishで足してその場で知らせる.md)）で、まだ施行していない（`effective_at` が現在より後）版のうち、その利用者の `t_user_legal_revision_ack` の行がないものを、1 件ずつ返す。1 件に、文書の種類（`document_type`。`terms` か `privacy`）・版の ID（`legal_document_version_id`）・施行日時（`effective_at`。日本時間）を入れる。なければ、空の配列を返す
- Next.js は、ログインした直後に、この一覧が空でなければ UIM19 を出す。「確認しました」で [API81](../API81/README.md) を呼び、見たことを記録する。記録したあとは、同じ版が一覧に出なくなる
- Gin がリクエストごとに確かめる順：(1) `Authorization: Bearer` のアクセストークンの署名を Cognito の公開鍵で検証する。有効期限・発行元・アプリクライアント・トークンの用途（`access`）も確かめる。(2) `sub` からサービスの利用者を DB で引く。(3) 利用者の状態を DB で確かめる。順は 利用停止 → 退会中 → 規約の再同意待ち。(4) 利用者の行にある「この時刻より前のログインは無効」の時刻と、アクセストークンの `auth_time` を比べ、`auth_time` が古ければ拒否する。Gin は Cookie を読まず、見るのは `Authorization: Bearer` ヘッダーのトークンだけ。ログインしているかどうかの最終的な判定は Gin が行い、Next.js が見るのは Cookie の有無だけ
- 拒否したときの応答の形：本文は共通の形（`type`・`title`・`errors`、`Content-Type` は `application/problem+json`）。状態による拒否はどれも項目に結び付かないので、`errors` には 1 件だけ入れ、`pointer` は省き、`code` は `type` と同じ値にする。401 は「トークンがない・使えない」の意味に限り、利用者の状態による拒否には使わない。削除対象になった利用者は 401 にする（退会したかどうかを明かさない）。振り分けは `lib/api` の 1 か所で行う
- 状態の判定結果と Next.js の動き：利用停止は 403 `account_suspended` で、Cookie を消して UIS05（`suspended=1`）へ。退会中は 403 `withdrawal_pending` で UIS51 へ。規約の再同意待ちは 403 `reconsent_required` で UIS08 へ（`return_to` 付き）。直近 10 分以内のログインが要る操作は 403 `reauthentication_required` で UIS05（`login_required`）へ。トークンがない・検証に失敗・`auth_time` が「無効」の時刻より古い・削除対象の利用者は 401 `unauthenticated` で、Cookie を消して未ログインとして扱う
- 状態にかかわらず通す API：退会中は、自分の状態の取得・退会の取り消し・ログアウト・更新。再同意待ちは、自分の状態の取得・規約本文の取得・同意の記録・ログアウト・更新・未ログインでも見られる公開の読み取り
- Cookie の消し方：Server Component は Cookie を書けないため、Server Component で 401（`unauthenticated`）や 403 の `account_suspended` を受けて Cookie を消す必要があるときは、Cookie を消すだけの Route Handler `GET /auth/clear?to=<同じサイト内のパス>` へリダイレクトする。この Route Handler が両方の Cookie を消してから `to` のパスへリダイレクトする。`to` は同じサイト内のパスだけ受け付ける

## DB項目

### 取得

- `m_user`
- `t_user_legal_consent`・`m_legal_document_version`（再同意待ちの判定）
- `m_legal_document_version`・`t_user_legal_revision_ack`（まだ見ていない規約の改定のお知らせ）
- `t_subscription`（退会中の利用者の、展示プラスの契約が終わっていないか。`status`）

## Web API 応答項目の由来

| Parameter Name | Settings | Note |
| --- | --- | --- |
| username など | m_user |  |
| display_name など | m_user_profile |  |
| 再同意待ちかどうか | t_user_legal_consent・m_legal_document_version から導く | m_user の列には持たない |
| reconsent_document_types | t_user_legal_consent・m_legal_document_version（`document_type`）から導く | 文書ごとの再同意待ちの判定の結果。再同意待ちでないときは省く |
| has_ongoing_subscription | t_subscription の行の有無と `status` から導く | 退会中の利用者にだけ返す。`canceled`・`incomplete_expired`・NULL は終わった（まだ契約がない）扱い。いまの状態で判断する |
| legal_revision_notices（document_type・legal_document_version_id・effective_at） | m_legal_document_version のうち、周知中でまだ施行しておらず、その利用者の t_user_legal_revision_ack がない版 | `legal_document_version_id` は版の公開 ID（`public_id`）。施行日時は日本時間（`+09:00`）の文字列で返す |

## エラー処理

- なし
