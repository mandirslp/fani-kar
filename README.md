# فنی‌کار شهرکرد | فن‌آوران

سامانه فارسی و راست‌چین معرفی متخصصان و خدمات فنی شهرکرد. نسخه نخست شامل صفحه اصلی واکنش‌گرا، ۱۷ دسته‌بندی، ساختار Next.js و طرح اولیه پایگاه داده است.

## فناوری‌ها
Next.js App Router، TypeScript، Tailwind CSS، Lucide React، Supabase (Auth/PostgreSQL/Storage/RLS) و PWA.

## اجرای محلی
1. Node.js نسخه 20.9 یا بالاتر نصب کنید.
2. `npm install`
3. `.env.example` را به `.env.local` کپی و مقادیر Supabase را تنظیم کنید.
4. مهاجرت `supabase/migrations/202612210001_initial_schema.sql` را در Supabase SQL Editor اجرا کنید.
5. `npm run dev` و سپس `http://localhost:3000`.

## محیط
`NEXT_PUBLIC_SUPABASE_URL` و `NEXT_PUBLIC_SUPABASE_ANON_KEY` را تنظیم کنید. `SUPABASE_SERVICE_ROLE_KEY` فقط برای عملیات امن سمت سرور است و هرگز نباید در Git یا مرورگر قرار گیرد.

## Vercel
مخزن را در Vercel وارد کنید، Framework را Next.js انتخاب کنید، متغیرهای محیطی را در Project Settings تنظیم و Deploy را اجرا کنید.

## وضعیت
صفحه اصلی و ۱۷ دسته‌بندی نمایشی آماده‌اند. احراز هویت، CRUD آگهی، آپلود Storage، پنل‌ها، پرداخت، نقشه، آمار و تیکت در مراحل بعدی تکمیل می‌شوند. داده کسب‌وکار ساختگی درج نشده است. فونت Vazirmatn باید در مرحله بعد به‌صورت محلی یا از سرویس میزبانی معتبر متصل شود.

## امنیت
RLS روی جداول فعال است. نقش مدیر باید فقط از مسیر امن مدیریت تعیین شود. پیش از بهره‌برداری عمومی، سیاست‌های Storage، اعتبارسنجی فایل، مجوزهای نقش‌ها و گردش تأیید آگهی بازبینی و تست شوند.
