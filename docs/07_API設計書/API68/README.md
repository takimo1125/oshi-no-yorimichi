# API68 みんなの展示の取得

## 処理概要

- `GET /exhibitions`
- みんなの公開の展示の一覧を返す。タブで「新着」と「フォロー中」を切り替える
- 参照：UIS50

## 対応画面

- UIS50 みんなの展示（新着／フォロー中）

## ビジネスロジック

- 応答の公開範囲 `visibility_type`は、値と `_display_name`（表示名）の 2 項目で返す（[APIの約束](../README.md#区分値)）
- タブの切り替えは、クエリ `feed=new|following` で行う。省いたら `new`（新着）。API28 と同じ名前を使う。「フォロー中」はログインが必要で、未ログインではログインへ案内する（[UIS50](../../06_画面設計書/UIS50/README.md)）
- 認証は任意。未ログインでも読める。ログインしているときだけ、自分のブロック・ミュートを当てる
- 続きの読み込みの対象。1 回に 20 件で固定し、`cursor` で続きを頼む
- 並び順は、はじめて公開した時刻（`first_published_at`）の新しい順（同じ時刻は `id` の大きい順）。`created_at` の順ではない。理由：[t_exhibition のインデックス](../../08_データモデル/README.md#t_exhibition)（`idx_2_t_exhibition_public`、みんなの展示用）の並びに合わせるため
- 自分だけの展示は出さない（本人のものでも出さない）。他人に見える記録が 0 件の展示も出さない
- 除外の決まりは [一覧と詳細から除くもの](../README.md#一覧と詳細から除くもの) のとおり。ブロックした相手と、ブロックされた相手（両方向）の展示は出さない。ミュートした利用者の展示は、自分の一覧からだけ外す
- 表紙と記録の数は、見える記録だけで決める（API41 と同じ）

## DB項目

### 取得

- `t_exhibition`
- `t_record`・`t_photo`（`target_type` = `record`・`target_id` = 記録の `id`。アイコンは `target_type` = `icon`・`target_id` = `m_user_profile.id`）・`m_user`・`m_user_profile`
- `t_user_block`（ブロックした相手とされた相手の展示を除くため）
- `t_user_mute`（ミュートした利用者の展示を自分の一覧から外すため）

## Web API 応答項目の由来

| Parameter Name | Settings | Note |
| --- | --- | --- |
| 展示の項目 | `t_exhibition` |  |
| 表紙・記録の数 | `t_record`・`t_photo` | 見える記録だけ |
| 作者 | `m_user`・`m_user_profile` | 表示名（`m_user_profile`）・アイコン（`t_photo`。`target_type` = `icon`） |

## エラー処理

- 422 `invalid_format`：`feed` が決めた値（`new`・`following`）以外（`feed` は区分値ではなく、文字列の enum。[API の約束：区分値](../README.md#区分値)）
