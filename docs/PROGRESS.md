# Progress Meong

| Tahap | Status | Catatan |
| --- | --- | --- |
| 1. Kerangka + CI | Selesai (CI hijau) | Skeleton, l10n, token/tema dasar, CI + release workflow, APK artifact |
| 2. Design system | Selesai (CI hijau) | Token lengkap, komponen, halaman File (grid + filter) |
| 3. Upload + riwayat | Selesai (CI hijau) | Drift, CatboxClient, validator, EXIF, bottom sheet upload |
| 4. Detail + hapus | Selesai (CI hijau) | Bottom sheet detail, salin, bagikan, hapus lokal/remote |
| 5. Sambutan + SFX | Selesai (CI hijau) | Onboarding sekali tampil, kucing ikut jari, konfeti, SFX MP3 |
| 6. Album + share + akun | Selesai (CI hijau) | Album, share Android, pengaturan akun, ekspor/impor JSON |

Terakhir diperbarui: 2026-12-22

Semua tahap 1-6 selesai. CI terakhir: 51196612792 (analyze, test, build APK release).

Pembaruan v1.1.0 (build 3): perbaikan userhash/upload/album, galeri foto+video
memakai Android Photo Picker, cache gambar + placeholder stabil, tab Setting
dengan Tentang aplikasi (paket, versi, developer, repo, Trakteer, Telegram),
splash dan ikon kucing keluar-masuk kerdus yang seragam, onboarding interaktif
tanpa lewati, animasi halaman/spring lebih halus, dan pembersihan dead code.

Build 4: login catbox wajib (username/password), ambil userhash otomatis
 dari Manage Account setelah login, userhash di secure storage dan username
ditampilkan; lupa password lewat email; tombol keluar di Setting; pendaftaran
baru lewat halaman resmi catbox karena reCAPTCHA.

Build 5: Setting dipecah per kategori (akun, tampilan, cadangan, tentang),
ikon telapak kaki di Tentang dihapus, dan lupa password tidak lagi memetakan
redirect 302 menjadi error login.

Build 6: halaman File mengambil daftar video dari user/view.php akun catbox
yang sedang login, hanya video yang ditampilkan; filter lama dihapus; cookie
sesi disimpan aman; upload/delete/share menyegarkan daftar video.

Build 7: halaman File menampilkan semua file akun catbox yang login (foto,
video, audio, file lain) dari user/view.php, bukan hanya video.

Build 8: pendaftaran di dalam aplikasi (form native + widget reCAPTCHA saja
di WebView), submit ke doregister.php, lalu login otomatis.

Build 9: posisi captcha dipusatkan dengan flex dan hanya widget reCAPTCHA
yang ditampilkan tanpa bingkai/latar tambahan.

Build 10: impor album dari URL publik catbox.moe (/c/<id>), parsing judul,
deskripsi, tanggal, dan daftar file album; detail album menampilkan grid file;
fetch daftar file akun memberi jeda antar halaman untuk mengurangi request.

Build 11: teks penjelasan singkat per mode di halaman login/daftar/lupa
password; teks panjang dihapus.

Build 12: perbaiki CaptchaBox agar reCAPTCHA muncul lagi (tidak memindahkan
DOM), dipusatkan dengan fixed 50%/50%, tinggi card kembali ringkas.

Build 13: CaptchaBox memakai User-Agent Chrome Android asli, setup WebView
berurutan (UA -> channel -> delegate -> load), dan menjaga rantai ancestor
captcha tetap visible agar reCAPTCHA benar-benar dirender.

Build 14: kembali ke cara awal CaptchaBox (cascade WebView + CSS visibility)
 dengan posisi tengah tanpa scale dan tanpa mengubah DOM/UA.

Build 15: CaptchaBox memuat HTML minimal reCAPTCHA langsung (loadHtmlString
baseUrl catbox.moe), tanpa scrape/hide halaman register; tinggi ringkas
kembali 96px sehingga tombol form tidak tertutup.

Build 16: APK rilis diberi nama unik per build; splash dan maskot auth
memakai Lottie (kucing keluar-masuk kerdus + pose menutup mata saat fokus
password); CaptchaBox kembali ke metode awal halaman resmi dengan deteksi
challenge saja.

Build 17: perbaiki crash CaptchaBox (clipBehavior tanpa decoration), tampilkan
popup challenge dengan benar, perbaiki animasi Lottie (easing/urutan shapes/
bunga api kerdus), dan tambah animasi Reveal di halaman utama, setting, auth,
dan ikon navigasi.

Build 18: captcha dipindah ke popup (tombol Saya bukan robot), maskot
tunggal MeongMascot dengan tangan menutup mata saat password, splash memakai
CatBoxLoop yang sama; aset Lottie yang tidak terpakai dihapus.

Build 19: maskot tunggal MeongMascot dipakai di splash/auth/onboarding; paw
menutup mata hanya saat password fokus dan sudah ada huruf; onboarding selalu
muncul dan alur beri makan membuka sheet pilih file lalu maskot memakan file;
ikon aplikasi dirender ulang dari SVG agar tajam.

Build 20: onboarding sekali tampil lagi (preferensi tersimpan), alur beri
makan memakai UploadSheet + UploadRepository yang sama dan benar-benar
mengupload file ke akun; pilihan bahasa ID/EN di onboarding dan Setting;
input URL upload/album memakai dialog bersama; kode sheet/picker khusus
onboarding dihapus.

Build 21: pilihan file saat membuat album memakai daftar file akun catbox
yang sedang login (bukan riwayat lokal campuran), jadi tidak ada file akun
lain yang ikut tampil.

Build 22: impor album dari URL langsung pindah ke tab beranda; tahap upload
file onboarding bisa dilewati lewat tombol Lewati.

Build 23: album diberi kolom owner per username akun catbox; migrasi schema
v2 menambah kolom; daftar album hanya menampilkan milik akun yang login.

Build 24: hapus album memakai API deletealbum (short dari URL album) lalu
menghapus catatan lokal; fitur impor album dan client album dihapus; onboarding
disimpan per akun catbox; ikon adaptive foreground dirender di ukuran densitas
standar (108-432px).

Build 25: perbaiki hapus file (respons "Files successfully deleted.") dan
hapus album (respons kosong 200); dialog konfirmasi hapus file/album disamakan;
fitur backup JSON beserta kode/file/terjemahannya dihapus.
