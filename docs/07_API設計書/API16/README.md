# API16 自分のプロフィールの取得

## 処理概要

- `GET /profile`
- 保存済みのプロフィール（表示名・自己紹介・推しのタグ・アイコン）を返す
- 参照：API17、API18、UIS32

## 対応画面

- UIS32 プロフィールの編集（初期表示）

## 入出力項目

応答は、保存済みのプロフィールを、保存（API17）の応答と同じ形で返す（API17の応答）。

| 項目 | 意味 |
| --- | --- |
| `display_name` | 表示名。空文字は「表示名なし」（ユーザー名を表示する） |
| `bio` | 自己紹介。空文字は「自己紹介なし」 |
| `oshi_tags` | 推しのタグの名前の配列。`t_user_oshi_tag.position` の順（1 から） |
| `icon` | アイコン。写真の形（下記）で入れ、ないときは `icon` の項目を省く。`null` は使わない |

アイコンなど、応答に入る写真の形は次のとおり。

```json
{
  "id": "3f6c2a9e-8b1d-4c57-9e2a-6d0b7f41a3c8",
  "status": "ready",
  "status_display_name": "使用可",
  "width": 1600,
  "height": 1200,
  "thumbnail_url": "https://...",
  "display_url": "https://..."
}
```

| 項目 | 意味 |
| --- | --- |
| `id` | 写真の公開 ID（UUID v4。内部の bigint は出さない） |
| `status`・`status_display_name` | 写真の状態。値と表示名の 2 つで返す（`processing` アップロード中・`ready` 使用可・`failed` 失敗。[ENUM02](../../08_データモデル/区分値/ENUM02/README.md)） |
| `width`・`height` | 表示用の画像の幅と高さ |
| `thumbnail_url` | 一覧用の小さい画像の署名付き URL |
| `display_url` | 表示用の画像の署名付き URL |

- `status` が `ready`（使用可）でないときは、`width`・`height`・`thumbnail_url`・`display_url` を省く。`null` にはしない
- `status` が `failed`（失敗）の写真は、本人への応答にだけ入れる。ほかの人への応答には入れない

## ビジネスロジック

- アイコンは、下の「応答に入れる写真」の形で入れる。ないときは `icon` の項目を省く
- アイコンの表示は CloudFront の署名付き URL で、`thumbnail_url` を使う。元の写真の URL は応答に入れない。アイコンの写真は、`t_photo` から `target_type` が `icon`・`target_id` がプロフィールの `id`（`m_user_profile.id`）のものとして引く（API17）
- アイコンの加工と位置情報の除去はワーカーが行い、記録の写真と同じ加工をする（API17）

## DB項目

### 取得

- `m_user_profile`（`id`・`display_name`・`bio`）
- `t_user_oshi_tag`・`m_tag`（推しのタグ）
- `t_photo`（アイコン。`target_type` = `icon`・`target_id` = `m_user_profile.id`）

## Web API 応答項目の由来

| Parameter Name | Settings | Note |
| --- | --- | --- |
| display_name / bio | m_user_profile |  |
| oshi_tags | t_user_oshi_tag・m_tag | position の順 |
| icon | t_photo | 応答に入れる写真の形 |

## エラー処理

- なし
