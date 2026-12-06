# 画面設計書

初版の画面の一覧と、全画面に共通する動きを書く。画面ごとの設計は、下の表の ID から開く。
管理画面は第 2 版のため、ここには含めない。

画面の構成・文言・ボタン・遷移は、[Figma「推しのよりみち（最新）」のページ「01 全画面」](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-41322) を正とする。UI 全体の参照先は [05_UI設計](../05_UI設計/README.md)。

## 記載方針

- 配置・色や表示項目の全文は Figma を参照する。ここには、イベントを識別する文言、遷移先と表示方法、受け渡すパラメータ、入力チェック、状態による表示の切り替えを書く
- 実際のリンクと説明フレームが食い違う場合はリンクを採用し、リンク未設定の操作は、説明フレーム・既存設計・出典で裏付けられる処理だけを書く
- Figma に専用フレームがない状態（書き出しの失敗など）は、個別設計書に確定した処理と未反映の範囲を記す。未作成のフレームに架空のノード ID を付けない
- 「イベント」の表に、イベントごとの画面モデル（Figma のフレーム）と処理・遷移先（遷移先のモデルと表示方法）を 1 行で書く。No は「イベント詳細」の小見出しの番号と同じ。同じ ID のモデル間の遷移は、別画面ではなく状態の切り替えとして扱う
- 料金・時刻・枚数・課金判定などの決定済み条件は出典を保持する。画面と矛盾する条件や、出典にない条件を推測で確定しない
- 画面項目の定義表は作らない
- 0 件のとき・フォロー済みのときなど、同じ画面の状態違いは 1 つの画面 ID にまとめ、「画面表示制御」に書く
- 起動パラメータの `record_id`・`draft_id`・`exhibition_id`・`goods_id`・`export_id`・`user_name`・`tag_name` で受け渡す。`draft_id` と `record_id` は同じ値で、下書きを記録すると同じ ID の記録になる
- 「画面モデル」は、デザインの元資料にあった画面の識別子で、Figma のフレーム名とも対応する
- 各画面の先頭に、最初の画面モデルの PC のフレームへのリンクを置く。その下の表に、画面モデルごとの PC・スマホと対応する説明フレームへのリンクを置く

標準画面 54 ID（UIS01〜UIS54）・モーダル 19 ID（UIM01〜UIM19）に、画面モデルを割り当てる。ID の付け方は [README のコード体系](../../README.md#コード体系) に従う。

## 標準画面

| ID | 論理名 | 画面モデル | 備考 | Figma（代表フレーム） |
| --- | --- | --- | --- | --- |
| [UIS01](./UIS01/README.md) | トップページ（LP） | `lp` | 未ログインの入口 | [4:80731](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-80731) |
| [UIS02](./UIS02/README.md) | 新規登録 | `signup` | | [16:108092](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=16-108092) |
| [UIS03](./UIS03/README.md) | Google 連携後の登録情報の入力 | `signup_profile` | | [4:90677](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-90677) |
| [UIS04](./UIS04/README.md) | メールアドレスで新規登録 | `signup_email`・`signup_email_confirm` | | [16:108290](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=16-108290) |
| [UIS05](./UIS05/README.md) | ログイン | `login`・`login_required`・`login_google_not_linked`・`login_suspended` | | [16:108188](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=16-108188) |
| [UIS06](./UIS06/README.md) | パスワード再設定の依頼 | `password_reset_request` | | [4:81399](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-81399) |
| [UIS07](./UIS07/README.md) | 新しいパスワードの設定 | `password_reset` | | [4:81479](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-81479) |
| [UIS08](./UIS08/README.md) | 規約の再同意 | `legal_reconsent`・`legal_reconsent_ready`・`legal_reconsent_terms_only`・`legal_reconsent_privacy_only`・`legal_reconsent_terms_checked`・`legal_reconsent_privacy_checked`・`legal_reconsent_terms_only_ready`・`legal_reconsent_privacy_only_ready` | | [4:91933](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91933) |
| [UIS09](./UIS09/README.md) | ホーム（みんなの記録） | `home`・`home_following`・`home_following_empty`・`home_day_collapsed`・`home_day_expanded`・`home_new_empty`・`home_guest`・`home_loading`・`home_sidebar_closed`・`home_account_menu`・`nav_menu` | | [4:81565](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-81565) |
| [UIS10](./UIS10/README.md) | 週刊ギャラリー | `weekly` | | [4:81964](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-81964) |
| [UIS11](./UIS11/README.md) | 記録の作成 | `post_create_photo`・`post_create_text` | | [4:82330](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-82330) |
| [UIS12](./UIS12/README.md) | 記録の編集 | `post_edit`・`post_edit_text`・`post_edit_photo_failed` | | [4:82886](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-82886) |
| [UIS13](./UIS13/README.md) | 下書き一覧 | `drafts`・`drafts_empty` | | [4:83134](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-83134) |
| [UIS14](./UIS14/README.md) | 記録の詳細 | `post_detail`・`post_detail_text`・`own_post_detail`・`own_post_detail_public`・`own_post_detail_text`・`own_post_detail_updated`・`own_post_detail_public_text`・`own_post_detail_public_updated`・`own_post_detail_text_updated`・`own_post_detail_public_text_updated`・`post_detail_guest`・`post_detail_comment_menu`・`post_preview`・`post_detail_photo_pending`・`own_post_detail_hidden`・`post_detail_comment_menu_own` | | [14:104888](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=14-104888) |
| [UIS15](./UIS15/README.md) | わたしの記録（日付順） | `diary`・`diary_empty` | | [4:83580](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-83580) |
| [UIS16](./UIS16/README.md) | わたしの記録（カレンダー） | `calendar`・`calendar_day_empty` | | [4:83858](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-83858) |
| [UIS17](./UIS17/README.md) | 月別ページ | `monthly`・`monthly_not_ready` | 本人だけが見られる。わたしの記録のタブ「月別」で開く | [4:87218](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-87218) |
| [UIS18](./UIS18/README.md) | わたしのグッズ | `goods_list`・`goods_list_empty`・`goods_list_photo_pending` | | [4:84310](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-84310) |
| [UIS19](./UIS19/README.md) | グッズの詳細 | `goods_detail`・`goods_detail_other` | | [2011:16820](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2011-16820) |
| [UIS20](./UIS20/README.md) | グッズの登録 | `goods_create`・`goods_create_future_date` | | [2011:16947](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2011-16947) |
| [UIS21](./UIS21/README.md) | グッズ情報の編集 | `goods_edit`・`goods_edit_photo_failed` | | [2011:17072](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2011-17072) |
| [UIS22](./UIS22/README.md) | タグ | `tag`・`tag_following`・`tag_empty`・`tag_loading` | | [4:84938](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-84938) |
| [UIS23](./UIS23/README.md) | ユーザーのページ | `user_posts`・`user_exhibitions`・`user_following`・`user_exhibitions_following`・`user_posts_empty`・`user_exhibitions_empty`・`profile_self`・`profile_self_exhibitions`・`user_blocked`・`user_posts_muted`・`user_posts_loading`・`user_exhibitions_loading` | 本人と他の利用者で表示が変わる | [14:105168](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=14-105168) |
| [UIS24](./UIS24/README.md) | 検索 | `search_tags`・`search_users`・`search_tags_empty`・`search_users_empty` | | [10:103278](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=10-103278) |
| [UIS25](./UIS25/README.md) | わたしの展示 | `exhibitions`・`exhibitions_empty`・`exhibitions_free`・`exhibitions_hidden_or_empty` | | [2011:16729](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2011-16729) |
| [UIS26](./UIS26/README.md) | 展示の作成（基本情報） | `exhibition_create` | | [4:86252](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-86252) |
| [UIS27](./UIS27/README.md) | 展示に使う記録の選択 | `exhibition_entries` | | [4:86474](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-86474) |
| [UIS28](./UIS28/README.md) | 展示の編集 | `exhibition_edit`・`exhibition_edit_reselect` | | [2067:17818](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2067-17818) |
| [UIS29](./UIS29/README.md) | 展示の詳細 | `exhibition_detail`・`exhibition_detail_with_private`・`exhibition_detail_self`・`exhibition_detail_self_hidden`・`exhibition_detail_self_reselect`・`exhibition_preview` | | [4:86960](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-86960) |
| [UIS30](./UIS30/README.md) | 通知一覧 | `notifications`・`notifications_unread`・`notifications_read`・`notifications_empty`・`notifications_loading`・`notifications_unread_99plus` | | [4:87394](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-87394) |
| [UIS31](./UIS31/README.md) | 設定 | `settings` | | [19:109852](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=19-109852) |
| [UIS32](./UIS32/README.md) | プロフィールの編集 | `profile_edit` | | [4:87798](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-87798) |
| [UIS33](./UIS33/README.md) | 通知の設定 | `notification_settings` | | [4:88004](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-88004) |
| [UIS34](./UIS34/README.md) | 週末便メールの配信停止 | `mail_unsubscribe` | メールのリンクから開く | [19:110006](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=19-110006) |
| [UIS35](./UIS35/README.md) | 退会 | `withdraw` | | [19:110096](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=19-110096) |
| [UIS36](./UIS36/README.md) | 退会前の展示プラス契約の確認 | `billing_withdraw_notice` | | [4:100132](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-100132) |
| [UIS37](./UIS37/README.md) | 退会の受付完了 | `withdraw_complete` | | [19:110262](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=19-110262) |
| [UIS38](./UIS38/README.md) | 展示プラス | `plus_inactive`・`plus_active`・`plus_cancel_scheduled`・`billing_payment_attention`・`billing_canceled`・`billing_rejoin` | 契約の状態で表示が変わる | [19:110328](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=19-110328) |
| [UIS39](./UIS39/README.md) | 展示プラスの申し込み内容の確認 | `billing_checkout_handoff`・`billing_checkout_handoff_error` | Stripe Checkout へ進む | [4:98659](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-98659) |
| [UIS40](./UIS40/README.md) | 申し込み状況の確認 | `billing_checkout_pending`・`billing_checkout_success`・`billing_checkout_canceled`・`billing_checkout_error` | Stripe Checkout から戻る | [4:98851](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-98851) |
| [UIS41](./UIS41/README.md) | 契約管理の案内 | `billing_portal_handoff`・`billing_portal_handoff_error` | カスタマーポータルへ進む | [4:99257](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99257) |
| [UIS42](./UIS42/README.md) | 契約情報の確認 | `billing_portal_return`・`billing_cancel_pending`・`billing_cancel_scheduled` | カスタマーポータルから戻る | [4:99401](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99401) |
| [UIS43](./UIS43/README.md) | ストーリーズ用画像の書き出し | `export_image_request`・`export_image_processing`・`export_image_ready`・`export_image_failed` | | [4:89072](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-89072) |
| [UIS44](./UIS44/README.md) | PDF 書き出しの状況 | `export_pdf_processing`・`export_pdf_ready`・`export_pdf_failed` | 展示プラス | [4:89538](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-89538) |
| [UIS45](./UIS45/README.md) | 利用規約 | `terms` | | [4:90055](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-90055) |
| [UIS46](./UIS46/README.md) | プライバシーポリシー | `privacy` | | [4:90273](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-90273) |
| [UIS47](./UIS47/README.md) | 特定商取引法に基づく表記 | `commerce` | | [4:90457](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-90457) |
| [UIS48](./UIS48/README.md) | ページが見つかりません | `error_404` | | [4:91789](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91789) |
| [UIS49](./UIS49/README.md) | サーバーエラー | `error_500` | | [4:91861](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91861) |
| [UIS50](./UIS50/README.md) | みんなの展示 | `public_exhibitions`・`public_exhibitions_following`・`public_exhibitions_following_empty`・`public_exhibitions_empty`・`public_exhibitions_loading` | | [4:82158](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-82158) |
| [UIS51](./UIS51/README.md) | 退会の取消し | `withdraw_pending` | 退会中にログインしたとき | [39:6733](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=39-6733) |
| [UIS52](./UIS52/README.md) | ブロック・ミュートした人 | `blocked_muted_users` | | [39:7260](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=39-7260) |
| [UIS53](./UIS53/README.md) | ログイン方法 | `auth_methods`・`auth_methods_google_linked`・`auth_methods_error`・`auth_methods_google_only` | | [49:11224](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-11224) |
| [UIS54](./UIS54/README.md) | フォロー中のタグ | `tag_follows`・`tag_follows_empty` | 設定から開く | [2158:26431](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2158-26431) |

## モーダル画面

| ID | 論理名 | 画面モデル | 備考 | Figma（代表フレーム） |
| --- | --- | --- | --- | --- |
| [UIM01](./UIM01/README.md) | 規約の本文 | `terms_modal`・`privacy_modal`・`reconsent_terms_modal`・`reconsent_privacy_modal` | | [4:90939](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-90939) |
| [UIM02](./UIM02/README.md) | グッズを選ぶ | `goods_picker`・`goods_picker_create` | 新しいグッズの登録も、このモーダルの中で行う | [2011:17210](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2011-17210) |
| [UIM03](./UIM03/README.md) | 記録の削除の確認 | `post_delete_confirm` | | [4:91331](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91331) |
| [UIM04](./UIM04/README.md) | ユーザー操作メニュー | `user_actions`・`user_actions_muted`・`user_actions_guest` | | [4:91509](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91509) |
| [UIM05](./UIM05/README.md) | ブロックの確認 | `block_confirm` | | [4:91637](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91637) |
| [UIM06](./UIM06/README.md) | ミュートの確認 | `mute_confirm` | | [4:91713](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-91713) |
| [UIM07](./UIM07/README.md) | PDF 書き出しの確認 | `export_pdf_request` | 展示プラス | [4:89430](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-89430) |
| [UIM08](./UIM08/README.md) | 展示プラスの案内 | `plus_gate_pdf`・`plus_gate_multiple`・`plus_gate_multiple_from_edit` | 有料権限がないとき | [4:99936](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-99936) |
| [UIM09](./UIM09/README.md) | 退会の最終確認 | `withdraw_confirm` | | [39:6615](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=39-6615) |
| [UIM10](./UIM10/README.md) | 下書きの削除の確認 | `draft_delete_confirm` | | [39:6964](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=39-6964) |
| [UIM11](./UIM11/README.md) | グッズの削除の確認 | `goods_delete_confirm` | | [39:7050](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=39-7050) |
| [UIM12](./UIM12/README.md) | フォローの解除の確認 | `unfollow_confirm` | | [39:7136](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=39-7136) |
| [UIM13](./UIM13/README.md) | 展示の削除の確認 | `exhibition_delete_confirm` | | [49:11416](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=49-11416) |
| [UIM14](./UIM14/README.md) | ログイン方法の解除の確認 | `auth_method_remove_confirm` | | [55:11710](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=55-11710) |
| [UIM15](./UIM15/README.md) | 通報 | `report_form`・`report_sent`・`report_already_sent` | | [4:89784](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-89784) |
| [UIM16](./UIM16/README.md) | タグを選ぶ | `tag_picker` | | [2001:11031](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2001-11031) |
| [UIM17](./UIM17/README.md) | 記録の並べ替え | `entries_reorder` | 展示の編集から開く | [2001:11101](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2001-11101) |
| [UIM18](./UIM18/README.md) | コメントの削除の確認 | `comment_delete_confirm` | 記録・展示の詳細から開く | [2059:17741](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2059-17741) |
| [UIM19](./UIM19/README.md) | 規約の改定のお知らせ | `legal_revision_notice` | 施行の前、ログインした直後に出す | [2070:19166](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=2070-19166) |

## 画面のパス

画面の URL のパス（ブラウザーのアドレス欄に出る部分）を決める。Next.js の `app/` のルートは、この表に合わせる。

決まり：

- だれでも見られる記録・展示・利用者・タグ・グッズの画面は、API と同じ名前のパスにする（`/records/{record_id}`・`/exhibitions/{exhibition_id}`・`/users/{user_name}`・`/tags/{tag_name}`・`/goods/{goods_id}`）。作る画面は `/{資源}/new`、直す画面は `/{資源}/{ID}/edit`。理由：一人で保守するので、画面と API で同じ名前を使えば覚えることが減るため。ID は UUID の公開 ID で、ユーザー名は登録後に変えられないので、メールや SNS に貼られた URL は変わらない
- 本人しか開かない画面は `/me` の下に、設定の画面は `/settings` の下に置く。理由：ログインが要るパスを頭の部分でまとめて守れるため。API の `/me` は本人用の一覧だけ（[パスと版](../07_API設計書/README.md#パスと版)）だが、画面のパスは利用者に見える場所なので、API とは別に決める
- 1 つのページを指す週・月はパスに入れ（週刊ギャラリーの `{week}` は週の月曜の日付 `YYYY-MM-DD`、月別ページの `{month}` は `YYYY-MM`）、一覧の見方の切り替えはクエリにする（わたしの記録の `?month=YYYY-MM`・カレンダーの `?date=YYYY-MM-DD`・検索の `?type=`・`?q=`）。理由：API と同じ分け方で、「1 つのページはパス、見方の切り替えはクエリ」の 1 つの決まりで説明できるため
- タブの切り替えは、すべてクエリの `tab` に残す（UIS09・UIS50 の `?tab=following`、UIS30 の `?tab=unread`・`?tab=read`、UIS23 の `?tab=exhibitions`。UIS24 は `?type=`）。最初のタブのときは付けない。理由：再読み込みやブラウザーの「戻る」で同じタブに戻れ、URL を共有しても同じタブで開くため
- 起動パラメータのうち、ID を表すものはパスに、それ以外（`draft_id`・`copy_from`・`version`・`result`・`return_to` など）はクエリにする。メールアドレスなど「URL には載せない」と書いた値は、URL に入れない
- 記録のプレビュー（[UIS14](./UIS14/README.md) の `post_preview`）は、別のパスにせず、入力の画面（UIS11・UIS12）の上に重ねて出す。ブラウザーの「戻る」はプレビューを閉じず、入力の画面を離れる操作になる（[未保存の入力と離脱](#未保存の入力と離脱)）。理由：保存していない入力はブラウザーの中にしかなく、記録の作成には画面をまたいで入力を持つ仕組み（[フロントエンド：画面をまたぐ入力](../03_開発規約/フロントエンド.md#画面をまたぐ入力展示の作成)）がないため
- 新しい展示の手順（UIS26 → UIS27 → UIS28 → プレビュー）は `/exhibitions/new` の下に置き、手順の中で開く記録の編集（UIS12）も `/exhibitions/new/records/{record_id}/edit` にする。理由：手順の入力を持つ layout の下にないと、入力が消えるため
- モーダル（UIM01〜UIM19）には、パスを付けない。開いた画面の上に出すだけで、再読み込みすると閉じる。理由：どのモーダルも画面での操作の途中で使うもので、URL を共有して開く場面がないため。モーダルの設計書には、パスの行を書かない
- 書き出しの状況は、画像も PDF も `/me/exports/{export_id}` の 1 つにし、書き出しの種類で UIS43 か UIS44 を出し分ける。理由：API が `/exports/{export_id}` の 1 つで、通知からも ID だけで開けるため
- Google ログインの `/auth/google/start`・`/auth/google/callback` は Route Handler で、画面ではない（[フロントエンド](../03_開発規約/フロントエンド.md)）

### ほかの人も開く画面

未ログインで見られるかは、[未ログインの閲覧](#未ログインの閲覧) に従う。

| ID | 論理名 | パス |
| --- | --- | --- |
| [UIS01](./UIS01/README.md) | トップページ（LP） | `/` |
| [UIS09](./UIS09/README.md) | ホーム（みんなの記録） | `/home` |
| [UIS10](./UIS10/README.md) | 週刊ギャラリー | `/weekly`・`/weekly/{week}` |
| [UIS14](./UIS14/README.md) | 記録の詳細 | `/records/{record_id}` |
| [UIS19](./UIS19/README.md) | グッズの詳細 | `/goods/{goods_id}` |
| [UIS22](./UIS22/README.md) | タグ | `/tags/{tag_name}` |
| [UIS23](./UIS23/README.md) | ユーザーのページ | `/users/{user_name}` |
| [UIS24](./UIS24/README.md) | 検索 | `/search` |
| [UIS29](./UIS29/README.md) | 展示の詳細 | `/exhibitions/{exhibition_id}`（プレビューは `/exhibitions/new/preview`・`/exhibitions/{exhibition_id}/edit/preview`） |
| [UIS50](./UIS50/README.md) | みんなの展示 | `/exhibitions` |
| [UIS45](./UIS45/README.md) | 利用規約 | `/terms` |
| [UIS46](./UIS46/README.md) | プライバシーポリシー | `/privacy` |
| [UIS47](./UIS47/README.md) | 特定商取引法に基づく表記 | `/commerce` |
| [UIS34](./UIS34/README.md) | 週末便メールの配信停止 | `/unsubscribe` |

### 登録・ログイン

| ID | 論理名 | パス |
| --- | --- | --- |
| [UIS02](./UIS02/README.md) | 新規登録 | `/signup` |
| [UIS04](./UIS04/README.md) | メールアドレスで新規登録 | `/signup/email` |
| [UIS03](./UIS03/README.md) | Google 連携後の登録情報の入力 | `/signup/profile` |
| [UIS05](./UIS05/README.md) | ログイン | `/login` |
| [UIS06](./UIS06/README.md) | パスワード再設定の依頼 | `/password-reset` |
| [UIS07](./UIS07/README.md) | 新しいパスワードの設定 | `/password-reset/confirm` |
| [UIS08](./UIS08/README.md) | 規約の再同意 | `/reconsent` |
| [UIS51](./UIS51/README.md) | 退会の取消し | `/withdrawal-pending` |
| [UIS37](./UIS37/README.md) | 退会の受付完了 | `/withdrawn` |

### 記録とグッズ

| ID | 論理名 | パス |
| --- | --- | --- |
| [UIS11](./UIS11/README.md) | 記録の作成 | `/records/new` |
| [UIS12](./UIS12/README.md) | 記録の編集 | `/records/{record_id}/edit`（新しい展示の手順の中では `/exhibitions/new/records/{record_id}/edit`） |
| [UIS13](./UIS13/README.md) | 下書き一覧 | `/me/drafts` |
| [UIS15](./UIS15/README.md) | わたしの記録（日付順） | `/me/records` |
| [UIS16](./UIS16/README.md) | わたしの記録（カレンダー） | `/me/records/calendar` |
| [UIS17](./UIS17/README.md) | 月別ページ | `/me/monthly`・`/me/monthly/{month}` |
| [UIS18](./UIS18/README.md) | わたしのグッズ | `/me/goods` |
| [UIS20](./UIS20/README.md) | グッズの登録 | `/goods/new` |
| [UIS21](./UIS21/README.md) | グッズ情報の編集 | `/goods/{goods_id}/edit` |

### 展示と書き出し

| ID | 論理名 | パス |
| --- | --- | --- |
| [UIS25](./UIS25/README.md) | わたしの展示 | `/me/exhibitions` |
| [UIS26](./UIS26/README.md) | 展示の作成（基本情報） | `/exhibitions/new` |
| [UIS27](./UIS27/README.md) | 展示に使う記録の選択 | `/exhibitions/new/records`・`/exhibitions/{exhibition_id}/edit/records` |
| [UIS28](./UIS28/README.md) | 展示の編集 | `/exhibitions/new/arrange`・`/exhibitions/{exhibition_id}/edit` |
| [UIS43](./UIS43/README.md) | ストーリーズ用画像の書き出し | `/exhibitions/{exhibition_id}/story-image`（依頼の前）・`/me/exports/{export_id}`（依頼のあと） |
| [UIS44](./UIS44/README.md) | PDF 書き出しの状況 | `/me/exports/{export_id}` |

### 通知・設定・展示プラス

| ID | 論理名 | パス |
| --- | --- | --- |
| [UIS30](./UIS30/README.md) | 通知一覧 | `/me/notifications` |
| [UIS31](./UIS31/README.md) | 設定 | `/settings` |
| [UIS32](./UIS32/README.md) | プロフィールの編集 | `/settings/profile` |
| [UIS33](./UIS33/README.md) | 通知の設定 | `/settings/notifications` |
| [UIS53](./UIS53/README.md) | ログイン方法 | `/settings/auth-methods` |
| [UIS52](./UIS52/README.md) | ブロック・ミュートした人 | `/settings/blocks-mutes` |
| [UIS54](./UIS54/README.md) | フォロー中のタグ | `/settings/tag-follows` |
| [UIS35](./UIS35/README.md) | 退会 | `/settings/withdraw` |
| [UIS36](./UIS36/README.md) | 退会前の展示プラス契約の確認 | `/settings/withdraw/plus` |
| [UIS38](./UIS38/README.md) | 展示プラス | `/plus` |
| [UIS39](./UIS39/README.md) | 展示プラスの申し込み内容の確認 | `/plus/checkout` |
| [UIS40](./UIS40/README.md) | 申し込み状況の確認 | `/plus/checkout/return` |
| [UIS41](./UIS41/README.md) | 契約管理の案内 | `/plus/portal` |
| [UIS42](./UIS42/README.md) | 契約情報の確認 | `/plus/portal/return` |

### エラー

| ID | 論理名 | パス |
| --- | --- | --- |
| [UIS48](./UIS48/README.md) | ページが見つかりません | なし（見つからないときに、開いたパスのまま出す） |
| [UIS49](./UIS49/README.md) | サーバーエラー | なし（エラーのときに、開いたパスのまま出す） |

## 主要な動線

[Figma「推しのよりみち（最新）」のページ「02 主要な動線」](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=31-9166) の矢印と分岐を示す。画面 ID は各設計書に対応し、同じ ID 内のモデル違いは状態として扱う。図のラベルは動線上の表記で、各画面の実際のボタン文言は個別の設計書を参照する。

### 1. はじめて使う（新規登録）

```mermaid
flowchart LR
  A["UIS01 トップページ"] -->|無料ではじめる| B["UIS02 新規登録"]
  B --> Q{"登録の方法"}
  Q -->|Google| C["UIS03 Google連携後の登録情報"]
  Q -->|メール| D["UIS04 メールで新規登録"]
  C -->|登録を完了する| H["UIS09 ホーム"]
  D -->|登録する| H
```

図は Figma の動線を示す。メール登録には [UIS04](./UIS04/README.md#2-登録する) のメール確認が要る。この手順は「02 主要な動線」には描いていないが、全画面のページには `signup_email_confirm` として描いている。Google の入口を既存利用者が使った場合は [UIS05 の共通分岐](./UIS05/README.md#google-認証後の共通分岐) に従う。

### 2. ログインする

```mermaid
flowchart LR
  A["UIS05 ログイン"] -->|ログイン| Q{"規約に同意済み？"}
  Q -->|はい| H["UIS09 ホーム"]
  Q -->|いいえ| R["UIS08 規約の再同意"]
  R -->|同意して続ける| H
```

図はホームへの通常の復帰を示す。保護された画面から来た場合の `return_to` と文書ごとの同意確認は [UIS05](./UIS05/README.md)・[UIS08](./UIS08/README.md) に従う。

### 3. 記録する

```mermaid
flowchart LR
  H["UIS09 ホーム"] -->|記録する| C["UIS11 記録の作成"]
  C --> Q{"保存の方法"}
  Q -->|記録する| D["UIS15 わたしの記録"]
  Q -->|下書き保存| R["UIS13 下書き一覧"]
  D -->|記録を開く| P["UIS14 記録の詳細"]
```

この動線に再掲された UIS14 は `post_detail`（他者の公開記録）だが、UIS15 の実際のリンク先は `own_post_detail`（本人の記録）。画面 ID は同じで、本人の記録の表示・操作は [UIS14](./UIS14/README.md) に従う。

### 4. みんなの記録を見る

```mermaid
flowchart LR
  H["UIS09 ホーム"] -->|記録を押す| P["UIS14 記録の詳細"]
  P -->|記録した人| U["UIS23 ユーザーのページ"]
  P -->|タグ| T["UIS22 タグ"]
```

### 5. 展示をつくる

```mermaid
flowchart LR
  A["UIS25 わたしの展示"] -->|展示をつくる| Q{"展示をつくれる？"}
  Q -->|はい| C["UIS26 基本情報"]
  Q -->|いいえ| M["UIM08 展示プラスの案内"]
  C -->|記録を選ぶ| E["UIS27 記録の選択"]
  E -->|選んだ記録で並べる| F["UIS28 展示の編集"]
  F -->|プレビューで確認| G["UIS29 展示の詳細"]
  G -->|編集に戻る| F
  F -->|記録を編集| R["UIS12 記録の編集"]
  F -->|並べ替え| O["UIM17 記録の並べ替え"]
  O -->|この順番にする| F
  F -->|保存する| D["UIS29 自分の展示の詳細"]
  D -->|Instagram用の画像を書き出す| I["UIS43 ストーリーズ用画像"]
  D -->|PDFを書き出す| P["UIM07 PDF 書き出しの確認"]
  M -->|展示プラスの内容を見る| X["7. 展示プラスに申し込む へ"]
```

- 既存の展示は、[UIS25](./UIS25/README.md) の展示（表紙・タイトル・「見る」）を押すと、まず [UIS29](./UIS29/README.md) の詳細へ進む。編集へは飛ばない
- 自分の展示の詳細には、右上に「編集」（[UIS28](./UIS28/README.md) へ）と「削除」（[UIM13](./UIM13/README.md) を起動し、削除したら [UIS25](./UIS25/README.md) へ）を置く。ストーリーズ用画像の書き出し（[UIS43](./UIS43/README.md)）も、この詳細から始める
- 展示を保存するのは [UIS28](./UIS28/README.md) の「保存する」
- 「展示をつくれる？」の判定条件は [UIS25](./UIS25/README.md) を参照。無料で作れる数・契約終了後の制限を、この分岐から確定しない。「いいえ」の先は、[UIM08](./UIM08/README.md) の展示プラスの案内を開く
- 表紙は [UIS26](./UIS26/README.md) では選ばず、記録を選んだあとの [UIS28](./UIS28/README.md) で、展示に入れた記録の写真から選ぶ
- プレビュー先の表示条件は [UIS29](./UIS29/README.md) を参照

### 6. みんなの展示を見る

```mermaid
flowchart LR
  E["UIS50 みんなの展示"] -->|展示を押す| D["UIS29 展示の詳細"]
  D -->|作者| U["UIS23 ユーザーのページ"]
  U -->|展示| X["UIS23 ユーザーの展示"]
  X -->|展示を押す| D
  D -->|通報| R["UIM15 通報"]
```

いいね・共有・コメントは展示の詳細の中で完結する。コメントの「…」から通報する流れは「8. 記録に反応する」と同じ。

### 7. 展示プラスに申し込む

```mermaid
flowchart LR
  A["UIS38 展示プラス"] -->|展示プラスをはじめる| B["UIS39 申し込み内容の確認"]
  B -->|お支払いへ進む| X["Stripe Checkout（外部）"]
  X -->|戻る| C["UIS40 申し込み状況の確認"]
  C --> Q{"申し込みの結果"}
  Q -->|成功| S["UIS40 成功の状態"]
  Q -->|キャンセル| N["UIS40 中断の状態"]
  S -->|わたしの展示へ| E["UIS25 わたしの展示"]
```

動線図の「お支払いへ進む」に対応する画面上のボタンは「同意して申し込む」。成功は [UIS40](./UIS40/README.md) のサーバー側の有料権限確認を満たした場合だけ表示する。確認中・確認できない状態も同じ ID に含め、中断を契約の解約完了と扱わない。

### 8. 記録に反応する（いいね・コメント・通報）

```mermaid
flowchart LR
  H["UIS09 みんなの記録"] -->|記録を押す| P["UIS14 記録の詳細"]
  P -->|いいね| P
  P -->|送る（コメント）| P
  P -->|コメントの「…」| C["UIS14 コメントのメニュー"]
  C -->|このコメントを通報する| R["UIM15 通報"]
  P -->|通報| R
  R -->|送る| S["UIM15 通報を受け付けた"]
```

未ログインでいいね・コメント・通報を押したら [UIS05](./UIS05/README.md)（`login_required`）へ進む（通報のモーダルは開かない）。自分のコメントと、自分の記録・展示に付いたほかの人のコメントは、「…」のメニューから削除できる（[UIS14](./UIS14/README.md#コメントの削除)）。

### 9. グッズを登録して記録に付ける

```mermaid
flowchart LR
  A["UIS11 記録の作成"] -->|グッズを選ぶ| G["UIM02 グッズを選ぶ"]
  G -->|新しいグッズを登録| N["UIM02 グッズの登録"]
  N -->|登録する| G
  G -->|選択したグッズを追加| A
  A -->|記録する| P["UIS14 自分の記録の詳細"]
  P -->|グッズの項目| D["UIS19 グッズの詳細"]
```

### 10. 通知から開く

```mermaid
flowchart LR
  S["サイドバー・3 本線の通知"] --> N["UIS30 通知一覧"]
  N -->|いいね・コメントの通知| P["UIS14 記録の詳細"]
  N -->|フォローの通知| U["UIS23 ユーザーのページ"]
  N -->|月別ページができた| W["UIS17 月別ページ"]
  N -->|写真が週刊ギャラリーに載った| G["UIS10 週刊ギャラリー"]
  N -->|書き出しが終わった| E["UIS43・UIS44 書き出しの状況"]
  N -->|通知の設定へ| C["UIS33 通知の設定"]
```

### 11. 設定から退会する

```mermaid
flowchart LR
  A["アカウントメニュー"] -->|設定| S["UIS31 設定"]
  S -->|退会| W["UIS35 退会"]
  S -->|フォロー中のタグ| T["UIS54 フォロー中のタグ"]
  W -->|展示プラスの契約中| B["UIS36 契約の確認"]
  W -->|退会する| C["UIM09 退会の最終確認"]
  B -->|退会の説明へ戻る| W
  C -->|退会する| D["UIS37 退会の受付完了"]
  C -->|キャンセル| W
```

## 全画面で共通の動き

### ヘッダー・スマホのナビゲーション

ログイン済み画面の共通リンクは次のとおり。PC は左のサイドバーと本文の上の細いバー、スマホは 3 本線のメニューにまとめ、下部ナビゲーションは置かない。理由：行き先を 1 か所にまとめ、画面の下の 87 px を写真に使うため。「＋ 記録」だけは、いちばん大事な操作なので、メニューに隠さずヘッダーに出す。

近道は、次の画面の本文に置かない。

- ホーム（[UIS09](./UIS09/README.md)）のみんなの展示への近道。理由：サイドバーにあるため
- 本人のページ（[UIS23](./UIS23/README.md)）の「わたしの記録を見る」「わたしの展示を管理」「下書き」「設定」「わたしの展示」の近道。理由：PC のサイドバー・アカウントメニューと、スマホの 3 本線のメニューにあるため

| 項目 | PC | スマホ | 遷移先 |
| --- | --- | --- | --- |
| ロゴ | サイドバーの最上部 | ヘッダー左 | [UIS01](./UIS01/README.md)（`lp`） |
| みんなの記録 | サイドバーの「みんな」 | 3 本線のメニュー | [UIS09](./UIS09/README.md)（`home`） |
| みんなの展示 | サイドバーの「みんな」 | 3 本線のメニュー | [UIS50](./UIS50/README.md)（`public_exhibitions`） |
| わたしの記録 | サイドバーの「わたし」 | 3 本線のメニュー | [UIS15](./UIS15/README.md)（`diary`） |
| わたしの展示 | サイドバーの「わたし」 | 3 本線のメニュー | [UIS25](./UIS25/README.md) |
| わたしのグッズ | サイドバーの「わたし」 | 3 本線のメニュー | [UIS18](./UIS18/README.md)（`goods_list`） |
| 下書き | サイドバーの「わたし」 | 3 本線のメニュー | [UIS13](./UIS13/README.md)（`drafts`） |
| 検索 | 上の細いバーの検索欄 | 3 本線のメニューの検索欄 | [UIS24](./UIS24/README.md)（`search_tags`） |
| 通知 | サイドバーの区切り線の下（未読の件数のバッジ付き） | 3 本線のメニュー（3 本線のアイコンに未読の点） | [UIS30](./UIS30/README.md) |
| 記録する | 上の細いバーの右の主ボタン | ヘッダー右の主ボタン「＋ 記録」 | [UIS11](./UIS11/README.md)（`post_create_photo`） |
| 自分のアイコン | 上の細いバーのいちばん右。押すとアカウントメニューを開く（サイドバー下部のプロフィールの行も同じ） | 3 本線のメニューのいちばん上（アイコンと名前） | [UIS23](./UIS23/README.md)（`profile_self`） |
| プロフィールを編集 | アカウントメニュー（自分のアイコンから） | 自分のページから | [UIS32](./UIS32/README.md)（`profile_edit`） |
| 展示プラス | サイドバーの区切り線の下 | 3 本線のメニュー | [UIS38](./UIS38/README.md) |
| 設定 | アカウントメニュー（自分のアイコンから） | 3 本線のメニュー | [UIS31](./UIS31/README.md) |
| ログアウト | サイドバーの下部・アカウントメニュー（自分のアイコンから） | 3 本線のメニュー | [UIS05](./UIS05/README.md)（`login`） |

- 説明フレームの「ユーザー → 設定」と、実際のリンク（本人のプロフィール）は食い違っているが、実際のリンクに従う
- PC には、ロゴを載せる上のヘッダーは置かない
- 通知の未読の数のバッジは、99 を超えたら「99+」と表示する（PC のサイドバーのバッジ）。スマホは点だけで、数は出さない
- PC の左のサイドバー（幅 220 px）の並びは次のとおり。見た目は [デザインシステム](../05_UI設計/デザインシステム.md#サイドバー) に従う
  - 上からロゴ（幅 160 px）、見出し「みんな」の下にみんなの記録・みんなの展示、見出し「わたし」の下にわたしの記録・わたしの展示・わたしのグッズ・下書き
  - 区切り線の下に通知（未読の件数のバッジ付き）と展示プラス
  - 下部に、展示プラスの案内（契約していない人だけ）・区切り線・プロフィールの行（押すとアカウントメニューを開く）・ログアウトを、余白を空けて寄せて置く
  - 設定はサイドバーに置かず、アカウントメニューに入れる
  - 開いている画面の項目には、背景の色とコーラルの点を付ける
- PC のサイドバーは開閉できる。見た目は [デザインシステム](../05_UI設計/デザインシステム.md#サイドバー) に従う
  - 閉じると、アイコンだけの細い形（幅 72 px）になる。ロゴの横（またはいちばん上）の開閉ボタンで切り替える。開閉の状態は、端末に覚えておく。未ログイン用のサイドバーも同じ
  - 閉じたときは、通知の未読の数をアイコンの右上の点にし、展示プラスの案内は出さず、プロフィールの行は自分のアイコンだけ、ログアウトはアイコンだけにする
  - 本文の幅は、空いた分だけ広げる
- 展示プラスのサイドバーの表示は、画面モデルではなく、API84 の有料権限の有無（`is_entitled`）と `status` で決める。理由：支払いの再試行中の人がポータルから戻って解約の反映の確認中になっても、有料権限がないのに「契約中」と出さないため。どの画面モデルにいても同じ決まりで足りる。見た目は [デザインシステム](../05_UI設計/デザインシステム.md#サイドバー) に従う

  | 状態 | 表示 |
  | --- | --- |
  | 有料権限がある（解約の予約中・解約の反映の確認中・申し込み直後も同じ） | 下部の「展示プラスの案内」を出さず、「展示プラス」の項目の右に「契約中」を添える |
  | `status` が `past_due`（支払いの再試行の間。有料権限はない） | 「契約中」の代わりに「展示プラス」の項目名の下の 2 行目に「支払い情報の確認が必要」を添える。案内の囲みは出さない。有料機能は使えないものとして見せる |
  | それ以外（未加入・契約終了・`billing_rejoin`・申し込みの確認中） | 契約していない扱いにする（案内を出し、「契約中」は付けない） |
- PC では、本文の上に高さ 64 px の細いバーを置き、右寄せで検索欄（白・丸い形・幅 320 px・「タグ・ユーザーをさがす」）・「＋ 記録する」・自分のアイコン（直径 40 px）を並べる。下端に 1 px の線（`color/divider`）を引き、ヘッダーとわかるようにする
- 自分のアイコン（サイドバー下部のプロフィールの行も同じ）を押すと、小さなアカウントメニュー（幅 240 px）を開く。上にアイコン・名前・@ユーザー名、区切り線、「自分のページ」「プロフィールを編集」「設定」、区切り線、「ログアウト」（`color/muted`）を並べる。見た目は [デザインシステム](../05_UI設計/デザインシステム.md#アカウントメニュー) に従う
- ログアウトは確認せずに行う
- 画面の幅が 1200 px 未満のときは、サイドバーをしまい、ヘッダーはスマホと同じ形にして 3 本線のメニューを使う。本文は PC の並べ方のままにする。未ログインの画面は 3 本線のメニューがないため、ロゴと白抜きの「ログイン」だけのヘッダーにする
- スマホのヘッダーは、ロゴ・「＋ 記録」・3 本線の順に並べる。通知のベルは置かない。通知は 3 本線のメニューに入れ、未読があれば 3 本線のアイコンの右上に直径 8 px のコーラルの点を付ける。3 本線を押すと、右からメニューを出す（`nav_menu`：スマホ [88:23594](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=88-23594)。ホームの上に開いた形を描いている）。メニューの並びと見た目は [デザインシステム](../05_UI設計/デザインシステム.md#3-本線のメニュー) に従う
- 3 本線のメニューでは、開いている画面の項目にコーラルの点を付ける
- スマホの申し込み・契約確認、書き出しの作成中・完成、通報の受付完了などで、ヘッダーの一部を省いたフレームがある。上表の項目を補って表示しない
- 未ログインで見られる画面（[未ログインの閲覧](#未ログインの閲覧)。`home_guest`・`post_detail_guest` など）の PC は、上のヘッダーではなく、未ログイン用のサイドバーを左に置く（下の「未ログインのサイドバー（PC）」）。スマホは、ロゴと白抜きの「ログイン」だけのヘッダーで、3 本線は置かない
- トップページ（[UIS01](./UIS01/README.md)）・利用規約などの文書（[UIS45](./UIS45/README.md)〜[UIS47](./UIS47/README.md)）・エラー（[UIS48](./UIS48/README.md)・[UIS49](./UIS49/README.md)）・ログイン・新規登録・パスワード再設定（[UIS02](./UIS02/README.md)〜[UIS07](./UIS07/README.md)）の PC ヘッダーには、ロゴ（[UIS01](./UIS01/README.md)）・みんなの記録（[UIS09](./UIS09/README.md)）・料金（`lp` の「料金」の節へのリンク）・ログイン（[UIS05](./UIS05/README.md)）を並べる。ロゴを左に置き、文字のリンクと、白抜きのボタンにした「ログイン」を右にまとめる。スマホはロゴと白抜きの「ログイン」だけで、3 本線は置かない
- [UIS08](./UIS08/README.md) の再同意中は、ヘッダーにロゴだけを置く。ログアウトはヘッダーに置かず、本文の枠の外の下に 1 つだけ置く（[UIS08 の「ログアウトの置き場所」](./UIS08/README.md#5-ログアウト)。ログアウトの遷移先は [UIS05](./UIS05/README.md)）。ロゴのリンクは設定されていない
- 退会を受け付けた後の [UIS51](./UIS51/README.md) も、ヘッダーはロゴだけにし、ナビゲーションを出さない

### 未ログインのサイドバー（PC）

未ログインで見られる画面の PC に共通する。ログイン済みの画面のサイドバーと同じ幅（220 px）・背景・線で、見た目は [デザインシステム](../05_UI設計/デザインシステム.md#未ログイン用のサイドバー) に従う。スマホは、上のヘッダー（ロゴと白抜きの「ログイン」）のままにする。

| 項目 | 場所 | 遷移先 |
| --- | --- | --- |
| ロゴ | サイドバーの最上部 | [UIS01](./UIS01/README.md)（`lp`） |
| みんなの記録 | サイドバーの「みんな」 | [UIS09](./UIS09/README.md)（`home_guest`） |
| みんなの展示 | サイドバーの「みんな」 | [UIS50](./UIS50/README.md)（`public_exhibitions`） |
| 無料ではじめる | サイドバーの下部の主ボタン | [UIS02](./UIS02/README.md) |
| ログイン | サイドバーの下部の白抜きボタン（「無料ではじめる」の下） | [UIS05](./UIS05/README.md)（`login`） |

- 「わたし」の見出しとその項目・通知・展示プラス・プロフィールの行・ログアウトは出さない
- 本文の上の細いバー（高さ 64 px）には、検索欄だけを置く。「＋ 記録する」と自分のアイコンは出さない。検索欄は、ログイン済みの画面と同じ（[UIS24](./UIS24/README.md)）
- 開いている画面の項目には、ログイン済みのサイドバーと同じ印を付ける

### ログインと再同意の確認

登録・ログインは、メールアドレスとパスワード、または Google で行う。認証基盤は Cognito を使う。

- ログインが必要な画面を未ログインで開いたら、[UIS05](./UIS05/README.md) へ移動する。ログインした後は、もともと開こうとした画面へ進む
- ログインした利用者が、更新後の利用規約・プライバシーポリシーに同意していない場合は、保護された画面・操作の利用前に [UIS08](./UIS08/README.md) を表示する。画面の遷移だけでなく、サーバー側でも確かめる
- 再同意に必要な本文の閲覧は妨げない。[UIM01](./UIM01/README.md) と、公開された全文ページの [UIS45](./UIS45/README.md)・[UIS46](./UIS46/README.md) は、未再同意の利用者も閲覧できる。文書を開いただけでは同意済みにしない
- Google 認証後の登録情報入力・通常ログインへの振り分けは [UIS05 の共通分岐](./UIS05/README.md#google-認証後の共通分岐) に従う
- 確認済みのメールアドレスが一致したら、メールアドレスとパスワードのログイン方法と Google のログイン方法を、自動で同じ利用者に結び付ける。Google で登録した人もパスワードを持つ。連携済みのログイン方法からは、同じ利用者の記録・展示・契約を利用する

### 戻り先（return_to）

- 起動パラメータの `return_to` は、操作のあとに開く画面を、同じサイト内のパスで渡す。画面 ID では渡さない。同じサイト内のパスでなければ使わず、その画面の既定の行き先へ進む。理由：ログインの戻り先（[API 設計書：Google](../07_API設計書/README.md#google)）と同じ形にそろえ、外部の URL へ誘導する踏み台にさせないため
- 各画面の表で「UIS28 のパス」などと書くときは、その画面を開くパスを指す

### 写真の準備中と失敗

写真は、アップロードのあとにワーカーが加工する。加工が終わるまでと、失敗したときの見せ方は次のとおり（[フロントエンドの開発規約](../03_開発規約/フロントエンド.md#画像)・[インフラ設計](../11_インフラ設計/README.md)）。

| 状態 | 対象の画面 | 見せ方 |
| --- | --- | --- |
| 加工が終わっていない（準備中） | 記録・グッズ・展示の詳細と一覧 | Gin が写真の URL なしで返す。画面は写真の枠だけを出す。本人にも、ほかの人にも同じ。記録は止めない |
| 加工に失敗した | 記録・グッズの編集の画面 | 本人にだけ「保存できませんでした」の枠を見せ、編集の画面で外せるようにする。ほかの人には出さない（応答に入らない）。通知は作らない。画面の状態（`photo_failed`）だけで知らせる |

- 準備中・失敗のフレームは Figma に描いてある（`post_detail_photo_pending`・`goods_list_photo_pending`・`post_edit_photo_failed`・`goods_edit_photo_failed`）

### 未ログインの閲覧

- 公開ホーム（[UIS09](./UIS09/README.md)）、公開記録（[UIS14](./UIS14/README.md)）、他の利用者のプロフィール詳細（[UIS23](./UIS23/README.md)）、タグのページ（[UIS22](./UIS22/README.md)）は、未ログインでも閲覧できる
- 公開展示の一覧・詳細（[UIS50](./UIS50/README.md)・[UIS29](./UIS29/README.md)）、週刊ギャラリー（[UIS10](./UIS10/README.md)）、タグとユーザーの検索（[UIS24](./UIS24/README.md)）は、未ログインでも閲覧・利用できる
- 公開記録・公開展示のコメントは、読むのはログインしなくてもできる。書くにはログインが必要
- 月別ページ（[UIS17](./UIS17/README.md)）は初版では本人だけが見られるため、未ログインでは見られない
- 未ログインで見られる画面も、Google などの検索結果には出さない（noindex を付ける）。検索結果に出すのはトップページ（[UIS01](./UIS01/README.md)）と、利用規約・プライバシーポリシー・特定商取引法に基づく表記（[UIS45](./UIS45/README.md)〜[UIS47](./UIS47/README.md)）だけ
- 記録の作成・編集、いいね、コメント、フォローなどの操作はログインを必要とする。未ログインで操作した場合は、実行せず [UIS05](./UIS05/README.md) へ案内する
- 通報も同じ。未ログインの閲覧者にも、通報のボタンと、ユーザーのページの「その他」のメニューを出す。押したら、通報のモーダル（[UIM15](./UIM15/README.md)）は開かず、[UIS05](./UIS05/README.md)（`login_required`）へ案内する
- 未ログインでは本人のフォロー状態などの情報を取得せず、自分だけの記録・自分だけの展示・下書きの内容や件数も表示しない。公開されている内容だけを表示する
- 未ログインで開いたホームと記録の詳細は `home_guest`（[UIS09](./UIS09/README.md)）・`post_detail_guest`（[UIS14](./UIS14/README.md)）、ログインを求める操作時は `login_required`（[UIS05](./UIS05/README.md)）を表示する。PC は未ログイン用のサイドバー、スマホは未ログイン用のヘッダーにし、「記録する」と 3 本線のメニューは出さない
- Figma に未ログインの表示を描いたのは、この 3 つだけ。ほかの公開画面はこの節に従い、Figma には描かない

### 未保存の入力と離脱

記録の作成・編集（[UIS11](./UIS11/README.md)・[UIS12](./UIS12/README.md)）と、展示の作成・編集（[UIS26](./UIS26/README.md)〜[UIS28](./UIS28/README.md)）に共通する。

- 未保存の入力・変更がある状態で作成・編集の手順から離れるときは、「編集を続ける／破棄して移動」を確認する。編集を続ける場合は入力を保持して同じ手順にとどまる。破棄して移動する場合は未保存の入力・変更だけを破棄し、選んだ遷移先へ進む。保存済みの記録・下書き・展示は削除しない
- 通常の作成手順内の往復、選択のために開く画面・モーダル、本人のプレビューとの往復では、入力を保持する。これらを手順外への離脱として破棄しない
- 新規作成中の展示（まだ保存していない）の編集（[UIS28](./UIS28/README.md)）と、そこから開く記録の編集（[UIS12](./UIS12/README.md)）との往復も、入力を保持する。離脱の確認は出さない。保存済みの展示を編集しているときは、この往復に入らず、展示の未保存の変更を離脱の確認で捨てる
- 確認は、PC・スマホとも画面の真ん中に出す（[モーダルの位置](#モーダルの位置)）。文言は「保存していない内容があります。このまま移動すると、入力した内容は消えます。」、ボタンは「編集を続ける」「破棄して移動」（`leave_confirm`：PC [66:12808](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=66-12808)・スマホ [66:12831](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=66-12831)）
- 作成途中の入力は、手順の中で画面を行き来しても消えない
- 展示の作成途中にブラウザを閉じた場合、入力した内容は残さない
- ブラウザの再読み込みとタブを閉じるときにも確認を出す。この確認は、ブラウザの決まった文言になり、こちらでは変えられない

### 保存の結果を確認できないとき

記録の保存・下書き保存・編集保存と、展示の保存に共通する。

- 通信エラーなどで保存に成功したことを確認できないときは、入力を消さず、同じ画面にエラーと再操作の導線を表示する。保存完了と表示せず、成功後の画面にも移動しない。未保存の入力・変更を保持する
- 保存中は、保存のボタンを押せない。応答が届かなかったときにもう一度保存すると、記録・下書き・展示が二重にできることがある。二重にできたものは、本人が消せる（[ADR-0026](../12_ADR/0026-二重送信の鍵は持たず送り直しの二重は受け入れる.md)）
- 保存ボタンのすぐ上に「保存できたか確認できませんでした。入力した内容は残っています。もう一度保存してください。」と出し、ボタンを「もう一度保存」にする（例：`post_create_photo_save_error`：PC [66:12868](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=66-12868)・スマホ [66:12919](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=66-12919)）

### 入力チェックの共通の文言

入力を確かめて出す文言は、次の表を共通にする。表の「エラーの名前」は、API が返す項目ごとのエラーの `code`（[エラーの名前](../07_API設計書/README.md#エラーの名前)）と同じ。画面ごとに違う文言が要るときだけ、その画面に書く。ユーザー名の重複・ログインの失敗など、すでに画面ごとにある文言は、そのまま使う。

| エラーの名前 | 文言 |
| --- | --- |
| `required` | 「入力してください」（選ぶ項目は「選んでください」） |
| `too_long` | 「{n} 文字以内で入力してください」 |
| `too_many` | 「{n} 個まで選べます」（写真は「{n} 枚まで選べます」、記録は「{n} 件まで選べます」） |
| `invalid_format` | 「正しい形式で入力してください」。ユーザー名は「3〜20 文字の半角の英小文字・数字・_ で入力してください」、メールアドレスは「メールアドレスの形式で入力してください」、日付は「日付を選んでください」 |
| `future_date` | 「未来の日付は選べません」 |
| `password_policy` | 「8 文字以上で、英字と数字を両方含めてください」 |
| `photo_too_large` | 「1 枚 10 MB までの写真を選んでください」 |
| `photo_type_not_allowed` | 「JPEG か PNG の写真を選んでください」 |
| `photo_unavailable` | 「この写真は使えません。もう一度選び直してください」 |
| `rate_limited` | 「しばらく時間をおいてから、もう一度お試しください」。ログインなど、すでに画面ごとの文言があるものは、その文言を使う |

数え方と前処理は、次のとおり。

- 文字数は、Unicode のコードポイントで数える。正本は [API 設計書の「文字数などの上限」](../07_API設計書/README.md#文字数などの上限)
- 前後の空白は、パスワード以外のすべての文字の入力（タグを含む）で削ってから確かめる。削って空になったら、必須の項目とタグは `required` にする。任意の項目は「入力なし」として保存し、エラーにしない。パスワードは削らない
- ユーザー名の長さと文字種の違反は、どちらも `invalid_format` にする
- タグの 30 文字は、表記をそろえたあと（NFKC の正規化のあと）の長さで数える。画面でも同じ正規化をしてから数える
- 写真の上限の 10 MB は、10,485,760 バイト（10 × 1024 × 1024）。S3 の `content-length-range` と画面のチェックを、この値にそろえる

### エラーのとき

- 存在しない URL・見られない対象を開いたら、[UIS48](./UIS48/README.md) を表示する
- サーバーの障害で表示できないときは、[UIS49](./UIS49/README.md) を表示する
- 一覧の 0 件表示を、通信エラーや自分だけの記録があることと結び付けない。0 件と通信エラーは別の表示にする

### 書き出しの失敗と再依頼

展示から作るストーリーズ用画像（[UIS43](./UIS43/README.md)）と PDF（[UIS44](./UIS44/README.md)）に共通する。

- サーバーが持つ処理状態から失敗が確認された場合は、作成中と区別して失敗を表示し、利用者が再依頼できる操作を置く。再取得時の通信エラーだけで、書き出し処理の失敗と決め付けない
- 書き出しに失敗しても、元の記録・展示は保持する
- 書き出し（ストーリーズ用の画像・PDF）の失敗は、通知でも知らせる。通知の種類は、完了の通知と同じ「書き出しの完了」とする（オフにすると、完了も失敗も届かない）。通知を押したら、各画面の失敗の表示を開く。写真の加工の失敗は、この通知にしない（[写真の準備中と失敗](#写真の準備中と失敗)）
- 書き出したファイルは、作ってから保存期間（[業務ルール](../04_ユーザーストーリー/業務ルール.md)）で消す。元の記録を削除したとき・退会を受け付けたときは、その時点で、その記録を含むファイルを取り出せなくする。記録を自分だけに変えただけでは消さない
- 完成のあとで取り出せなくなったとき（保存期間が過ぎた・収録した記録を削除した）は、完成の表示の代わりに、理由の文（「保存期間が過ぎたため、取り出せません」「収録した記録が削除されたため、取り出せません」）と元の展示へ戻る導線だけを出し、保存のボタンは出さない。理由：API88 が URL を返さなくなった書き出しを、失敗とも完成とも見分けられるようにするため
- 再依頼できる期限は設けない。ただし、対象の記録・展示を削除した後は再依頼できない
- 再依頼では、失敗した依頼と同じ内容を使う。対象の展示が後から編集されていても、その最新内容に置き換えない。編集後の内容を出力する場合は、新しい書き出し依頼として扱う
- この区別ができるように、画像・PDF とも、依頼したときの展示の内容（タイトル・説明・表紙の写真・記録の並びと展示用の解説）を残しておき、最初の依頼も再依頼も、その写しから作る。記録のひとこと・写真は、処理する時点の最新を使う（[データモデル：t_export](../08_データモデル/README.md#t_export)）。理由：[ADR-0024](../12_ADR/0024-書き出しは依頼したときの展示の写しから作る.md)
- 有料権限が有効な間に受け付けた PDF の作成が失敗した場合、契約終了後でも元の依頼と同じ内容で再依頼できる。編集後の内容など、新しい PDF の書き出し依頼には、その時点の有料権限を必要とする
- 再依頼を受け付けたら、サーバーから取得した処理状態に従って表示する。依頼したことだけで完成にしない
- 失敗の表示は `export_image_failed`（[UIS43](./UIS43/README.md)）・`export_pdf_failed`（[UIS44](./UIS44/README.md)）、取り出せない表示は `export_image_unavailable`・`export_pdf_unavailable`。これらも各書き出し画面 ID 内の状態として扱う

### 認証の画面の並べ方

[UIS02](./UIS02/README.md)〜[UIS07](./UIS07/README.md) と [UIS53](./UIS53/README.md) に共通する。

- PC でもスマホと同じく 1 列に並べ、ボタンを横に並べない。並べ方は [デザインシステム](../05_UI設計/デザインシステム.md#ログイン新規登録の画面) に従う
- Google の認証のボタンは、公式の G のロゴを付けた [Google のボタン](../05_UI設計/デザインシステム.md#google-のボタン) にする
- ログイン（[UIS05](./UIS05/README.md)）と新規登録（[UIS02](./UIS02/README.md)）の PC は、画面の左半分いっぱいに写真を敷く。写真を小さくして中央に置く形にはしない。スマホでは写真を出さず、フォームだけにする

### 「戻る」リンクの置き場所

- 「〜に戻る」「〜へ戻る」のリンクは、すべて本文の左上（見出しや写真の上・左寄せ）に置く。対象は、記録の詳細（[UIS14](./UIS14/README.md)）・展示の詳細（[UIS29](./UIS29/README.md)）・展示の編集（[UIS28](./UIS28/README.md)）・展示に使う記録の選択（[UIS27](./UIS27/README.md)）・下書き一覧（[UIS13](./UIS13/README.md)）・グッズの登録と編集（[UIS20](./UIS20/README.md)・[UIS21](./UIS21/README.md)）・設定から開く画面など、「戻る」と名の付く操作すべて
- 設定から開く画面（展示プラス [UIS38](./UIS38/README.md)・通知の設定 [UIS33](./UIS33/README.md)・ログイン方法 [UIS53](./UIS53/README.md)・ブロック・ミュートした人 [UIS52](./UIS52/README.md)・フォロー中のタグ [UIS54](./UIS54/README.md)・退会前の展示プラス契約の確認 [UIS36](./UIS36/README.md)・契約情報の確認 [UIS42](./UIS42/README.md)）の「設定へ戻る」も、本文の左上に置く
- 展示プラスの画面（[UIS38](./UIS38/README.md) など）も、「設定へ戻る」などのナビゲーションを上（左上）に出す。未加入（`plus_inactive`）でも、「展示プラスをはじめる」の下には置かない

### 見出しとボタンの並べ方

- 見出しの右にボタンがある画面（例：「選んだ記録の順序と解説」の「記録を選ぶ」）は、見出しの行と縦の中央をそろえ、右端をそろえて、バランスよく置く
- 入力する画面（記録・展示・グッズ・プロフィールの作成・編集）の見出しと説明の文言は短くする。見出しは「記録の編集」「展示の編集」くらいの短さにし、長い説明文は置かないか、1 行にする
- 詳細の画面の右上に置く「編集」「削除」は、小さくせずふつうの大きさ（高さ 40 px、左右の余白 16 px）にする（わたしの記録・わたしの展示・わたしのグッズの詳細）

### 入力する画面の下の操作

記録・展示・グッズ・プロフィールの作成・編集の画面に共通する。

- いちばん下の操作は、PC では横に並べる。登録（保存・記録）の主ボタンを左、削除などを右に置く。スマホでは、主ボタンを幅いっぱいにし、その下に削除などを並べる
- 記録の作成（[UIS11](./UIS11/README.md)）は、「下書き保存」「プレビューで確認」を「記録する」の上に置く
- 記録の作成・編集（[UIS11](./UIS11/README.md)・[UIS12](./UIS12/README.md)）は、タグの欄の中に「＋ タグを追加」があるため、いちばん下には「タグを追加」のボタンを置かない
- グッズの登録・編集（[UIS20](./UIS20/README.md)・[UIS21](./UIS21/README.md)）は、左上に「戻る」があるため、「キャンセル」を置かない。写真の欄があるため、「写真を変更」のボタンも置かない

### 一覧から詳細へ

- わたしの記録（[UIS15](./UIS15/README.md)）・カレンダー（[UIS16](./UIS16/README.md)）・わたしの展示（[UIS25](./UIS25/README.md)）・ユーザーのページ（[UIS23](./UIS23/README.md)）の一覧から、自分の記録・展示を押したら、まず詳細（[UIS14](./UIS14/README.md)・[UIS29](./UIS29/README.md)）へ遷移する。いきなり編集へは飛ばない
- 自分の記録・展示の詳細には、右上に「編集」と「削除」を置く。編集は詳細の「編集」から開く

### モーダルの位置

- モーダルは、PC・スマホとも画面の真ん中に出す。スマホでも下から出さない
- 3 本線のメニュー（スマホ）は、モーダルではなく右から出す

### 確認のモーダルのボタン

フォローをやめる・削除・ブロック・ミュート・離脱の確認などに共通する（[UIM03](./UIM03/README.md)・[UIM05](./UIM05/README.md)・[UIM06](./UIM06/README.md)・[UIM09](./UIM09/README.md)・[UIM10](./UIM10/README.md)・[UIM11](./UIM11/README.md)・[UIM12](./UIM12/README.md)・[UIM13](./UIM13/README.md)・[UIM14](./UIM14/README.md)・[UIM18](./UIM18/README.md) と、離脱の確認 `leave_confirm`）。各モーダルの設計書には、決まりと違うところだけを書く。

- 決める操作のボタン（例：「フォローをやめる」）を上に、「キャンセル」をその下に置く
- 決める操作のボタンには色を付ける。取り消せない操作・削除系は `color/danger` で塗り、それ以外は `color/teal` の主ボタンにする（下の表）

#### 確認のモーダルの色分け

| 色 | 確認のモーダル |
| --- | --- |
| `color/danger` | 記録の削除（UIM03）・退会（UIM09）・下書きの削除（UIM10）・グッズの削除（UIM11）・展示の削除（UIM13）・ログイン方法の解除（UIM14）・コメントの削除（UIM18）・離脱の確認（`leave_confirm`）の「破棄して移動」 |
| `color/teal` の主ボタン | フォローの解除（UIM12）・ブロック（UIM05）・ミュート（UIM06）。PDF 書き出しの確認（UIM07）も同じ |

### 削除の操作

記録・下書き・グッズ・展示・ログイン方法の削除と、退会に共通する。

- 編集画面などの削除の入口は、ごみ箱のアイコンと `color/danger` の文字のボタンにする。いちばん下の操作の行の右に置き、左に保存などの主ボタンを置く（[入力する画面の下の操作](#入力する画面の下の操作)）
- 一覧や詳細の画面に置く削除の入口も、ごみ箱のアイコンと `color/danger` の文字のボタンにする。置き場所は、下書き一覧（[UIS13](./UIS13/README.md)）は各下書きの中、記録の詳細（[UIS14](./UIS14/README.md)）と展示の詳細（[UIS29](./UIS29/README.md)）は右上の「編集」の横。スマホの下書き一覧は、削除のボタンを行の下ではなく横に置く。窮屈なときは、ごみ箱のアイコンだけのボタンにする
- 削除の確認のモーダルのボタンは [確認のモーダルの色分け](#確認のモーダルの色分け) に従う

### いいねとコメント

記録の詳細（[UIS14](./UIS14/README.md)）と展示の詳細（[UIS29](./UIS29/README.md)）に共通する。

- いいねのボタンは、ハートのアイコンと数を 1 つのボタンにまとめる。PC は「♡ いいね 12」（ハート・文言「いいね」・数）、スマホは「♡ 12」。数は小さく入れる。記録・展示のどちらも同じ
- 「コメント」のボタンは、いいねの横に置かない（下にコメント欄があるため）
- コメントの数はボタンに入れず、コメント欄の見出しに「コメント 3」と書く。数は、記録は API29、展示は API69 が返す（一覧の件数からは出さない）
- コメントの件数・並び順・理由は [API56](../07_API設計書/API56/README.md)・[API59](../07_API設計書/API59/README.md) に従う。画面は、取った件数を古い順に並べ替えて出し、一覧の上に「前のコメントを見る」を置く。押すと、さらに古いコメントを一覧の上に足す。古いコメントがもうないときは、このボタンを出さない
- コメントを送ったあと・消したあとは、新しい 20 件を取り直して一覧を置き換える。「前のコメントを見る」で読んだ古いコメントは画面から外れ、もう一度押して読み直す。理由：作りがいちばん単純で、コメントの多くは 20 件に収まり、古いコメントを読んでから送る場面は少ないため。送ったコメントが必ず出るという受け入れ条件は満たせる
- コメント欄では、入力欄をコメントの一覧の上（見出しのすぐ下）に置く
- スマホでも、コメントの入力欄と「送る」ボタンは縦に積まず、横に並べる
- 自分のコメントは削除できるが、直せない。記録・展示の持ち主は、付いたほかの人のコメントを削除できる。自分の記録・展示への自分のコメントは通知しない。くり返しのコメントは、1 回ごとに通知する
- ブロックしている・されている相手の過去のいいね・コメントは、消さず、お互いに見えなくするだけにする。ブロックを解いたら元に戻る

### 公開範囲

- 他の利用者の画面には、公開している記録・展示だけを出す。自分だけの記録の件数・タイトル・空の枠も出さない
- 本人の画面では、公開・自分だけを「公開」「自分だけ」の印で区別する
- 新しい記録・展示の公開範囲には初期値を置かない。本人が選ぶ
- 公開の展示に入れた自分だけの記録は、ほかの人には最初から入っていないものとして見せる。空の枠を出さない。記録の数に数えない。順番の数字は、見える記録だけで 1 から振り直す。その記録の解説も出さない（[UIS29](./UIS29/README.md)）
- 記録・展示を自分だけに変えても、いいね・コメントは消さず、見えなくするだけにする。公開に戻したら元のまま出す
- 運営者が非表示にした記録・コメント・展示は、ほかの人には見せない。本人には、「運営が非表示にしました」の印を付け、印の横に問い合わせの窓口（`support@oshi-no-yorimichi.com`）を出して見せる。理由：利用規約が、措置の理由や問い合わせ方法を可能な範囲で案内すると約束しているため。本人への通知はしない
- 公開範囲を変える画面（[UIS11](./UIS11/README.md)・[UIS12](./UIS12/README.md)・[UIS28](./UIS28/README.md)）には、「SNS がすでに取り込んだ画像は消せない」という注意を出さない。この注意は、利用規約またはプライバシーポリシーに書く。展示を自分だけに変えたら、SNS のカード画像は 10 分以内に出なくなる。ストーリーズ用の画像は消さない

## Figma にまだ反映していないこと

Figma の「推しのよりみち（最新）」にまだ描いていないこと。描いたら、その行を消す。

- [UIS34](./UIS34/README.md)：ログインが要る画面にしたので、ヘッダーをログイン中のものにする。「このリンクは使えません」の表示はなくなったので消す

## 出典

画面の構成・文言・ボタン・遷移と説明:

- [Figma「推しのよりみち（最新）」のページ「01 全画面」](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=4-41322)。各設計書から画面と説明のフレームを参照する
- [Figma「推しのよりみち（最新）」のページ「02 主要な動線」](https://www.figma.com/design/ol2HCZEcCYc3gnr3lJmADF?node-id=31-9166)。矢印・分岐と再掲された画面を参照する

Figma に描かれていない入力チェック・課金判定・定期処理などの条件:

- [業務ルール](../04_ユーザーストーリー/業務ルール.md)（決まっている仕様）・[機能一覧](../04_ユーザーストーリー/機能一覧.md)（機能）

各画面の「関連する機能」に書いた A-01 などは、[機能一覧](../04_ユーザーストーリー/機能一覧.md) の機能の ID。
