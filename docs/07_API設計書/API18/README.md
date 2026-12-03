# API18 写真のアップロードの発行

## 処理概要

- `POST /photos`
- 選んだ写真の一覧（種類と大きさ）を受け取り、写真の行を「アップロード中」（`status` が `processing`）で作って、写真ごとの署名付き POST を返す。ブラウザは署名付き POST で S3 へ直接送る

## 対応画面

- UIS11 記録の作成・UIS12 記録の編集・UIS20 グッズの登録・UIS21 グッズ情報の編集・UIM02 グッズを選ぶ（写真を追加）、UIS32 プロフィールの編集（アイコン）

## 入出力項目

ブラウザは、選んだ写真の一覧（種類と大きさ）を送る。Gin は、写真の行を「アップロード中」（`status` が `processing`）で作り、写真ごとの署名付き POST を返す。

要求です。1 回で 1〜10 枚を頼める。`photos` が 0 件（空の配列）のときは、422 `required` を返す。`target_type` は最上位に 1 つ置き、必須。1 回で頼んだ写真は、すべて同じ付け先の種類になる。

```json
{
  "target_type": "record",
  "photos": [
    { "content_type": "image/jpeg", "size": 2400000 }
  ]
}
```

| 項目 | 意味 |
| --- | --- |
| `target_type` | 写真の付け先の種類（最上位に 1 つ）。値で送る：`record` 記録（下書きも含む）・`goods` グッズ・`icon` アイコン（[ENUM15](../../08_データモデル/区分値/ENUM15/README.md)）。発行のときに決まり、あとから変えられない。応答には入れない |
| `content_type` | `image/jpeg` か `image/png` |
| `size` | 大きさ（バイト）。10 MB（10,485,760 バイト。10 × 1024 × 1024）まで |

応答は 201 で、写真ごとに 1 つ返す。作成の応答は、読む GET と同じ形にする決まりだが（[作成・更新の応答](../README.md#作成更新の応答)）、この API は例外で、アップロードの手続きに要るものだけを返す。発行した直後の写真は、いつも「アップロード中」なので、状態は返さない。

```json
{
  "photos": [
    {
      "id": "3f6c2a9e-8b1d-4c57-9e2a-6d0b7f41a3c8",
      "upload": {
        "url": "https://...",
        "fields": { "key": "..." }
      },
      "expires_at": "2026-11-14T10:15:00+09:00"
    }
  ]
}
```

| 項目 | 意味 |
| --- | --- |
| `id` | 写真の公開 ID（UUID v4。内部の bigint は出さない）。記録やグッズに付けるときに送る |
| `upload.url` | ブラウザが S3 に送るフォームの送り先 |
| `upload.fields` | ブラウザが S3 に送るフォームの項目 |
| `expires_at` | 署名付き POST の期限。発行から 15 分 |

## 処理シーケンス

```mermaid
sequenceDiagram
  actor U as 利用者
  participant Next as Next.js
  participant Gin as Gin (API18)
  participant DB as DB
  participant S3 as S3
  U->>Next: 操作
  Next->>Gin: POST /photos
  Gin->>DB: 取得・登録・更新（「DB項目」のとおり）
  Gin->>S3: 署名付き POST を作る
  Gin-->>Next: 応答
  Next-->>U: 表示
```

## ビジネスロジック

- 1 回で 1〜10 枚。種類は JPEG・PNG、1 枚 10 MB（10,485,760 バイト）まで。署名付き POST の期限は発行から 15 分（[ADR-0010](../../12_ADR/0010-写真はブラウザからS3へ署名付きPOSTで直接送る.md)）
- 1 件の記録に 10 枚までの決まりは、発行では確かめない。記録を保存するときに確かめる
- 発行した `id` の使い方：記録・下書き・グッズを保存するときに写真 ID を送る。保存側（記録・グッズの保存 API）では、送られた写真 ID のそれぞれについて、本人の写真であること、付け先の種類（`t_photo.target_type`）が保存先に合うこと（記録・下書きは `record` 記録、グッズは `goods` グッズ、プロフィールは `icon` アイコン。ほかの種類の写真は付けられない）、状態が「失敗」でないこと（「アップロード中」は付けてかまわない）、`target_id` が NULL かこの付け先であること、1 件につき 10 枚以下であることを確かめ、どれかに当たれば保存しない。保存では、同じトランザクションで写真の `target_id` と `position` を入れる。付ける UPDATE は条件（`target_id IS NULL OR target_id` = この付け先）付きで行い、更新できた行数が送った枚数に足りなければ断る（ほぼ同時の保存が同じ写真を奪い合っても、後の方が断られる）。付け先から外した写真は、同じトランザクションで `target_id`・`position` を NULL に戻す。問題のある写真は `photo_unavailable`（`pointer` は `#/photo_ids/N`、送られた順で 0 から数えた番号）、10 枚を超えた場合は `too_many`（`pointer` は `#/photo_ids`）で、全体の `type` は `invalid_input`、状態コードは 422。順番（`position`）は送られた順に 1 から振り、1 枚目を代表の写真にする。並べ替えは初版では作らない。前に登録したグッズの内容を写して登録するとき（B-04）は、写真は写さない
- 付け先の種類の決め方：付け先の種類は発行のときに決め、あとから変えない。ある種類で上げた写真を別の種類の付け先に使うには、上げ直す。付け先は写真の行（`target_type`・`target_id`）に残るので、1 枚の写真が 2 か所に付くことはなく、記録の保存とプロフィールの保存がほぼ同時に起きても、後の方が断られる（[ADR-0029](../../12_ADR/0029-写真は付け先の種類とIDを自分で持つ.md)）
- アイコン：プロフィールのアイコンも、同じこの API で `target_type` を `icon`（アイコン）にして発行する。形式と大きさの上限と発行の確かめは記録の写真と同じで、1 回の枚数の決まり（1〜10 枚）も変えない（画面は 1 枚だけ送り、使わなかった写真は毎晩の整理で消える）。加工と位置情報の除去はワーカーが行い、表示は CloudFront の署名付き URL。アイコンへの設定・解除は API17（`PUT /profile`）で行い、アイコンにできるのは付け先の種類が `icon` の写真だけ
- 使われなかった写真の整理：記録・グッズを消しても写真の行には触らず、S3 のファイルもすぐには消さない。付け先がない（`target_id` が NULL か、`target_type` に応じた表（`t_record`・`m_goods`・`m_user_profile`）に `target_id` の行がない）写真で、作ってから 7 日たったものは、毎晩の整理（I-04）が消す

## DB項目

### 登録

- `t_photo`（`status` は `processing`（アップロード中）、`target_type` は要求の `target_type`。`target_id`・`position` は NULL）

## エラー処理

- 422 `invalid_input`：項目ごとの誤りは次のとおり。全体の `type` は `invalid_input` で、下の `code` と `pointer` は `errors` の要素に入る。`pointer` の `N` は、頼んだ写真の何番目か（0 から数える）

| `code` | `pointer` | 起きるとき | 状態コード |
| --- | --- | --- | --- |
| `required` | `#/photos` | 0 枚（空の配列）を頼んだ | 422 |
| `required` | `#/target_type` | `target_type` がない | 422 |
| `invalid_format` | `#/target_type` | 知らない値（`record`・`goods`・`icon` 以外） | 422 |
| `too_many` | `#/photos` | 11 枚以上を頼んだ | 422 |
| `photo_too_large` | `#/photos/N/size` | 1 枚が 10 MB（10,485,760 バイト）を超える | 422 |
| `photo_type_not_allowed` | `#/photos/N/content_type` | JPEG・PNG 以外 | 422 |
| `rate_limited` | なし（省く） | 1 人が 10 分で 100 枚を超えた | 429 |

- 429 `rate_limited`：`type` も `code` も `rate_limited` で、`errors` に 1 件だけ入れ、`pointer` は省く
