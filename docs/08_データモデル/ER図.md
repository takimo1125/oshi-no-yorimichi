# ER 図

全表の列・型・キー・null 可否の ER 図。表と列の意味・制約は [README](README.md) を参照。型の `varchar_N` は `varchar(N)`、`PK` 主キー、`FK` 外部キー、`UK` 一意、`"null"` は null 可（付かない列は not null）。`t_report.reporter_user_id`・`target_id` は外部キーを張らない（[ADR-0015](../12_ADR/0015-いいねコメントは対象ごとに外部キーを張り通報は張らない.md)）。`t_email_suppression` も外部キーを張らない（[データモデル：メールの送信停止](README.md#メールの送信停止)）。`t_photo.target_id` は付け先の種類（`target_type`）によって指す表が変わるので、外部キーを張らず、線も引かない（[ADR-0029](../12_ADR/0029-写真は付け先の種類とIDを自分で持つ.md)）。`t_notification.target_id` も、通知の種類（`notification_type`）によって指す表が変わるので、外部キーを張らず、線も引かない（[ADR-0028](../12_ADR/0028-通知の対象を通知の種類と1つのIDで持つ.md)）。

```mermaid
erDiagram
  m_user {
    id bigint PK
    public_id uuid UK
    cognito_sub varchar_36 UK
    username varchar_20 UK
    email varchar_254
    registration_completed_at timestamptz "null"
    sessions_invalid_before timestamptz "null"
    password_login_disabled_at timestamptz "null"
    suspended_at timestamptz "null"
    withdrawal_requested_at timestamptz "null"
    created_at timestamptz
    updated_at timestamptz
  }
  m_user_profile {
    id bigint PK
    user_id bigint FK, UK
    display_name varchar_30
    bio varchar_160
    created_at timestamptz
    updated_at timestamptz
  }
  m_legal_document_version {
    id bigint PK
    public_id uuid UK
    document_type varchar_16
    version integer
    is_reconsent_required boolean
    body_markdown varchar_100000
    body_sha256 varchar_64
    change_summary varchar_1000 "null"
    enacted_on date
    announced_at timestamptz
    effective_at timestamptz
    created_at timestamptz
    created_by varchar_64
  }
  t_user_legal_consent {
    id bigint PK
    user_id bigint FK
    legal_document_version_id bigint FK
    consented_at timestamptz
    consent_source_type varchar_32
    created_at timestamptz
  }
  t_user_legal_revision_ack {
    id bigint PK
    user_id bigint FK
    legal_document_version_id bigint FK
    acknowledged_at timestamptz
    created_at timestamptz
  }
  m_tag {
    id bigint PK
    tag_name varchar_30
    normalized_name varchar_30 UK
    description varchar_500 "null"
    created_at timestamptz
    updated_at timestamptz
  }
  m_goods {
    id bigint PK
    public_id uuid UK
    user_id bigint FK
    goods_name varchar_50
    goods_type varchar_32 "null"
    welcomed_on date "null"
    welcomed_place varchar_50 "null"
    official_url varchar_2000 "null"
    memo varchar_300 "null"
    created_at timestamptz
    updated_at timestamptz
  }
  t_photo {
    id bigint PK
    public_id uuid UK
    user_id bigint FK
    status varchar_32
    target_type varchar_32
    target_id bigint "null"
    position integer "null"
    content_type varchar_32
    byte_size bigint
    width integer "null"
    height integer "null"
    created_at timestamptz
    updated_at timestamptz
  }
  t_record {
    id bigint PK
    public_id uuid UK
    user_id bigint FK
    status varchar_32
    recorded_on date "null"
    body varchar_300
    record_type varchar_32 "null"
    visibility_type varchar_32 "null"
    posted_at timestamptz "null"
    hidden_at timestamptz "null"
    created_at timestamptz
    updated_at timestamptz
  }
  t_exhibition {
    id bigint PK
    public_id uuid UK
    user_id bigint FK
    title varchar_40
    description varchar_200 "null"
    visibility_type varchar_32
    cover_photo_id bigint FK "null"
    first_published_at timestamptz "null"
    hidden_at timestamptz "null"
    created_at timestamptz
    updated_at timestamptz
  }
  t_record_tag {
    id bigint PK
    record_id bigint FK
    tag_id bigint FK
    position integer
    created_at timestamptz
  }
  t_goods_tag {
    id bigint PK
    goods_id bigint FK
    tag_id bigint FK
    position integer
    created_at timestamptz
  }
  t_record_goods {
    id bigint PK
    record_id bigint FK
    goods_id bigint FK
    position integer
    created_at timestamptz
  }
  t_user_oshi_tag {
    id bigint PK
    user_id bigint FK
    tag_id bigint FK
    position integer
    created_at timestamptz
  }
  t_exhibition_record {
    id bigint PK
    exhibition_id bigint FK
    record_id bigint FK
    position integer
    commentary varchar_200 "null"
    created_at timestamptz
    updated_at timestamptz
  }
  t_record_comment {
    id bigint PK
    public_id uuid UK
    user_id bigint FK
    record_id bigint FK
    body varchar_300
    hidden_at timestamptz "null"
    created_at timestamptz
  }
  t_exhibition_comment {
    id bigint PK
    public_id uuid UK
    user_id bigint FK
    exhibition_id bigint FK
    body varchar_300
    hidden_at timestamptz "null"
    created_at timestamptz
  }
  t_record_like {
    id bigint PK
    user_id bigint FK
    record_id bigint FK
    created_at timestamptz
  }
  t_exhibition_like {
    id bigint PK
    user_id bigint FK
    exhibition_id bigint FK
    created_at timestamptz
  }
  t_user_follow {
    id bigint PK
    follower_user_id bigint FK
    following_user_id bigint FK
    created_at timestamptz
  }
  t_tag_follow {
    id bigint PK
    user_id bigint FK
    tag_id bigint FK
    created_at timestamptz
  }
  t_user_block {
    id bigint PK
    user_id bigint FK
    blocked_user_id bigint FK
    created_at timestamptz
  }
  t_user_mute {
    id bigint PK
    user_id bigint FK
    muted_user_id bigint FK
    created_at timestamptz
  }
  t_report {
    id bigint PK
    public_id uuid UK
    reporter_user_id bigint
    target_type varchar_32
    target_id bigint
    reason_type varchar_32
    detail varchar_500 "null"
    status varchar_32
    resolved_at timestamptz "null"
    created_at timestamptz
    updated_at timestamptz
  }
  t_notification {
    id bigint PK
    public_id uuid UK
    recipient_user_id bigint FK
    notification_type varchar_32
    actor_user_id bigint FK "null"
    target_id bigint "null"
    dedupe_key varchar_64 "null"
    created_at timestamptz
    read_at timestamptz "null"
  }
  m_user_notification_setting {
    id bigint PK
    user_id bigint FK, UK
    is_social_enabled boolean
    is_weekend_digest_enabled boolean
    is_goods_anniversary_enabled boolean
    is_exhibition_published_enabled boolean
    is_export_enabled boolean
    is_weekly_gallery_enabled boolean
    is_weekend_digest_email_enabled boolean
    unsubscribe_token varchar_64 UK "null"
    created_at timestamptz
    updated_at timestamptz
  }
  t_subscription {
    id bigint PK
    user_id bigint FK, UK
    stripe_customer_id varchar_255 UK "null"
    stripe_subscription_id varchar_255 UK "null"
    status varchar_32 "null"
    current_period_end_at timestamptz "null"
    is_cancel_scheduled boolean
    stripe_checkout_session_id varchar_255 "null"
    checkout_started_at timestamptz "null"
    portal_returned_at timestamptz "null"
    stripe_synced_at timestamptz "null"
    created_at timestamptz
    updated_at timestamptz
  }
  t_export {
    id bigint PK
    public_id uuid UK
    user_id bigint FK
    exhibition_id bigint FK "null"
    exhibition_title varchar_40
    exhibition_description varchar_200 "null"
    cover_photo_id bigint FK "null"
    export_type varchar_32
    status varchar_32
    file_key varchar_512 "null"
    expires_at timestamptz "null"
    revoked_at timestamptz "null"
    created_at timestamptz
    updated_at timestamptz
  }
  t_export_record {
    id bigint PK
    export_id bigint FK
    record_id bigint FK
    position integer
    commentary varchar_200 "null"
    created_at timestamptz
  }
  t_email_suppression {
    id bigint PK
    email varchar_254 UK
    reason_type varchar_32
    created_at timestamptz
  }
  m_user ||--|| m_user_profile : "user_id"
  m_user ||--o{ t_user_legal_consent : "user_id"
  m_legal_document_version ||--o{ t_user_legal_consent : "legal_document_version_id"
  m_user ||--o{ t_user_legal_revision_ack : "user_id"
  m_legal_document_version ||--o{ t_user_legal_revision_ack : "legal_document_version_id"
  m_user ||--o{ m_goods : "user_id"
  m_user ||--o{ t_photo : "user_id"
  m_user ||--o{ t_record : "user_id"
  m_user ||--o{ t_exhibition : "user_id"
  t_photo |o--o{ t_exhibition : "cover_photo_id"
  t_record ||--o{ t_record_tag : "record_id"
  m_tag ||--o{ t_record_tag : "tag_id"
  m_goods ||--o{ t_goods_tag : "goods_id"
  m_tag ||--o{ t_goods_tag : "tag_id"
  t_record ||--o{ t_record_goods : "record_id"
  m_goods ||--o{ t_record_goods : "goods_id"
  m_user ||--o{ t_user_oshi_tag : "user_id"
  m_tag ||--o{ t_user_oshi_tag : "tag_id"
  t_exhibition ||--o{ t_exhibition_record : "exhibition_id"
  t_record ||--o{ t_exhibition_record : "record_id"
  m_user ||--o{ t_record_comment : "user_id"
  t_record ||--o{ t_record_comment : "record_id"
  m_user ||--o{ t_exhibition_comment : "user_id"
  t_exhibition ||--o{ t_exhibition_comment : "exhibition_id"
  m_user ||--o{ t_record_like : "user_id"
  t_record ||--o{ t_record_like : "record_id"
  m_user ||--o{ t_exhibition_like : "user_id"
  t_exhibition ||--o{ t_exhibition_like : "exhibition_id"
  m_user ||--o{ t_user_follow : "follower_user_id"
  m_user ||--o{ t_user_follow : "following_user_id"
  m_user ||--o{ t_tag_follow : "user_id"
  m_tag ||--o{ t_tag_follow : "tag_id"
  m_user ||--o{ t_user_block : "user_id"
  m_user ||--o{ t_user_block : "blocked_user_id"
  m_user ||--o{ t_user_mute : "user_id"
  m_user ||--o{ t_user_mute : "muted_user_id"
  m_user ||--o{ t_notification : "recipient_user_id"
  m_user |o--o{ t_notification : "actor_user_id"
  m_user ||--o| m_user_notification_setting : "user_id"
  m_user ||--o| t_subscription : "user_id"
  m_user ||--o{ t_export : "user_id"
  t_exhibition |o--o{ t_export : "exhibition_id"
  t_photo |o--o{ t_export : "cover_photo_id"
  t_export ||--o{ t_export_record : "export_id"
  t_record ||--o{ t_export_record : "record_id"
```
