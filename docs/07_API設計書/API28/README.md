# API28 みんなの記録の取得

## 処理概要

- `GET /records`
- みんなの公開の記録の一覧を返す。タブで「新着」と「フォロー中」を切り替える
- 参照：データモデル「ホームの組み立て方」、APIの約束「一覧の続きの読み込み」、UIS09

## 対応画面

- UIS09 ホーム（みんなの記録。新着／フォロー中）

## ビジネスロジック

- 応答の記録の状態 `status`・記録の種類 `record_type`・公開範囲 `visibility_type`は、値と `_display_name`（表示名）の 2 項目で返す（[APIの約束](../README.md#区分値)）
- タブの切り替えは、クエリ `feed=new|following` で行う。省いたら `new`（新着）。API68 と同じ名前を使う。「フォロー中」はログインが必要で、未ログインでは個人のフォロー情報を取得せず、ログインへ案内する（[UIS09](../../06_画面設計書/UIS09/README.md)）
- 並び順は、記録した時刻（`posted_at`）の新しい順。カーソルには、`posted_at` と記録の公開 ID（`public_id`）を入れ、内部 ID を含めない。続きを読むときは、公開 ID から内部の `id` を引く（データモデル「ホームの組み立て方」。[APIの約束](../README.md#一覧の続きの読み込み)）
- 続きの読み込みの対象。1 回に 20 件で固定し、`cursor` で続きを頼む（APIの約束「一覧の続きの読み込み」）
- 日ごとの件数は返さない。UIS09 の「残り n 件」は、画面が読み込んだ記録だけで数える（[UIS09](../../06_画面設計書/UIS09/README.md)）
- フォロー中は、フォローした人とフォローしたタグの公開の記録。両方に当たった同じ記録は 1 件として出す
- ログインしているときは、ミュートした利用者の記録を自分の一覧から外す
- 共通の除外（ブロックした相手とされた相手・退会受付中と利用停止中と登録が途中の人・運営者が非表示にしたもの・自分だけのもの）を守る。決まりは [一覧と詳細から除くもの](../README.md#一覧と詳細から除くもの)
- 未ログインでも見られる

## DB項目

### 取得

- `t_record`（`status` が `recorded`（下書きでない）で `visibility_type` が `public`（公開）のもの）
- `t_photo`（`target_type` = `record`・`target_id` = 記録の `id`。アイコンは `target_type` = `icon`・`target_id` = `m_user_profile.id`）・`m_user`・`m_user_profile`
- `t_user_follow`・`t_tag_follow`・`t_record_tag`（「フォロー中」の判定。フォローした人の記録と、フォローしたタグの付いた記録）
- `t_user_block`・`t_user_mute`（ログインしているとき、ブロック関係とミュートした利用者の記録を外すため）

## Web API 応答項目の由来

| Parameter Name | Settings | Note |
| --- | --- | --- |
| 記録の項目 | t_record |  |
| 写真 | t_photo | 応答に入れる写真の形 |
| 記録した人 | m_user・m_user_profile | 表示名（`m_user_profile`）・アイコン（`t_photo`。`target_type` = `icon`） |

## エラー処理

- 422 `invalid_format`：`feed` が決めた値（`new`・`following`）以外（`feed` は区分値ではなく、文字列の enum。[API の約束：区分値](../README.md#区分値)）
