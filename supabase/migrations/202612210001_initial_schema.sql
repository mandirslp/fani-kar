-- فنی‌کار شهرکرد | طرح اولیه پایگاه داده
create extension if not exists pgcrypto;
create type public.user_role as enum ('customer','technician','business','admin');
create type public.ad_status as enum ('draft','pending','approved','rejected','archived');
create type public.subscription_plan as enum ('free','professional','gold');
create table public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 full_name text, phone text unique, role public.user_role not null default 'customer',
 avatar_path text, created_at timestamptz not null default now()
);
create table public.regions (
 id bigint generated always as identity primary key, name text not null unique,
 city text not null default 'شهرکرد', is_active boolean not null default true
);
create table public.categories (
 id bigint generated always as identity primary key, title text not null unique,
 slug text not null unique, icon text, is_active boolean not null default true,
 sort_order int not null default 0
);
insert into public.categories(title,slug,sort_order) values
('تعمیر لوازم خانگی','home-appliance',1),('تأسیسات و لوله‌کشی','plumbing',2),
('برق‌کاری ساختمان','electrician',3),('کولر و تهویه','hvac',4),('تعمیر خودرو','auto-repair',5),
('جوشکاری و آهنگری','welding',6),('نقاشی ساختمان','painting',7),('کامپیوتر و لپ‌تاپ','computer',8),
('موبایل و تبلت','mobile',9),('گرمایش و پکیج','heating',10),('کلید و قفل','locksmith',11),
('دوربین مداربسته','cctv',12),('نجاری و کابینت','carpentry',13),('آسانسور','elevator',14),
('مبل‌شویی','upholstery',15),('خدمات فنی عمومی','general-services',16),('نصب و تعمیرات','installation',17)
on conflict (slug) do nothing;
create table public.businesses (
 id uuid primary key default gen_random_uuid(), owner_id uuid not null references public.profiles(id),
 title text not null, slug text unique, description text, phone text, address text,
 region_id bigint references public.regions(id), latitude double precision, longitude double precision,
 verified boolean not null default false, created_at timestamptz not null default now()
);
create table public.ads (
 id uuid primary key default gen_random_uuid(), owner_id uuid not null references public.profiles(id),
 business_id uuid references public.businesses(id), category_id bigint not null references public.categories(id),
 region_id bigint references public.regions(id), title text not null, description text not null,
 phone text, status public.ad_status not null default 'pending',
 is_featured boolean not null default false, is_urgent boolean not null default false,
 views_count bigint not null default 0, calls_count bigint not null default 0,
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table public.ad_images (
 id uuid primary key default gen_random_uuid(), ad_id uuid not null references public.ads(id) on delete cascade,
 storage_path text not null, sort_order int not null default 0
);
create table public.reviews (
 id uuid primary key default gen_random_uuid(), ad_id uuid not null references public.ads(id) on delete cascade,
 author_id uuid not null references public.profiles(id), rating int not null check (rating between 1 and 5),
 body text, created_at timestamptz not null default now(), unique(ad_id,author_id)
);
create table public.subscriptions (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references public.profiles(id),
 plan public.subscription_plan not null default 'free', starts_at timestamptz not null default now(),
 ends_at timestamptz, payment_status text not null default 'manual_pending'
);
create table public.banners (
 id uuid primary key default gen_random_uuid(), title text not null, image_path text not null,
 target_url text, is_active boolean not null default false, starts_at timestamptz, ends_at timestamptz
);
create table public.payments (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references public.profiles(id),
 amount bigint not null check(amount > 0), method text not null default 'manual',
 reference text, status text not null default 'pending', created_at timestamptz not null default now()
);
create table public.support_tickets (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references public.profiles(id),
 subject text not null, status text not null default 'open', created_at timestamptz not null default now()
);
create table public.ticket_messages (
 id uuid primary key default gen_random_uuid(), ticket_id uuid not null references public.support_tickets(id) on delete cascade,
 sender_id uuid not null references public.profiles(id), body text not null, created_at timestamptz not null default now()
);
create or replace function public.is_admin() returns boolean language sql stable security definer set search_path=public
as $$ select exists(select 1 from public.profiles where id=auth.uid() and role='admin') $$;
alter table public.profiles enable row level security;
alter table public.regions enable row level security;
alter table public.categories enable row level security;
alter table public.businesses enable row level security;
alter table public.ads enable row level security;
alter table public.ad_images enable row level security;
alter table public.reviews enable row level security;
alter table public.subscriptions enable row level security;
alter table public.banners enable row level security;
alter table public.payments enable row level security;
alter table public.support_tickets enable row level security;
alter table public.ticket_messages enable row level security;
create policy "profiles readable by authenticated" on public.profiles for select to authenticated using (true);
create policy "profile owner update" on public.profiles for update to authenticated using(id=auth.uid() or public.is_admin()) with check(id=auth.uid() or public.is_admin());
create policy "public active categories" on public.categories for select using(is_active or public.is_admin());
create policy "public active regions" on public.regions for select using(is_active or public.is_admin());
create policy "public approved ads" on public.ads for select using(status='approved' or owner_id=auth.uid() or public.is_admin());
create policy "owners create ads" on public.ads for insert to authenticated with check(owner_id=auth.uid());
create policy "owners update pending ads" on public.ads for update to authenticated using(owner_id=auth.uid() or public.is_admin()) with check(owner_id=auth.uid() or public.is_admin());
create policy "owners delete ads" on public.ads for delete to authenticated using(owner_id=auth.uid() or public.is_admin());
create policy "public businesses" on public.businesses for select using(true);
create policy "business owner writes" on public.businesses for all to authenticated using(owner_id=auth.uid() or public.is_admin()) with check(owner_id=auth.uid() or public.is_admin());
create policy "images follow ad visibility" on public.ad_images for select using(exists(select 1 from public.ads a where a.id=ad_id and (a.status='approved' or a.owner_id=auth.uid() or public.is_admin())));
create policy "image owners manage" on public.ad_images for all to authenticated using(exists(select 1 from public.ads a where a.id=ad_id and (a.owner_id=auth.uid() or public.is_admin()))) with check(exists(select 1 from public.ads a where a.id=ad_id and (a.owner_id=auth.uid() or public.is_admin())));
create policy "reviews public read" on public.reviews for select using(true);
create policy "authenticated review insert" on public.reviews for insert to authenticated with check(author_id=auth.uid());
create policy "review owner or admin" on public.reviews for delete to authenticated using(author_id=auth.uid() or public.is_admin());
create policy "subscriptions private" on public.subscriptions for select to authenticated using(user_id=auth.uid() or public.is_admin());
create policy "subscriptions admin manage" on public.subscriptions for all to authenticated using(public.is_admin()) with check(public.is_admin());
create policy "active banners public" on public.banners for select using(is_active and (starts_at is null or starts_at<=now()) and (ends_at is null or ends_at>=now()));
create policy "banner admin manage" on public.banners for all to authenticated using(public.is_admin()) with check(public.is_admin());
create policy "payments private" on public.payments for select to authenticated using(user_id=auth.uid() or public.is_admin());
create policy "payments owner create" on public.payments for insert to authenticated with check(user_id=auth.uid());
create policy "payments admin update" on public.payments for update to authenticated using(public.is_admin()) with check(public.is_admin());
create policy "tickets private" on public.support_tickets for all to authenticated using(user_id=auth.uid() or public.is_admin()) with check(user_id=auth.uid() or public.is_admin());
create policy "ticket messages scoped" on public.ticket_messages for all to authenticated using(sender_id=auth.uid() or public.is_admin() or exists(select 1 from public.support_tickets t where t.id=ticket_id and t.user_id=auth.uid())) with check(sender_id=auth.uid() or public.is_admin());
-- Storage bucket را پس از اجرای migration در پنل Supabase با نام ad-images و دسترسی خصوصی بسازید.
