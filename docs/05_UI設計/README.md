# UI 設計

画面のデザインは Figma にあります。正本は、改善案を作り直した「推しのよりみち（最新）」です。

- [推しのよりみち（最新）（Figma）](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF)

ページは 2 つあります。

- 「01 全画面」：カテゴリーごとに画面を並べています。作り直した画面は 303 で、PC とスマホで描いています。フレームの名前は「画面モデルの識別子 日本語の画面名 / PC」のように付けています（例：`home ホーム / PC`）。各フレームの横には、その画面の説明を書いたフレーム（名前が「説明」で始まるもの）を置いています。
- 「02 主要な動線」：主要な利用の流れを、PC の画面と矢印・分岐でまとめています。動線は次の 11 本です。
  1. はじめて使う（新規登録）
  2. ログインする
  3. 記録する
  4. みんなの記録を見る
  5. 展示をつくる
  6. みんなの展示を見る
  7. 展示プラスに申し込む
  8. 記録に反応する（いいね・コメント・通報）
  9. グッズを登録して記録に付ける
  10. 通知から開く
  11. 設定から退会する

部品は、ページ「01 全画面」のセクション「00 Components 部品」の「部品一覧」にまとめています。名前は `New/` から始まります。

- Button・Input・Chip・Toggle・SidebarItem・TopBar・MobileHeader・MobileMenu・AccountMenu・HeaderSignedOut・HeaderLogoOnly・GoogleButton・LikeButton
- Sidebar（開いた形・閉じた形・未ログイン）
- 公開範囲の切り替え（VisibilityToggle）
- 行「row-status」：UnreadBadge・VisibilityMark・HiddenByAdminMark・AvatarUnset・FollowButton・MoreButton・MoreMenu・Tab・SavedNotice・EmptyState・ReportedNotice
- アイコン：「アイコン」の枠に `New/Icon/` の名前で並べています

色・文字・部品の決まりは、[デザインシステム](デザインシステム.md) にあります。

