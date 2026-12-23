---
title: Desain Game
description: Ringkasan Game Design Document Si Ngacir. Konsep, keunikan, core loop, sistem paket, rating, dan desain level.
---

Halaman ini merangkum **Game Design Document (GDD)** Si Ngacir yang disusun Varmintz KW Studio (27 September 2026, revisi 21 November 2026).

## Ringkasan

| | |
| --- | --- |
| **Nama** | Si Ngacir — *"Trobos Ajalah"* |
| **Genre** | 2D Arcade / Casual |
| **Elemen** | Delivery, road crossing, obstacle avoidance, package management, time challenge, customer rating, level progression |
| **Pemain** | Single player |
| **Platform** | Web, Windows, Android |
| **Target pemain** | Pemain kasual yang menyukai permainan sederhana, cepat dipahami, dengan tantangan berbasis refleks dan pengambilan keputusan |
| **Inspirasi** | *Varmintz Deluxe* (GameHouse), game road-crossing dan obstacle avoidance era 2000-an, dipadukan dengan konsep game kurir |

## Keunikan

> Si Ngacir mengubah sistem nyawa menjadi **kondisi paket**. Pemain bukan hanya berusaha mencapai tujuan, tetapi harus memastikan barang yang dibawanya tetap dalam kondisi baik. Setiap level membawa jenis paket yang berbeda, dan karakteristik paket itu mengubah cara pemain bermain.

Capybara adalah *visual hook*; **paket sebagai resource utama** adalah inti gameplay-nya.

## Core gameplay loop

```text
Ambil Paket → Menyeberang → Hindari Kendaraan/Rintangan
     → Jaga Kondisi Paket → Sampai Tujuan → Dapat Rating
```

```text
MAIN MENU → TERIMA ORDER → AMBIL PAKET → PENGANTARAN
                                            │
                                     Tabrakan? ── tidak ──┐
                                            │ ya          │
                                     Paket rusak          │
                                            │             │
                                  Hancur? ── tidak ───────┤
                                            │ ya          │
                                  PENGIRIMAN GAGAL        ▼
                                                  SAMPAI TUJUAN
                                                        │
                                              RATING PELANGGAN
                                                        │
                                                 UPAH / HASIL
                                                        │
                                              HARI BERIKUTNYA
```

## Sistem paket & kerusakan

Paket menggantikan konsep health. Tabrakan tidak membunuh karakter; dampak utamanya adalah berkurangnya kondisi paket.

| Kerusakan | Kondisi paket | Status |
| --- | --- | --- |
| 0 | Paket aman | Good |
| 1 | Kerusakan kecil | Minor Damage |
| 2 | Kerusakan sedang | Damaged |
| 3 | Paket hancur | Failed Delivery |

Sumber kerusakan: menabrak kendaraan, masuk lubang, tercebur sungai, dan hazard lain di level. Nilai akhirnya disesuaikan lewat playtesting: gorengan tahan 4 kerusakan, Patung Kristal Jeruk hanya 2, dan kue ultah & akuarium cupang yang berat memperlambat langkah.

## Sistem rating

Setelah sampai, pemain tidak sekadar melihat tulisan *LEVEL COMPLETED*, tetapi menerima **Customer Rating** berdasarkan kondisi paket, waktu pengantaran, dan jumlah tabrakan, lengkap dengan komentar pelanggan yang lucu.

| Rating | Kondisi | Contoh komentar |
| --- | --- | --- |
| ★★★★★ | Utuh dan cepat | "Mukanya santai, tapi paketnya mulus tanpa lecet. Mantap!" |
| ★★★★ | Sedikit rusak | "Paket agak penyok, tapi masih aman." |
| ★★★ | Beberapa kerusakan | "Lain kali lebih hati-hati, Masbro." |
| ★★ | Cukup parah | "Paketnya agak hancur, tapi isinya masih bisa dipakai." |
| ★ | Hampir rusak total | "Ini paket atau hasil bongkar muatan kapal karam?!" |
| 💥 | Hancur | "Masbro... paket saya mana?" |

## Desain level

Kesulitan naik bertahap lewat rintangan **dan** sifat paket. Paket contoh di GDD diganti mengikuti naskah cerita Kedai Chill dari tim Writer Story; peran tiap level tetap.

| Level | Fokus di GDD | Paket contoh GDD | Paket di game |
| --- | --- | --- | --- |
| 1 | Introduction: gerak, menyeberang, tabrakan, antar | Bantal | Gorengan Hangat |
| 2 | Heavy Delivery: langkah lebih lambat | Galon Air | Kue Ultah & Akuarium Cupang |
| 3 | Fragile Delivery: paket mudah rusak | Telur | Es Krim (ETA paling ketat) |
| 4 | Traffic Challenge: lebih banyak dan cepat | Barang sensitif | Laptop VIP di tengah badai |
| 5 | Final Delivery: semua mekanik digabung | Paket final | Patung Kristal Jeruk |

## Monetisasi & ekonomi (GDD bagian 12)

Model *Free-to-Play* yang tidak mengganggu: semua item berbayar kosmetik murni, tanpa gacha, tanpa iklan paksa, dan cerita bisa ditamatkan tanpa membeli apa pun.

| Bagian GDD | Status di game |
| --- | --- |
| Ngacir Reward System: koin dan penghargaan dari performa | Koin dari jalan, antaran, dan Shift Malam; item hadiah dari pencapaian |
| Masbro Shop: item Free, Standard, Rare | Sudah ada ([Masbro Shop](/fitur/toko/)) |
| Cosmetic IAP item Legend | Bisa dicoba, belum dijual |
| Paket top-up koin | Belum ada |
| Iklan berhadiah opsional: *Second Chance* atau koin ganda | Belum ada |

## Audio & visual

- **Visual:** 2D casual arcade yang sederhana, berwarna, dan mudah dikenali. Pemain harus cepat membedakan Masbro, paket, kendaraan, rintangan, tujuan, dan status kerusakan.
- **Musik:** ringan dan playful, dengan tema khusus untuk momen sedih dan tegang di cutscene.
- **Efek suara:** langkah, ambil paket, kendaraan, tabrakan, paket rusak, sampai tujuan, bintang rating, dan hadiah. Suara paket rusak dan rating sengaja dibuat sedikit lebay untuk memperkuat humor.

## Dari GDD ke game

Beberapa ide GDD yang sudah diwujudkan dan dikembangkan lebih jauh:

| Ide di GDD | Di dalam game |
| --- | --- |
| Customization capybara bila scope memungkinkan | [Masbro Shop](/fitur/toko/) dengan 24 item di 5 slot (GDD bagian 12) |
| Side character selain Masbro | Bos Koko, Nana, Kuro, Pak Buldog, Pemilik Lahan, Pak Wali Kota, dan warga jalanan |
| Musuh dan hazard | Kuro dan kulit pisangnya, Pak Buldog, kucing jalanan, hujan, lubang, sungai |
| Pilihan Retry / Return to Menu | Ditambah **Lanjut dari Pos** (checkpoint) |
