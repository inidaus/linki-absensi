# Shared Mobile Components

Folder ini disiapkan untuk komponen lintas aplikasi Flutter, misalnya theme token, formatter tanggal, validator, dan DTO yang identik antara `mobile-employee` dan `mobile-admin`.

Untuk tahap awal, komponen dipisahkan di masing-masing app agar setup tetap sederhana. Saat kebutuhan reuse bertambah, jadikan folder ini package Dart lokal:

```yaml
dependencies:
  attendance_shared:
    path: ../shared
```
