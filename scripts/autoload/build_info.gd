extends RefCounted
## Identitas build untuk update konten (lihat scripts/autoload/updater.gd).
## Nilai di bawah diisi CI saat build rilis (.github/godot/stamp_build.py). Kosong = build lokal
## atau editor: pengecekan dan pemasangan update dimatikan.

## Sidik "mesin" aplikasi: versi Godot, pengaturan proyek & export, daftar class_name, dan kode
## updater. Paket konten (.pck) hanya boleh dipasang di aplikasi dengan COMPAT yang sama; selain itu
## pemain diminta memasang aplikasi versi baru.
const COMPAT := ""
