# معماری فنی

## تصمیم پایه
Flutter + Dart با یک کدبیس برای Android و Windows 10. معماری feature-first با لایه‌های presentation، application، domain و data. منطق حسابداری در UI قرار نمی‌گیرد.

## ساختار هدف
```
lib/
  app/
    app.dart
    router/
    theme/
    localization/
  core/
    database/
    errors/
    formatting/
    security/
    widgets/
  features/
    counterparties/
      data/ domain/ application/ presentation/
    dispatch/
      data/ domain/ application/ presentation/
    ledger/
      data/ domain/ application/ presentation/
    handover/
      data/ domain/ application/ presentation/
    reports/
      data/ domain/ application/ presentation/
    settings/
      data/ domain/ application/ presentation/
```

## ذخیره‌سازی
نسخه اول: SQLite محلی، با migration نسخه‌بندی‌شده و کلیدهای خارجی فعال. Repository interface در domain/application تعریف شود تا در آینده backend یا همگام‌سازی افزوده شود. تاریخ‌ها به صورت UTC/ISO یا epoch ذخیره و در UI شمسی نمایش داده شوند.

## اصول مالی
- مبلغ به صورت integer در کوچک‌ترین واحد پول انتخاب‌شده ذخیره شود.
- هر تراکنش مالی دارای شناسه یکتا و مرجع منبع باشد.
- تراکنش قطعی حذف فیزیکی نشود؛ اصلاح با reversal/adjustment و دلیل ثبت شود.
- مانده از دفتر گردش محاسبه شود و در صورت cache شدن، قابلیت بازسازی داشته باشد.
- ثبت لیست و ردیف‌های مالی در یک تراکنش دیتابیس اتمیک انجام شود.

## چندسکویی
- قابلیت‌های مشترک در Dart.
- وابستگی‌های پلتفرمی پشت interface قرار گیرند.
- چاپ/فایل و مسیر ذخیره‌سازی در adapterهای Android و Windows پیاده شوند.
- تست‌های domain و محاسبات روی هر دو پلتفرم مستقل از UI اجرا شوند.

## امنیت و نگهداری
- احراز هویت محلی و نقش‌ها؛ رمز عبور هرگز به صورت متن ساده ذخیره نشود.
- نسخه‌برداری با نسخه schema و checksum؛ بازیابی ابتدا اعتبارسنجی شود.
- لاگ‌ها نباید اطلاعات حساس یا رمزها را ثبت کنند.
- همگام‌سازی چند دستگاهی تا زمان طراحی conflict resolution فعال نشود.
