-- ─────────────────────────────────────────────────────────────
-- STROVA CRM — Supabase Schema (clean, no reserved words)
-- Paste entire contents into Supabase SQL Editor and click Run
-- ─────────────────────────────────────────────────────────────

create extension if not exists "uuid-ossp";

-- ── PROFILES ─────────────────────────────────────────────────
create table if not exists profiles (
  id uuid references auth.users on delete cascade primary key,
  email text,
  full_name text,
  role text default 'member',
  created_at timestamptz default now()
);
alter table profiles enable row level security;
create policy "profiles_self" on profiles for all using (auth.uid() = id);

create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, email, full_name)
  values (new.id, new.email, new.raw_user_meta_data->>'full_name')
  on conflict (id) do nothing;
  return new;
end;
$$ language plpgsql security definer;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

-- ── PROSPECTS ────────────────────────────────────────────────
create table if not exists prospects (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references auth.users on delete cascade not null,
  business_name text not null,
  owner_name text,
  phone text,
  email text,
  town text,
  niche text,
  website text,
  gbp text,
  status text default 'Not contacted',
  priority text default '3',
  notes text,
  follow_up_date text,
  follow_up_note text,
  email_stage text,
  email_open text,
  email_followup text,
  activities jsonb default '[]',
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);
alter table prospects enable row level security;
create policy "prospects_owner" on prospects for all using (auth.uid() = user_id);

-- ── CLIENTS ──────────────────────────────────────────────────
create table if not exists clients (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references auth.users on delete cascade not null,
  business_name text not null,
  owner_name text,
  phone text,
  email text,
  division text default 'Websites & AI',
  stage text default '1',
  plan text,
  ad_plan text,
  content_plan text,
  mrr numeric default 0,
  setup_fee numeric,
  upsell text,
  upsell_date text,
  website text,
  gbp text,
  start_date text,
  next_payment text,
  notes text,
  created_at timestamptz default now()
);
alter table clients enable row level security;
create policy "clients_owner" on clients for all using (auth.uid() = user_id);

-- ── CALLS ────────────────────────────────────────────────────
create table if not exists calls (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references auth.users on delete cascade not null,
  outcome text,
  prospect text,
  logged_at timestamptz default now(),
  created_at timestamptz default now()
);
alter table calls enable row level security;
create policy "calls_owner" on calls for all using (auth.uid() = user_id);

-- ── CALLBACKS ────────────────────────────────────────────────
create table if not exists callbacks (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references auth.users on delete cascade not null,
  name text,
  scheduled_at text,
  done boolean default false,
  created_at timestamptz default now()
);
alter table callbacks enable row level security;
create policy "callbacks_owner" on callbacks for all using (auth.uid() = user_id);

-- ── ONBOARDINGS ──────────────────────────────────────────────
create table if not exists onboardings (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references auth.users on delete cascade not null,
  client_name text,
  plan text,
  ob_date text,
  steps jsonb default '[]',
  created_at timestamptz default now()
);
alter table onboardings enable row level security;
create policy "onboardings_owner" on onboardings for all using (auth.uid() = user_id);

-- ── TRANSACTIONS ─────────────────────────────────────────────
create table if not exists transactions (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references auth.users on delete cascade not null,
  tx_date text,
  tx_type text,
  amount numeric,
  description text,
  category text,
  client text,
  invoice text,
  notes text,
  created_at timestamptz default now()
);
alter table transactions enable row level security;
create policy "transactions_owner" on transactions for all using (auth.uid() = user_id);

-- ── CONTENT DAYS ─────────────────────────────────────────────
create table if not exists content_days (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references auth.users on delete cascade not null,
  client text,
  location text,
  shoot_date text,
  miles integer default 0,
  fee numeric default 0,
  status text default 'Booked',
  delivery_date text,
  delivered text default 'no',
  notes text,
  deliverables jsonb default '[]',
  created_at timestamptz default now()
);
alter table content_days enable row level security;
create policy "content_days_owner" on content_days for all using (auth.uid() = user_id);

-- ── ADS ──────────────────────────────────────────────────────
create table if not exists ads (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references auth.users on delete cascade not null,
  campaign_name text,
  platform text,
  spend numeric default 0,
  leads integer default 0,
  adcalls integer default 0,
  closed integer default 0,
  status text,
  start_date text,
  notes text,
  created_at timestamptz default now()
);
alter table ads enable row level security;
create policy "ads_owner" on ads for all using (auth.uid() = user_id);

-- ── POSTS ────────────────────────────────────────────────────
create table if not exists posts (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references auth.users on delete cascade not null,
  account text,
  platform text,
  post_date text,
  status text default 'drafted',
  caption text,
  notes text,
  created_at timestamptz default now()
);
alter table posts enable row level security;
create policy "posts_owner" on posts for all using (auth.uid() = user_id);

-- ── PROPOSALS ────────────────────────────────────────────────
create table if not exists proposals (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references auth.users on delete cascade not null,
  biz text,
  owner text,
  town text,
  division text,
  plan text,
  monthly numeric,
  setup_fee numeric,
  proposal_date text,
  why text,
  deliverables jsonb default '[]',
  created_at timestamptz default now()
);
alter table proposals enable row level security;
create policy "proposals_owner" on proposals for all using (auth.uid() = user_id);

-- ── REFERRALS ────────────────────────────────────────────────
create table if not exists referrals (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references auth.users on delete cascade not null,
  by_name text,
  to_name text,
  ref_date text,
  status text,
  notes text,
  created_at timestamptz default now()
);
alter table referrals enable row level security;
create policy "referrals_owner" on referrals for all using (auth.uid() = user_id);

-- ── REPORTS ──────────────────────────────────────────────────
create table if not exists reports (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references auth.users on delete cascade not null,
  client text,
  report_month text,
  visits integer,
  gbp_views integer,
  gbp_calls integer,
  directions integer,
  review_count integer,
  stars numeric,
  leads integer,
  jobs integer,
  work_done text,
  next_month text,
  notes text,
  created_at timestamptz default now()
);
alter table reports enable row level security;
create policy "reports_owner" on reports for all using (auth.uid() = user_id);

-- ── EMAIL TEMPLATES ──────────────────────────────────────────
create table if not exists email_templates (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references auth.users on delete cascade not null,
  template_name text,
  seq text,
  subject text,
  body text,
  notes text,
  created_at timestamptz default now()
);
alter table email_templates enable row level security;
create policy "email_templates_owner" on email_templates for all using (auth.uid() = user_id);

-- ── REVIEWS ──────────────────────────────────────────────────
create table if not exists reviews (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references auth.users on delete cascade not null,
  reviewer_name text,
  biz text,
  stars integer,
  platform text,
  review_date text,
  testimonial text,
  review_text text,
  req_status text,
  created_at timestamptz default now()
);
alter table reviews enable row level security;
create policy "reviews_owner" on reviews for all using (auth.uid() = user_id);

-- ── DOCUMENTS ────────────────────────────────────────────────
create table if not exists documents (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references auth.users on delete cascade not null,
  title text,
  doc_type text,
  client text,
  doc_date text,
  content text,
  link text,
  created_at timestamptz default now()
);
alter table documents enable row level security;
create policy "documents_owner" on documents for all using (auth.uid() = user_id);

-- ── COMPETITORS ──────────────────────────────────────────────
create table if not exists competitors (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references auth.users on delete cascade not null,
  comp_name text,
  website text,
  price_range text,
  threat text,
  niches text,
  they_do_well text,
  your_edge text,
  created_at timestamptz default now()
);
alter table competitors enable row level security;
create policy "competitors_owner" on competitors for all using (auth.uid() = user_id);

-- ── SNAPSHOTS ────────────────────────────────────────────────
create table if not exists snapshots (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references auth.users on delete cascade not null,
  client text,
  version text,
  deploy_date text,
  status text,
  modifications text,
  notes text,
  created_at timestamptz default now()
);
alter table snapshots enable row level security;
create policy "snapshots_owner" on snapshots for all using (auth.uid() = user_id);

-- ── TIME LOGS ────────────────────────────────────────────────
create table if not exists time_logs (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references auth.users on delete cascade not null,
  client text,
  log_date text,
  hours numeric,
  category text,
  notes text,
  created_at timestamptz default now()
);
alter table time_logs enable row level security;
create policy "time_logs_owner" on time_logs for all using (auth.uid() = user_id);

-- ── MAIN GROUPS (projects) ───────────────────────────────────
create table if not exists main_groups (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references auth.users on delete cascade not null,
  project_name text not null,
  client text,
  due_date text,
  project_desc text,
  collapsed boolean default false,
  created_at timestamptz default now()
);
alter table main_groups enable row level security;
create policy "main_groups_owner" on main_groups for all using (auth.uid() = user_id);

-- ── SUB GROUPS ───────────────────────────────────────────────
create table if not exists sub_groups (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references auth.users on delete cascade not null,
  main_id uuid references main_groups on delete cascade,
  sub_name text not null,
  client text,
  due_date text,
  sub_desc text,
  collapsed boolean default false,
  created_at timestamptz default now()
);
alter table sub_groups enable row level security;
create policy "sub_groups_owner" on sub_groups for all using (auth.uid() = user_id);

-- ── TASKS ────────────────────────────────────────────────────
create table if not exists tasks (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references auth.users on delete cascade not null,
  group_id uuid references sub_groups on delete cascade,
  task_name text not null,
  status text default 'Not Started',
  priority text default 'med',
  due_date text,
  assignee text,
  notes text,
  created_at timestamptz default now()
);
alter table tasks enable row level security;
create policy "tasks_owner" on tasks for all using (auth.uid() = user_id);

-- ── SETTINGS ─────────────────────────────────────────────────
create table if not exists settings (
  id uuid default uuid_generate_v4() primary key,
  user_id uuid references auth.users on delete cascade unique not null,
  goals jsonb default '{}',
  notes text default '',
  call_script text,
  focus_plans jsonb default '[]',
  cal_month integer,
  cal_year integer,
  acc_tab text default 'all',
  updated_at timestamptz default now()
);
alter table settings enable row level security;
create policy "settings_owner" on settings for all using (auth.uid() = user_id);
