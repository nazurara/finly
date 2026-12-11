# Finly

**Kenal & rawat cupangmu.**

**Coba langsung:** https://nazurara.github.io/finly/

Finly adalah aplikasi edukasi sekaligus peliharaan virtual untuk mengenal dan merawat ikan cupang (betta). Pengguna memilih cupang dari lapak pasar malam, memberinya nama, lalu merawatnya setiap hari. Cara merawatnya mengikuti perawatan cupang sungguhan: memberi makan secukupnya, mengganti air, menjaga suhu, dan mengobati penyakit.

## Fitur

- **Pembuka beranimasi**: layar muat dengan logo, gelembung, dan cahaya, lalu tiga halaman perkenalan.
- **Akun**: masuk dengan email, Google, atau sebagai tamu. Merawat cupang dan lampion harian butuh akun.
- **Lapak cupang**: 30 jenis cupang dengan foto asli, termasuk deretan jenis satu warna (solid). Setiap jenis punya sifat, tingkat perawatan, ciri khas, dan asal-usul.
- **Rak cupang**: cupang pertama tinggal di toples di atas meja. Ketuk wadahnya untuk mendekat, tahan lalu geser untuk memindah. Meja bisa di-upgrade sampai rak besar, dan setiap wadah bisa di-upgrade dari toples kecil sampai aquascape bermesin.
- **Rawat dari dekat**: beri makan (pelet jatuh dan cupang naik ke permukaan), ganti air, obati, ajak main dengan cermin, atau ketuk kacanya.
- **Penyakit & perawatan**: sirip busuk, white spot, kembung, stres, luka, dan lemas, lengkap dengan langkah penanganannya.
- **Panduan**: akuarium, air & suhu, pakan, jantan & betina, tanda cupang sakit, dan kenapa cupang tidak boleh dilepas ke alam.
- **Toko**: pakan, obat, peralatan, dekorasi, dan upgrade rak.
- **Main**: lima mini game (Pecah Gelembung, Tangkap Pelet, Tebak Sirip, Buru Jentik, Kontes Cupang) untuk mengumpulkan koin.
- **Lampion harian & misi**: hadiah koin untuk mampir setiap hari dan menyelesaikan misi harian.
- **Koleksi & kenangan**: catatan jenis cupang yang pernah dirawat serta kenangan cupang yang telah pergi.
- **Tampil pas di mana saja**: navbar bawah di HP, navigasi samping dan tata letak dua kolom di laptop.

## Tema

Tampilan bernuansa pasar malam: lampu bohlam, lampion merah, kantong plastik berisi cupang yang tergantung di bambu, dan palet merah tua dengan aksen emas.

## Dibuat dengan

Flutter & Dart, Firebase Authentication untuk login. Progres disimpan di perangkat dan bisa dicadangkan ke file.

## Rencana berikutnya

Sinkron progres ke cloud, papan peringkat, notifikasi pengingat, Sarang Busa, Arus Deras, dan Pencapaian.

## Menyambungkan Firebase

Login email & Google serta progres per akun memakai Firebase (Authentication + Cloud Firestore). Tanpa Firebase, aplikasi tetap jalan dalam mode tamu.

1. Buat project di [Firebase Console](https://console.firebase.google.com), lalu tambahkan aplikasi **Web**.
2. Salin nilai `firebaseConfig` ke `lib/firebase_options.dart` (atau jalankan `flutterfire configure`).
3. **Authentication › Sign-in method**: aktifkan Email/Password dan Google.
4. **Authentication › Settings › Authorized domains**: tambahkan `nazurara.github.io`.
5. **Firestore Database**: buat database, lalu salin isi `firestore.rules` ke tab **Rules** dan publish.

Progres setiap akun disimpan di dokumen `pemain/{uid}`, dan hanya pemilik akun yang bisa membaca atau mengubahnya.
