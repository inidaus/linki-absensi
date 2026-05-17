# Testing Strategy

- Unit test:
  - Haversine radius validation.
  - Mapper DTO Supabase.
  - Attendance controller success/error path.
- Widget test:
  - Login form.
  - Attendance home states: loading, empty, error, data.
  - Request form validation.
- Integration test:
  - Login sampai check in memakai mock repository.
  - Offline/retry behavior untuk upload selfie.
- Database test:
  - RLS: employee hanya lihat data sendiri.
  - Admin/operator bisa lihat monitoring.
  - Storage: user hanya bisa membaca file miliknya kecuali admin.
- Load target:
  - Index `attendance(employee_id, work_date)` dan `attendance_logs(employee_id, captured_at)` disiapkan untuk minimal 1000 pegawai.
  - Dashboard memakai count/head query dan limit live feed agar tetap murah.
