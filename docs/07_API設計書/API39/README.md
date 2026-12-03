# API39 ユーザーのページの取得

## 処理概要

- `GET /users/{user_name}`
- その利用者のプロフィールと、フォロー数・フォロワー数、フォロー中かどうかなどを返す。あわせて、その利用者の公開 ID（`id`）と、自分がその利用者をミュートしているか（`is_muted`）・ブロックしているか（`is_blocking`）も返す。理由：UIM04・UIS23 が `user_actions_muted`・`user_posts_muted`・`user_blocked` の状態を決めるため、また通報（[API62](../API62/README.md)・[API63](../API63/README.md)）の `target_id` に、その利用者の公開 ID が要るため
- 参照：データモデル「m_user」、UIS23

## 対応画面

- UIS23 ユーザーのページ（初期表示）

## ビジネスロジック

- 公開 ID（`id`）は `m_user.public_id`。`is_muted`・`is_blocking` は、ログインしているときだけ、自分の `t_user_mute`・`t_user_block` の行があるかで決める。未ログインでは省く。自分のページでは省く
- 他人のページは公開のものだけを出す。自分だけの記録のタイトル・一覧用の小さい画像・件数は出さない
- フォロー数・フォロワー数は、退会受付中・利用停止中・登録が途中の人と、ブロック関係の人を数えない。フォロー数は人のフォローだけ（タグは数えない）
- ブロックされている相手・退会受付中・利用停止中・登録が途中の人のページは 404（[一覧と詳細から除くもの](../README.md#一覧と詳細から除くもの)）。ブロックしている相手のページは、内容を出さずブロック中と解除の操作だけを出す

## DB項目

### 取得

- `m_user`・`m_user_profile`
- `t_user_follow`（フォロー数・フォロワー数・フォロー中かどうか）
- `t_user_block`（ブロック関係の人を、フォロー数・フォロワー数から除くため。ページを 404 にするかの判定と、`is_blocking` にも使う）
- `t_user_mute`（`is_muted`）
- `t_user_oshi_tag`・`m_tag`
- `t_photo`（アイコン。`target_type` = `icon`・`target_id` = `m_user_profile.id`）

## Web API 応答項目の由来

| Parameter Name | Settings | Note |
| --- | --- | --- |
| プロフィール | m_user・m_user_profile | 表示名・自己紹介は `m_user_profile` |
| 推しのタグ | t_user_oshi_tag・m_tag |  |
| アイコン | t_photo | 応答に入れる写真の形 |
| 公開 ID | m_user | `public_id` |
| ミュートしているか・ブロックしているか | t_user_mute・t_user_block | 自分の行があるか |
| フォロー数・フォロワー数 | `t_user_follow` | 数え方は業務ルールの決まり |

## エラー処理

- 404：対象が見つからない。他人の「自分だけ」のものも 404
