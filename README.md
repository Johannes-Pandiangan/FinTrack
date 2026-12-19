# FinTrack - Financial Intelligence & Tracking

**FinTrack** adalah aplikasi pencatat keuangan pribadi berbasis Android yang membantumu memantau pemasukan, pengeluaran, dan saldo dari berbagai dompet dalam satu genggaman yang dilengkapi laporan grafik visual, simulasi anggaran, serta asisten keuangan pintar berbasis AI (**FinAI**).

---

## Tentang Aplikasi

Sering merasa uang cepat habis di pertengahan bulan tetapi bingung dipakai untuk apa saja? **FinTrack** dirancang agar siapa saja mulai dari pelajar, mahasiswa, hingga pekerja bisa mencatat arus kas harian dalam hitungan detik tanpa perlu buku catatan atau tabel yang rumit.

Setiap transaksi yang dicatat otomatis memperbarui saldo dompet, tersimpan aman di cloud per akun, dan langsung diolah menjadi grafik analisis serta saran penghematan yang mudah dipahami.

---

## Cara Download & Instal Langsung (Android)

Kamu tidak perlu menginstal alat developer apa pun untuk mencoba FinTrack di HP Android:

1. Buka halaman **Releases** repositori ini: **Release v1.0.0 - Aplikasi Fintrack**
2. Pada bagian **Assets**, klik file **`FinTrack.apk`** untuk mulai mengunduh.
3. Buka file `FinTrack.apk` yang sudah selesai diunduh di HP Android kamu.
4. Jika muncul peringatan izin pemasangan dari luar Play Store, pilih **Izinkan dari sumber ini (*Allow from this source*)**, lalu tekan **Instal**.
5. Setelah terpasang, buka ikon **FinTrack** di layar utama HP kamu dan aplikasi siap untuk digunakan.

---

## Tampilan Aplikasi (Screenshots)

|                  login                   |                   Register                    |                Beranda (Atas)                 |                Beranda (Bawah)                |
|:----------------------------------------:|:---------------------------------------------:|:---------------------------------------------:|:---------------------------------------------:|
| ![login.png](docs/screenshots/login.png) |![register.png](docs/screenshots/register.png) |![beranda1.png](docs/screenshots/beranda1.png) |![beranda2.png](docs/screenshots/beranda2.png) |

|                       Catat Transaksi                       |                Daftar Transaksi                 |              Asisten FinAI              |            Profil & Pengaturan            |
|:-----------------------------------------------------------:|:-----------------------------------------------:|:---------------------------------------:|:-----------------------------------------:|
|![catat_transaksi.png](docs/screenshots/catat_transaksi.png) |![transaksi.png](docs/screenshots/transaksi.png) |![FinAI.png](docs/screenshots/FinAI.png) |![profil.png](docs/screenshots/profil.png) |

---

## Panduan Singkat Penggunaan

1. **Buat Akun atau Masuk**
    - Buka FinTrack, tekan **Daftar** untuk membuat akun baru dengan nama, email, dan kata sandi (minimal 6 karakter), lalu **Masuk**.
    - Kamu cukup login sekali; saat aplikasi ditutup dan dibuka kembali, sesi akun akan tetap aktif sampai kamu menekan **Keluar dari Akun** di menu Profil.
2. **Atur Dompet Sumber Dana**
    - Buka menu **Dompet** dari Beranda untuk menambahkan dompet baru (Tunai, Bank, atau E-Wallet) beserta saldo awalnya.
3. **Catat Pemasukan & Pengeluaran**
    - Tekan tombol **`+`** berwarna hijau di bagian tengah bawah layar.
    - Pilih jenis (**Pengeluaran** atau **Pemasukan**), isi nominal, judul, kategori, sumber dompet, dan catatan opsional, lalu tekan **Simpan**.
4. **Pantau Laporan & Coba Simulasi Anggaran**
    - Buka menu **Laporan** untuk melihat grafik arus kas mingguan, bulanan, atau tahunan.
    - Tekan **Simulasi Anggaran** lalu geser slider (0–40%) untuk melihat berapa rupiah yang bisa kamu hemat jika menekan pengeluaran fleksibel.
5. **Tanya Asisten FinAI**
    - Buka tab **FinAI**, lalu ketik pertanyaan seputar keuanganmu (contoh: *"Bagaimana kondisi pengeluaranku bulan ini?"*, *"Kalau mau beli laptop 10 juta butuh berapa bulan?"*, atau *"Pasang batas harian 150rb"*).
6. **Ekspor Data & Atur Keamanan**
    - Buka tab **Profil** untuk mengekspor laporan ke **PDF/CSV**, mengaktifkan **Pengingat jam 20:00 WIB**, mengganti **Tema Gelap**, atau menyalakan **Kunci PIN**.

---

## Fitur Utama

| Fitur | Kegunaan |
| :--- | :--- |
| **Pencatatan Transaksi Cepat** | Tambah, edit, dan hapus pemasukan maupun pengeluaran dengan kategori bawaan atau kategori buatan sendiri (*Kategori Lain*). Saldo dompet otomatis berubah secara *real-time*. |
| **Multi-Dompet (Sumber Dana)** | Kelola beberapa dompet sekaligus—**Tunai (Cash)**, **Rekening Bank**, dan **E-Wallet**—dengan proteksi agar dompet yang masih memiliki riwayat transaksi tidak terhapus sembarangan. |
| **FinAI — Asisten Keuangan AI** | Ajak ngobrol asisten pintar berbasis **Google Gemini** yang membaca riwayat transaksimu untuk menganalisis kebiasaan belanja, memberi saran penghematan, menghitung simulasi target pembelian, hingga memasang batas harian lewat chat. |
| **Laporan Visual & Simulasi Anggaran** | Pantau arus kas **Mingguan, Bulanan, dan Tahunan**, persentase pengeluaran per kategori, serta **Simulasi Anggaran** (pangkas pengeluaran fleksibel 0–40%) untuk melihat kenaikan surplus secara instan. |
| **Batas Harian & Pengingat 20:00 WIB** | Atur target maksimal pengeluaran harian di Beranda dan aktifkan notifikasi pengingat otomatis setiap pukul **20:00 WIB** yang pintar melewati hari jika kamu sudah mencatat transaksi. |
| **Ekspor Laporan PDF & CSV** | Unduh dan bagikan rekap keuangan rapi dalam format **PDF** (siap cetak/kirim) atau **CSV** (dapat dibuka di Excel) untuk bulan tertentu maupun seluruh riwayat transaksi. |
| **Keamanan & Kenyamanan** | Sinkronisasi cloud aman per akun (otomatis tetap login hingga pengguna memilih keluar), fitur **Lupa Kata Sandi** via email, **Kunci PIN** terenkripsi (SHA-256 + salt), serta pilihan **Tema Terang & Gelap**. |

---

## Teknologi yang Digunakan

- **Frontend Mobile**: Flutter & Dart (`Provider` untuk state management)
- **Autentikasi & Database**: Firebase Authentication & Cloud Firestore
- **Asisten AI**: Google Gemini (`gemini-3.5-flash-lite`) via Firebase AI Logic & Firebase App Check
- **Fitur Lokal Perangkat**: `flutter_local_notifications` (pengingat 20:00 WIB), `pdf` & `share_plus` (ekspor PDF/CSV), `crypto` (hash PIN SHA-256 + salt)
