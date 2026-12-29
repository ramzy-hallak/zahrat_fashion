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

## لقطات من التطبيق

| المنتجات | تفاصيل المنتج | الدردشة |
|---|---|---|
| ![المنتجات](https://eqmscgevwqolgciwfhsh.supabase.co/storage/v1/object/public/product-images/media-generation-mobile-app-screenshot-mockup-a-0-40fdffce-d7fc-4417-99d4-c0abd493c091.webp) | ![تفاصيل المنتج](https://eqmscgevwqolgciwfhsh.supabase.co/storage/v1/object/public/product-images/media-generation-mobile-app-screenshot-mockup-a-0-f67f724c-b9e0-4f41-a393-378eef25a86d.webp) | ![الدردشة](https://eqmscgevwqolgciwfhsh.supabase.co/storage/v1/object/public/product-images/media-generation-mobile-app-screenshot-mockup-a-0-47e90b86-45c9-4b41-92d7-56145728dff0.webp) |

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

انسخ `config.example.json` إلى `config.json` وحط فيه رابط مشروع Supabase والمفتاح الـ Publishable، وبعدين:

```bash
flutter pub get
flutter run --dart-define-from-file=config.json
```

ملف `config.json` محلي ومو مرفوع على GitHub (موجود في `.gitignore`) حتى ما تنكشف المفاتيح. يحتاج المشروع كمان ملف `android/app/google-services.json` من Firebase.

## الاختبارات

```bash
flutter test
```
