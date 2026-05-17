# Deployment Guide

## Supabase

1. Install dan login Supabase CLI.
2. Copy env lokal dari `.env.example`.
3. Jalankan migration:

```bash
supabase link --project-ref elvelvpnhydgsqlyigni
supabase db push
supabase db reset --linked
supabase functions deploy attendance-check
supabase functions deploy notify
supabase secrets set FCM_SERVER_KEY=replace-with-fcm-server-key
```

Gunakan SQL editor Supabase jika CLI belum tersedia.

## Web Admin ke Cloudflare Pages

- Root directory: `web-admin`
- Build command: `npm run build`
- Output directory: `dist`
- Env:
  - `VITE_SUPABASE_URL`
  - `VITE_SUPABASE_ANON_KEY`

## Flutter

1. Copy `.env.example` menjadi `.env` di `mobile-employee` dan `mobile-admin`.
2. Tambahkan konfigurasi Firebase platform:
   - Android: `android/app/google-services.json`
   - iOS: `ios/Runner/GoogleService-Info.plist`
3. Tambahkan Google Maps API key di konfigurasi native.
4. Jalankan:

```bash
flutter pub get
flutter run
```

Android minimum SDK sudah diset ke 24 di `mobile-employee/android/app/build.gradle`.
