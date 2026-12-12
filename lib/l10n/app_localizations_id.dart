// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Zap';

  @override
  String get homeTitle => 'Zap';

  @override
  String get profileTitle => 'Profil';

  @override
  String get settingsTitle => 'Setelan';

  @override
  String get historyTitle => 'Riwayat';

  @override
  String get friendsTitle => 'Teman';

  @override
  String get receiveTitle => 'Terima';

  @override
  String get sendTitle => 'Kirim';

  @override
  String get themeTitle => 'Tema';

  @override
  String get languageTitle => 'Bahasa';

  @override
  String get settingsLanguage => 'Bahasa';

  @override
  String get languageEnglish => 'Inggris';

  @override
  String get languageHindi => 'Hindi';

  @override
  String get trayOpenZap => 'Buka Zap';

  @override
  String get trayStatusTransferring => 'Zap — Mentransfer';

  @override
  String get trayStatusReady => 'Zap — Siap menerima';

  @override
  String get trayCloseMessage =>
      'Zap masih berjalan di baki sistem. Gunakan menu baki untuk keluar.';

  @override
  String get onboardingSkip => 'Lewati';

  @override
  String get onboardingContinue => 'Lanjut';

  @override
  String get onboardingFinish => 'Mulai';

  @override
  String get onboardingSetupChecklist => 'Jalankan daftar periksa penyiapan';

  @override
  String onboardingStepLabel(int step, int total) {
    return 'Langkah $step dari $total';
  }

  @override
  String get onboardingDiscoverTitle => 'Temukan perangkat';

  @override
  String get onboardingDiscoverDescription =>
      'Perangkat di sekitar langsung muncul. Tanpa penyandingan, tanpa kata sandi, cukup ketuk dan kirim.';

  @override
  String get onboardingSelectTitle => 'Pilih file Anda';

  @override
  String get onboardingSelectDescription =>
      'Foto, video, dokumen. Kumpulkan dan kirim semuanya sekaligus.';

  @override
  String get onboardingTransferTitle => 'Transfer instan';

  @override
  String get onboardingTransferDescription =>
      'Lihat file berpindah ke seberang ruangan secara real-time. Tanpa cloud, tanpa menunggu.';

  @override
  String get onboardingVerifyTitle => 'Selalu terverifikasi';

  @override
  String get onboardingVerifyDescription =>
      'Setiap transfer diverifikasi end-to-end, jadi file tiba persis seperti saat dikirim.';

  @override
  String get qrMyCodeTitle => 'Kode QR saya';

  @override
  String get qrSetupNotReadyTitle => 'Penyiapan QR belum siap';

  @override
  String get qrSetupNotReadyMessage =>
      'Tunggu hingga pendaftaran perangkat selesai, lalu buka layar ini lagi.';

  @override
  String get qrScanToConnect => 'Pindai untuk terhubung';

  @override
  String get qrConnectionCode => 'Kode koneksi';

  @override
  String get qrCopyConnectionCode => 'Salin kode';

  @override
  String get qrConnectionCodeCopied => 'Kode koneksi disalin';

  @override
  String get qrShowConnectionDetails => 'Tampilkan detail koneksi';

  @override
  String get qrHideConnectionDetails => 'Sembunyikan detail koneksi';

  @override
  String get qrConnectionDetailsWarning =>
      'Bagikan kode ini hanya kepada orang yang ingin Anda hubungkan.';

  @override
  String get ui4d2cf951 => 'Menghubungkan…';

  @override
  String ui65393754(String p0) {
    return 'Menerima… $p0%';
  }

  @override
  String get ui76fc465e => 'Terjadi kesalahan';

  @override
  String get uife2079dc => 'Zap';

  @override
  String get ui2fce4529 => 'Signal';

  @override
  String get uidb9cc3e => 'Pulse';

  @override
  String get uib6e9217c => 'Bloom';

  @override
  String get ui7354314e =>
      'Biru elektrik dengan aksen transfer kuning amber yang hangat.';

  @override
  String get uif39caff4 => 'Cahaya sosial ungu dengan aksen koneksi biru.';

  @override
  String get ui3c45c2e2 =>
      'Gerakan amber dengan aksen hijau segar saat selesai.';

  @override
  String get ui29cc3b47 => 'Siang';

  @override
  String get ui3f412a9e => 'Gerhana';

  @override
  String get uifc321421 => 'Tengah malam';

  @override
  String get uic2954bc2 => 'Kembali';

  @override
  String get uicd86acc3 => 'Tutup';

  @override
  String get ui9c70263c => 'Contoh warna';

  @override
  String get ui35afca3b => 'Batal';

  @override
  String get uif28e14cf => 'Kirim';

  @override
  String get uiabcd3a39 => 'Hapus file';

  @override
  String get uia0fee571 => 'Jenis file';

  @override
  String get ui1a36a166 => 'Progres';

  @override
  String get ui826bac69 => 'Salin kode';

  @override
  String get ui5a13e946 => 'Hapus pencarian';

  @override
  String get ui500e3555 => 'Tampilkan kata sandi';

  @override
  String get uicd577cde => 'Sembunyikan kata sandi';

  @override
  String get uid36a45c0 => 'Berbagi belum siap. Coba lagi.';

  @override
  String get ui71ab25f5 => 'Beberapa item yang dipilih tidak dapat dibaca.';

  @override
  String get ui521fb838 => 'Ganti file yang dipilih?';

  @override
  String get uif18a56fc =>
      'Draf Anda saat ini akan diganti dengan file dari Explorer.';

  @override
  String get uie4d54f63 => 'Ganti';

  @override
  String get uic7d473a => 'Keluar dari Zap?';

  @override
  String get uiac87c7d =>
      'Transfer yang sedang berjalan akan terputus. Anda bisa mencobanya lagi saat Zap dibuka kembali.';

  @override
  String get uic7b3d356 => 'Keluar';

  @override
  String get ui545ead3e => 'Papan klip kosong';

  @override
  String get uicdff6b87 => 'Tidak dapat membaca papan klip';

  @override
  String get uifbaf1b33 => 'Sinkronisasi tujuan';

  @override
  String get ui2bb86d40 => 'Memuat perangkat dan tujuan tersimpan';

  @override
  String get ui4e570d50 => 'Sinkronisasi teman';

  @override
  String get ui327af582 => 'Memuat teman dan tujuan bersama';

  @override
  String get uiba669c74 => 'Transfer berjalan di latar belakang';

  @override
  String get uic60cabbb =>
      'iOS hanya mengizinkan sekitar 30 detik — biarkan aplikasi tetap terbuka untuk file besar.';

  @override
  String get uid3c61db7 => 'Pusat notifikasi';

  @override
  String get ui6d267c97 => 'Tandai semua sudah dibaca';

  @override
  String get ui797a9445 => 'Hapus semua';

  @override
  String get ui265915f3 => 'Tutup';

  @override
  String get uib057c8ee => 'Kirim ke perangkat';

  @override
  String get ui766a583e => 'Mulai transfer';

  @override
  String get uif629ec3e => 'Daftar periksa penyiapan';

  @override
  String get ui27ad7c16 => 'Tempel dari papan klip';

  @override
  String get ui381d190f => 'Notifikasi';

  @override
  String get ui9cb97ca5 => 'Sembunyikan diri';

  @override
  String get ui48363871 =>
      'Teman akan melihat Anda offline sampai Anda mengaktifkannya lagi. Transfer yang Anda mulai sendiri tetap berjalan.';

  @override
  String get ui24d8dcdf => 'Tidak dapat memperbarui status Anda';

  @override
  String get ui48ef35cc => 'Periksa koneksi Anda dan coba lagi.';

  @override
  String get uie9ec213f => 'Aksi cepat';

  @override
  String get ui8f185e21 => 'Kirim teks atau tautan';

  @override
  String get ui6bbd49b1 => 'Bagikan catatan dan tautan';

  @override
  String get ui34f48578 => 'Kirim file';

  @override
  String get uieae74749 => 'Bagikan file atau media apa pun';

  @override
  String get ui13badd69 => 'Terima file';

  @override
  String get ui94f2d1a3 => 'Tampilkan kode QR untuk terhubung';

  @override
  String get ui334aaf1b => 'Pindai QR';

  @override
  String get uiadef371b => 'Pindai kode QR perangkat';

  @override
  String get ui4b058728 => 'Setelan';

  @override
  String get ui4c7552b0 => 'Kelola preferensi';

  @override
  String get ui50e888fe => 'Terbaru';

  @override
  String get ui708cee6e => 'Tidak ada aktivitas terbaru';

  @override
  String get ui9e549ac6 => 'Transfer yang selesai akan muncul di sini.';

  @override
  String get ui5213420e => 'Periksa kotak masuk Anda';

  @override
  String get ui679a51e9 => 'Atur ulang kata sandi';

  @override
  String uidcd01328(String p0) {
    return 'Kami telah mengirim tautan pengaturan ulang ke $p0';
  }

  @override
  String get ui1742ce50 =>
      'Masukkan email Anda dan kami akan mengirim tautan pengaturan ulang.';

  @override
  String get ui5b7ba2af => 'Kembali ke halaman masuk';

  @override
  String get ui43352167 => 'Email';

  @override
  String get ui94e61966 => 'email@example.com';

  @override
  String get uid36dc6d0 => 'Masukkan email Anda';

  @override
  String get uib3bf70c => 'Masukkan email yang valid';

  @override
  String get uie10f2988 => 'Kirim tautan pengaturan ulang';

  @override
  String get ui16437fb6 => 'Nama pengguna disimpan';

  @override
  String get uif074a3a2 => 'Nama pengguna sudah tidak tersedia';

  @override
  String get ui1086715 => 'Pilih nama pengguna lain dan coba lagi.';

  @override
  String get uife04fc0 => 'Tidak dapat menyimpan nama pengguna';

  @override
  String get uiddea5a0d => 'Pilih nama pengguna Anda';

  @override
  String get uif86cc04a =>
      'Nama pengguna yang unik memudahkan teman menemukan Anda di Zap.';

  @override
  String get uiab43d664 => 'Lanjut';

  @override
  String get ui1ed888f4 => 'Ayo masuk';

  @override
  String get ui377594b4 => 'Mulai dengan akun terdaftar';

  @override
  String get ui2cc30838 => 'Kata sandi';

  @override
  String get uif8b9b41 => 'Masukkan kata sandi Anda';

  @override
  String get uic936ae54 => 'Kata sandi minimal 6 karakter';

  @override
  String get ui844e6efc => 'Ingat saya';

  @override
  String get uie2619568 => 'Lupa kata sandi?';

  @override
  String get ui744be623 => 'Masuk';

  @override
  String get ui50dc6622 => 'Buat akun';

  @override
  String get ui54251ef9 => 'Buat akun untuk melanjutkan';

  @override
  String get ui3ec793ba => 'Email verifikasi terkirim.';

  @override
  String get uid92a8284 => 'Email terverifikasi. Membuka Zap.';

  @override
  String get ui39cc21f6 => 'Masih menunggu verifikasi.';

  @override
  String get ui50ec3767 => 'Verifikasi email Anda';

  @override
  String get ui8904008f => 'Buka tautan yang kami kirim, lalu kembali ke sini.';

  @override
  String get uifdf49204 => 'Periksa status verifikasi';

  @override
  String ui45102e8a(String p0) {
    return 'Kirim ulang email ($p0 dtk)';
  }

  @override
  String get ui329d64e6 => 'Kirim ulang email';

  @override
  String get ui7f914f2a => 'Masukkan alamat email yang valid.';

  @override
  String get uif481a681 => 'Email atau kata sandi salah.';

  @override
  String get ui8e631098 => 'Periksa email dan kata sandi Anda, lalu coba lagi.';

  @override
  String get uid3bc332e => 'Akun ini telah dinonaktifkan.';

  @override
  String get ui956341cc =>
      'Tidak dapat membuat akun. Coba masuk atau gunakan email lain.';

  @override
  String get uic9e0e45c => 'Pilih kata sandi yang lebih kuat.';

  @override
  String get ui3d1de66e =>
      'Terlalu banyak percobaan. Tunggu sebentar dan coba lagi.';

  @override
  String get ui12b2ce2a =>
      'Masuk dengan email dan kata sandi tidak diaktifkan.';

  @override
  String get uidac1b838 =>
      'Metode masuk tersebut sudah terhubung ke akun lain.';

  @override
  String get uia7731081 => 'Masuk lagi untuk melanjutkan.';

  @override
  String get ui637088ba => 'Tautan ini sudah kedaluwarsa. Minta tautan baru.';

  @override
  String get uia20799ab => 'Tautan ini sudah tidak valid. Minta tautan baru.';

  @override
  String get ui1553cfbc => 'Nama pengguna sudah dipakai. Pilih yang lain.';

  @override
  String get ui3cf999d2 => 'Nama pengguna tidak memenuhi persyaratan.';

  @override
  String get uib583a9e3 => 'Format nama pengguna tidak valid.';

  @override
  String get uib3c04cad =>
      'Anda tidak memiliki izin untuk melakukan tindakan ini.';

  @override
  String get uiad7b0fa9 => 'Masuk untuk melanjutkan.';

  @override
  String get ui452214db => 'Layanan sementara tidak tersedia. Coba lagi nanti.';

  @override
  String get ui24546606 => 'Pembaruan terpasang';

  @override
  String ui98f5003c(String p0) {
    return 'Patch $p0 telah diunduh. Mulai ulang Zap untuk menyelesaikan pembaruan.';
  }

  @override
  String get uic309c973 =>
      'Pembaruan baru telah diunduh. Mulai ulang Zap untuk menerapkannya.';

  @override
  String get ui8dfd6c42 => 'Memulai Zap…';

  @override
  String get uibbcf88 => 'Membuka Zap…';

  @override
  String get uid36ed6cc => '3–20 huruf, angka, atau garis bawah';

  @override
  String get ui1c08d4d9 => 'Nama pengguna';

  @override
  String get uic6127a81 => 'nama_anda';

  @override
  String get ui373bfc47 => 'Gunakan 3–20 huruf, angka, atau garis bawah';

  @override
  String get uiacf22070 => 'Pilih nama pengguna yang tersedia';

  @override
  String get ui56a785a9 => 'Izinkan orang menemukan saya lewat nama pengguna';

  @override
  String get uid450faf4 =>
      'Setelan ini terpisah dari pencarian email dan dapat diubah nanti.';

  @override
  String get uif88ce2e9 => 'Kekuatan kata sandi';

  @override
  String get ui49614039 => 'Saya menyetujui syarat dan ketentuan';

  @override
  String get ui2e6acad => 'Syarat wajib disetujui';

  @override
  String get ui909885ac => 'Setujui syarat & ketentuan.';

  @override
  String get uid0c9f614 => 'Email verifikasi terkirim. Periksa kotak masuk.';

  @override
  String get ui9010932f => 'Nama lengkap';

  @override
  String get ui45e079f8 => 'Budi Santoso';

  @override
  String get ui55f3e10b => 'Masukkan nama Anda';

  @override
  String get ui5ad9dc20 => 'Konfirmasi kata sandi';

  @override
  String get uia8bf4976 => 'Kata sandi tidak cocok';

  @override
  String get ui2c681f6f => 'Tidak dapat mencari saat ini';

  @override
  String uifb1ac22a(String p0, String p1) {
    return '$p0/$p1 permintaan diterima';
  }

  @override
  String uie843d29a(String p0) {
    return '$p0 permintaan diterima';
  }

  @override
  String ui2ae1864f(String p0, String p1) {
    return '$p0/$p1 permintaan ditolak';
  }

  @override
  String ui1d6dd199(String p0) {
    return '$p0 permintaan ditolak';
  }

  @override
  String get ui1b6055cb => 'Hapus teman';

  @override
  String uie3423280(String p0) {
    return 'Yakin ingin menghapus $p0?';
  }

  @override
  String get ui21a5901d => 'Hapus';

  @override
  String get ui690f1139 => 'Blokir pengguna';

  @override
  String ui36189d23(String p0) {
    return 'Blokir $p0? Mereka tidak akan bisa menemukan Anda atau mengirim permintaan baru.';
  }

  @override
  String get uibd074002 => 'Blokir';

  @override
  String get uib0a2dbb9 => 'Tidak dapat memblokir pengguna';

  @override
  String get ui1e440972 => 'Cari dulu seseorang yang bisa Anda tambahkan';

  @override
  String get ui765bc5a9 => 'Pencarian email';

  @override
  String get ui3c2dfe59 => 'Tersembunyi';

  @override
  String get ui9dada1a2 =>
      'Orang dapat menemukan Anda dengan awal alamat email Anda.';

  @override
  String get ui8acc49b4 =>
      'Profil Anda tidak akan muncul di pencarian email Cari Orang.';

  @override
  String get uif955511d => 'Cari orang';

  @override
  String get ui6e1e19e9 => 'Cari berdasarkan nama pengguna atau email';

  @override
  String get ui63cc7b7a => 'Teman';

  @override
  String get ui65720d51 => 'Kelola koneksi dan permintaan Anda';

  @override
  String get ui47a22ca6 => 'Permintaan pertemanan terkirim';

  @override
  String get ui499ffd12 => 'Permintaan pertemanan baru';

  @override
  String uie3932ed8(String p0) {
    return '$p0 mengirimi Anda permintaan pertemanan.';
  }

  @override
  String get ui8e251a0d => 'Teman dihapus';

  @override
  String get ui83750471 => 'Gagal menghapus teman';

  @override
  String get uia12c6979 => 'Gagal memperbarui favorit';

  @override
  String get uid4027991 => 'Permintaan pertemanan diterima';

  @override
  String get uid349b94e => 'Gagal menerima permintaan';

  @override
  String get ui3bde9a3a => 'Permintaan pertemanan ditolak';

  @override
  String get ui584d551d => 'Gagal menolak permintaan';

  @override
  String get ui84cf15cb => 'Permintaan pertemanan dibatalkan';

  @override
  String get ui266258b4 => 'Gagal membatalkan permintaan';

  @override
  String get uif4392052 => 'Pengguna diblokir';

  @override
  String get ui33be84c3 => 'Blokir pengguna dibuka';

  @override
  String get ui71322d9f => 'Detail teman';

  @override
  String get ui13788018 => 'Bagikan file cepat';

  @override
  String get ui95ed8147 => 'Hapus dari favorit';

  @override
  String get ui90dc84ec => 'Tandai favorit';

  @override
  String get ui67624834 => 'Cari teman';

  @override
  String get ui5cf817d2 => 'Diterima';

  @override
  String get ui3171a39a => 'Aksi massal';

  @override
  String get ui74b18739 => 'Terima semua permintaan?';

  @override
  String ui4ecbf2b9(String p0) {
    return 'Ini akan menerima $p0 permintaan masuk.';
  }

  @override
  String get ui77e04f49 => 'Tolak semua permintaan?';

  @override
  String uib763d4a9(String p0) {
    return 'Ini akan menolak $p0 permintaan masuk.';
  }

  @override
  String get uie28dfb9f => 'Terkirim';

  @override
  String get uia183c9ef => 'Konfirmasi';

  @override
  String get ui3074e04b => 'Aksi lainnya';

  @override
  String get uif42ffecf => 'Offline atau tersembunyi';

  @override
  String get ui50b26149 => 'Terima';

  @override
  String get ui58eaef39 => 'Tolak';

  @override
  String get uif47caeb8 => 'Temukan perangkat di sekitar secara instan';

  @override
  String get ui4b7508ea =>
      'Perangkat di Wi-Fi lokal atau hotspot Anda langsung muncul. Tanpa kode penyandingan, tanpa repot.';

  @override
  String get uiecaa0a37 => 'Tanpa penyandingan';

  @override
  String get ui3b47703b => 'Wi-Fi lokal & hotspot';

  @override
  String get ui91174e97 => 'Android & Windows';

  @override
  String get ui8da5a8b1 => 'Kirim apa saja, tanpa kompresi';

  @override
  String get uibe5273e7 =>
      'Foto RAW, video 4K, folder lengkap, dan arsip besar. Semuanya tiba identik bit demi bit.';

  @override
  String get ui23b67f3b => '4K & RAW asli';

  @override
  String get ui8cd313dd => 'Tanpa batas ukuran';

  @override
  String get ui2d382b77 => 'Direktori lengkap';

  @override
  String get uic6706d3a => 'Kecepatan maksimal, tanpa mampir ke cloud';

  @override
  String get ui8dca926a =>
      'File mengalir langsung dari perangkat ke perangkat dengan bandwidth lokal penuh. Tidak ada yang menyentuh server cloud.';

  @override
  String get uiad890318 => 'Hingga 100+ MB/dtk';

  @override
  String get ui9cc40c3b => 'Tanpa penyimpanan cloud';

  @override
  String get uibc3af3b2 => 'Berfungsi offline';

  @override
  String get uidf37cdd1 => 'Privat sejak awal';

  @override
  String get ui4b56bf67 =>
      'Koneksi peer-to-peer langsung dengan verifikasi kriptografis. Transfer Anda tidak pernah keluar dari ruangan.';

  @override
  String get uia7f835fc => 'Terverifikasi end-to-end';

  @override
  String get ui15661eb9 => '100% di perangkat';

  @override
  String get ui4265a5f2 => 'Tautan P2P langsung';

  @override
  String get uie83ca5ee => 'Mulai';

  @override
  String get ui65f50b6b => 'Jalankan daftar periksa penyiapan';

  @override
  String get ui49e4f6f5 => 'Kualitas penuh';

  @override
  String get ui9570ab7e => 'P2P langsung';

  @override
  String get uid8afe88c => 'Berbagi log tidak tersedia di web';

  @override
  String get ui6241dfc => 'Layanan log tidak tersedia';

  @override
  String get uic595853 => 'Belum ada file log';

  @override
  String get uid7ecab2a => 'File log kosong';

  @override
  String get ui47971dfd => 'Menghapus log tidak tersedia di web';

  @override
  String get uid012157a => 'Log dihapus';

  @override
  String get ui5bce1716 => 'Ekspor dibuat';

  @override
  String get ui2ffbfcdc => 'Tidak dapat membuat ekspor';

  @override
  String get ui9c9a92a1 => 'Akun dihapus';

  @override
  String get ui644e46a1 => 'Tidak dapat menghapus akun';

  @override
  String get ui76a85421 => 'Hapus akun';

  @override
  String get ui5a7b4d74 => 'Konfirmasi';

  @override
  String get uicfeba444 => 'Ketik DELETE';

  @override
  String get ui7b5830fd => 'Masukkan kata sandi Anda';

  @override
  String get uid8100383 => 'Hapus permanen';

  @override
  String get ui40192f12 => 'Akun & Data';

  @override
  String get ui68ed19b4 => 'Zona berbahaya';

  @override
  String get ui4cbbbdfc => 'Minta ekspor';

  @override
  String get uie87485d0 => 'Ekspor siap';

  @override
  String get ui6964bb19 => 'Unduh';

  @override
  String get ui37cb16ff => 'Kebijakan privasi';

  @override
  String get ui70ad7706 => 'Periksa pembaruan';

  @override
  String get uif6458364 => 'Salin email';

  @override
  String get ui88c6d8b5 => 'Keluar';

  @override
  String get ui114b5092 => 'Keluar dari Zap di perangkat ini?';

  @override
  String get uicd17328e => 'Profil';

  @override
  String get ui81f51acc => 'Aplikasi';

  @override
  String get ui58fd874f => 'Transfer';

  @override
  String get ui9ea4ff9 => 'Koneksi';

  @override
  String get ui31018b9f => 'Tampilan';

  @override
  String get uida76db83 => 'Privasi & Penemuan';

  @override
  String get uifb84c56c => 'Akun & Keamanan';

  @override
  String get ui837a3d6 => 'Penyiapan';

  @override
  String get ui18916907 => 'Dukungan & Tentang';

  @override
  String get uia0c93121 => 'Akses foto & file';

  @override
  String get ui6a53f14d =>
      'Pilih file untuk dikirim dan folder untuk file yang diterima.';

  @override
  String get ui1684f7fd => 'Penyandingan QR dengan kamera';

  @override
  String get uibb8748ee =>
      'Untuk menyandingkan perangkat dengan memindai kode QR.';

  @override
  String get uied8c0511 => 'Notifikasi latar belakang';

  @override
  String get ui8693f92b =>
      'Untuk memberi tahu Anda saat transfer di latar belakang selesai.';

  @override
  String get ui363398db => 'Belum ada ekspor yang dibuat';

  @override
  String get uiff45ebb4 => 'Email dukungan disalin';

  @override
  String get uie90c6bba => 'Kirim file pertama Anda';

  @override
  String get ui829f4dad => 'Tambahkan teman';

  @override
  String get ui3c004cbe => 'Atur peringatan transfer';

  @override
  String get ui9978a05f => 'Pindai kode QR';

  @override
  String get ui547179c9 => 'Hubungkan penerima QR';

  @override
  String get ui9eacf9c8 => 'Sesuaikan profil & avatar';

  @override
  String get uibc3b88aa => 'Online';

  @override
  String get ui31c91431 => 'Tampilkan QR saya';

  @override
  String get ui27acf320 => 'Perangkat';

  @override
  String get ui6c31e08c => 'Edit profil';

  @override
  String uid479447a(String p0) {
    return 'Kirim tautan pengaturan ulang kata sandi ke $p0?';
  }

  @override
  String get ui54c6f521 => 'Kirim tautan';

  @override
  String get ui38e640cf => 'Email pengaturan ulang kata sandi terkirim';

  @override
  String get ui336da2ba => 'Gagal mengirim email pengaturan ulang';

  @override
  String get ui54d2ca80 => 'Data akun & ekspor';

  @override
  String get uia4b2c4d7 => 'Ekspor riwayat transfer atau kelola data akun';

  @override
  String ui6d09e012(String p0) {
    return 'Kirim tautan pengaturan ulang kata sandi ke $p0';
  }

  @override
  String get ui8a2b0259 => 'Pilih bahasa';

  @override
  String get uif93c7238 => 'Pilih tema';

  @override
  String get ui4eaf7c92 => 'Tema';

  @override
  String get ui9a73db9b => 'Bahasa';

  @override
  String uid238c97c(String p0) {
    return 'Saat ini: $p0';
  }

  @override
  String get uid1d5de63 => 'Perutean koneksi';

  @override
  String get ui70ef668d => 'Setelan perutean diperbarui';

  @override
  String get uifc85b24a => 'Otomatis (Disarankan)';

  @override
  String get uicfe7e163 => 'Otomatis memilih rute tercepat yang tersedia.';

  @override
  String get ui22fab1fb => 'Paksa Jaringan Lokal (LAN)';

  @override
  String get ui1569be44 =>
      'Hanya koneksi langsung. Relay internet dinonaktifkan.';

  @override
  String get ui98651be4 => 'Relay Privasi (Hanya TURN)';

  @override
  String get ui71aeb879 =>
      'Paksa semua lalu lintas lewat server relay. Menyamarkan IP Anda.';

  @override
  String get uieaa9a274 => 'Server STUN/TURN Kustom';

  @override
  String get ui71c0f1f0 =>
      'stun:my-server.com:3478\n(satu per baris, opsional)';

  @override
  String get ui61efb279 => 'Simpan perubahan';

  @override
  String get ui7d7f936a => 'Otomatis (Rute Terbaik)';

  @override
  String get uib66ebd5a => 'Setelan koneksi lanjutan';

  @override
  String get ui2bf6e11a =>
      'Tidak dapat memperbarui setelan desktop. Coba lagi.';

  @override
  String get uidb418603 => 'Perilaku desktop';

  @override
  String get ui3a50cdbd => 'Saat menutup Zap';

  @override
  String get uibf2098b8 => 'Mulai bersama Windows';

  @override
  String get uic9d7cf4d => 'Tambahkan Zap ke menu Kirim ke di Explorer';

  @override
  String get uia61983c1 => 'Transfer selesai';

  @override
  String get uie72ef35f => 'Beri tahu saat file selesai';

  @override
  String get uic07e2bc4 => 'Permintaan transfer';

  @override
  String get ui23d195e1 => 'Peringatkan saat ada file masuk';

  @override
  String get uid40ba662 => 'Efek suara';

  @override
  String get ui9398a773 => 'Putar suara saat transfer selesai atau gagal';

  @override
  String get uiaf2641f5 => 'Getar haptik';

  @override
  String get uic21b5ad6 => 'Getaran saat mengetuk dan saat ada hasil';

  @override
  String get uiecb1db73 => 'Jam tenang & pengecualian';

  @override
  String get ui442ba761 =>
      'Jadwalkan waktu tenang dan atur peringatan per teman';

  @override
  String get uib9d1cbf9 =>
      'Pencarian nama pengguna, visibilitas email, undangan & pengguna diblokir';

  @override
  String get uia2e83a6c => 'Atur izin dan opsi';

  @override
  String get uid3dc12ac => 'Hubungi dukungan';

  @override
  String get ui541948d9 => 'Baca komitmen privasi kami';

  @override
  String get ui51325705 => 'Laporkan masalah';

  @override
  String get uie8f636f6 => 'Kirim log atau masukan lewat email';

  @override
  String get uid98ffb79 => 'Tentang Zap';

  @override
  String get uie0635379 => 'Versi dan informasi legal';

  @override
  String get ui9ccbf986 => 'Lokasi simpan default';

  @override
  String get uic4e2f181 => 'Memuat…';

  @override
  String get ui254f60a5 => 'Memilih…';

  @override
  String get uia1de2fdd => 'Ubah';

  @override
  String get uie1eb1c2f => 'Penanganan duplikat';

  @override
  String get uib10902e => 'Tindakan untuk file yang sudah ada';

  @override
  String get ui509b7286 => 'Terima otomatis dari Teman';

  @override
  String get uieeb2e737 => 'Lewati dialog untuk teman tepercaya';

  @override
  String get ui87c520ea => 'Data & Penyimpanan';

  @override
  String get ui2f9e56fd => 'Total transfer';

  @override
  String get ui8ff341c9 => 'Data terkirim';

  @override
  String get ui1ebf690 => 'Data diterima';

  @override
  String get uife7aeb98 => 'Total data dipindahkan';

  @override
  String get uie54b24e9 => 'Hapus riwayat transfer';

  @override
  String get ui10a76e23 => 'Hapus riwayat?';

  @override
  String get ui6cd71667 =>
      'Ini akan menghapus permanen semua catatan riwayat transfer.';

  @override
  String get ui4a57fc2 => 'Hapus';

  @override
  String get uif77ba266 => 'Riwayat transfer dihapus';

  @override
  String get uic737aba3 => 'Nama tidak boleh kosong';

  @override
  String get ui2247edc5 => 'Profil diperbarui';

  @override
  String get uia2efbfb7 => 'Gagal memperbarui profil';

  @override
  String get ui4e167b8c => 'Nama tampilan';

  @override
  String get uida35da87 => 'Masukkan nama Anda';

  @override
  String get ui319d40af => 'Tidak dapat mengubah nama pengguna';

  @override
  String get ui7dbb062c =>
      'Mungkin sudah dipakai. Pilih yang lain dan coba lagi.';

  @override
  String get ui9560812f => 'Ubah nama pengguna';

  @override
  String get ui4d2d5d68 => 'Simpan';

  @override
  String get uibe88f667 =>
      'Izin sistem dan preferensi peringatan dalam aplikasi';

  @override
  String get ui66fb0320 => 'Preferensi peringatan dalam aplikasi';

  @override
  String get uic663e65c =>
      'Sakelar ini disimpan di perangkat ini dan hanya mengubah apa yang ditampilkan Zap.';

  @override
  String get uie1ff4a96 => 'Permintaan transfer masuk';

  @override
  String get ui87ace084 =>
      'Menampilkan peringatan saat seseorang ingin mengirimi Anda file.';

  @override
  String get ui84605b6d => 'Progres transfer';

  @override
  String get ui5d8a3798 => 'Menampilkan pembaruan selama transfer berlangsung.';

  @override
  String get ui970e09a8 => 'Transfer selesai';

  @override
  String get uibd5cf30d =>
      'Menampilkan peringatan akhir saat transfer selesai.';

  @override
  String get ui721abce4 => 'Jam tenang';

  @override
  String get ui9eedccd0 =>
      'Senyapkan semua notifikasi selama rentang waktu lokal ini.';

  @override
  String get uia5605bc0 => 'Mulai (HH:mm)';

  @override
  String get uid596144d => 'Selesai (HH:mm)';

  @override
  String get uic08934ed => 'Hapus jam tenang';

  @override
  String get uia61b1804 => 'Simpan rentang waktu';

  @override
  String get ui79d57a06 => 'Pengecualian lanjutan';

  @override
  String get uiea0dd92d =>
      'Aktifkan pengecualian preferensi per teman atau per perangkat.';

  @override
  String get ui2eed3132 => 'Pengecualian per teman';

  @override
  String get ui99605347 => 'Izinkan aturan notifikasi per kontak.';

  @override
  String get ui25d3a27d => 'Kelola aturan teman';

  @override
  String ui8d39bbdf(String p0) {
    return '$p0 diatur';
  }

  @override
  String get ui5c7cd9d8 => 'Pengecualian per perangkat';

  @override
  String get ui3e9afb6a => 'Izinkan aturan notifikasi khusus perangkat tujuan.';

  @override
  String get ui97aa1d3 => 'Kelola aturan perangkat';

  @override
  String get ui760aaee6 => 'Notifikasi diaktifkan';

  @override
  String get ui43bcacf1 =>
      'Notifikasi masih nonaktif. Anda bisa mengaktifkannya nanti di setelan sistem.';

  @override
  String get uif66eef1d => 'Tidak dapat menyimpan preferensi notifikasi';

  @override
  String get uid5487daf => 'Aturan notifikasi teman';

  @override
  String get uif998f5a9 => 'Aturan notifikasi perangkat';

  @override
  String get ui340586f3 => 'Permintaan';

  @override
  String get uieb58d4c7 => 'Penyelesaian';

  @override
  String get uifff00206 =>
      'Kontrol penemuan lewat nama pengguna dan email, permintaan, dan pemblokiran';

  @override
  String get uiedfc4af6 => 'Belum ada nama pengguna';

  @override
  String get uia9ac1cbb => 'Temukan saya lewat nama pengguna';

  @override
  String get uia70e3092 =>
      'Orang dapat menemukan akun Anda dengan awalan nama pengguna. Ini tidak mengubah visibilitas pencarian email.';

  @override
  String get ui1ac70285 => 'Terima permintaan pertemanan baru';

  @override
  String get ui432b5f5c =>
      'Matikan untuk menghentikan permintaan baru dari Cari Orang dan QR.';

  @override
  String get ui21e3bb05 => 'Tampilkan status online saya';

  @override
  String get ui9e3aa962 =>
      'Matikan agar tampak offline bagi teman saat Anda menggunakan Zap.';

  @override
  String get ui987c7d5f => 'Buka blokir';

  @override
  String get ui1ed50feb => 'Semua file';

  @override
  String get ui277ef7e2 => 'Buang file yang dipilih?';

  @override
  String get uifbcf46f0 =>
      'Anda punya batch transfer yang siap. Jika keluar sekarang, file yang dipilih akan dihapus.';

  @override
  String get ui1e706c21 => 'Buang';

  @override
  String get uid233d38c => 'Lanjut mengedit';

  @override
  String get ui4dce18e => 'Pilih file';

  @override
  String get ui17ec53cb => 'Gambar';

  @override
  String get ui63609fed => 'Video';

  @override
  String get ui88971439 => 'Audio';

  @override
  String get ui8fcacbf2 => 'Dokumen';

  @override
  String get ui542fed8a => 'Folder';

  @override
  String uifee74d6e(String p0, String p1) {
    return '$p0 dipilih - total $p1';
  }

  @override
  String get uib27e438d => 'Pilih file dulu, lalu pilih tujuan.';

  @override
  String get uie71d1b30 => 'File';

  @override
  String get uia6478e7c => 'Ukuran';

  @override
  String get ui7914d749 => 'Perkiraan';

  @override
  String get ui48d3f4c1 =>
      'Lebih cepat di Wi-Fi yang sama, lebih lambat lewat internet.';

  @override
  String get uif99fb30d => 'Hapus file yang tidak valid';

  @override
  String get ui7c773c02 => 'Tidak ada file dipilih';

  @override
  String get uib1bca6e =>
      'Tambahkan file atau folder untuk membuat batch transfer.';

  @override
  String get uife07306 => 'Nama';

  @override
  String get uid155d06d => 'Jenis';

  @override
  String get uieb66e456 => 'Jalur';

  @override
  String get ui8dd31791 => 'Selesai';

  @override
  String get uib7b36609 => 'Pilih tujuan';

  @override
  String get uidd45c7bb => 'Tambah file';

  @override
  String get uiee6f9829 => 'Pindai kode QR saja';

  @override
  String get uiee58d1e6 => 'File tidak valid';

  @override
  String get uic554a193 => 'Ukuran file tidak valid.';

  @override
  String get uif1892a1a => 'File terlalu besar';

  @override
  String ui3ee793bb(String p0) {
    return 'Ukuran maksimal $p0 GB.';
  }

  @override
  String get ui625e6b4b => 'Tidak dapat mengirim dari perangkat ini';

  @override
  String get ui15fdc3ba =>
      'Perangkat ini tidak dapat membuat koneksi langsung. Perbarui Zap atau kirim dari perangkat lain.';

  @override
  String get uia7785792 => 'Harus berteman';

  @override
  String get uif572bb6b => 'Anda hanya dapat mengirim file ke teman.';

  @override
  String get ui1ad8fd82 => 'Batch terlalu besar';

  @override
  String uif1a39bc(String p0) {
    return 'Total ukuran melebihi $p0 GB.';
  }

  @override
  String get uiad344b0c => 'Teman tampaknya offline';

  @override
  String ui6683a89c(String p0) {
    return '$p0 tampaknya offline. Tetap kirim permintaan?';
  }

  @override
  String get ui95b82514 => 'Tetap kirim';

  @override
  String get ui81d492e6 => 'Batas tercapai';

  @override
  String ui2bdd8816(String p0, String p1, String p2) {
    return 'Anda dapat mengirim hingga $p0 permintaan per $p1 ke penerima yang sama. Coba lagi dalam $p2.';
  }

  @override
  String ui4ef954ed(String p0) {
    return '$p0 transfer dalam antrean';
  }

  @override
  String get ui6fb649ee => 'Transfer tidak dapat dimulai. Coba lagi.';

  @override
  String get uie3cc5c0a => 'Dihapus dari antrean';

  @override
  String get uifc966021 => 'Perangkat belum siap';

  @override
  String get uiae9f3da4 => 'Coba lagi sebentar lagi.';

  @override
  String get ui9021f278 => 'Menunggu koneksi pengirim…';

  @override
  String get ui92243173 => 'Transfer diterima';

  @override
  String get ui6c1f346c => 'Permintaan sudah ditangani';

  @override
  String get ui4896335f => 'Perangkat lain telah menerima atau menolaknya.';

  @override
  String get ui14d643a6 => 'Gagal menerima';

  @override
  String get uiae4bc148 => 'Buka Zap dan coba terima lagi sebentar lagi.';

  @override
  String get ui9b539395 => 'Transfer selesai.';

  @override
  String get ui7c1c51d0 => 'Pengirim menghentikan transfer.';

  @override
  String get ui878b22e0 => 'Waktu habis saat menunggu progres dari pengirim.';

  @override
  String get uicdb373ba => 'Izin ditolak saat membaca progres pengirim.';

  @override
  String get ui7128e835 => 'Tidak dapat membaca progres pengirim.';

  @override
  String ui8abd0241(String p0) {
    return 'Menerima dari $p0';
  }

  @override
  String get ui38a50b10 => 'Menggunakan setelan penerimaan tersimpan Anda.';

  @override
  String get ui1aeb17a2 => 'File masuk';

  @override
  String get uiaf565765 => 'File masuk';

  @override
  String get ui708f6d67 => 'Penyimpanan tidak cukup';

  @override
  String get ui9a8f1dc1 => 'Pilih folder lain dan coba lagi.';

  @override
  String get ui7b9999aa => 'Ketuk Coba lagi untuk melanjutkan pengiriman.';

  @override
  String get uie8a961bd => 'File asli sudah tidak tersedia.';

  @override
  String get ui18c6da5f => 'File yang hilang dihapus dari percobaan ulang ini.';

  @override
  String get ui8036af59 => 'Coba lagi';

  @override
  String get ui34a5f472 => 'Menunggu penerimaan…';

  @override
  String get uif5910557 => 'Kirim lagi';

  @override
  String get ui8d95e2ad => 'Coba ulang batch';

  @override
  String get uia884d27c => 'Permintaan transfer gagal';

  @override
  String get ui3688ca7f => 'Ketuk Batal untuk berhenti';

  @override
  String get ui6437cb8b => 'Coba sambungkan lagi';

  @override
  String get uie182a7a6 => 'Koneksi langsung terbuka.';

  @override
  String get ui5bfa2ae0 => 'Penerima mengonfirmasi file telah disimpan.';

  @override
  String ui93faae63(String p0) {
    return 'Dibatalkan oleh $p0.';
  }

  @override
  String get ui7cbb7401 => 'Transfer dibatalkan.';

  @override
  String get ui9b839d1 => 'Izin ditolak saat memeriksa status permintaan.';

  @override
  String get ui1bae747e => 'Permintaan transfer sudah tidak tersedia';

  @override
  String get ui61753079 => 'Penerima tidak menerima transfer.';

  @override
  String get ui3434c2ff => 'Teman tidak menerima transfer.';

  @override
  String get ui3e21cc4b => 'Teman tidak menerima transfer';

  @override
  String get uia9b0c64 => 'Dibatalkan oleh Anda.';

  @override
  String get uidc1b10a2 => 'Dibatalkan oleh Anda';

  @override
  String get ui35eb80b5 => 'Transfer dibatalkan';

  @override
  String get uif93b3e8e => 'Koneksi habis waktu. Coba lagi.';

  @override
  String get uidf515d7 => 'Batalkan transfer?';

  @override
  String uib454ab75(String p0) {
    return 'Ini akan menghentikan $p0 dan mengakhiri sesi saat ini.';
  }

  @override
  String get ui8228f82b => 'Lanjutkan transfer';

  @override
  String get ui5f355512 => 'Batalkan transfer';

  @override
  String get ui6d23bbbc => 'Menghentikan transfer…';

  @override
  String get uib6e11c0e => 'File diterima';

  @override
  String get ui538b10e9 => 'Buka';

  @override
  String get ui63890d31 => 'Tampilkan di folder';

  @override
  String get uia130993f => 'Transfer lain sedang berlangsung';

  @override
  String get ui17da6d71 => 'Selesaikan transfer saat ini, lalu coba lagi.';

  @override
  String ui10380094(String p0) {
    return 'Sesi saat ini: $p0';
  }

  @override
  String get ui3f5decad => 'File dan riwayat dihapus';

  @override
  String get uifd4a0565 => 'Dihapus dari riwayat';

  @override
  String get uia8594442 => 'File sudah tidak tersedia';

  @override
  String get uibd78d3a1 => 'Buka tidak tersedia di platform ini';

  @override
  String get ui7607c754 => 'Tampilkan di folder tidak tersedia di platform ini';

  @override
  String uie369b5f1(String p0) {
    return 'Perangkat \"$p0\" tersambung kembali. Melanjutkan transfer yang gagal…';
  }

  @override
  String ui9dd9e17a(String p0) {
    return 'Teman \"$p0\" sedang online. Melanjutkan transfer yang gagal…';
  }

  @override
  String get ui9ed8952 => 'File yang dipilih sudah tidak tersedia';

  @override
  String uic2540667(String p0) {
    return '$p0 file disiapkan untuk dikirim ulang';
  }

  @override
  String get uifed724f6 => 'File siap. Pilih tujuan untuk mengirim.';

  @override
  String get uiba26331a => 'Batch sudah tidak tersedia';

  @override
  String get uic658d87d => 'File sudah tidak tersedia';

  @override
  String ui56056156(String p0) {
    return 'Mengirim lagi ke $p0…';
  }

  @override
  String ui9a89f696(String p0) {
    return '$p0 file';
  }

  @override
  String get uia2a24532 => 'Detail File & Transfer';

  @override
  String get uic6ad2d39 => 'Informasi file';

  @override
  String get ui84aecf35 => 'Status di disk';

  @override
  String get ui789c166c => 'Tersedia secara lokal';

  @override
  String get ui21b18e23 => 'Tidak ada di perangkat';

  @override
  String get uifd6a4df1 => 'Jalur penyimpanan';

  @override
  String get ui8f1204 => 'Informasi transfer';

  @override
  String get ui61fefc0a => 'Arah';

  @override
  String get ui1e9b3a8b => 'File terkirim';

  @override
  String get uifb1b510 => 'File diterima';

  @override
  String get ui3d8e8284 => 'Lawan transfer';

  @override
  String get ui282db3b3 => 'Selesai pada';

  @override
  String get ui6ed44af3 => 'Rute transfer';

  @override
  String get uic2fe21db => 'Keamanan';

  @override
  String get ui5a874e8 => 'Terenkripsi end-to-end';

  @override
  String get uic01ba290 => 'Koneksi standar';

  @override
  String get uibd385078 => 'Disalin ke papan klip';

  @override
  String get uiaf6bd13a => 'Lanjutkan otomatis saat tersambung kembali';

  @override
  String get ui53557dd =>
      'Memulai transfer otomatis saat perangkat lawan online';

  @override
  String get ui210d68ec => 'Bagikan tanda terima';

  @override
  String get ui2514b55c => 'Kirim ulang file';

  @override
  String get ui74b93237 => 'Tanda terima berhasil diekspor';

  @override
  String get ui2094b3ad => 'Tidak dapat mengekspor bukti';

  @override
  String get ui500bcacd => 'Jalur file tidak valid';

  @override
  String get ui1acb7a85 => 'Tidak dapat membuka file';

  @override
  String get ui8d6d2c2f => 'Gagal membuka file';

  @override
  String get ui59caa9be => 'Tidak dapat membagikan file';

  @override
  String get ui3e890e04 => 'Buka di…';

  @override
  String get ui4f856dd8 => 'Bagikan';

  @override
  String get uiec24245 => 'Detail';

  @override
  String get uie3e47f => 'File sudah tidak ada di disk';

  @override
  String get uiff50eb3 => 'Pratinjau tidak didukung untuk jenis file ini';

  @override
  String get ui7beee351 => 'Hapus file';

  @override
  String ui91b42fd0(String p0) {
    return '$p0 transfer yang dipilih akan dihapus permanen dari perangkat ini dan dari riwayat.';
  }

  @override
  String get ui5797ea6a => 'Hapus';

  @override
  String get uie7409664 => 'Belum ada transfer';

  @override
  String get uie7ed6381 =>
      'Transfer yang selesai, gagal, habis waktu, dan dibatalkan akan muncul di sini agar Anda dapat membuka, mengirim ulang, dan memulihkannya dengan cepat.';

  @override
  String get ui3f5279c5 => 'Data';

  @override
  String get ui9c85df05 => 'Buka file';

  @override
  String get ui136a35ae => 'Lihat detail';

  @override
  String get uib26d54ce => 'Pilih / Aksi massal';

  @override
  String get ui5f9ef9c3 => 'Hapus dari riwayat';

  @override
  String get uicc200e59 => 'Tidak diketahui';

  @override
  String get uif333e253 => 'Terenkripsi';

  @override
  String get ui7d96597f => 'Riwayat';

  @override
  String uic25fc0d8(String p0, String p1, String p2) {
    return '$p0 transfer  •  $p1 terkirim  •  volume $p2';
  }

  @override
  String get ui3813826e => 'Hapus riwayat';

  @override
  String get uic8612678 => 'Hapus file';

  @override
  String uiea033631(String p0) {
    return '\"$p0\" akan dihapus permanen dari perangkat ini dan dari riwayat.';
  }

  @override
  String get uid485938d => 'Buka dengan…';

  @override
  String get ui1236df3e => 'Bagikan file';

  @override
  String get ui38781f66 => 'Kirim ulang batch';

  @override
  String get ui121c8c1e => 'Kirim ulang';

  @override
  String get ui5d8d5261 => 'Diterima otomatis dari perangkat tepercaya';

  @override
  String uid2ed9494(String p0) {
    return 'Menyimpan ke $p0';
  }

  @override
  String uiddec938b(String p0) {
    return 'Mengunduh $p0…';
  }

  @override
  String get ui7348bc60 =>
      'Menyiapkan perangkat terpilih untuk menerima secara otomatis.';

  @override
  String get ui1c278f46 =>
      'Perangkat penerima mengonfirmasi file telah disimpan.';

  @override
  String get uibf2605b5 => 'Perangkat penerima tidak tersambung tepat waktu.';

  @override
  String get ui7ecf7d6a => 'Koneksi habis waktu';

  @override
  String get ui9d6aad16 => 'Periksa jaringan Anda dan coba lagi.';

  @override
  String get ui57610f00 => 'Gagal membatalkan transfer';

  @override
  String get ui7a27ff7d => 'Pindai kode';

  @override
  String get ui912a6556 => 'Masukkan kode';

  @override
  String get ui5d7875 => 'Kode atau tautan koneksi';

  @override
  String get uidb89a899 => 'Hubungkan';

  @override
  String ui69e2109a(String p0) {
    return 'Mengirim ke $p0';
  }

  @override
  String get ui213e90fa => 'Coba lagi';

  @override
  String get ui14f08730 => 'Kode manual';

  @override
  String get ui87f62cb7 => 'Memeriksa…';

  @override
  String get uicc19f4c0 => 'Kode saya';

  @override
  String get ui9662f8e6 => 'Tautan disalin ke papan klip';

  @override
  String get uia15f37e4 => 'Salin tautan koneksi';

  @override
  String get ui8aa23e3f => 'Sembunyikan detail';

  @override
  String get uidc152062 => 'Tampilkan detail';

  @override
  String get ui81adfaaa => 'Kode koneksi disalin';

  @override
  String get ui26237259 =>
      'Kode koneksi harus diawali dengan \"Zap://connect\"';

  @override
  String get uia726bd10 => 'Format kode koneksi tidak valid';

  @override
  String get uid1dcc966 =>
      'Kode koneksi tidak memuat informasi yang diperlukan';

  @override
  String get ui1db070cf =>
      'Kode koneksi tidak memuat informasi pengguna. Tempel tautan lengkapnya.';

  @override
  String uifeb00abc(String p0) {
    return 'Menghubungkan ke $p0…';
  }

  @override
  String get uidfbac333 =>
      'Perangkat belum terdaftar. Coba lagi sebentar lagi.';

  @override
  String get ui91379574 => 'Anda harus masuk untuk terhubung';

  @override
  String get ui70048249 => 'Gagal memproses kode koneksi';

  @override
  String get uic5358468 => 'Pindai kode QR';

  @override
  String get uida059c79 => 'Arahkan kamera ke kode QR Zap';

  @override
  String ui330fe8a5(String p0) {
    return 'Kirim ke $p0?';
  }

  @override
  String get ui86b3c8a8 => 'Periksa nama di perangkat lain sebelum mengirim.';

  @override
  String get ui65293d55 => 'Koneksi manual';

  @override
  String get uia16fe8e4 =>
      'Pemindaian QR tidak tersedia di platform ini. Masukkan kode koneksi secara manual:';

  @override
  String get uicbc2fe2 => 'Kode koneksi';

  @override
  String get uief97074d => 'Zap://connect?id=...';

  @override
  String get ui659f8cca => 'Izin kamera diperlukan';

  @override
  String get uid014e1bd =>
      'Akses kamera diblokir di setelan sistem. Buka Setelan untuk mengaktifkannya, atau masukkan kode koneksi secara manual.';

  @override
  String get uic55522fc =>
      'Akses kamera diperlukan untuk memindai kode QR. Buka Setelan untuk mengaktifkannya, atau masukkan kode koneksi secara manual.';

  @override
  String get ui1336b4d6 => 'Buka setelan';

  @override
  String get ui34462 => 'Masukkan manual';

  @override
  String get uif96641ba => 'Pilih dulu file yang akan dibagikan';

  @override
  String get ui79b86482 => 'Pilih perangkat di sekitar';

  @override
  String get ui14c7dcec => 'Masuk dengan akun Anda';

  @override
  String ui5f6451c1(String p0) {
    return 'Perangkat $p0';
  }

  @override
  String get uiad97af38 => 'Menunggu koneksi aktif.';

  @override
  String get uidb6dc985 => 'Batch dibatalkan oleh pengguna.';

  @override
  String ui24e3c7be(String p0) {
    return 'File yang tidak terbaca dilewati: $p0';
  }

  @override
  String get uif5dcb0bb => 'Pilih teman';

  @override
  String get ui6d441aba => 'Koneksi lokal tidak tersedia';

  @override
  String get ui9620257b =>
      'Pilih perangkat di sekitar pada Wi-Fi atau hotspot yang sama, atau pilih Internet.';

  @override
  String ui6e664a47(String p0) {
    return 'Pengguna dengan email $p0 tidak ditemukan';
  }

  @override
  String get ui567eaecc => 'Transfer ditolak oleh penerima.';

  @override
  String get ui5717ee8e =>
      'Permintaan yang diterima tidak memiliki perangkat tujuan.';

  @override
  String get ui28765aea => 'Tidak ada respons dari penerima.';

  @override
  String get uie1be7ddb => 'Folder tidak didukung di sini';

  @override
  String get uia55cd584 =>
      'Pemilihan folder tersedia di versi seluler dan desktop.';

  @override
  String get ui52b8bfaa => 'Folder kosong';

  @override
  String get uiaa3f8ce0 => 'Pilih folder yang berisi file untuk dibagikan.';

  @override
  String get ui58742b43 => 'Folder ditambahkan';

  @override
  String uiec8c7db2(String p0, String p1) {
    return '$p0 file ditambahkan dari $p1.';
  }

  @override
  String uicc0eb1a(String p0) {
    return '$p0 file duplikat dilewati';
  }

  @override
  String get ui835808fb => 'Transfer dimulai';

  @override
  String ui856d5122(String p0, String p1) {
    return '$p0 file masuk antrean untuk $p1.';
  }

  @override
  String get ui300cf4c9 =>
      'Hubungkan kedua perangkat ke Wi-Fi atau hotspot yang sama, atau pilih Internet.';

  @override
  String get uibdb86db1 => 'Pilih file dulu';

  @override
  String get ui1d90bf8e =>
      'Pilih satu atau beberapa file sebelum memilih tujuan.';

  @override
  String get ui894da8a3 => 'Anda harus masuk untuk mengirim file';

  @override
  String get uiee3b7825 => 'Kirim ulang terbaru tidak tersedia di sini';

  @override
  String get ui7898aac4 =>
      'Gunakan pemilih biasa untuk memilih file di browser.';

  @override
  String get uie6036a04 => 'File terakhir sudah tidak tersedia';

  @override
  String ui4757389d(String p0) {
    return 'Pilih file lain untuk dikirim ke $p0.';
  }

  @override
  String get uie70470ef =>
      'Pilih perangkat di Wi-Fi atau hotspot yang sama, atau gunakan Internet.';

  @override
  String get ui8aca607b => 'Diterima di perangkat ini.';

  @override
  String get uid365c52f => 'Menunggu koneksi…';

  @override
  String get uia83cf3e4 => 'Harus masuk';

  @override
  String get uifc27d663 => 'Masuk sebelum mengirim file.';

  @override
  String get ui141b4d41 => 'Verifikasi email Anda dulu';

  @override
  String get ui82ed0536 =>
      'Periksa kotak masuk, verifikasi akun Anda, lalu coba lagi.';

  @override
  String get uic66ecba3 =>
      'Dikeluarkan: jumlah maksimal transfer jarak jauh aktif tercapai.';

  @override
  String get ui9710b1e6 => 'Transfer dikeluarkan';

  @override
  String ui222d636a(String p0) {
    return 'Batas $p0 transfer jarak jauh aktif tercapai. Transfer terlama dibatalkan.';
  }

  @override
  String get uia20e7220 => 'Permintaan file masuk';

  @override
  String get ui9396bdf6 => 'Menyimpan ke folder pilihan Anda.';

  @override
  String uif03a7352(String p0) {
    return 'Ini akan menghentikan $p0 dan memutus koneksi saat ini.';
  }

  @override
  String get ui7a1a59cc => 'Kirim ke';

  @override
  String get ui792e2160 => 'Pilih penerima, lalu pilih file.';

  @override
  String ui31d6d95d(String p0) {
    return 'Pilih penerima untuk $p0.';
  }

  @override
  String get uic627bfbe => 'Ganti file';

  @override
  String get ui95bc003f => 'Cari penerima';

  @override
  String get ui301a1bca => 'Di sekitar';

  @override
  String get ui17b9f9c => 'Perangkat saya';

  @override
  String get ui2db80312 => 'Penerimaan Wi-Fi langsung tidak tersedia';

  @override
  String get uif71092f2 =>
      'Perangkat ini tidak dapat memulai server transfer lokalnya, jadi perangkat lain tidak dapat mengirim langsung lewat Wi-Fi. Transfer lewat internet tetap berfungsi.';

  @override
  String get uid740be84 => 'Rute: soket LAN';

  @override
  String get ui44cad7a6 => 'Disimpan di perangkat ini lewat LAN.';

  @override
  String get uif9663874 => 'Dilewati karena file sudah ada.';

  @override
  String get ui2b5d3fd5 => 'Disimpan di perangkat penerima lewat LAN.';

  @override
  String ui32ab404a(String p0) {
    return 'Transfer LAN gagal: $p0';
  }

  @override
  String ui927195cc(String p0) {
    return 'Rute: soket LAN | $p0';
  }

  @override
  String uif0a4409(String p0, String p1) {
    return 'Rute: soket LAN | $p0 | $p1';
  }

  @override
  String get ui9dadb872 => 'Rute: Nearby native';

  @override
  String get ui5e6f1bf1 => 'Disimpan di perangkat ini lewat Nearby native.';

  @override
  String get ui2a951d42 => 'File Nearby masuk';

  @override
  String get ui48eddaf4 => 'Penerima menolak transfer Nearby native.';

  @override
  String get ui69cd4420 => 'Masuk lagi untuk menggunakan Nearby.';

  @override
  String get ui54878ff8 =>
      'Nearby memerlukan perangkat ini menyelesaikan pendaftaran.';

  @override
  String get uif36a7f67 => 'Nearby tidak dapat dimulai. Coba lagi.';

  @override
  String uic06fb671(String p0) {
    return 'Terlihat di sekitar selama $p0';
  }

  @override
  String uib026ff84(String p0) {
    return 'Nearby tidak dapat dimulai. $p0';
  }

  @override
  String get uif0447a17 =>
      'Hubungkan ke Wi-Fi atau hotspot yang sama untuk menggunakan Berbagi Lokal.';

  @override
  String get uic52d5021 => 'Nearby siap.';

  @override
  String get ui3b79aa8 => 'Dibatalkan oleh penerima.';

  @override
  String get ui1a22b397 =>
      'Ketuk Coba lagi untuk melanjutkan di jaringan lokal yang sama.';

  @override
  String get ui584b2813 => 'Verifikasi perangkat di sekitar';

  @override
  String get uie526e4a9 => 'Kode cocok';

  @override
  String get uiaef49b77 => 'Sesi Nearby kedaluwarsa';

  @override
  String get ui1172895a => 'Buka berbagi Nearby dan coba lagi.';

  @override
  String get uibff05de0 => 'Nearby tidak tersedia';

  @override
  String get ui7dd1497a => 'Transfer Nearby ditolak';

  @override
  String get uic48aaa77 => 'Batalkan Transfer?';

  @override
  String get ui76e862a => 'Lanjutkan';

  @override
  String get ui8f6e8163 => 'Transfer gagal';

  @override
  String get ui8e848f3 =>
      'File yang dipilih tidak dapat dibaca dalam sesi ini.';

  @override
  String get ui993a9730 => 'LAN';

  @override
  String get ui7bfbbbbc => 'Langsung';

  @override
  String get uibeea5c62 => 'Relay';

  @override
  String get uic0cc603d => 'Seimbang';

  @override
  String get uie7f50dc1 => 'Dioptimalkan untuk LAN';

  @override
  String get ui55e92233 => 'Dioptimalkan untuk relay';

  @override
  String get uibecb56cc =>
      'Tinjau transfer di perangkat ini untuk melanjutkan.';

  @override
  String get ui8061cac0 => 'Transfer masuk';

  @override
  String ui66888157(String p0) {
    return '$p0 siap ditinjau.';
  }

  @override
  String get uieaf9dad1 => 'Hanya koneksi langsung';

  @override
  String get uia966d0f0 =>
      'Server relay tidak dapat dijangkau saat ini. Transfer akan menggunakan koneksi langsung dan bisa gagal di jaringan yang ketat.';

  @override
  String uid66e00f2(String p0) {
    return 'Perlu tindakan: tinjau $p0';
  }

  @override
  String ui75655f13(String p0) {
    return '$p0 ingin mengirimi Anda file';
  }

  @override
  String get ui7f9bd4c => 'File ini tidak dapat diterima';

  @override
  String get uia62c1875 => 'File ini tidak dapat dikirim';

  @override
  String get uia4392345 => 'Menerima';

  @override
  String get ui83fd00e9 => 'Mengirim';

  @override
  String get uie84a8faf => 'Terkirim';

  @override
  String get uiffb5b7dd => 'Menunggu penerima menyimpan';

  @override
  String get ui4d2c3701 =>
      'Memberi tahu saat seseorang ingin mengirimi Anda file';

  @override
  String get ui5be345b4 => 'Menampilkan file saat sedang dikirim atau diterima';

  @override
  String get ui1d2c3b8b => 'Transfer selesai';

  @override
  String get uif92c11a3 => 'Memberi tahu saat transfer selesai atau gagal';

  @override
  String get uiae17e2d0 => 'Pembaruan transfer langsung';

  @override
  String get ui9d70a4 =>
      'Menampilkan transfer aktif sebagai pembaruan langsung di bilah status';

  @override
  String get ui4f5a851d => 'Transfer latar belakang';

  @override
  String get ui8cc7feb0 =>
      'Menjaga transfer tetap berjalan saat Zap di latar belakang';

  @override
  String get ui682e977 => 'Pembaruan lainnya';

  @override
  String get uid5e1cfac => 'Notifikasi lain dari Zap';

  @override
  String get ui3ecdc898 => 'Transfer sedang berlangsung';

  @override
  String get uid63ab2d5 =>
      'Menjaga transfer Anda tetap berjalan di latar belakang';

  @override
  String get ui9ddc09b => 'Disimpan di perangkat ini';

  @override
  String get uib3eed218 => 'Disimpan di perangkat penerima';

  @override
  String get ui7d00138b => 'Transfer aktif di perangkat ini';

  @override
  String get uie51a102 => 'Transfer aktif ke penerima';

  @override
  String get ui8877d311 => 'Buka Zap untuk melihat pembaruan ini';

  @override
  String ui76965f17(String p0, String p1) {
    return '$p0 ingin mengirimi Anda \"$p1\"';
  }

  @override
  String get ui2ac7a3f9 => 'Bersiap menerima';

  @override
  String get uif74cf0e => 'Menyiapkan transfer';

  @override
  String get uic9854ac => 'Transfer ditolak';

  @override
  String get uidb2a1cea => 'Gagal menerima transfer';

  @override
  String get uif7b0257e => 'Gagal menolak transfer';

  @override
  String get ui4f748fdf => 'Permintaan transfer';

  @override
  String get ui183bdd3 =>
      'Buka Zap untuk menyelesaikan penerimaan transfer ini.';

  @override
  String get ui85d95242 =>
      'Buka Zap untuk menyelesaikan penolakan permintaan ini.';

  @override
  String get uicc29904e =>
      'Aplikasi tidak dapat dibuka tepat waktu. Coba bagikan lagi.';

  @override
  String get uic5e1f8b =>
      'Wi-Fi langsung tidak tersedia — menggunakan rute internet';

  @override
  String get ui126befb6 => 'Otomatis';

  @override
  String get ui8570d5 => 'Paksa langsung';

  @override
  String get uid8ab261d => 'Paksa relay';

  @override
  String get ui7a9b0017 => 'Simpan keduanya';

  @override
  String get ui60d134c0 => 'Ganti yang ada';

  @override
  String get ui75072687 => 'Lewati duplikat';

  @override
  String get ui3d54363b => 'Koneksi terautentikasi siap.';

  @override
  String get uie030dc74 => 'Pengujian habis waktu.';

  @override
  String get ui9dd9ee2a => 'Unggahan LAN gagal setelah transfer dimulai';

  @override
  String get ui28b223a8 => 'Lokal';

  @override
  String get uida0f373 => 'Jarak jauh';

  @override
  String get ui96668938 =>
      'Utamakan koneksi lokal, jika tidak ada gunakan internet.';

  @override
  String get ui328845a1 =>
      'Gunakan Wi-Fi atau hotspot yang sama. Tanpa cadangan internet.';

  @override
  String get ui2ea7ce3d =>
      'Gunakan koneksi internet untuk menjangkau perangkat lain.';

  @override
  String ui9cbdb4d(String p0, String p1) {
    return 'Gagal mengirim \"$p0\" ke $p1';
  }

  @override
  String ui77b9c131(String p0, String p1) {
    return 'Gagal menerima \"$p0\" dari $p1';
  }

  @override
  String get ui3352afdc => 'Tertunda';

  @override
  String get ui383a8dc6 => 'Menunggu penerimaan';

  @override
  String get ui41d09a60 => 'Diterima';

  @override
  String get ui30e84ec7 => 'Menghubungkan';

  @override
  String get uiabc58ffc => 'Mentransfer';

  @override
  String get uif47b555d => 'Memulihkan';

  @override
  String get uiec88aab2 => 'Selesai';

  @override
  String get ui5579c3d4 => 'Gagal';

  @override
  String get uia62b09bc => 'Dibatalkan';

  @override
  String get ui478d190e => 'Belum diverifikasi';

  @override
  String get uic89721e5 => 'Terverifikasi';

  @override
  String get uicfc2598b => 'Verifikasi gagal';

  @override
  String get uife5bd142 => 'Verifikasi dilewati';

  @override
  String get uif7f62b49 => 'Nanti';

  @override
  String get ui8614a9ee => 'Aktifkan';

  @override
  String get ui2e823442 => 'Terima';

  @override
  String get uic4e23f84 => 'Tampilkan kode QR';

  @override
  String get ui3bc0e3b7 => 'Pindai untuk terhubung';

  @override
  String get ui3dd0a1d9 =>
      'Pilih file, lalu kirim ke perangkat lain di akun Anda.';

  @override
  String get uie13c6bd0 =>
      'Pindai dulu, lalu pilih file setelah perangkat ditemukan.';

  @override
  String get uic0a8e29e => 'Pilih file, lalu kirim ke salah satu kontak Anda.';

  @override
  String get ui2fce5efe =>
      'Biarkan perangkat Anda sendiri memindai dan terhubung dengan cepat.';

  @override
  String get ui90344cd2 => 'Penerimaan di sekitar dihentikan';

  @override
  String get uib3e104e6 =>
      'Perangkat ini sudah tidak terlihat di jaringan lokal.';

  @override
  String get uid9b1545a => 'Penerimaan di sekitar diaktifkan';

  @override
  String get uidb25d2e4 =>
      'Perangkat ini terlihat di jaringan lokal yang sama selama 15 menit.';

  @override
  String get ui37c9f0fa => 'Gunakan internet';

  @override
  String get ui6a7bbb34 => 'Tambah teman';

  @override
  String get uiaff0c27f => 'Opsi koneksi';

  @override
  String get uiafa6c0a3 => 'Cari lagi';

  @override
  String get uib46dd872 => 'Konten ini tidak dapat dipratinjau.';

  @override
  String get ui658f3664 => 'Salin';

  @override
  String get ui173a8def => 'Buka tautan';

  @override
  String get ui1ecc4ef9 => 'Tidak dapat membuka tautan ini.';

  @override
  String get ui6d2a6275 =>
      'Draf Anda saat ini akan diganti dengan teks atau tautan ini.';

  @override
  String get uiff76963e => 'Tidak dapat menyiapkan konten ini. Coba lagi.';

  @override
  String get ui8cffd9d1 => 'Teks atau tautan HTTP/HTTPS';

  @override
  String get uif2d8afbf => 'Pilih penerima';

  @override
  String get ui98bfff6f => 'Menyiapkan';

  @override
  String get uic9450e48 => 'Menunggu';

  @override
  String get ui299ee3d4 => 'Memverifikasi';

  @override
  String get uied8ccc73 => 'Menyiapkan saluran aman';

  @override
  String get ui4a737cc6 => 'Menunggu konfirmasi perangkat lawan';

  @override
  String get uib0a79728 => 'Memindahkan file';

  @override
  String get uic9bf778 => 'Menjalankan pemeriksaan integritas';

  @override
  String get ui6dc68a8b => 'Tanda terima tersedia di Riwayat';

  @override
  String get ui675d458e => 'Coba lagi lewat tombol aksi';

  @override
  String get ui5207cfce => 'Lanjutkan atau kirim ulang dari Riwayat';

  @override
  String get ui59ec076 => 'Diperlukan pembaruan untuk melanjutkan.';

  @override
  String get ui5edca568 => 'Aplikasi sudah versi terbaru.';

  @override
  String get ui40c424d6 => 'Status pembaruan aplikasi belum dimuat.';

  @override
  String get ui27b05f68 => 'Memeriksa pembaruan';

  @override
  String get ui825b7695 => 'Pembaruan wajib';

  @override
  String get uibbbbda26 => 'Mulai ulang untuk memperbarui';

  @override
  String get ui676409df => 'Pembaruan tersedia';

  @override
  String get ui889579c => 'Tidak dapat memulai pembaruan';

  @override
  String uib883fc60(String p0) {
    return 'Fungsi cloud gagal (HTTP $p0)';
  }

  @override
  String get ui4941342a =>
      'Operasi habis waktu. Periksa koneksi dan coba lagi.';

  @override
  String get uia7c8539 =>
      'Jaringan tidak tersedia. Sambungkan kembali dan coba lagi.';

  @override
  String get ui20fb27c9 =>
      'Akses penyimpanan gagal. Periksa ketersediaan file dan izin.';

  @override
  String get ui79280c61 =>
      'Izin diperlukan untuk melanjutkan. Perbarui setelan akses.';

  @override
  String get ui7fc42596 =>
      'Layanan sementara tidak tersedia. Coba lagi sebentar lagi.';

  @override
  String get ui73a78f5c => 'Akses ditolak. Periksa izin akun dan coba lagi.';

  @override
  String get ui4877bc61 => 'Autentikasi kedaluwarsa. Masuk lagi dan coba lagi.';

  @override
  String get uib61a81f9 =>
      'Tidak dapat menjangkau layanan. Periksa koneksi dan coba lagi.';

  @override
  String get uibaf32f26 =>
      'Layanan sedang tidak tersedia. Coba lagi sebentar lagi.';

  @override
  String get uib3e407d5 =>
      'Masalah jaringan terdeteksi. Periksa koneksi dan coba lagi.';

  @override
  String get ui6a8b7280 =>
      'Layanan tidak tersedia saat ini. Coba lagi sebentar lagi.';

  @override
  String get ui4670fe76 =>
      'Input tidak valid atau data tidak didukung. Periksa dan coba lagi.';

  @override
  String get uif7eb6dc4 => 'Habis waktu';

  @override
  String get uiddf203fe => 'Pembaruan tidak tersedia di build ini.';

  @override
  String get ui23ca2c1c =>
      'Gunakan build rilis Shorebird untuk menguji pembaruan dalam aplikasi.';

  @override
  String get uia96577a4 => 'Aplikasi sudah versi terbaru.';

  @override
  String get uib37ba663 => 'Pembaruan tersedia.';

  @override
  String get ui2ea337a6 =>
      'Ukuran patch dan progres unduhan belum disediakan oleh Shorebird.';

  @override
  String get ui429ca228 => 'Pembaruan berhasil diunduh.';

  @override
  String ui4f0090fc(String p0) {
    return 'Patch $p0 siap dan akan diterapkan setelah dimulai ulang.';
  }

  @override
  String get uia7fb6121 =>
      'Mulai ulang aplikasi untuk menerapkan patch yang diunduh.';

  @override
  String get uibe6379ec =>
      'Pembaruan yang diunduh sedang menunggu untuk diterapkan.';

  @override
  String uidd414563(String p0) {
    return 'Patch $p0 siap. Mulai ulang aplikasi untuk menyelesaikan pembaruan.';
  }

  @override
  String get ui2aebbf4 => 'Mulai ulang aplikasi untuk menyelesaikan pembaruan.';

  @override
  String get ui910d6c54 => 'Stack Trace:';

  @override
  String get uicb4844e6 => 'Tolak';

  @override
  String get ui744f18ca => 'Terima yang dipilih';

  @override
  String uia8ce5bdf(String p0) {
    return 'Ruang kosong: $p0';
  }

  @override
  String get ui539307de => 'Unduhan';

  @override
  String get uif8f3c436 => 'File lainnya';

  @override
  String get ui6749c5ea => 'Masukkan teks atau tautan.';

  @override
  String get ui403528f5 => 'Teks maksimal 64 KiB.';

  @override
  String get uibafcdd26 => 'Masukkan tautan HTTP atau HTTPS yang valid.';

  @override
  String get ui93a27e55 => 'Atur ulang gagal';

  @override
  String get ui743c7de0 => 'Coba lagi.';

  @override
  String get uib62966b7 => 'Gagal masuk';

  @override
  String get uibb5088ab => 'Gagal mengirim ulang';

  @override
  String get ui5a5fd5d => 'Coba lagi nanti.';

  @override
  String get ui6dc44571 => 'Gagal memuat ulang';

  @override
  String get uicd97d886 => 'Gagal mendaftar';

  @override
  String get uia57007d7 => 'Tidak dapat memperbarui nama';

  @override
  String get uia636709e => 'Tidak dapat mengirim log';

  @override
  String get uiddf4f36b => 'Periksa akses penyimpanan dan coba lagi.';

  @override
  String get ui68939bad => 'Tidak dapat menghapus log';

  @override
  String get ui96b112a1 => 'Tidak dapat memperbarui setelan';

  @override
  String get uif74b459a => 'Tidak dapat membuka blokir pengguna';

  @override
  String get ui433d7a46 => 'Tidak dapat menerima permintaan transfer.';

  @override
  String get uidab04c8e => 'Coba batalkan lagi.';

  @override
  String get ui111d6118 => 'Gagal menghapus riwayat';

  @override
  String get uid85891e0 => 'Tidak dapat menghapus item';

  @override
  String get ui37b532df => 'Tidak dapat menyiapkan kirim ulang';

  @override
  String get ui659e4021 => 'Periksa ketersediaan file dan coba lagi.';

  @override
  String get ui9a1e579f => 'Transfer jarak jauh gagal';

  @override
  String get ui43abdc9 =>
      'Periksa koneksi dan ketersediaan tujuan, lalu coba lagi.';

  @override
  String get ui4593fae8 => 'Gagal menemukan pengguna';

  @override
  String get ui6631dde3 => 'Periksa email dan koneksi, lalu coba lagi.';

  @override
  String get ui91d68789 => 'Gagal memilih file';

  @override
  String get ui2194336e => 'Periksa akses penyimpanan dan coba lagi.';

  @override
  String get ui939972b6 => 'Gagal memilih folder';

  @override
  String get uif99572e0 => 'Periksa izin akses folder dan coba lagi.';

  @override
  String get ui6e13cbcb => 'Periksa koneksi dan coba kirim lagi.';

  @override
  String get uiff9fd14e => 'Periksa ketersediaan penerima dan coba lagi.';

  @override
  String get ui5f8d9a4a => 'Transfer Nearby tidak dapat dimulai. Coba lagi.';

  @override
  String get uia79b77ff =>
      'Tidak dapat menjangkau perangkat tujuan. Coba lagi sebentar lagi.';

  @override
  String get ui55c5943a => 'Transfer Nearby gagal';

  @override
  String get uiebb598e8 =>
      'Pastikan kedua perangkat berada di jaringan yang sama dan coba lagi.';

  @override
  String get ui5dd76094 =>
      'Terjadi kesalahan tak terduga. Tim telah diberi tahu.';

  @override
  String get ui14515e31 => 'Perangkat tidak dikenal';

  @override
  String get uicc810ae4 => 'Bagikan tautan yang disalin';

  @override
  String get ui27e1123 => 'Bagikan teks yang disalin';

  @override
  String get ui4b0fd830 => 'Ketuk × untuk menutup';

  @override
  String get uibbd12f21 => 'Berbagi langsung antarperangkat';

  @override
  String get uib71d4612 =>
      'Pilih foto, video, atau folder untuk dikirim langsung ke perangkat di sekitar atau teman.';

  @override
  String get uicb7a044f => 'Terlihat oleh teman';

  @override
  String get uidbaec539 => 'Tersembunyi — ketuk untuk terlihat';

  @override
  String get uia9789e95 => 'Pembaruan Zap';

  @override
  String get ui642d8934 => 'Pemeriksaan pembaruan';

  @override
  String get uiedd06259 => 'Versi tidak tersedia';

  @override
  String ui1609c444(String p0) {
    return 'Versi saat ini: $p0';
  }

  @override
  String get ui6f2c7466 => 'Dengan melanjutkan, Anda menyetujui dan menerima';

  @override
  String get ui2526541f => 'Kebijakan Privasi';

  @override
  String get uid63843d4 => 'Transfer secepat cahaya';

  @override
  String get uic47c37c8 => 'Offline';

  @override
  String get uid0efcbee => 'Terima semua';

  @override
  String get ui60937e5e => 'Tolak semua';

  @override
  String get uiccc53ed6 => 'Hapus favorit';

  @override
  String get ui7c6c19ed => 'Favoritkan';

  @override
  String ui75995d2b(String p0) {
    return '$p0 · Tertunda';
  }

  @override
  String get uic197c7e2 => 'Lewati';

  @override
  String get ui1742fd3e => 'MacBook Pro';

  @override
  String get ui8d5a8c84 => 'Siap menerima';

  @override
  String get uif3e05a2c => 'Pixel 9 milik Alex';

  @override
  String get ui5f1c1daf => 'Jaringan Wi-Fi yang sama';

  @override
  String get uib8b931bf => 'Vacation_RAW';

  @override
  String get uiaed3c5d8 => '48 file · 4,8 GB';

  @override
  String get uia36eb1db => 'Project_Film_4K.mov';

  @override
  String get uifb771552 => 'ProRes · 8,2 GB';

  @override
  String get uie427b7c => 'Terverifikasi End-to-End';

  @override
  String get ui959e38be => 'Kode Keamanan:';

  @override
  String get uic02ae80 =>
      'Transfer tidak pernah keluar dari jaringan lokal Anda';

  @override
  String get ui694c5671 => '58 MB/dtk';

  @override
  String get uibdaa9426 => '3,2 GB dari 4,5 GB';

  @override
  String get uife5eef91 => 'Sisa 18 dtk';

  @override
  String get uia143683f =>
      'Ini akan menghapus permanen akun, profil, dan metadata transfer Anda. Ketik DELETE untuk membuka tindakan terakhir.';

  @override
  String get ui819f3fe => 'Data Anda';

  @override
  String get uib307f160 =>
      'Buat paket berisi setelan akun dan statistik metadata transfer Anda.';

  @override
  String uic748bef3(String p0) {
    return 'Terakhir diminta $p0';
  }

  @override
  String get uib10d4f4e => 'Setelah akun dihapus, tidak ada jalan kembali.';

  @override
  String get uia620b366 => 'Ada pertanyaan atau permintaan data?';

  @override
  String get ui3d2097b4 => 'Penyiapan pertama';

  @override
  String get ui32e60e16 => 'Nanti saya selesaikan';

  @override
  String get uib281961f => 'Hal lain untuk dicoba';

  @override
  String get ui603ef3f7 => 'Aktivitas & Penyimpanan';

  @override
  String get ui6a180d15 => 'Kelola file';

  @override
  String uif8c2e14f(String p0, String p1) {
    return 'Zap telah memindahkan $p0 dalam $p1 transfer.';
  }

  @override
  String get ui7ca39490 => 'Semua sistem aktif';

  @override
  String get ui77006e3e => 'Konfigurasi sistem';

  @override
  String get ui884edc85 =>
      'Anda siap mengirim dan menerima file secara instan.';

  @override
  String get ui72bb6e29 =>
      'Berikan izin yang diperlukan di bawah untuk mengaktifkan berbagi di sekitar.';

  @override
  String ui917dae9(String p0, String p1) {
    return '$p0 dari $p1 diatur';
  }

  @override
  String get ui7da450dc =>
      'Pilih cara Zap merutekan koneksi Anda dan atur server STUN/TURN kustom.';

  @override
  String get uie352a53a => 'Kecilkan ke baki sistem';

  @override
  String get uief198661 => 'Keluar dari aplikasi';

  @override
  String get uib4bb78d9 => 'Pilih avatar';

  @override
  String get ui6e3c0713 => 'Pilih warna latar';

  @override
  String get uif9528907 =>
      'Kontrol izin sistem secara terpisah dari tiga kategori peringatan di bawah.';

  @override
  String get ui97c1cc57 =>
      'Notifikasi sistem sedang diblokir, jadi preferensi ini akan berlaku setelah izin dipulihkan.';

  @override
  String get ui83fd046f => 'Visibilitas pencarian email';

  @override
  String get ui1fc1a882 => 'Orang yang diblokir';

  @override
  String get ui4a4ae4ba => 'Tidak ada yang diblokir saat ini.';

  @override
  String get uic2c76cb1 => 'Edit';

  @override
  String get ui138f40b0 => 'Telusuri file';

  @override
  String get ui43efba47 => 'Pilih foto, video, dokumen, atau arsip';

  @override
  String get uif4acc73a => 'Siap memilih tujuan';

  @override
  String get ui74a0ae7 => 'Susun antrean kirim Anda';

  @override
  String uid7a29917(String p0) {
    return '$p0 file tidak memiliki jalur. Hapus atau ganti sebelum mengirim.';
  }

  @override
  String get ui13d0aec => '0 file · 0 KB';

  @override
  String uic4eeaa73(String p0, String p1) {
    return '$p0 siap | $p1';
  }

  @override
  String get ui3bef723f => 'Tidak ada detail';

  @override
  String get ui72a02209 => 'Tidak ada file media';

  @override
  String get ui927aaf9a => 'Gagal memutar video';

  @override
  String get uibcade02b => 'Analitik';

  @override
  String ui3826ddde(String p0) {
    return '$p0 dipilih';
  }

  @override
  String get ui2124c3c5 => 'Volume 7 Hari';

  @override
  String uidfa4f7c7(String p0) {
    return 'Maks: $p0';
  }

  @override
  String get uibba2a3f0 => 'Tampilkan';

  @override
  String get uiade3b28d => 'Hapus file dan riwayat';

  @override
  String uiece34790(String p0, String p1) {
    return '$p0 • $p1 File';
  }

  @override
  String get ui8300979f => 'Ringkasan batch';

  @override
  String get uiee83229e => 'Ringkasan transfer';

  @override
  String get uic5f11e28 => 'Transfer berhasil';

  @override
  String get ui1b927d2 => 'Dikirim ke:';

  @override
  String get ui72ad2498 => 'Diterima dari:';

  @override
  String get uib4a5eeab => 'Pemindaian kamera tidak tersedia';

  @override
  String get ui4bc33d06 =>
      'Masukkan kode koneksi yang ditampilkan di perangkat lain untuk menyandingkan dan mengirim file Anda.';

  @override
  String get ui21350d43 => 'Koneksi tersambung';

  @override
  String get uicba1427f => 'Memindai QR koneksi…';

  @override
  String get uid781bc61 => 'Kode Anda belum bisa ditampilkan';

  @override
  String get ui9391d555 =>
      'Menyelesaikan penyiapan perangkat ini. Coba lagi sebentar lagi.';

  @override
  String get ui90a7e9cd =>
      'Masuk ke Zap agar perangkat di sekitar dapat memastikan bahwa itu memang Anda.';

  @override
  String ui7d564449(String p0) {
    return 'Perangkat: $p0';
  }

  @override
  String ui58007d04(String p0) {
    return 'Pengguna: $p0';
  }

  @override
  String get uifd349395 =>
      'Tidak ada perangkat di sekitar yang tersedia saat ini';

  @override
  String get ui5808e843 => 'Sekitar lokal';

  @override
  String get ui5c29b1fb => 'Teman tidak ditemukan';

  @override
  String ui1cae4d3b(String p0) {
    return 'Diterima otomatis dari $p0 — transfer dimulai';
  }

  @override
  String ui6199fa64(String p0) {
    return 'Cocokkan kode ini dengan $p0 sebelum mengirim.';
  }

  @override
  String ui5455f616(String p0) {
    return 'Minta $p0 mengonfirmasi kode ini sebelum menerima file.';
  }

  @override
  String ui4289de6b(String p0) {
    return 'Hentikan $p0 sekarang? Data sebagian akan dihapus dan transfer tidak akan dilanjutkan.';
  }

  @override
  String get uif174705b => 'Aktifkan pembaruan bilah status';

  @override
  String get ui1d350ed9 =>
      'Lihat progres transfer file secara real-time di chip bilah status dan notifikasi berjalan.';

  @override
  String get ui4da23db0 => 'Pilih penerima, lalu file';

  @override
  String get uib7833b1d => 'Pilih file dulu, lalu pilih ke mana akan dikirim.';

  @override
  String get ui5ba40b6c =>
      'Pilih cara perangkat lain mengirim file ke perangkat ini.';

  @override
  String get ui9a76fea7 => 'Transfer aktif';

  @override
  String get ui4e66f4c5 => 'Tidak ada penerima tersedia';

  @override
  String get ui18f82bd3 =>
      'Hubungkan kedua perangkat ke Wi-Fi atau hotspot yang sama dan buka Zap. Mode lokal tidak akan beralih ke internet.';

  @override
  String get uid3ffc33f =>
      'Hubungkan kedua perangkat ke internet dan buka Zap. Tambahkan teman atau pindai kode QR mereka untuk terhubung.';

  @override
  String get ui76d1b7d7 =>
      'Buka Zap di perangkat lain. Gunakan Wi-Fi yang sama untuk koneksi lokal, atau tambahkan teman untuk mengirim lewat internet.';

  @override
  String get ui8fd4cc07 => 'Aktivitas terbaru';

  @override
  String get uia475d9f3 => 'Lihat semua';

  @override
  String get ui1b4eb2a => 'Otomatis (disarankan)';

  @override
  String get ui3e142d5e => 'Teks';

  @override
  String get ui8e08e589 => 'Tautan';

  @override
  String ui7e289577(String p0, String p1) {
    return 'File $p0 dari $p1';
  }

  @override
  String get uide98eb3e => 'Layar ini tidak dapat ditampilkan:';

  @override
  String get uif1c67ab1 => 'Simpan ke';

  @override
  String get uief87c8fb => 'Jika file sudah ada';

  @override
  String get uic6e4fcbf =>
      'Permintaan berikutnya akan memakai folder tersimpan dan aturan duplikat Anda.';

  @override
  String ui3f51462b(String p0) {
    return 'Ukuran terpilih: $p0';
  }

  @override
  String get ui823681e8 => 'File yang akan diterima';

  @override
  String uie7855fa0(String p0, String p1) {
    return '$p0/$p1 dipilih';
  }

  @override
  String uic75b62f6(String p0, String p1) {
    return '$p0 file · $p1';
  }

  @override
  String get ui52f50eae => 'Beranda';

  @override
  String get ui6de87ae9 => 'Lemah';

  @override
  String get ui82fa0d53 => 'Cukup';

  @override
  String get ui7a8c7df8 => 'Baik';

  @override
  String get uidad409a => 'Kuat';

  @override
  String get ui1b9ae0bb => 'English';

  @override
  String get ui6afed25 => 'Tema terang perkamen hangat';

  @override
  String get ui55e3ba2f => 'Tema gelap arang pekat';

  @override
  String get uif6fe6860 => 'Hitam OLED murni';

  @override
  String get ui6a4179d8 => 'Tidak perlu izin tambahan';

  @override
  String get ui3966b4e5 =>
      'Perangkat ini dapat menampilkan peringatan Zap tanpa permintaan izin notifikasi terpisah.';

  @override
  String get ui59a6ebea => 'Notifikasi aktif';

  @override
  String get uiab0ffc47 =>
      'Peringatan transfer diaktifkan untuk perangkat ini.';

  @override
  String get uibdb15edc => 'Notifikasi nonaktif';

  @override
  String get ui81aead6b =>
      'Aktifkan untuk menerima permintaan transfer dan peringatan progres.';

  @override
  String get ui3fe0ca70 => 'Diblokir di setelan sistem';

  @override
  String get uiea76c8ab =>
      'Buka setelan sistem untuk mengaktifkan notifikasi lagi.';

  @override
  String get ui79d04770 => 'Lihat riwayat';

  @override
  String get ui4e4885ac => 'Lihat tanda terima';

  @override
  String get ui5353e207 => 'Transfer Zap';

  @override
  String get uid48ce16f => 'Bersiap menerima…';

  @override
  String get uid6a53243 => 'Perlu tindakan di perangkat ini';

  @override
  String get ui67dde974 => 'Permintaan masuk';

  @override
  String get ui444dd63a => 'Bersiap mengirim';

  @override
  String get ui349f4172 => 'Transfer keluar';

  @override
  String get uie6cbf045 => 'Menghubungkan ke pengirim';

  @override
  String get ui980aa8d3 => 'Menghubungkan ke penerima';

  @override
  String get ui1c282c33 => 'Diterima. Menunggu pengirim';

  @override
  String get ui92a54e06 => 'Menunggu persetujuan';

  @override
  String get ui38be57e4 => 'Menerima di perangkat ini';

  @override
  String get ui5d93a339 => 'Mengirim ke penerima';

  @override
  String get ui6e0a640c => 'Melanjutkan penerimaan';

  @override
  String get uif4f6d601 => 'Melanjutkan pengiriman';

  @override
  String get uid285f18e => 'Menyimpan ke perangkat ini';

  @override
  String get uia613a292 => 'Menunggu konfirmasi simpan dari penerima';

  @override
  String get ui652ef2f5 => 'Menyelesaikan penerimaan';

  @override
  String get ui4a9494b6 => 'Menyelesaikan pengiriman';

  @override
  String get ui699ef19 => 'Transfer selesai';

  @override
  String get ui36df4431 => 'File yang ada dipertahankan di perangkat ini';

  @override
  String get ui3bd2fc46 => 'Penerima mempertahankan file yang ada';

  @override
  String get uia5d944ca => 'Transfer dilewati';

  @override
  String get uia16b60bf => 'Tidak dapat menyimpan di perangkat ini';

  @override
  String get ui1cd10190 => 'Penerima tidak dapat menyimpan file';

  @override
  String get ui5290260f => 'Transfer dihentikan';

  @override
  String get uid95075eb => 'Pembaruan transfer';

  @override
  String get ui9e437c74 => 'Dalam antrean';

  @override
  String get ui86e0e3ee => 'Menyelesaikan';

  @override
  String get uiSidebarExpand => 'Luaskan bilah samping';

  @override
  String get uiSidebarCollapse => 'Ciutkan bilah samping';

  @override
  String get uiManageSavedDevice => 'Kelola perangkat tersimpan';

  @override
  String get uiRemoveSavedDevice => 'Hapus perangkat tersimpan';

  @override
  String uiQueuePosition(String p0) {
    return 'Antrean #$p0';
  }

  @override
  String get uiaf34335c => 'Internet';

  @override
  String get ui62fda38d => 'Cara terhubung';

  @override
  String get ui4b91d34b => 'Gunakan internet saja';

  @override
  String get uic5f1f3fb =>
      'Lewat sekitar jika memungkinkan, jika tidak lewat internet.';

  @override
  String get ui982b5338 =>
      'Hanya Wi-Fi atau hotspot yang sama. Tidak perlu internet.';

  @override
  String get ui1b5b590f =>
      'Berfungsi di mana saja selama kedua perangkat online.';

  @override
  String get uie99bd022 => 'Mencari perangkat…';

  @override
  String get uie3f24339 =>
      'Buka Zap di perangkat Anda yang lain, atau tambahkan teman.';

  @override
  String get uife31b3f8 =>
      'Buka Zap di perangkat pada Wi-Fi atau hotspot yang sama.';

  @override
  String get ui13820c38 =>
      'Tambahkan teman atau pindai kode QR mereka untuk terhubung.';

  @override
  String get uifd8a0849 => 'Semua yang Anda kirim atau terima muncul di sini.';

  @override
  String uif61870e7(String p0) {
    return '$p0 transfer sedang berlangsung';
  }

  @override
  String get ui502b7d7a => 'Biarkan Zap tetap terbuka sampai ini selesai';

  @override
  String get ui1aed6aaa =>
      'iOS menjeda transfer sekitar 30 detik setelah Anda keluar dari aplikasi.';

  @override
  String get ui5d0f1e01 => 'Letakkan file untuk dikirim';

  @override
  String get ui32d7a557 => 'Dilewati';

  @override
  String get uif050c067 => 'Ditolak';

  @override
  String get uid29421ef => 'Tidak ada yang cocok';

  @override
  String get uic7dd223e =>
      'Tidak ada yang cocok dengan pencarian atau filter Anda.';

  @override
  String get ui240d53c9 => 'Hapus filter';

  @override
  String get ui4c107cc7 => 'Mencari transfer lama…';

  @override
  String get uie7c0775e => 'Hari ini';

  @override
  String get ui93ae68c7 => 'Kemarin';

  @override
  String get uif0a1b2c3 => 'Pilih folder untuk dibagikan';

  @override
  String ui3c9d5e71(String p0) {
    return '$p0 item yang tidak terbaca dilewati';
  }

  @override
  String ui7a2e4b90(String p0) {
    return 'Memindai folder… $p0 file';
  }

  @override
  String get uid4e6f803 =>
      'Bagikan ke perangkat dan teman Anda lewat internet.';

  @override
  String get uiSenderCancelled => 'Pengirim membatalkan';

  @override
  String get uiChooseReceiveFolder =>
      'Pilih tempat menyimpan file yang diterima';

  @override
  String get uiVerifyEmailPending =>
      'Belum terverifikasi. Buka tautan di email yang kami kirim, lalu periksa lagi. Mungkin perlu satu menit, jadi periksa juga folder spam Anda.';

  @override
  String get uiVerifyEmailWrongAddress => 'Alamat salah?';

  @override
  String get uiVerifyEmailUseDifferent => 'Gunakan email lain';

  @override
  String get uiTransferSendingNow => 'Mengirim…';

  @override
  String get uiTransferReceivingNow => 'Menerima…';

  @override
  String get uiTransferSending => 'Mengirim';

  @override
  String get uiTransferReceiving => 'Menerima';

  @override
  String uiTransferTimeLeft(String p0) {
    return 'Sekitar $p0 lagi';
  }

  @override
  String uiTransferToTarget(String p0) {
    return 'Ke $p0';
  }

  @override
  String uiTransferFromTarget(String p0) {
    return 'Dari $p0';
  }

  @override
  String get uiTransferWaitingForSender => 'Menunggu pengirim';

  @override
  String uiTransferWaitingForNamed(String p0) {
    return 'Menunggu $p0 mengirim';
  }

  @override
  String get uiTransferFailedSendHint =>
      'Koneksi terputus sebelum file ini selesai. Anda dapat mengirimnya lagi dari Riwayat.';

  @override
  String get uiTransferFailedReceiveHint =>
      'Koneksi terputus sebelum file ini selesai. Minta pengirim mengirimnya lagi.';

  @override
  String get uiTargetNearbyDevice => 'Perangkat di sekitar';

  @override
  String get uiTargetOnYourNetwork => 'Di jaringan Anda';

  @override
  String get uiTargetCloseBy => 'Di dekat';

  @override
  String get uiTargetOpenZapOnDevice => 'Buka Zap di perangkat ini';

  @override
  String get uiTargetOnYourWifi => 'Di Wi-Fi Anda';

  @override
  String get uiTargetNotFoundNearby => 'Belum ditemukan di sekitar';

  @override
  String get uiTargetOverInternet => 'Lewat internet';

  @override
  String get uiTargetOfflineRequest => 'Offline · akan menerima permintaan';

  @override
  String get uiTargetFriendFallback => 'Teman';

  @override
  String get uiTargetRoleMyDevice => 'Perangkat saya';

  @override
  String get uiTargetAvailable => 'Tersedia';

  @override
  String get uiModeAutoSummary =>
      'Terhubung otomatis: lewat sekitar jika memungkinkan, jika tidak lewat internet.';

  @override
  String get uiHotspotHelpLink => 'Tidak ada Wi-Fi? Gunakan hotspot';

  @override
  String get uiHotspotHelpTitle => 'Berbagi tanpa Wi-Fi';

  @override
  String get uiHotspotHelpIntro =>
      'Hotspot dari satu ponsel bisa menjadi jaringannya. Zap lalu mengirim langsung antara kedua perangkat.';

  @override
  String get uiHotspotStepTurnOn =>
      'Di satu ponsel, aktifkan hotspot seluler di Setelan.';

  @override
  String get uiHotspotStepJoin =>
      'Di perangkat lain, sambungkan ke jaringan Wi-Fi hotspot tersebut.';

  @override
  String get uiHotspotStepOpen =>
      'Buka Zap di keduanya. Perangkat lain akan muncul di Di sekitar.';

  @override
  String get uiHotspotHelpNoData =>
      'File yang dikirim dengan cara ini tidak memakai data seluler.';

  @override
  String get uiHotspotHelpDone => 'Mengerti';

  @override
  String uiPickerNoMatches(String p0) {
    return 'Tidak ada yang cocok dengan \"$p0\"';
  }

  @override
  String get uiFileCountOne => '1 file';

  @override
  String uiFileCountMany(String p0) {
    return '$p0 file';
  }

  @override
  String uiFilesQueuedOne(String p0) {
    return '1 file masuk antrean untuk $p0.';
  }

  @override
  String uiFilesAddedOne(String p0) {
    return '1 file ditambahkan dari $p0.';
  }

  @override
  String get uiDuplicatesSkippedOne => '1 file duplikat dilewati';

  @override
  String get uiMissingPathOne =>
      '1 file tidak memiliki jalur. Hapus atau ganti sebelum mengirim.';

  @override
  String get uiPickerNoOneYet => 'Belum ada tujuan pengiriman';

  @override
  String get uiSelectionDirectPicks => 'File yang dipilih';

  @override
  String get uiSelectionRootFolder => 'Folder utama';

  @override
  String get uiCancelAll => 'Batalkan semua';

  @override
  String get uiCancelAllTitle => 'Batalkan semua transfer?';

  @override
  String uiCancelAllBody(String p0) {
    return '$p0 transfer yang berjalan akan dihentikan.';
  }

  @override
  String uiTransferBytesOf(String p0, String p1) {
    return '$p0 dari $p1';
  }

  @override
  String uiFriendInternetLimitNote(String p0) {
    return 'Teman dapat menerima hingga $p0 per pengiriman lewat internet. Perangkat Anda sendiri bisa lebih banyak.';
  }

  @override
  String get uiDropToAddFiles => 'Letakkan untuk menambah file';

  @override
  String get uiBrowseOrDropFiles =>
      'Letakkan file di sini, atau pilih foto, video, dokumen, atau arsip';

  @override
  String get uiUndo => 'Urungkan';

  @override
  String get uiSelectionClearedOne => '1 file dihapus dari pilihan Anda';

  @override
  String uiSelectionClearedMany(String p0) {
    return '$p0 file dihapus dari pilihan Anda';
  }

  @override
  String uiDurationSeconds(String p0) {
    return '$p0 dtk';
  }

  @override
  String uiDurationMinutes(String p0) {
    return '$p0 mnt';
  }

  @override
  String uiDurationHours(String p0) {
    return '$p0 j';
  }

  @override
  String uiNavItemWithCount(String p0, String p1) {
    return '$p0, $p1 baru';
  }

  @override
  String get uiSignOut => 'Keluar';

  @override
  String get uiHandleRules =>
      'Nama pengguna hanya boleh berisi huruf, angka, dan garis bawah (3-20 karakter)';

  @override
  String get uiHandleAvailable => 'Tersedia';

  @override
  String get uiHandleTaken => 'Nama pengguna itu sudah dipakai';

  @override
  String get uiHandleCheckFailed =>
      'Tidak dapat memeriksa ketersediaan. Coba lagi.';

  @override
  String get uiRestartApp => 'Mulai ulang aplikasi';

  @override
  String get uiZapUser => 'Pengguna Zap';

  @override
  String get uiSetupFilesReady => 'Pemilih file siap digunakan.';

  @override
  String get uiSetupNoSetupNeeded => 'Tidak perlu pengaturan';

  @override
  String get uiSetupCameraWeb =>
      'Browser Anda akan meminta akses kamera saat memindai.';

  @override
  String get uiSetupCameraReady => 'Sudah terlihat resmi!';

  @override
  String get uiSetupNearbyTitle => 'Berbagi di sekitar';

  @override
  String get uiSetupNearbyReady =>
      'Zap dapat menemukan ponsel di sekitar Anda.';

  @override
  String get uiSetupNotificationsReady => 'Peringatan transfer aktif!';

  @override
  String uiSetupTimeSeconds(String p0) {
    return '~ $p0 dtk';
  }

  @override
  String get uiChecklistAllActive => 'Semua aktif!';

  @override
  String get uiChecklistHalfway => 'Sudah lebih dari setengah jalan!';

  @override
  String get uiChecklistGreatStart => 'Awal yang bagus! Lanjutkan.';

  @override
  String get uiChecklistAlreadyDone => 'Sudah selesai';

  @override
  String get uiSaveFolderIos =>
      'Disimpan ke folder dokumen aplikasi (dikelola iOS)';

  @override
  String get uiSaveFolderAndroid =>
      'Disimpan ke Downloads/Zap (dikelola Android)';

  @override
  String get uiChooseDefaultReceiveFolder => 'Pilih folder penerimaan default';

  @override
  String get uiSaveFolderWeb => 'Unduhan disimpan oleh browser Anda.';

  @override
  String get uiAnalyticsTitle => 'Bantu kami meningkatkan produk';

  @override
  String get uiAnalyticsSubtitle => 'Bagikan data koneksi dan performa anonim';

  @override
  String get uiUpdatePreferenceSaveFailed =>
      'Tidak dapat menyimpan preferensi pembaruan. Coba lagi.';

  @override
  String get uiDiscoveryOn =>
      'Orang kini dapat menemukan Anda lewat nama pengguna';

  @override
  String get uiDiscoveryOff => 'Pencarian lewat nama pengguna dimatikan';

  @override
  String get uiVisibilityUpdated => 'Visibilitas diperbarui';

  @override
  String get uiFriendRequestsOn => 'Permintaan teman diaktifkan';

  @override
  String get uiFriendRequestsOff => 'Permintaan teman dimatikan';

  @override
  String get uiPresenceOnline => 'Anda terlihat online oleh teman';

  @override
  String get uiPresenceOffline => 'Anda kini terlihat offline';

  @override
  String get uiTurnOnNotifications => 'Aktifkan notifikasi';

  @override
  String get uiOpenSystemSettings => 'Buka pengaturan sistem';

  @override
  String get uiNoDevicesFound => 'Tidak ada perangkat ditemukan';

  @override
  String get uiFriendRequestSent => 'Permintaan terkirim';

  @override
  String get uiFriendRequestReceived => 'Permintaan diterima';

  @override
  String get uiNoPendingRequests => 'Tidak ada permintaan tertunda';

  @override
  String get uiNoPendingRequestsBody => 'Permintaan baru akan muncul di sini.';

  @override
  String get uiAddFirstFriend => 'Tambahkan teman pertama Anda';

  @override
  String get uiAddFirstFriendBody =>
      'Bagikan file lewat internet dengan orang yang Anda percaya.';

  @override
  String uiIncomingRequestFrom(String p0) {
    return 'Permintaan masuk • $p0';
  }

  @override
  String get uiRemoveSavedDeviceTitle => 'Hapus perangkat tersimpan?';

  @override
  String uiRemoveSavedDeviceBody(String p0, String p1) {
    return 'Hapus “$p0” dari daftar perangkat? Perangkat ini akan muncul lagi jika Anda membuka Zap di sana.\n\nTerakhir aktif: $p1';
  }

  @override
  String get uiSavedDeviceRemoved => 'Perangkat tersimpan dihapus';

  @override
  String get uiRemoveDeviceFailed =>
      'Tidak dapat menghapus perangkat. Coba lagi.';

  @override
  String uiSentToPeer(String p0) {
    return 'Dikirim ke $p0';
  }

  @override
  String uiReceivedFromPeer(String p0) {
    return 'Diterima dari $p0';
  }

  @override
  String get uiDismissPreview => 'Tutup pratinjau';

  @override
  String get uiCategoryMusicAudio => 'Musik & Audio';

  @override
  String get uiCategoryDocuments => 'Dokumen';

  @override
  String get uiCategoryArchives => 'Arsip';

  @override
  String get uiTransferWasCancelled => 'Transfer dibatalkan.';

  @override
  String get uiTransferFailedToComplete => 'Transfer gagal diselesaikan.';

  @override
  String get uiInvalidQrCode => 'Kode QR tidak valid';

  @override
  String get uiFileSendFailed => 'Gagal mengirim file';

  @override
  String get uiNoNotificationsYet => 'Belum ada notifikasi';

  @override
  String get uiNoNotificationsBody =>
      'Pembaruan transfer dan permintaan teman akan muncul di sini.';

  @override
  String uiAlertSettingOn(String p0) {
    return '$p0 aktif';
  }

  @override
  String uiAlertSettingOff(String p0) {
    return '$p0 nonaktif';
  }

  @override
  String get uiGreetingAnonymous => 'Halo';

  @override
  String uiGreetingNamed(String p0) {
    return 'Halo, $p0';
  }

  @override
  String get uiKeychainError =>
      'Zap tidak dapat mengakses Keychain yang aman. Instal build Mac terbaru dan izinkan akses Keychain macOS jika diminta.';

  @override
  String get uiDesktopUpdateTitle => 'Pembaruan aplikasi';

  @override
  String get uiDesktopUpdatePreference => 'Preferensi pembaruan';

  @override
  String get uiDesktopUpdateManual => 'Hanya pemeriksaan manual';

  @override
  String get uiDesktopUpdateNotify => 'Beri tahu saat memulai';

  @override
  String get uiDesktopUpdateAutomatic => 'Instal otomatis saat memulai';

  @override
  String get uiDesktopUpdateCheck => 'Periksa pembaruan';

  @override
  String get uiDesktopUpdateInstall => 'Instal dan mulai ulang';

  @override
  String get uiDesktopUpdateCancel => 'Batalkan pembaruan tertunda';

  @override
  String get uiDesktopUpdateDescription =>
      'Pemeriksaan diulang setiap 6 jam selama Zap berjalan. Pembaruan menunggu transfer aktif selesai.';

  @override
  String get uiDesktopUpdateManualDescription =>
      'Zap hanya memeriksa saat Anda memilih Periksa pembaruan. Instalasi menunggu transfer aktif selesai.';

  @override
  String get uiDesktopUpdateUnconfigured =>
      'Pembaruan tidak tersedia di build ini. Instal rilis resmi.';

  @override
  String get uiDesktopUpdateAvailableTitle => 'Pembaruan Zap tersedia';

  @override
  String uiDesktopUpdateAvailableBody(String p0) {
    return 'Zap $p0 siap. Buka Pengaturan → Pembaruan aplikasi untuk menginstal.';
  }

  @override
  String get uiDesktopUpdateIdle => 'Periksa saat Anda siap.';

  @override
  String get uiDesktopUpdateChecking => 'Memeriksa pembaruan…';

  @override
  String get uiDesktopUpdateCurrent => 'Anda memakai versi terbaru.';

  @override
  String uiDesktopUpdateVersionAvailable(String p0) {
    return 'Versi $p0 tersedia.';
  }

  @override
  String uiDesktopUpdateDownloading(String p0) {
    return 'Mengunduh pembaruan… $p0%';
  }

  @override
  String get uiDesktopUpdateWaiting =>
      'Pembaruan terunduh. Menunggu transfer selesai sebelum memulai ulang.';

  @override
  String get uiDesktopUpdateInstalling =>
      'Menginstal pembaruan. Zap akan dibuka lagi…';

  @override
  String get uiDesktopUpdateReadOnly =>
      'Pindahkan Zap ke folder Applications yang dapat ditulis, lalu coba perbarui lagi.';

  @override
  String get uiDesktopUpdateFailed =>
      'Pembaruan tidak dapat diselesaikan. Periksa koneksi Anda dan coba lagi.';

  @override
  String get uiChecklistGetStarted => 'Ayo kita siapkan!';

  @override
  String get uiThemeMatchDevice => 'Ikuti perangkat';

  @override
  String get uiThemeMatchDeviceHint =>
      'Terang atau gelap, mengikuti perangkat Anda';

  @override
  String get uiLanguageMatchDevice => 'Bahasa perangkat';

  @override
  String get uiRiskyFilesWarning =>
      'Beberapa file dapat menjalankan kode di perangkat Anda (misalnya .apk atau .exe). Terima hanya jika Anda memercayai pengirimnya.';

  @override
  String uiTransferFromSender(String p0) {
    return 'Dari $p0';
  }

  @override
  String uiAlwaysAcceptFrom(String p0) {
    return 'Selalu terima dari $p0';
  }

  @override
  String get uiSomeone => 'Seseorang';

  @override
  String get uiThisFriend => 'teman ini';

  @override
  String get uiDeclineFailed => 'Tidak dapat menolak permintaan';

  @override
  String get uiShareUsageDataTitle => 'Bagikan data penggunaan?';

  @override
  String get uiShareUsageDataBody =>
      'Laporan kerusakan anonim dan statistik penggunaan membantu kami memperbaiki bug. File Anda tidak pernah disertakan. Anda dapat mengubahnya kapan saja di Pengaturan.';

  @override
  String get uiNotNow => 'Nanti saja';

  @override
  String get uiAllow => 'Izinkan';

  @override
  String get uiOpenWithDefaultApp => 'Buka dengan aplikasi default';

  @override
  String get uiSendWithAnotherApp => 'Kirim dengan aplikasi lain';

  @override
  String get uiSendRequest => 'Kirim permintaan';

  @override
  String get uiResendMessageCopied =>
      'Pesan disalin. Tempel dan kirim ke pengirim.';

  @override
  String get uiCopyResendRequest => 'Salin permintaan kirim ulang';

  @override
  String uiResendRequestNamed(String p0, String p1) {
    return '$p0, \"$p1\" tidak selesai diterima di perangkat saya. Bisakah kamu mengirimnya lagi? Zap melanjutkan dari titik terakhir.';
  }

  @override
  String uiResendRequestUnnamed(String p0) {
    return '\"$p0\" tidak selesai diterima di perangkat saya. Bisakah kamu mengirimnya lagi? Zap melanjutkan dari titik terakhir.';
  }

  @override
  String uiAskNameToSendAgain(String p0) {
    return 'Minta $p0 mengirimnya lagi.';
  }

  @override
  String get uiConnectionDroppedBeforeFinish =>
      'Koneksi terputus sebelum file ini selesai.';

  @override
  String get uiStalled => 'Macet';

  @override
  String get uiCalculating => 'Menghitung…';

  @override
  String get uiBulkRemovedOne => '1 dihapus dari riwayat';

  @override
  String uiBulkRemovedOther(String p0) {
    return '$p0 dihapus dari riwayat';
  }

  @override
  String uiBulkRemovedFailed(String p0, String p1) {
    return '$p0 dihapus, $p1 gagal';
  }

  @override
  String get uiBulkSkippedOne =>
      '1 dilewati: file tidak lagi ada di perangkat ini';

  @override
  String uiBulkSkippedOther(String p0) {
    return '$p0 dilewati: file tidak lagi ada di perangkat ini';
  }

  @override
  String get uiSearchHistory => 'Cari riwayat';

  @override
  String get uiSharedStat => 'Dibagikan';

  @override
  String get uiFileKindImage => 'Gambar';

  @override
  String get uiFileKindVideo => 'Video';

  @override
  String get uiFileKindDocument => 'Dokumen';

  @override
  String get uiFileKindArchive => 'Arsip';

  @override
  String get uiFileKindFile => 'File';

  @override
  String get uiSelect => 'Pilih';

  @override
  String get uiReview => 'Tinjau';

  @override
  String get uiWaitingForYourDecision => 'Menunggu keputusan Anda';

  @override
  String get uiLocalConnectionUnavailableDetail =>
      'Koneksi lokal tidak tersedia. Pilih perangkat terdekat di Wi-Fi yang sama atau gunakan Internet.';

  @override
  String get uiCouldNotSignOut => 'Tidak dapat keluar. Coba lagi.';

  @override
  String get uiAddFriendCodeOnlyId =>
      'Kode ini hanya berisi ID. Minta mereka membagikan @handle-nya, lalu cari di sini.';

  @override
  String get uiAddFriendScanMismatch =>
      'Orang ini tidak cocok dengan kode yang dipindai. Tidak ada permintaan yang dikirim.';

  @override
  String uiAddPersonTitle(String p0) {
    return 'Tambahkan $p0?';
  }

  @override
  String get uiAddPersonBody =>
      'Zap akan mengirim permintaan pertemanan kepadanya. Pastikan ini orang yang benar.';

  @override
  String get uiFriendCodeScanHint =>
      'Ini kode teman. Gunakan Cari orang untuk menambahkan teman.';

  @override
  String get uiTorchOff => 'Matikan senter';

  @override
  String get uiTorchOn => 'Nyalakan senter';

  @override
  String get uiShareConnectionLink => 'Bagikan tautan koneksi';

  @override
  String get uiQrConnectLabel => 'Kode QR untuk terhubung dengan perangkat ini';

  @override
  String uiInternetLimitBanner(String p0) {
    return 'Lebih dari $p0: kirim lewat Wi-Fi atau perangkat terdekat, atau pengiriman lewat internet akan gagal.';
  }

  @override
  String uiStorageNoSpace(String p0) {
    return 'Ruang tidak cukup di $p0: pilih folder lain.';
  }

  @override
  String uiStorageCannotSave(String p0) {
    return 'Tidak dapat menyimpan ke $p0: pilih folder lain.';
  }

  @override
  String get uiYou => 'Anda';

  @override
  String get uiAdd => 'Tambah';

  @override
  String get uiYourEmail => 'email Anda';

  @override
  String get uiAboutLegalese => '© 2026 Penulis Zap';

  @override
  String get uiDeleteConfirmPhrase => 'HAPUS';

  @override
  String uiTypePhrase(String p0) {
    return 'Ketik $p0';
  }

  @override
  String uiDeleteAccountConfirmBody(String p0) {
    return 'Ini akan menghapus permanen akun, profil, dan metadata transfer Anda. Ketik $p0 untuk membuka tindakan terakhir.';
  }
}
