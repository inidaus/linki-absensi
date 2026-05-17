insert into public.divisions (name, description) values
  ('Engineering', 'Tim produk dan teknologi'),
  ('Operations', 'Operasional harian'),
  ('Finance', 'Keuangan dan administrasi')
on conflict (name) do nothing;

insert into public.positions (name, description) values
  ('Staff', 'Pegawai operasional'),
  ('Supervisor', 'Koordinator tim'),
  ('Manager', 'Manajer unit')
on conflict (name) do nothing;

insert into public.offices (name, address, latitude, longitude, radius_meters) values
  ('Kantor Pusat', 'Jakarta, Indonesia', -6.2000000, 106.8166660, 150),
  ('Cabang Bandung', 'Bandung, Indonesia', -6.9174640, 107.6191230, 120)
on conflict do nothing;

insert into public.shifts (name, start_time, end_time, check_in_tolerance_minutes) values
  ('Reguler', '08:00', '17:00', 15),
  ('Pagi', '07:00', '15:00', 10),
  ('Sore', '15:00', '23:00', 10)
on conflict do nothing;

insert into public.work_days (name, day_of_week, is_working_day) values
  ('Minggu', 0, false),
  ('Senin', 1, true),
  ('Selasa', 2, true),
  ('Rabu', 3, true),
  ('Kamis', 4, true),
  ('Jumat', 5, true),
  ('Sabtu', 6, false)
on conflict do nothing;
