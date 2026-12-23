---
title: Riwayat Versi
description: Catatan perubahan Si Ngacir dari versi pertama yang bisa dimainkan sampai rilis terbaru.
---

Semua versi bisa diunduh di [itch.io](https://cyphera-game.itch.io/si-ngacir).

## v0.17.1 — 23 Desember 2026

- **Mode Endless terkunci** sampai Hari 5 selesai. Pemain yang sudah menamatkan Hari 5 tetap bisa masuk.
- **Versi web:** bila unduhan diam 20 detik saat loading, muncul tombol **Muat ulang**.
- Halaman [Lapor Bug](/bermain/lapor-bug/) dan formulir bug di GitHub.

## v0.17.0 — 29 November 2026

- **Masbro Shop** (GDD bagian 12): 5 slot kustomisasi (Kostum, Jeruk Kepala, Topi, Kacamata, Tas), tier **Free / Standard / Rare / Legend**, dan 12 item baru: Masbro Santai, Abang Bakso, Ojol, CEO Kedai Chill, Sultan Balai Kota, Jeruk Mini Segar, Jeruk Yuzu Jepang, Mahkota Kristal Jeruk, Topi Magang Ngacir, Helm Proyek Anti Galian, Tas Termal Anti Meleleh, dan Ransel Jet Kardus.
- **Coba sebelum beli:** ketuk item untuk mencobanya di pratinjau; koin baru terpakai saat menekan Beli.
- **Hadiah pencapaian:** selesaikan Hari 1, antar paket dengan kondisi 100%, atau tanpa tabrakan untuk membuka item Free. Hadiah tampil di kartu hasil.
- Item **Legend** bisa dicoba, dan akan dijual lewat pembelian dalam aplikasi di versi Play Store.
- **Update dari dalam game** (Android & Windows): saat online, menu utama memberi tahu versi baru. Update konten diunduh langsung dan aktif saat game dibuka lagi, tanpa pasang ulang. Pengaturan baru: **Pengaturan → Update**.
- Pemain lama tetap memiliki semua item; jeruk pindah ke slot Jeruk sendiri.

## v0.16.0 — 25 November 2026

- **Mode Endless (Shift Lembur):** jalan 2D yang terus menyambung ke atas. Ambil paket di kios, antar ke pelanggan, dapat skor, koin streak, dan tambahan waktu ETA tanpa jeda. Makin jauh makin padat: sungai dan rakit, Kuro dengan kulit pisang, Pak Buldog, dan hujan. Rekor (skor dan jumlah antaran terbaik) tersimpan permanen. Bisa dibuka dari Menu Utama dan layar Ending.
- **Suara Voice Artist:** 8 rekaman asli untuk pelanggan, pengirim, dan pejalan kaki menggantikan suara sementara.
- **Musik dan efek suara baru:** 5 lagu tema (menu, gameplay siang, gameplay malam, ending, endless) dengan loop mulus, serta 20 SFX baru/diperbarui (klakson per kendaraan, kucing, gonggongan, tercebur, terpeleset, kardus penyok, jingle cutscene). Suara tukang bakso: "Ting-ting! So.. bakso!".
- **Volume awal lebih lembut:** musik dan SFX bawaan diturunkan, dengan fade-in saat musik pertama kali menyala.
- **Tombol pause "II"** kini tampil juga di Web dan Desktop, jadi tidak perlu menekan Esc (yang keluar dari layar penuh).
- **Panduan ambil paket:** baris kios bersih dari rintangan, ada tulisan "AMBIL PAKET!", garis jalur, dan panah. Masbro tidak bisa ke finis sebelum mengambil paket (Bos Koko mengingatkan lewat radio).
- **APK Android bisa di-update tanpa uninstall** mulai versi ini (ditandatangani kunci permanen). Pemain yang memasang v0.15.0 atau sebelumnya perlu uninstall satu kali terakhir.

## v0.15.0 — 2 November 2026

- **Cerita baru: Kedai Chill.** Diadaptasi dari dokumen cerita tim Writer Story. Masbro kini pemilik Kedai Chill yang harus melunasi tunggakan sewa Rp350.000 dalam lima hari sebagai kurir jalan kaki masa percobaan di Ngacir Express. Malam setelah tiap hari berlangsung di Kedai Chill; ending lulus menjadikan kedainya tempat istirahat para kurir kota.
- **Tokoh dan potret baru:** Bos Koko (kakatua kepala kurir), Nana (bebek pelanggan VIP), Kuro "El Gato" (kurir rival CepatKilat Corp), Pak Buldog (satpam komplek), Pemilik Lahan, dan Pak Wali Kota.
- **Paket baru:** Gorengan Hangat, Kue Ultah & Akuarium Cupang, Es Krim, Laptop VIP, dan Patung Kristal Jeruk, dengan judul hari baru.
- **Nana, pelanggan tidak sabaran** (Hari 1 dan 4): potongan telat 2x, maks 3 bintang bila telat, tip bila sempurna.
- **Kuro dan kulit pisang** (mulai Hari 2): kadang membuang kulit pisang yang membuat Masbro tergelincir satu petak.
- **Pak Buldog** (Hari 3–5): menggonggong bila Masbro lewat dekat, membuat **mode panik** (langkah lebih cepat, tapi gampang tergelincir).
- **Earpiece Bos Koko:** teriakan di bawah bar atas saat paket hampir hancur atau waktu tipis.
- **Jeruk Kepala:** aksesori topi bawaan yang gratis dan langsung dipakai.
- Musik cutscene diganti nama: `music/sedih` dan `music/tegang` (plus `sfx/sting_tegang` dan gonggongan `sfx/bark`).
- Digabung dari PR #69: suara NPC saat Masbro mendekat, *ducking* musik, musik gameplay ceria, dan tombol **M** untuk membisukan suara.
- CI lebih ramping: build hanya untuk Pull Request dan tag rilis, perubahan dokumen tidak memicu build, dan run lama dibatalkan otomatis.

## v0.14.0 — 11 Oktober 2026

- **Rakit digambar ulang:** satu panel kayu per petak, dipisah ikatan tali, setinggi hampir satu petak. Panjang rakit langsung terbaca dan tepinya pas dengan area pijakan (penanda lingkaran dihapus).
- **Pijakan baru di sungai:** perahu kayu 2 dan 3 petak (beberapa warna), satu bangku per petak.
- **Kendaraan baru di jalan:** bajaj (1 petak), angkot (2 petak), dan bus kota (4 petak, merusak paket 2). Campuran kendaraan berbeda tiap hari.
- Model 3D ikut diperbarui: rakit per panel, perahu, bajaj, angkot, dan bus.

## v0.13.0 — 11 Oktober 2026

Perbaikan dari hasil playtest:

- **Cutscene di HP:** ketuk di mana saja (kotak teks, gambar) untuk lanjut; mode Auto lebih cepat.
- **Kontrol keyboard:** satu tekan = satu langkah; jalan terus hanya saat tombol ditahan, dengan tempo yang sama dengan HP.
- **Koin:** langsung masuk dompet saat dipungut, penghitung koin di bar atas sama dengan toko, tidak hilang walau paket hancur.
- **Sungai:** garis pemisah dan warna selang-seling antar lane, pendaratan di ujung rakit lebih toleran.
- **Main Lagi** setiap hari setelah lulus, untuk terus mengumpulkan koin.
- **Suara di versi web** kembali berbunyi.

## v0.12.0 — 9 Oktober 2026

- Tampilan 3D (beta) kini juga tersedia di browser.

## v0.11.0 — 9 Oktober 2026

- **Tampilan 3D (beta)** untuk Windows dan Android: jalanan, kendaraan, dan Masbro dalam 3D dengan kamera menyerong, aturan main tetap sama.

## v0.10.1 — 9 Oktober 2026

- Perbaikan: helm tidak pecah bila Masbro tertabrak sebelum mengambil paket.
- Map lebih panjang.

## v0.10.0 — 9 Oktober 2026

- **Ambil paket dulu:** Masbro berangkat tanpa paket, mengambilnya di kios pengirim di tengah rute, lalu mengantarnya.
- Map lebih panjang dengan Pos lebih sering.

## v0.9.0 — 9 Oktober 2026

- **Gaya ala poster:** shading gradasi, cahaya matahari, bayangan awan, tiang listrik, papan LEVEL NEXT, lampu kendaraan saat hujan, Masbro dengan ransel dan kacamata piksel.
- **Efek benturan ala komik:** BRAK!, BYUR!, GEDEBUK!, TENG!, KRAK!

## v0.8.2 — 9 Oktober 2026

- **Album Cerita**, ringkasan **Sebelumnya…** saat Lanjutkan, dan mode **Auto** di cutscene.

## v0.8.1 — 9 Oktober 2026

- Perbaikan: cutscene kosong di build export.
- Musik khusus cutscene: tema sedih untuk Nana dan tema tegang untuk Bang Kilat.

## v0.8.0 — 9 Oktober 2026

- Cutscene dialog dengan potret tokoh dan malam di rumah bersama Nana.
- Aksesibilitas: ukuran teks, filter buta warna, kurangi efek gerak.
- Layar loading bertema, pause otomatis, getar HP.

## v0.7.0 — 8 Oktober 2026

- Bahasa Inggris dan pilihan bahasa.
- Lokasi berbeda di setiap hari: perumahan, pasar, sekolah, pusat kota, kawasan bisnis.

## v0.6.0 — 8 Oktober 2026

- Layar responsif untuk HP potret, lanskap, dan layar lebar; kontrol swipe; menu baru.

## v0.5.0 / v0.5.1 — 8 Oktober 2026

- Pelanggan menunggu dan bereaksi di depan rumah.
- Warga jalanan: pengemudi, pejalan kaki, pedagang bakso, Bang Kilat.
- **Toko Masbro** dan aksesori.
- Tips tutorial kontekstual.

## v0.4.0 — 8 Oktober 2026

- **Map prosedural** panjang dengan kamera scroll.
- Rintangan statis, koin, dan power-up.
- Sungai dan rakit.
- Pos (checkpoint).

## v0.3.0 — 8 Oktober 2026

- Tampilan flat kawaii untuk karakter, dunia, menu, HUD, dan ilustrasi cutscene.
- Animasi lompat, partikel, dan transisi layar.

## v0.2.0 — 8 Oktober 2026

- Versi pertama yang bisa dimainkan: Hari 1–5, tabungan, dan ending.
- Kucing jalanan, hujan, dan Pak Ojan.
- Cutscene cerita, musik dan efek suara, simpan otomatis.
- Kontrol sentuh, export Web dan Windows.
