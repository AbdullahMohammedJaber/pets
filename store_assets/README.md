# Petly — ملفات الرفع على المتاجر

## Google Play (`google_play/`)
| الملف | المقاس | مكانه في Play Console |
|---|---|---|
| `icon_512.png` | 512×512 | App icon |
| `feature_graphic_1024x500.png` | 1024×500 | Feature graphic |
| `screenshots/01…06.png` | 1080×1920 | Phone screenshots (2–8) |

## App Store (`app_store/`)
| الملف | المقاس | مكانه في App Store Connect |
|---|---|---|
| `icon_1024.png` | 1024×1024 | (يُؤخذ تلقائياً من الـ build) |
| `screenshots_6.9in/01…06.png` | 1320×2868 | iPhone 6.9" Display (المطلوب) |
| `screenshots_1179x2556/01…06.png` | 1179×2556 | iPhone 6.3" Display (اختياري) |

التطبيق للآيفون فقط، فما تحتاج لقطات آيباد.

## مفتاح Android (Upload key)
- `android/app/upload-keystore.jks` وكلمة السر في `android/key.properties` (alias: `upload`).
- **احتفظ بنسخة احتياطية من الملفين في مكان آمن خارج المشروع.** إذا ضاع المفتاح ما تقدر ترفع تحديثات إلا بطلب إعادة تعيين من Google.
- لا ترفع الملفين على git (موجودين في `android/.gitignore`).
- عند إنشاء التطبيق في Play Console فعّل **Play App Signing** (الافتراضي)، والملف اللي ترفعه موقّع بمفتاح الرفع هذا.

البناء:
```
flutter build appbundle --release
```
الناتج: `build/app/outputs/bundle/release/app-release.aab`

## iOS (يحتاج جهاز Mac + حساب Apple Developer)
1. افتح `ios/Runner.xcworkspace` في Xcode → Runner → Signing & Capabilities:
   اختر الـ Team، وخلّ Automatically manage signing مفعّل (Bundle ID: `com.onpoint.pets`).
2. فعّل Push Notifications في نفس الصفحة (الـ entitlements جاهزة).
3. في `ios/ExportOptions.plist` استبدل `TEAM_ID` بالـ Team ID.
4. أنشئ التطبيق في App Store Connect بنفس الـ Bundle ID.
5. البناء والرفع:
   ```
   flutter build ipa --release --export-options-plist=ios/ExportOptions.plist
   ```
   ثم ارفع `build/ios/ipa/*.ipa` عبر تطبيق Transporter.
6. في App Privacy أجب بما يطابق `ios/Runner/PrivacyInfo.xcprivacy`:
   الاسم، الإيميل، رقم الهاتف، الموقع الدقيق، الصور، الرسائل، معرّف الجهاز —
   كلها مرتبطة بالمستخدم، لوظائف التطبيق فقط، بدون تتبّع.

## قبل الإرسال للمراجعة
- ارفع رقم البناء في `pubspec.yaml` (`version: 1.0.0+1` → `+2`…) مع كل رفعة.
- أضف ملفات Firebase (`google-services.json` و `GoogleService-Info.plist`) لتشتغل الإشعارات.
- جهّز رابط سياسة الخصوصية (مطلوب في المتجرين)، وحساب تجريبي للمراجعين.
- Apple تشترط وجود خيار **حذف الحساب** داخل التطبيق للتطبيقات اللي فيها تسجيل.

## إعادة توليد اللقطات
`_src/raw/` فيها اللقطات الخام من المحاكي، و`_src/mockup.html` القالب.
```
powershell -ExecutionPolicy Bypass -File store_assets\_src\render.ps1
```
لالتقاط لقطات جديدة شغّل التطبيق ببيانات العرض:
`flutter run --dart-define=STORE_DEMO=true`
