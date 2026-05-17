# Absensi Mobile Flutter + Supabase

Monorepo aplikasi absensi modern dengan Flutter, Supabase, React/Vite, Tailwind, TanStack Query, Recharts, GPS radius, face detection ringan, FCM, RLS, dan admin dashboard.

## Struktur

```text
attendance-system/
  mobile-employee/     Flutter app pegawai
  mobile-admin/        Flutter app admin ringan
  web-admin/           React + Vite admin dashboard
  supabase/            SQL migrations, seed, Edge Functions
  shared/              Calon package shared Flutter
  docs/                Arsitektur, deploy, testing
```

## Fitur yang Sudah Disiapkan

- Auth Supabase dengan session persistence.
- Role: `super_admin`, `admin`, `operator`, `employee`.
- Register pegawai oleh admin via Edge Function `admin-create-user`.
- Check in/out dengan GPS realtime, Haversine radius, device info, selfie compress, dan upload storage.
- Face detection memakai Google ML Kit: satu wajah, mata terbuka, pose sederhana untuk liveness ringan.
- Database PostgreSQL lengkap: users, employees, attendance, attendance_logs, offices, shifts, permissions, leave_requests, notifications, devices, face_logs.
- RLS policy, index, storage bucket, audit log, dan helper role di schema privat.
- Web dashboard dengan statistik, grafik mingguan, live attendance, halaman pegawai, approval, dan lokasi.
- Mobile admin dashboard ringan.

## Environment

Copy file contoh:

```bash
cp mobile-employee/.env.example mobile-employee/.env
cp mobile-admin/.env.example mobile-admin/.env
cp web-admin/.env.example web-admin/.env.local
```

Jangan simpan `SUPABASE_SERVICE_ROLE_KEY` di Flutter, React, atau repository. Key tersebut hanya boleh dipasang sebagai Supabase Edge Function secret.

## Menjalankan Supabase

```bash
supabase link --project-ref elvelvpnhydgsqlyigni
supabase db push
supabase functions deploy attendance-check
supabase functions deploy admin-create-user
supabase functions deploy notify
supabase secrets set FCM_SERVER_KEY=replace-with-fcm-key
```

Seed data ada di `supabase/seed/seed.sql`.

## Menjalankan Flutter Employee

```bash
cd mobile-employee
flutter pub get
flutter run
```

Android minimum SDK disiapkan ke 24. Tambahkan konfigurasi Firebase dan Google Maps native sebelum build release.

## Menjalankan Web Admin

```bash
cd web-admin
npm.cmd install
npm.cmd run dev
```

Deploy Cloudflare Pages:

- Root directory: `web-admin`
- Build command: `npm run build`
- Output directory: `dist`

## Catatan Produksi

- Validasi final check-in sebaiknya dipusatkan di Edge Function agar radius, device trust, dan rate limit tidak hanya bergantung pada client.
- Gunakan FCM server credential sebagai secret Edge Function.
- Jalankan Supabase advisors setelah migration.
- Tambahkan test RLS sebelum go-live.
- Untuk 1000+ pegawai, query dashboard sudah memakai index dan count/head query; hindari mengambil row penuh untuk statistik.
