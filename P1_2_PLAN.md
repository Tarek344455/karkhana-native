# خطة Phase 1.2 — جسر ترمكس وواجهة العرض العربية

## الهدف
تنفيذ جسر ترمكس (MethodChannel + RUN_COMMAND) وواجهة عرض عربية أصلية (Flutter RTL + TextField) لتطبيق KARKHANA Native.

## المكونات المتأثرة
- android/app/src/main/kotlin/com/karkhana/nativeapp/MainActivity.kt — جسر Kotlin
- lib/main.dart — واجهة Flutter مع RTL
- android/app/src/main/AndroidManifest.xml — الأذونات المطلوبة
- .github/workflows/build-apk.yml — تأكيد CI

## ما لن يتغير
- لا تعديل على OpenCode
- لا تعديل على إعدادات ترمكس الأساسية
- لا تعديل على Notion Delivery Engine
- لا تعديل على Kashkool

## خطوات العمل
1. تحديث AndroidManifest بإذن WRITE_EXTERNAL_STORAGE وQUERY_PACKAGES لترمكس
2. تحديث MainAware بجسر MethodChannel لـ: storage permission، vault file IO، Termux RUN_COMMAND
3. تحديث main.dart بواجهة RTL مع نصوص عربية إنجليزية مختلطة
4. اختبار CI عبر GitHub Actions
5. fortress-guard PASS

## معايير النجاح
- CI نجح وAPK arm64-v8a يحتوي على libapp.so
- fortress-guard PASS
- واجهة تظهر نصوص عربية correctamente في Flutter RTL