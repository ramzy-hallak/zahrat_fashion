# زهرة العرائس | Zahrat Fashion

تطبيق منتجات ودردشة لمتجر أزياء، مبني بـ Flutter وفق Clean Architecture.

## الميزات

- تسجيل دخول عبر Google باستخدام Firebase Authentication (بدون كلمة سر).
- عرض المنتجات وتفاصيلها والبحث عنها من Supabase.
- زر «تواصل معنا» تحت كل منتج يفتح دردشة مباشرة مع الأدمن.
- دردشة لحظية عبر Supabase Realtime، وتبويب المحادثات يظهر لحساب الأدمن فقط (`role = admin` في جدول `profiles`).
- كل مستخدم يسجل دخول ينضاف تلقائياً لجدول `profiles` بـ `role = user`.
- ملف شخصي مع تعديل الاسم وتسجيل الخروج.
- لغتان: العربية والإنجليزية (شيك بوكس)، مع قلب الاتجاه RTL/LTR.
- وضع ليلي (Dark mode).
- صور المنتجات مخزنة في Supabase Storage.

## البنية

```
lib/
  core/            # DI (get_it), theme, localization, error handling
  features/
    auth/          # Firebase Google sign-in
    products/      # Supabase products
    chat/          # Supabase Realtime chat
    profile/       # Supabase profiles + role
  home_view.dart   # bottom navigation (admin-aware)
```

كل feature مقسمة `data / domain / presentation`، وإدارة الحالة بـ Cubit، والأخطاء بـ `Either<Failure, T>` من fpdart.

## التشغيل

```bash
flutter pub get
flutter run
```

يحتاج المشروع ملف `android/app/google-services.json` من Firebase، ومفتاح Supabase Publishable في `lib/main.dart`.

## الاختبارات

```bash
flutter test
```
