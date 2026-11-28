# دليل النشر والتشغيل الإنتاجي — Modern Learning Skills (M.L.S)

هذا الدليل يوضح خطوات ربط المشروع بقاعدة بيانات **Supabase (PostgreSQL)** ونشره على الإنترنت (Production).

---

## 1. إعداد مشروع Supabase

1. أنشئ مشروعاً جديداً على [supabase.com](https://supabase.com).
2. من القائمة الجانبية افتح **SQL Editor** ونفّذ الملفات التالية بالترتيب:
   1. `supabase/migrations/001_initial_schema.sql` (الجداول، القيود، الفهارس، ودالة إنشاء الحساب التلقائي)
   2. `supabase/migrations/002_rls_policies.sql` (تفعيل Row Level Security وصلاحيات الطالب/المحاضر/الإدارة)
   3. `supabase/migrations/003_storage.sql` (إنشاء Buckets للمواد، التكاليف، وصور المفقودات مع صلاحياتها)
   4. `supabase/seed.sql` (البيانات الأولية للكليات، الأقسام، المقررات، الجداول، الامتحانات، الاختبارات، والمجموعات)
3. من **Authentication → Providers → Email**:
   - فعّل **Email** ويفضّل تفعيل **Confirm email** في بيئة الإنتاج.
   - في **Authentication → URL Configuration**: أضف رابط موقعك المنشور في **Site URL** و**Redirect URLs**.
4. من **Project Settings → API**: انسخ:
   - `Project URL` (`SUPABASE_URL`)
   - `anon public` key (`SUPABASE_ANON_KEY`)
   > ⚠️ **تنبيه أمني:** لا تضع مفتاح `service_role` في ملفات الواجهة الأمامية أو متغيرات البناء العامة أبداً.

---

## 2. ترقية أول حساب إدارة (Admin)

لأسباب أمنية، التسجيل العام عبر الواجهة ينشئ حساب `student` أو `lecturer` (بانتظار التوثيق) فقط، ولا يسمح بإنشاء `admin` مباشرة.
بعد تسجيل حسابك عبر صفحة `login.html`:
نفّذ في **SQL Editor**:
```sql
UPDATE public.profiles
SET role = 'admin', status = 'active'
WHERE email = 'admin@yourdomain.edu';
```

---

## 3. النشر الاختياري لدالة المساعد الذكي (Edge Function)

```bash
supabase functions deploy ai-assistant
supabase secrets set GEMINI_API_KEY=your_gemini_key_if_desired
```
*(في حال عدم ضبط `GEMINI_API_KEY`، تجيب الدالة تلقائياً من بيانات الطالب الحقيقية في قاعدة البيانات).*

---

## 4. التشغيل المحلي وبناء نسخة الإنتاج

```bash
npm install
cp .env.example .env
# أضف SUPABASE_URL و SUPABASE_ANON_KEY داخل .env
npm run build
npm test
npm run dev
```

---

## 5. النشر على الإنترنت (Netlify / Docker)

### أ) Netlify (مُوصى به)
1. اربط المستودع في Netlify (ملف `netlify.toml` مضبوط مسبقاً على `npm run build` ومجلد `dist` وترويسات الأمان CSP/HSTS).
2. من **Site configuration → Environment variables** أضف:
   - `SUPABASE_URL`
   - `SUPABASE_ANON_KEY`
   - `APP_ENV` = `production`
   - `ENABLE_DEMO_FALLBACK` = `false`
3. اضغط **Deploy site**.

### ب) Docker / Nginx
```bash
docker build \
  --build-arg SUPABASE_URL="https://YOUR_PROJECT.supabase.co" \
  --build-arg SUPABASE_ANON_KEY="YOUR_ANON_KEY" \
  -t mls-platform .
docker run -p 8080:80 mls-platform
```
