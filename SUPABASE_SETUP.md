# Supabase холбох заавар (админтай хувилбар)

1. **Төсөл үүсгэх:** supabase.com → New project. "Enable Data API" идэвхтэй, "Grant API access to new tables" тэмдэглэсэн байна.
2. **Authentication → Providers → Email → "Confirm email"-ийг унтраа.**
3. **SQL Editor** → `supabase/schema.sql`-ийн бүх агуулгыг paste → **Run**.
4. **Түлхүүр:** Settings → Data API дахь `Project URL`, Settings → API Keys дахь publishable (эсвэл legacy `anon`) түлхүүрийг `lib/supabase_config.dart`-д хий.
5. `flutter pub get` → `flutter run -d chrome`
6. **Админ үүсгэх:** апп дээр "Шинээр бүртгүүлэх" → утас `99000000`, нууц үг `admin1234` (6+ тэмдэгт) → дараа нь SQL Editor дээр:
   ```sql
   update public.profiles set is_admin = true where phone = '99000000';
   ```
   Апп-аас гарч дахин нэвтэрвэл СӨХ админ самбар нээгдэнэ.
7. Оршин суугчаар дахин бүртгүүлж (жишээ `99112233`) хүсэлт илгээж, админ самбараас төлөв солиж шалга. Админ дээр хуудас шинэчлэхийг ↻ товчоор хийнэ.

Анхаарах: Android release build-д `AndroidManifest.xml`-д `INTERNET` permission нэм.
