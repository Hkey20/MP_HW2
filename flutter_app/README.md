# CampusLife — Flutter Reference Codebase (HW2)

کد مرجع فلاتر اپلیکیشن **CampusLife** بر اساس مستندات طراحی `CampusLife_inspect.figcraft` و ساختار دیتابیس `DATABASE_SCHEMA.md` (چیدمان بومی فارسی RTL و تقویم شمسی).

## تنظیم شناسه دانشجویی الزامی

پیش از ساخت نسخه نهایی APK، شماره دانشجویی خود را جایگزین `401100000` کنید:

1. در فایل `android/app/build.gradle` مقدار `def studentId = "401100000"` را به شماره دانشجویی خود تغییر دهید:
   - **Package Name**: `ir.sharif.mp.{std_id}`
   - **App Display Name**: `{std_id}`
2. فونت دلخواه `BNazanin.ttf` و `BNazaninBold.ttf` را در مسیر `assets/fonts/` قرار دهید (در صورت نبود فایل فونت، سیستم به فونت پیش‌فرض فارسی دستگاه برمی‌گردد).

## دستورات اجرا و بیلد APK

```bash
flutter pub get
flutter run
flutter build apk --release
```

فایل خروجی در مسیر زیر ساخته می‌شود:
`build/app/outputs/flutter-apk/app-release.apk`
