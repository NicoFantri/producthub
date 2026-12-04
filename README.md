# ProductHub

Aplikasi katalog dan manajemen produk berbasis Flutter yang terhubung dengan REST API [DummyJSON](https://dummyjson.com/docs/products). Proyek ini dibuat sebagai contoh implementasi aplikasi Flutter dengan pemisahan layer Clean Architecture, state management `provider`, komunikasi HTTP melalui package `http`, dan fitur berbagi produk memakai `share_plus`.

## Fitur Utama

- **Onboarding & Autentikasi Sesi**
  Menampilkan cuplikan produk dari API pada halaman pembuka sebelum masuk ke katalog utama, dengan pilihan `Skip Register` atau `Register` / `Login` yang tersimpan di memori selama sesi aplikasi berjalan.
- **Katalog Produk**
  Daftar produk ditampilkan dalam grid responsif untuk ukuran layar ponsel maupun tablet, dilengkapi banner promo, filter kategori horizontal dan modal filter, serta tab `Cart` dan `Saved`.
- **Pencarian, Pull to Refresh, dan Infinite Scroll**
  Pencarian menggunakan debounce 450ms ke endpoint `/products/search`. Tarik layar ke bawah (`RefreshIndicator`) untuk memuat ulang data dan scroll ke bawah untuk memuat halaman berikutnya (`limit=10`).
- **Detail Produk & Bagikan**
  Menyediakan galeri gambar (`PageView`), kategori, rating, stok, brand, spesifikasi produk, pengatur jumlah (`QTY`), tombol `Add to Cart` dengan notifikasi animasi centang, serta tombol share di AppBar menggunakan `share_plus`.
- **CRUD Produk & Validasi Form**
  - **Tambah (`+` di AppBar Home):** Validasi nama produk, kategori, harga (> 0), link gambar (`http`/`https`) dengan preview langsung, dan deskripsi.
  - **Ubah & Hapus (Menu `⋮` di AppBar Detail):** Form ubah otomatis mengisi data produk yang dipilih, sedangkan aksi hapus memakai dialog konfirmasi terlebih dahulu.
- **Loading Skeleton & Penanganan State**
  Menyediakan skeleton loader dengan animasi shimmer pada katalog dan detail, empty state saat data kosong, serta error state dengan tombol `Try Again`.

## Catatan API DummyJSON

DummyJSON memproses request `POST /products/add`, `PUT /products/{id}`, dan `DELETE /products/{id}` secara simulasi tanpa menyimpan perubahan permanen di server mereka. Agar perubahan tetap konsisten selama aplikasi dijalankan, data produk baru, pembaruan, penghapusan, keranjang, favorit, dan profil sesi disinkronkan di memori melalui `ProductProvider`.

## Package yang Digunakan

- `provider` (`^6.1.5+1`)
- `http` (`^1.6.0`)
- `share_plus` (`^13.3.1`)

## Struktur Proyek

```text
lib/
├── core/           # Konstanta API, client HTTP, error handling, tema, formatter, validator
├── data/           # Remote datasource, model JSON, implementasi repository
├── domain/         # Entity, kontrak repository, dan use case
├── presentation/   # Provider, routing, halaman, dan komponen widget
└── main.dart
```

## Endpoint API

Base URL: `https://dummyjson.com`

- `GET /products?limit=10&skip=0`
- `GET /products/{id}`
- `GET /products/search?q={keyword}&limit=10&skip=0`
- `GET /products/categories`
- `GET /products/category/{category}?limit=10&skip=0`
- `POST /products/add`
- `PUT /products/{id}`
- `DELETE /products/{id}`

## Menjalankan Proyek

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

Untuk membuat APK rilis Android:

```bash
flutter build apk --release
```

File APK hasil build tersimpan di `build/app/outputs/flutter-apk/app-release.apk`.
