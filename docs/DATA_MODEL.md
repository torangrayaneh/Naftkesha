# مدل داده پیشنهادی

## entities

### counterparties
- id: UUID (PK)
- first_name, last_name
- vehicle_number, vehicle_type
- phone nullable, notes nullable
- is_active
- created_at, updated_at

### dispatch_sheets
- id: UUID (PK)
- sheet_number (unique)
- service_date
- status: draft/posted/handed_over/archived
- created_by, created_at, posted_at nullable
- notes nullable

### dispatch_items
- id: UUID (PK)
- sheet_id (FK)
- counterparty_id (FK)
- row_number
- amount_minor (integer)
- receipt_number nullable
- description nullable
- created_at

### ledger_transactions
- id: UUID (PK)
- counterparty_id (FK)
- transaction_date
- direction: receipt/payment/opening/reversal/adjustment
- amount_minor (positive integer)
- receipt_number nullable
- description nullable
- dispatch_item_id nullable (FK)
- status: draft/posted/reversed
- created_by, created_at, posted_at nullable
- reversal_of_id nullable (FK)

### handovers
- id: UUID (PK)
- dispatch_sheet_id (FK)
- page_number
- status: prepared/handed_over/returned/archived
- handed_by, received_by nullable
- handover_receipt nullable
- handed_at nullable
- notes nullable

### audit_events
- id, actor_id, entity_type, entity_id, action, before_json, after_json, reason, created_at

### users and roles
برای نسخه محلی: users، roles و user_role_permissions؛ ذخیره امن credential و کنترل مجوز در application layer.

## روابط
- هر طرف‌حساب می‌تواند چندین ردیف خروج و چند تراکنش داشته باشد.
- هر لیست خروج چند ردیف دارد.
- هر ردیف خروج به یک طرف‌حساب متصل است.
- هر تحویل به یک لیست و شماره صفحه مشخص متصل است.
- هر تراکنش مالی به یک طرف‌حساب و در صورت ارتباط به ردیف خروج متصل است.

## قیود
- sheet_number یکتا.
- amount_minor > 0.
- row_number در هر sheet یکتا.
- foreign keys فعال.
- حذف طرف‌حساب دارای گردش مالی ممنوع؛ فقط غیرفعال‌سازی.
- تغییر تراکنش قطعی فقط با سند اصلاحی و audit event.
