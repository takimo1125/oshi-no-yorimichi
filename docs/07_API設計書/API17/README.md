# API17 プロフィールの保存

## 処理概要

- `PUT /profile`
- プロフィール（表示名・自己紹介・推しのタグ・アイコン）を、送った内容で全体を置き換える

## 対応画面

- UIS32 プロフィールの編集（「保存する」）

## 入出力項目

表示名・自己紹介・推しのタグ・アイコンを、1 回でまとめて送る（UIS32 の「保存する」）。送った内容で、プロフィール全体を置き換える。

要求です。

```json
{
  "display_name": "ゆう",
  "bio": "週末はだいたい推しのところへ。",
  "oshi_tags": ["推しの名前", "作品名"],
  "icon_photo_id": "3f6c2a9e-8b1d-4c57-9e2a-6d0b7f41a3c8"
}
```

| 項目 | 必須 | 意味 |
| --- | --- | --- |
| `display_name` | 必須 | 表示名。30 文字まで。空文字は「表示名なし」にする（ユーザー名を表示する） |
| `bio` | 必須 | 自己紹介。160 文字まで。空文字は「自己紹介なし」にする |
| `oshi_tags` | 必須 | 推しのタグの名前の配列。送った配列で、いまの推しのタグ全体を置き換える。10 個まで、1 つは 30 文字まで（表記をそろえた（NFKC の正規化の）あとの長さで数える）。順番を `t_user_oshi_tag.position` に（1 から）振る。空の配列は「推しなし」にする |
| `icon_photo_id` | 任意 | アイコンにする写真の公開 ID（UUID v4）。`POST /photos`（API18）で発行したもの。省くと、アイコンなし（外す） |

- 値を消すには、空文字（`display_name`・`bio`）か空の配列（`oshi_tags`）を送る。`icon_photo_id` は省く。`null` は使わない
- アイコンを変えないときは、いまのアイコンの写真 ID をそのまま送る。省くとアイコンが外れる
- 応答は、200 と、保存した後のプロフィール（[API16](../API16/README.md) と同じ形）。アイコンはAPI16 の「応答に入れる写真」の形で入れ、ないときは `icon` の項目を省く

## ビジネスロジック

- 表示名は 30 文字まで、自己紹介は 160 文字まで、推しのタグは 10 個まで・1 つは 30 文字まで（NFKC の正規化のあとの長さで数える。[API の約束：文字数などの上限](../README.md#文字数などの上限)）。空文字・空の配列は、それぞれ「なし」にする
- 推しのタグは、送った配列で全体を置き換え、順番を `t_user_oshi_tag.position` に振る。タグの名前は `m_tag.normalized_name` で探し、なければ作る
- アイコンにできる写真は、本人の写真で、付け先の種類 `target_type` が `icon`（アイコン。発行のときに決めたもの。[ENUM15](../../08_データモデル/区分値/ENUM15/README.md)）で、状態 `status` が `failed`（失敗）でないもの（記録・グッズに写真を付けるときと同じ条件。`processing`（アップロード中）でも付けられる。理由：データモデルの `t_photo` の保存のときの決まりにそろえるため）。`target_id` が NULL か、自分のプロフィール（`m_user_profile.id`）のものだけを受け付ける。いま自分のアイコンに使っている写真はそのまま通す。省くとアイコンを外す
- アイコンの写真は、記録にもグッズにも付けない。記録・グッズに写真を付けるときは付け先の種類が `record`・`goods` の写真だけを受け付けるので、`icon` の写真は断られる
- アイコンの保存は、同じトランザクションで、新しいアイコンの写真の `target_id` に `m_user_profile.id`、`position` に 1 を入れる。付ける UPDATE は条件（`target_id IS NULL OR target_id` = 自分のプロフィール）付きで行い、更新できた行数が足りなければ `photo_unavailable` で断る。変えたり外したりした古いアイコンの写真は、`target_id`・`position` を NULL に戻す。付け先のなくなった古い写真は、毎晩の整理（I-04）が消す
- アイコンの形式と大きさの上限は、記録の写真と同じ（JPEG・PNG、1 枚 10 MB（10,485,760 バイト）まで）。発行は API18（`POST /photos`）で、発行の確かめも同じ。切り抜きの操作は作らず、表示で中央を丸く切り取る（`object-fit: cover` と丸い枠）。アイコンの写真は `t_photo` の `target_type` = `icon`・`target_id` = `m_user_profile.id` で持つ

## DB項目

### 取得

- `t_photo`（アイコンの確かめ）
- `m_tag`（`normalized_name` で探す）

### 登録

- `m_tag`（なければ）

### 更新

- `m_user_profile`（`display_name`・`bio`）
- `t_photo`（新しいアイコンに `target_id`・`position` を入れ、外した古いアイコンは NULL に戻す）
- `t_user_oshi_tag`（全体を置き換える）

## エラー処理

- 422 `invalid_input`：項目ごとの誤りは次のとおり。全体の `type` は `invalid_input` で、下の `code` と `pointer` は `errors` の要素に入る。`pointer` の `N` は、送られた順で 0 から数えた番号

| `code` | `pointer` | 起きるとき | 状態コード |
| --- | --- | --- | --- |
| `too_long` | `#/display_name` | 31 文字以上 | 422 |
| `too_long` | `#/bio` | 161 文字以上 | 422 |
| `too_many` | `#/oshi_tags` | 11 個以上 | 422 |
| `required` | `#/oshi_tags/N` | タグの名前が空、または空白だけ | 422 |
| `too_long` | `#/oshi_tags/N` | 1 つが 31 文字以上（NFKC の正規化のあと） | 422 |
| `photo_unavailable` | `#/icon_photo_id` | 本人の写真でない・付け先の種類が `icon`（アイコン）でない・`status` が `failed`（失敗）・ほかの付け先に付いている | 422 |

- `too_long`・`too_many`・`required` は、ほかの API と同じ共通の名前で、どの項目かは `pointer` で区別する（[エラーの名前](../README.md#エラーの名前)）
- `photo_unavailable` は、記録・グッズに写真を付けるときと同じ名前で、`pointer` だけが `#/icon_photo_id` になる
