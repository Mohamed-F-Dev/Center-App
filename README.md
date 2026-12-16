# دفتر — Center App

تطبيق إدارة السنترات التعليمية، مبني بـ Flutter بواجهة عربية كاملة من اليمين إلى اليسار.

## الهوية

- الاسم التجاري: **دفتر** (Daftar).
- الشعار الفعلي: `assets/images/app_logo.png` (نفس شعار الموقع والمشروع الحالي).
- رسومات التقديم: `assets/images/onboarding_students.png` و`onboarding_schedule.png` و`onboarding_management.png`.
- الألوان: الأخضر المزرق `#0F766E` لتطبيق السنتر، مع أزرق ترحيبي `#2B5CFF` لشاشتي البداية والتقديم المستوحى من المرجع.
- الخط: **Cairo** بكل أوزانها من `assets/fonts/`.
- نبرة الرسائل مطابقة للموقع: «إدارة أذكى. تعليم أفضل».

## البنية

```
lib/
├── core/
│   ├── constants/      # الهوية، الألوان، الثيم، النصوص، مفاتيح التخزين
│   ├── error/          # Exceptions و Failures وترجمة أخطاء Firebase للعربية
│   ├── routing/        # أسماء المسارات + onGenerateRoute والوسائط الآمنة
│   ├── utils/          # الاتصال، Hive، GetStorage، التنسيقات، التحقق
│   └── widgets/        # مكوّنات مشتركة (الشعار، خلفية الترحيب، مسار غير موجود)
├── features/
│   ├── splash/         # شاشة البداية الزرقاء + تهيئة التطبيق
│   ├── onboarding/     # تقديم التعريف بثلاث صفحات + cubit + repository
│   └── home/           # وجهة مؤقتة بعد التقديم
├── app.dart
├── injection_container.dart
├── firebase_options.dart
└── main.dart
```

## التدفق

1. الاسبلاش يهيئ Firebase وHive وGetStorage والاتصال.
2. عند أول تشغيل فقط ينتقل إلى شاشة التقديم `onboarding`.
3. عند إكمال التقديم أو تخطيه تُحفظ الراية `has_seen_intro` في GetStorage.
4. التشغيلات التالية تنتقل مباشرة إلى `home`.

## التشغيل

```bash
flutter pub get
flutter run -d chrome
```

- التطبيق يعمل بالعربية (`ar`) واتجاه `RTL` فقط.
- `Hive` للتخزين المهيكل و`GetStorage` للرايات السريعة، ويُهيّآن في `injection_container.dart`.
- Firebase مهيأ من نفس مشروع الموقع، مع بقاء التشغيل آمناً إذا تعذر تحميله.
- لمعاينة المقاسات أثناء التطوير اختيارياً:

```bash
flutter run --dart-define=ENABLE_DEVICE_PREVIEW=true
```
