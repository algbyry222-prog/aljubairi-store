-- =========================================================================
-- سكريبت تأسيس قاعدة بيانات موقع الجبيري لتجارة الأدوات المنزلية (Supabase)
-- انسخ هذا الملف بالكامل والصقه في SQL Editor داخل لوحة Supabase ثم اضغط Run
-- =========================================================================

-- 1. جدول إعدادات المتجر وبيانات التواصل
create table if not exists public.store_settings (
  id integer primary key default 1 check (id = 1),
  brand_ar text not null default 'الجبيري لتجارة الأدوات المنزلية',
  brand_en text not null default 'Al jubairi',
  slogan text not null default 'معكم في تفاصيل كل منزل',
  welcome_title text not null default 'أهلاً بكم في محلات الجبيري لتجارة الأدوات المنزلية',
  welcome_subtitle text not null default 'تشكيلة مختارة من أجود الأدوات المنزلية وأواني الطبخ والضيافة لبيوتكم في إب',
  address text not null default 'إب – شارع العدين – جوار الزوقري للهواتف',
  whatsapp text not null default '771778110',
  phone_secondary text not null default '772226081',
  landline text not null default '04533827',
  updated_at timestamptz not null default now()
);

-- إدراج البيانات الرسمية الافتراضية
insert into public.store_settings (id) values (1) on conflict (id) do nothing;

-- 2. جدول أقسام المنتجات
create table if not exists public.categories (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  icon text default '🏺',
  sort_order integer not null default 0,
  is_published boolean not null default true,
  created_at timestamptz not null default now()
);

-- إدراج الأقسام الأولية العشرة المعتمدة (تُضاف مرة واحدة فقط إذا كان الجدول فارغاً)
insert into public.categories (name, icon, sort_order)
select v.name, v.icon, v.sort_order
from (values
  ('القدور والمقالي', '🍳', 1),
  ('قدور الضغط', '🍲', 2),
  ('الشولات', '🔥', 3),
  ('التنور', '🫓', 4),
  ('أدوات الطبخ', '🥄', 5),
  ('أباريق الشاي', '🫖', 6),
  ('ثلاجات الشاي الزجاجية', '🧴', 7),
  ('الأكواب والفناجين', '☕', 8),
  ('أدوات التنظيم', '🧺', 9),
  ('الأدوات المنزلية الأخرى', '🏠', 10)
) as v(name, icon, sort_order)
where not exists (select 1 from public.categories);

-- 3. جدول مواسم الجبيري
create table if not exists public.seasons (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  description text default '',
  image_url text default '',
  start_date date,
  end_date date,
  is_active boolean not null default false,
  is_published boolean not null default true,
  created_at timestamptz not null default now()
);

-- 4. جدول المنتجات
create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  model_number text default '',
  category_id uuid references public.categories(id) on delete set null,
  description text default '',
  specs text default '',
  price numeric(12, 2),
  old_price numeric(12, 2),
  show_price boolean not null default false,
  availability text not null default 'متوفر' check (availability in ('متوفر', 'غير متوفر حالياً', 'يحتاج إلى تأكيد')),
  main_image text default '',
  extra_images jsonb not null default '[]'::jsonb,
  is_new boolean not null default false,
  is_featured boolean not null default false,
  is_offer boolean not null default false,
  offer_label text default '',
  season_ids jsonb not null default '[]'::jsonb,
  is_published boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 5. جدول البانرات الرئيسية
create table if not exists public.banners (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  subtitle text default '',
  image_url text default '',
  link_section text default 'catalog',
  sort_order integer not null default 0,
  is_published boolean not null default true,
  created_at timestamptz not null default now()
);

-- 6. جدول جديد الجبيري (المستجدات والمنشورات)
create table if not exists public.posts (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  content text not null default '',
  image_url text default '',
  is_published boolean not null default true,
  created_at timestamptz not null default now()
);

-- 7. جدول حلقات معلومة من الجبيري
create table if not exists public.tips (
  id uuid primary key default gen_random_uuid(),
  episode_number text default '',
  title text not null,
  summary text default '',
  content text not null default '',
  image_url text default '',
  is_published boolean not null default true,
  created_at timestamptz not null default now()
);

-- =========================================================================
-- تفعيل الحماية الصارمة على مستوى الصفوف (Row Level Security - RLS)
-- الزوار: قراءة المحتوى المنشور فقط | المدير المسجل دخوله: تحكم كامل
-- =========================================================================

alter table public.store_settings enable row level security;
alter table public.categories enable row level security;
alter table public.seasons enable row level security;
alter table public.products enable row level security;
alter table public.banners enable row level security;
alter table public.posts enable row level security;
alter table public.tips enable row level security;

-- سياسات القراءة العامة (للزوار)
create policy "Public read settings" on public.store_settings for select using (true);
create policy "Public read published categories" on public.categories for select using (is_published = true or auth.role() = 'authenticated');
create policy "Public read published seasons" on public.seasons for select using (is_published = true or auth.role() = 'authenticated');
create policy "Public read published products" on public.products for select using (is_published = true or auth.role() = 'authenticated');
create policy "Public read published banners" on public.banners for select using (is_published = true or auth.role() = 'authenticated');
create policy "Public read published posts" on public.posts for select using (is_published = true or auth.role() = 'authenticated');
create policy "Public read published tips" on public.tips for select using (is_published = true or auth.role() = 'authenticated');

-- سياسات التعديل والإضافة والحذف (للمدير المسجل دخوله فقط)
create policy "Admin write settings" on public.store_settings for all using (auth.role() = 'authenticated') with check (auth.role() = 'authenticated');
create policy "Admin write categories" on public.categories for all using (auth.role() = 'authenticated') with check (auth.role() = 'authenticated');
create policy "Admin write seasons" on public.seasons for all using (auth.role() = 'authenticated') with check (auth.role() = 'authenticated');
create policy "Admin write products" on public.products for all using (auth.role() = 'authenticated') with check (auth.role() = 'authenticated');
create policy "Admin write banners" on public.banners for all using (auth.role() = 'authenticated') with check (auth.role() = 'authenticated');
create policy "Admin write posts" on public.posts for all using (auth.role() = 'authenticated') with check (auth.role() = 'authenticated');
create policy "Admin write tips" on public.tips for all using (auth.role() = 'authenticated') with check (auth.role() = 'authenticated');

-- =========================================================================
-- إنشاء مخزن الصور (Storage Bucket) باسم media
-- =========================================================================

insert into storage.buckets (id, name, public)
values ('media', 'media', true)
on conflict (id) do nothing;

-- السماح للزوار بعرض الصور وللمدير فقط برفع وحذف الصور
create policy "Public view media" on storage.objects
for select using (bucket_id = 'media');

create policy "Admin upload media" on storage.objects
for insert with check (bucket_id = 'media' and auth.role() = 'authenticated');

create policy "Admin update media" on storage.objects
for update using (bucket_id = 'media' and auth.role() = 'authenticated');

create policy "Admin delete media" on storage.objects
for delete using (bucket_id = 'media' and auth.role() = 'authenticated');
