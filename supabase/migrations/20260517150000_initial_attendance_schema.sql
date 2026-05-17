create extension if not exists "pgcrypto";
create extension if not exists "uuid-ossp";

create schema if not exists app_private;

create type public.user_role as enum ('super_admin', 'admin', 'operator', 'employee');
create type public.attendance_kind as enum ('check_in', 'check_out');
create type public.attendance_status as enum ('valid', 'outside_radius', 'face_invalid', 'device_invalid', 'late', 'manual_review');
create type public.request_type as enum ('permission', 'sick', 'leave', 'attendance_revision');
create type public.request_status as enum ('pending', 'approved', 'rejected', 'cancelled');
create type public.notification_type as enum ('check_in_reminder', 'check_out_reminder', 'approval', 'announcement', 'late_warning');

create table public.users (
  id uuid primary key references auth.users(id) on delete cascade,
  email text not null unique,
  full_name text not null,
  phone text,
  avatar_url text,
  role public.user_role not null default 'employee',
  is_active boolean not null default true,
  last_login_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.divisions (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  description text,
  created_at timestamptz not null default now()
);

create table public.positions (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  description text,
  created_at timestamptz not null default now()
);

create table public.offices (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  address text not null,
  latitude numeric(10,7) not null,
  longitude numeric(10,7) not null,
  radius_meters integer not null default 100 check (radius_meters between 10 and 5000),
  timezone text not null default 'Asia/Jakarta',
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.shifts (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  start_time time not null,
  end_time time not null,
  check_in_tolerance_minutes integer not null default 15,
  check_out_tolerance_minutes integer not null default 0,
  is_overnight boolean not null default false,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.work_days (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  day_of_week smallint not null check (day_of_week between 0 and 6),
  is_working_day boolean not null default true,
  created_at timestamptz not null default now()
);

create table public.employees (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null unique references public.users(id) on delete cascade,
  employee_number text not null unique,
  division_id uuid references public.divisions(id),
  position_id uuid references public.positions(id),
  office_id uuid references public.offices(id),
  shift_id uuid references public.shifts(id),
  hire_date date not null default current_date,
  device_lock_enabled boolean not null default true,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.devices (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users(id) on delete cascade,
  device_uid text not null,
  platform text not null,
  brand text,
  model text,
  os_version text,
  fcm_token text,
  is_trusted boolean not null default false,
  last_seen_at timestamptz,
  created_at timestamptz not null default now(),
  unique (user_id, device_uid)
);

create table public.attendance (
  id uuid primary key default gen_random_uuid(),
  employee_id uuid not null references public.employees(id) on delete cascade,
  work_date date not null,
  office_id uuid references public.offices(id),
  shift_id uuid references public.shifts(id),
  check_in_at timestamptz,
  check_out_at timestamptz,
  check_in_status public.attendance_status,
  check_out_status public.attendance_status,
  late_minutes integer not null default 0,
  total_work_minutes integer not null default 0,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (employee_id, work_date)
);

create table public.attendance_logs (
  id uuid primary key default gen_random_uuid(),
  attendance_id uuid references public.attendance(id) on delete cascade,
  employee_id uuid not null references public.employees(id) on delete cascade,
  kind public.attendance_kind not null,
  captured_at timestamptz not null default now(),
  latitude numeric(10,7) not null,
  longitude numeric(10,7) not null,
  distance_meters numeric(10,2),
  office_id uuid references public.offices(id),
  device_id uuid references public.devices(id),
  device_info jsonb not null default '{}'::jsonb,
  selfie_path text,
  status public.attendance_status not null,
  validation jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table public.face_logs (
  id uuid primary key default gen_random_uuid(),
  attendance_log_id uuid references public.attendance_logs(id) on delete cascade,
  user_id uuid not null references public.users(id) on delete cascade,
  image_path text not null,
  face_count integer not null,
  left_eye_open_probability numeric(5,4),
  right_eye_open_probability numeric(5,4),
  smiling_probability numeric(5,4),
  head_euler_y numeric(7,3),
  head_euler_z numeric(7,3),
  liveness_passed boolean not null default false,
  created_at timestamptz not null default now()
);

create table public.leave_requests (
  id uuid primary key default gen_random_uuid(),
  employee_id uuid not null references public.employees(id) on delete cascade,
  type public.request_type not null,
  status public.request_status not null default 'pending',
  start_date date not null,
  end_date date not null,
  reason text not null,
  attachment_path text,
  attendance_id uuid references public.attendance(id),
  approved_by uuid references public.users(id),
  approved_at timestamptz,
  rejection_reason text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (end_date >= start_date)
);

create table public.permissions (
  id uuid primary key default gen_random_uuid(),
  leave_request_id uuid not null references public.leave_requests(id) on delete cascade,
  policy_code text not null,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references public.users(id) on delete cascade,
  title text not null,
  body text not null,
  type public.notification_type not null,
  payload jsonb not null default '{}'::jsonb,
  read_at timestamptz,
  sent_at timestamptz,
  created_by uuid references public.users(id),
  created_at timestamptz not null default now()
);

create table public.login_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users(id) on delete cascade,
  device_id uuid references public.devices(id),
  ip_address inet,
  user_agent text,
  created_at timestamptz not null default now()
);

create table app_private.audit_logs (
  id uuid primary key default gen_random_uuid(),
  table_name text not null,
  record_id uuid,
  action text not null,
  old_data jsonb,
  new_data jsonb,
  actor_id uuid,
  created_at timestamptz not null default now()
);

create table app_private.rate_limits (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null,
  action text not null,
  window_start timestamptz not null,
  attempts integer not null default 1,
  unique (user_id, action, window_start)
);

create or replace function app_private.current_role()
returns public.user_role
language sql
stable
security definer
set search_path = public
as $$
  select role from public.users where id = auth.uid() and is_active = true
$$;

create or replace function app_private.is_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select coalesce(app_private.current_role() in ('super_admin', 'admin', 'operator'), false)
$$;

create or replace function app_private.is_super_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select coalesce(app_private.current_role() = 'super_admin', false)
$$;

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create or replace function app_private.audit_row()
returns trigger
language plpgsql
security definer
set search_path = public, app_private
as $$
declare
  row_id uuid;
begin
  row_id := coalesce((to_jsonb(new)->>'id')::uuid, (to_jsonb(old)->>'id')::uuid);
  insert into app_private.audit_logs(table_name, record_id, action, old_data, new_data, actor_id)
  values (tg_table_name, row_id, tg_op, to_jsonb(old), to_jsonb(new), auth.uid());
  return coalesce(new, old);
end;
$$;

create or replace function public.haversine_meters(lat1 numeric, lon1 numeric, lat2 numeric, lon2 numeric)
returns numeric
language sql
immutable
as $$
  select 6371000 * 2 * asin(sqrt(
    power(sin(radians(($3 - $1) / 2)), 2) +
    cos(radians($1)) * cos(radians($3)) * power(sin(radians(($4 - $2) / 2)), 2)
  ));
$$;

create or replace function app_private.check_rate_limit(action_name text, max_attempts integer, window_seconds integer)
returns boolean
language plpgsql
security definer
set search_path = app_private, public
as $$
declare
  current_window timestamptz;
  current_attempts integer;
begin
  current_window := to_timestamp(floor(extract(epoch from now()) / window_seconds) * window_seconds);
  insert into app_private.rate_limits(user_id, action, window_start, attempts)
  values (auth.uid(), action_name, current_window, 1)
  on conflict (user_id, action, window_start)
  do update set attempts = app_private.rate_limits.attempts + 1
  returning attempts into current_attempts;

  return current_attempts <= max_attempts;
end;
$$;

create trigger users_updated_at before update on public.users for each row execute function public.set_updated_at();
create trigger offices_updated_at before update on public.offices for each row execute function public.set_updated_at();
create trigger shifts_updated_at before update on public.shifts for each row execute function public.set_updated_at();
create trigger employees_updated_at before update on public.employees for each row execute function public.set_updated_at();
create trigger attendance_updated_at before update on public.attendance for each row execute function public.set_updated_at();
create trigger leave_requests_updated_at before update on public.leave_requests for each row execute function public.set_updated_at();

create trigger audit_users after insert or update or delete on public.users for each row execute function app_private.audit_row();
create trigger audit_employees after insert or update or delete on public.employees for each row execute function app_private.audit_row();
create trigger audit_attendance after insert or update or delete on public.attendance for each row execute function app_private.audit_row();
create trigger audit_leave_requests after insert or update or delete on public.leave_requests for each row execute function app_private.audit_row();

create index idx_users_role on public.users(role);
create index idx_employees_user_id on public.employees(user_id);
create index idx_employees_office_id on public.employees(office_id);
create index idx_attendance_employee_date on public.attendance(employee_id, work_date desc);
create index idx_attendance_work_date on public.attendance(work_date desc);
create index idx_attendance_logs_employee_time on public.attendance_logs(employee_id, captured_at desc);
create index idx_attendance_logs_office_time on public.attendance_logs(office_id, captured_at desc);
create index idx_leave_requests_employee_status on public.leave_requests(employee_id, status);
create index idx_notifications_user_created on public.notifications(user_id, created_at desc);
create index idx_devices_user_trusted on public.devices(user_id, is_trusted);
create index idx_face_logs_user_created on public.face_logs(user_id, created_at desc);

alter table public.users enable row level security;
alter table public.divisions enable row level security;
alter table public.positions enable row level security;
alter table public.offices enable row level security;
alter table public.shifts enable row level security;
alter table public.work_days enable row level security;
alter table public.employees enable row level security;
alter table public.devices enable row level security;
alter table public.attendance enable row level security;
alter table public.attendance_logs enable row level security;
alter table public.face_logs enable row level security;
alter table public.leave_requests enable row level security;
alter table public.permissions enable row level security;
alter table public.notifications enable row level security;
alter table public.login_logs enable row level security;

create policy "users can read own profile" on public.users for select using (id = auth.uid() or app_private.is_admin());
create policy "admins manage users" on public.users for all using (app_private.is_admin()) with check (app_private.is_admin());
create policy "users update own basic profile" on public.users for update using (id = auth.uid()) with check (id = auth.uid() and role = (select role from public.users where id = auth.uid()));

create policy "authenticated read divisions" on public.divisions for select to authenticated using (true);
create policy "admins manage divisions" on public.divisions for all using (app_private.is_admin()) with check (app_private.is_admin());
create policy "authenticated read positions" on public.positions for select to authenticated using (true);
create policy "admins manage positions" on public.positions for all using (app_private.is_admin()) with check (app_private.is_admin());
create policy "authenticated read offices" on public.offices for select to authenticated using (is_active = true or app_private.is_admin());
create policy "admins manage offices" on public.offices for all using (app_private.is_admin()) with check (app_private.is_admin());
create policy "authenticated read shifts" on public.shifts for select to authenticated using (is_active = true or app_private.is_admin());
create policy "admins manage shifts" on public.shifts for all using (app_private.is_admin()) with check (app_private.is_admin());
create policy "authenticated read work days" on public.work_days for select to authenticated using (true);
create policy "admins manage work days" on public.work_days for all using (app_private.is_admin()) with check (app_private.is_admin());

create policy "employees read own employee record" on public.employees for select using (user_id = auth.uid() or app_private.is_admin());
create policy "admins manage employees" on public.employees for all using (app_private.is_admin()) with check (app_private.is_admin());

create policy "users manage own devices" on public.devices for all using (user_id = auth.uid() or app_private.is_admin()) with check (user_id = auth.uid() or app_private.is_admin());

create policy "employees read own attendance" on public.attendance for select using (
  app_private.is_admin() or employee_id in (select id from public.employees where user_id = auth.uid())
);
create policy "admins manage attendance" on public.attendance for all using (app_private.is_admin()) with check (app_private.is_admin());

create policy "employees insert own attendance logs" on public.attendance_logs for insert with check (
  employee_id in (select id from public.employees where user_id = auth.uid())
);
create policy "employees read own attendance logs" on public.attendance_logs for select using (
  app_private.is_admin() or employee_id in (select id from public.employees where user_id = auth.uid())
);
create policy "admins manage attendance logs" on public.attendance_logs for all using (app_private.is_admin()) with check (app_private.is_admin());

create policy "users read own face logs" on public.face_logs for select using (user_id = auth.uid() or app_private.is_admin());
create policy "users insert own face logs" on public.face_logs for insert with check (user_id = auth.uid());
create policy "admins manage face logs" on public.face_logs for all using (app_private.is_admin()) with check (app_private.is_admin());

create policy "employees manage own requests" on public.leave_requests for all using (
  app_private.is_admin() or employee_id in (select id from public.employees where user_id = auth.uid())
) with check (
  app_private.is_admin() or employee_id in (select id from public.employees where user_id = auth.uid())
);
create policy "admins manage permissions" on public.permissions for all using (app_private.is_admin()) with check (app_private.is_admin());

create policy "users read own notifications" on public.notifications for select using (user_id = auth.uid() or app_private.is_admin());
create policy "users update own notifications" on public.notifications for update using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "admins create notifications" on public.notifications for insert with check (app_private.is_admin());

create policy "users read own login logs" on public.login_logs for select using (user_id = auth.uid() or app_private.is_admin());
create policy "users insert own login logs" on public.login_logs for insert with check (user_id = auth.uid());

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
  ('attendance-selfies', 'attendance-selfies', false, 5242880, array['image/jpeg','image/png','image/webp']),
  ('avatars', 'avatars', true, 2097152, array['image/jpeg','image/png','image/webp']),
  ('request-attachments', 'request-attachments', false, 5242880, array['image/jpeg','image/png','image/webp','application/pdf'])
on conflict (id) do update set
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

create policy "users upload own selfies" on storage.objects for insert to authenticated with check (
  bucket_id = 'attendance-selfies' and owner = auth.uid()
);
create policy "users read own selfies and admins read all" on storage.objects for select to authenticated using (
  bucket_id = 'attendance-selfies' and (owner = auth.uid() or app_private.is_admin())
);
create policy "users manage own avatars" on storage.objects for all to authenticated using (
  bucket_id = 'avatars' and owner = auth.uid()
) with check (bucket_id = 'avatars' and owner = auth.uid());
create policy "request attachments owner/admin" on storage.objects for all to authenticated using (
  bucket_id = 'request-attachments' and (owner = auth.uid() or app_private.is_admin())
) with check (bucket_id = 'request-attachments' and owner = auth.uid());

grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on all tables in schema public to authenticated;
grant usage on all sequences in schema public to authenticated;
