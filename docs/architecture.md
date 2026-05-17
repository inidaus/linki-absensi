# Arsitektur

## Modul

- `mobile-employee`: aplikasi pegawai untuk login, check in/out, riwayat, pengajuan, dan profil.
- `mobile-admin`: dashboard admin mobile ringan untuk monitoring cepat.
- `web-admin`: dashboard admin React untuk operasional penuh.
- `supabase`: migrations, seed, storage policy, dan Edge Functions.
- `shared`: calon package komponen lintas Flutter.

## Clean Architecture Flutter

- `core`: konfigurasi, theme, network, storage, error.
- `features/<feature>/data`: repository dan datasource Supabase.
- `features/<feature>/domain`: model, enum, entity, use case.
- `features/<feature>/presentation`: page, controller Riverpod, widget.
- `services`: integrasi perangkat seperti GPS, camera, ML Kit, device info, FCM.
- `routes`: konfigurasi GoRouter.

## ERD Ringkas

```mermaid
erDiagram
  users ||--|| employees : owns
  users ||--o{ devices : registers
  users ||--o{ notifications : receives
  divisions ||--o{ employees : groups
  positions ||--o{ employees : assigns
  offices ||--o{ employees : hosts
  offices ||--o{ attendance_logs : validates
  shifts ||--o{ employees : schedules
  employees ||--o{ attendance : has
  attendance ||--o{ attendance_logs : records
  attendance_logs ||--o{ face_logs : validates
  employees ||--o{ leave_requests : submits
  leave_requests ||--o{ permissions : maps
```

## Security

- RLS aktif untuk semua tabel public.
- Role disimpan di `public.users.role`, bukan user metadata.
- Helper role berada di schema `app_private`.
- Service role tidak boleh masuk ke Flutter, React, atau repository.
- Storage bucket private untuk selfie dan attachment.
- Validasi radius berjalan di client dan dapat dipindahkan penuh ke Edge Function untuk enforcement server-side.
