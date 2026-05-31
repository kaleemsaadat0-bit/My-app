# IQBAL TRADERS — Flutter Business Management App
## مکمل کاروباری مینجمنٹ سسٹم

---

## 📁 پروجیکٹ اسٹرکچر

```
iqbal_traders/
├── lib/
│   ├── main.dart                          ← ایپ کا مرکزی نقطہ آغاز
│   ├── models/
│   │   └── models.dart                   ← تمام ڈیٹا ماڈلز (Dart)
│   ├── database/
│   │   └── database_helper.dart          ← SQLite مکمل اسکیما + CRUD
│   ├── providers/
│   │   └── business_provider.dart        ← تمام بزنس لاجک + اسٹیٹ
│   ├── utils/
│   │   └── app_theme.dart                ← تھیم، رنگ، ہیلپرز
│   ├── widgets/
│   │   └── common_widgets.dart           ← ری یوز ایبل ویجٹس
│   └── screens/
│       ├── login_screen.dart             ← لاگ ان
│       ├── main_navigation_screen.dart   ← بٹم نیو + ڈرائر
│       ├── dashboard/
│       │   └── dashboard_screen.dart     ← ڈیش بورڈ
│       ├── customers/
│       │   ├── customers_screen.dart     ← کسٹمرز لسٹ
│       │   └── customer_detail_screen.dart← کسٹمر تفصیل
│       ├── suppliers/
│       │   └── suppliers_screen.dart     ← سپلائرز
│       ├── udhar/
│       │   └── udhar_screen.dart         ← ادھار مینجمنٹ
│       ├── stock/
│       │   └── stock_screen.dart         ← اسٹاک + ایڈجسٹمنٹ
│       ├── transactions/
│       │   ├── transactions_screen.dart  ← فروخت + خریداری لسٹ
│       │   └── add_sale_screen.dart      ← نئی فروخت + نئی خریداری
│       ├── expenses/
│       │   └── expenses_screen.dart      ← اخراجات
│       ├── reports/
│       │   └── reports_screen.dart       ← رپورٹس (تاریخ فلٹر)
│       ├── profit/
│       │   └── profit_cash_screen.dart   ← منافع تجزیہ + کیش ان/آؤٹ
│       ├── partners/
│       │   └── partners_screen.dart      ← پارٹنرز
│       └── settings/
│           └── settings_screen.dart      ← سیٹنگز + بیک اپ
├── pubspec.yaml                           ← ڈپینڈنسیز
└── android/
    └── app/src/main/
        └── AndroidManifest.xml           ← اینڈرائیڈ پرمیشنز
```

---

## 🗄️ SQLite ڈیٹا بیس ٹیبلز

| ٹیبل | مقصد |
|------|------|
| settings | شاپ نام، پاسورڈ، کیش بیلنس |
| customers | کسٹمر ریکارڈ + بیلنس |
| customer_transactions | کسٹمر لین دین تاریخچہ |
| suppliers | سپلائر ریکارڈ + بیلنس |
| supplier_transactions | سپلائر لین دین تاریخچہ |
| udhar | ادھار افراد |
| udhar_transactions | ادھار تاریخچہ |
| stock | اسٹاک آئٹمز + WAC ریٹ |
| purchase_history | خریداری تاریخچہ (WAC کیلکولیشن) |
| stock_adjustments | وزن کمی/اضافہ |
| sales | فروخت ریکارڈ |
| sale_items | فروخت آئٹمز + cost rate |
| purchases | خریداری ریکارڈ |
| purchase_items | خریداری آئٹمز |
| expenses | اخراجات |
| cash_in_out | کیش ان/آؤٹ انٹریاں |
| cash_history | کیش ان ہینڈ تاریخچہ |
| partners | پارٹنرز + شیئر فیصد |
| partner_withdrawals | پارٹنر نکاسی تاریخچہ |

---

## 💡 اہم بزنس لاجک

### WAC (Weighted Average Cost)
```
نیا WAC = (موجودہ مقدار × موجودہ WAC + نئی مقدار × نئی قیمت)
          ÷ (موجودہ مقدار + نئی مقدار)
```

### خالص منافع کیلکولیشن
```
خالص منافع = مجموعی منافع
            - کل اخراجات
            - وزن نقصان
            + وزن فائدہ
            - کسٹمر ڈسکاؤنٹ
            + سپلائر ڈسکاؤنٹ
            + کسٹمر ٹیکس
```

### کیش ان ہینڈ اپڈیٹ
```
فروخت نقد وصول → +کیش
خریداری نقد ادائیگی → -کیش
اخراجات → -کیش
کیش ان → +کیش
کیش آؤٹ → -کیش
کسٹمر وصولی → +کیش
سپلائر ادائیگی → -کیش
ادھار دیا → -کیش
ادھار لیا → +کیش
```

---

## ⚙️ انسٹالیشن

```bash
# 1. پروجیکٹ میں جائیں
cd iqbal_traders

# 2. ڈپینڈنسیز انسٹال کریں
flutter pub get

# 3. فونٹ فائل بنائیں (اگر ضرورت ہو)
mkdir -p assets/fonts
# NotoNastaliqUrdu-Regular.ttf کاپی کریں

# 4. ایپ چلائیں
flutter run

# 5. APK بنائیں
flutter build apk --release
```

---

## 🔐 ڈیفالٹ پاسورڈ: **1234**

---

## 📱 اسکرینز

1. ✅ لاگ ان اسکرین
2. ✅ ڈیش بورڈ (مکمل سمری)
3. ✅ کسٹمرز (CRUD + وصولی + ڈسکاؤنٹ + ٹیکس)
4. ✅ کسٹمر تفصیل (تاریخچہ + فروخت)
5. ✅ سپلائرز (CRUD + ادائیگی + ڈسکاؤنٹ)
6. ✅ ادھار مینجمنٹ (دیا/لیا/واپسی)
7. ✅ اسٹاک (CRUD + WAC + الرٹ + ایڈجسٹمنٹ)
8. ✅ نئی فروخت (آئٹم سرچ + ڈسکاؤنٹ + ادھار)
9. ✅ نئی خریداری (WAC خودبخود اپڈیٹ)
10. ✅ فروخت/خریداری لسٹ
11. ✅ اخراجات (کیٹیگری + فلٹر)
12. ✅ رپورٹس (تاریخ فلٹر + آئٹم وار)
13. ✅ منافع تجزیہ (مجموعی + ماہانہ + آئٹم وار)
14. ✅ کیش ان/آؤٹ + تاریخچہ
15. ✅ پارٹنرز (شیئر + نکاسی)
16. ✅ سیٹنگز (بیک اپ + ریسٹور + ریسیٹ)
17. ✅ UNDO سسٹم
