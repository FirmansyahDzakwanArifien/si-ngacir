class_name Cosmetics
extends RefCounted
## Katalog Masbro Shop (GDD bagian 12) dan cara memasang item di sprite Masbro.
## Sprite item: assets/sprites/acc_<id>, frame 96 x 96 sejajar sprite Masbro menghadap kanan.
## Semua item kosmetik murni: tidak mengubah kecepatan, ketahanan paket, atau ETA.

## Nilai lama (HAT, GLASSES, BAG) dipertahankan supaya profil tersimpan tetap terbaca.
enum Slot { HAT, GLASSES, BAG, OUTFIT, ORANGE }
## Free: bawaan atau hadiah pencapaian. Standard/Rare: koin. Legend: eksklusif (Cosmetic IAP).
enum Tier { FREE, STANDARD, RARE, LEGEND }

## Urutan tab di toko.
const SLOT_ORDER := [Slot.OUTFIT, Slot.ORANGE, Slot.HAT, Slot.GLASSES, Slot.BAG]
const SLOT_NAMES := {
	Slot.OUTFIT: "Kostum",
	Slot.ORANGE: "Jeruk",
	Slot.HAT: "Topi",
	Slot.GLASSES: "Kacamata",
	Slot.BAG: "Tas",
}
const TIER_NAMES := {Tier.FREE: "Free", Tier.STANDARD: "Standard", Tier.RARE: "Rare", Tier.LEGEND: "Legend"}
const TIER_COLORS := {
	Tier.FREE: Color("2ec4b6"),
	Tier.STANDARD: Color("4d96ff"),
	Tier.RARE: Color("9b5de5"),
	Tier.LEGEND: Color("f4a261"),
}
## Bagian sprite yang dipakai sebagai ikon di toko (koordinat 96 x 96).
const ICON_REGIONS := {
	Slot.HAT: Rect2(40, 0, 58, 40),
	Slot.GLASSES: Rect2(52, 28, 34, 24),
	Slot.BAG: Rect2(2, 20, 70, 66),
	Slot.OUTFIT: Rect2(10, 4, 88, 82),
	Slot.ORANGE: Rect2(54, -2, 32, 24),
}
## Urutan gambar dari belakang ke depan. Jeruk di paling atas (duduk di atas topi).
const DRAW_ORDER := [Slot.OUTFIT, Slot.BAG, Slot.GLASSES, Slot.HAT, Slot.ORANGE]
## Naik-turun tubuh Masbro per frame animasi (piksel 2x), supaya item ikut bergerak.
const BOB := {
	&"idle": [0, 0, 1, 1, 1, 0, 0, 0],
	&"walk": [0, -3, 0, -3],
	&"hit": [2, 1],
}

## Pencapaian yang membuka item Free (lihat GameState.grant_rewards).
const UNLOCK_TEXT := {
	&"starter": "Bawaan awal",
	&"day1": "Selesaikan Hari 1",
	&"perfect": "Antar paket dengan kondisi 100%",
	&"no_hit": "Antar paket tanpa tabrakan",
}

## Kolom opsional:
## - "unlock": id pencapaian untuk item Free.
## - "hides": slot lain yang tertutup item ini saat dipakai (tidak dilepas, hanya disembunyikan).
## - "lift": jeruk kepala dinaikkan (piksel 96) supaya duduk di atas topi/helm ini.
const ITEMS := [
	# --- Set Kostum ---
	{"id": &"outfit_santai", "slot": Slot.OUTFIT, "tier": Tier.FREE, "price": 0, "unlock": &"starter",
		"name": "Masbro Santai",
		"desc": "Kaos kasual pemilik Kedai Chill, lengkap dengan tas selempang kurir percobaan."},
	{"id": &"outfit_bakso", "slot": Slot.OUTFIT, "tier": Tier.RARE, "price": 80,
		"name": "Masbro Abang Bakso",
		"desc": "Kaos putih, celemek biru, dan handuk kecil di leher. Ting-ting!"},
	{"id": &"outfit_ojol", "slot": Slot.OUTFIT, "tier": Tier.RARE, "price": 100, "hides": [Slot.HAT], "lift": -4,
		"name": "Masbro Ojol",
		"desc": "Jaket hijau-hitam dan helm berstiker \"Bintang 5 ya Kak\"."},
	{"id": &"outfit_ceo", "slot": Slot.OUTFIT, "tier": Tier.LEGEND, "price": 0, "hides": [Slot.GLASSES, Slot.BAG],
		"name": "Masbro CEO Kedai Chill",
		"desc": "Setelan jas berdasi merah ala Bos Koko, kacamata bingkai emas, dan koper kulit."},
	{"id": &"outfit_sultan", "slot": Slot.OUTFIT, "tier": Tier.LEGEND, "price": 0,
		"name": "Masbro Sultan Balai Kota",
		"desc": "Kemeja batik emas-cokelat dengan selempang kehormatan ala Pak Wali Kota."},
	# --- Jeruk Kepala ---
	{"id": &"jeruk", "slot": Slot.ORANGE, "tier": Tier.FREE, "price": 0, "unlock": &"starter",
		"name": "Jeruk Kepala", "desc": "Jeruk segar khas Masbro. Tenang, nggak bakal jatuh."},
	{"id": &"jeruk_mini", "slot": Slot.ORANGE, "tier": Tier.FREE, "price": 0, "unlock": &"perfect",
		"name": "Jeruk Mini Segar", "desc": "Jeruk lokal mungil dengan dua helai daun dan kilau ringan."},
	{"id": &"jeruk_yuzu", "slot": Slot.ORANGE, "tier": Tier.RARE, "price": 70,
		"name": "Jeruk Yuzu Jepang", "desc": "Yuzu kuning cerah beraroma segar dengan kilau tipis."},
	{"id": &"jeruk_kristal", "slot": Slot.ORANGE, "tier": Tier.LEGEND, "price": 0,
		"name": "Mahkota Kristal Jeruk", "desc": "Miniatur Patung Kristal Jeruk berkilau dengan percikan emas."},
	# --- Topi ---
	{"id": &"topi_magang", "slot": Slot.HAT, "tier": Tier.FREE, "price": 0, "unlock": &"day1", "lift": -3,
		"name": "Topi Magang Ngacir",
		"desc": "Topi kanvas kurir Ngacir Express, bordiran \"Trobos Ajalah\"."},
	{"id": &"caping", "slot": Slot.HAT, "tier": Tier.STANDARD, "price": 15, "lift": -10,
		"name": "Caping", "desc": "Caping anyaman, adem di bawah terik matahari."},
	{"id": &"beanie", "slot": Slot.HAT, "tier": Tier.STANDARD, "price": 20, "lift": -10,
		"name": "Beanie", "desc": "Kupluk rajut hangat untuk shift malam."},
	{"id": &"koki", "slot": Slot.HAT, "tier": Tier.STANDARD, "price": 25, "lift": -12,
		"name": "Topi Koki", "desc": "Topi koki dapur Kedai Chill."},
	{"id": &"helm_proyek", "slot": Slot.HAT, "tier": Tier.STANDARD, "price": 35, "lift": -5,
		"name": "Helm Proyek Anti Galian",
		"desc": "Helm kuning dengan lampu senter kecil, terinspirasi galian jalan."},
	{"id": &"mahkota", "slot": Slot.HAT, "tier": Tier.RARE, "price": 60, "lift": -7,
		"name": "Mahkota", "desc": "Mahkota emas untuk kurir paling sultan."},
	# --- Kacamata ---
	{"id": &"kacamata_piksel", "slot": Slot.GLASSES, "tier": Tier.FREE, "price": 0, "unlock": &"no_hit",
		"name": "Kacamata Pixel Thug Life",
		"desc": "Kacamata hitam kotak-kotak 8-bit ala poster utama game."},
	{"id": &"kacamata_bulat", "slot": Slot.GLASSES, "tier": Tier.STANDARD, "price": 10,
		"name": "Kacamata Bulat", "desc": "Kacamata bulat, kelihatan pintar."},
	{"id": &"kacamata_hitam", "slot": Slot.GLASSES, "tier": Tier.STANDARD, "price": 15,
		"name": "Kacamata Hitam Rival",
		"desc": "Kacamata sporty gelap ala Kuro, kurir rival dari CepatKilat."},
	{"id": &"kacamata_bintang", "slot": Slot.GLASSES, "tier": Tier.STANDARD, "price": 30,
		"name": "Kacamata Bintang", "desc": "Kacamata bintang untuk kurir bintang lima."},
	# --- Tas Kurir ---
	{"id": &"tas_pink", "slot": Slot.BAG, "tier": Tier.STANDARD, "price": 10,
		"name": "Tas Pink", "desc": "Tas pinggang pink dengan kancing kuning."},
	{"id": &"tas_oranye", "slot": Slot.BAG, "tier": Tier.STANDARD, "price": 10,
		"name": "Tas Oranye", "desc": "Tas pinggang oranye, senada dengan jeruk."},
	{"id": &"tas_kucing", "slot": Slot.BAG, "tier": Tier.STANDARD, "price": 35,
		"name": "Tas Kucing", "desc": "Tas berbentuk kepala kucing jalanan."},
	{"id": &"tas_termal", "slot": Slot.BAG, "tier": Tier.STANDARD, "price": 40,
		"name": "Tas Termal Anti Meleleh",
		"desc": "Ransel kotak berinsulasi biru-perak dengan stiker es batu."},
	{"id": &"ransel_jet", "slot": Slot.BAG, "tier": Tier.LEGEND, "price": 0,
		"name": "Ransel Jet Kardus",
		"desc": "Kardus paket modifikasi dengan dua botol soda sebagai roket hiasan."},
]


static func item(id: StringName) -> Dictionary:
	for entry: Dictionary in ITEMS:
		if entry["id"] == id:
			return entry
	return {}


static func items_for(slot: Slot) -> Array:
	return ITEMS.filter(func(entry: Dictionary) -> bool: return entry["slot"] == slot)


## Item Legend dijual dengan uang asli (Cosmetic IAP) dan belum bisa dibeli di build ini.
static func is_exclusive(id: StringName) -> bool:
	return item(id).get("tier", Tier.FREE) == Tier.LEGEND


## Item Free yang terbuka lewat pencapaian (bukan bawaan awal).
static func is_reward(id: StringName) -> bool:
	return item(id).get("unlock", &"starter") != &"starter"


static func unlock_text(id: StringName) -> String:
	return UNLOCK_TEXT.get(item(id).get("unlock", &""), "")


## Item yang membuka dari pencapaian tertentu.
static func rewards_for(achievement: StringName) -> Array[StringName]:
	var ids: Array[StringName] = []
	for entry: Dictionary in ITEMS:
		if entry.get("unlock", &"") == achievement:
			ids.append(entry["id"])
	return ids


## Ikon kecil item untuk tombol toko.
static func icon(id: StringName) -> Texture2D:
	var entry := item(id)
	var sheet := SpriteLibrary.hires("acc_%s" % id, 2.0)
	if entry.is_empty() or sheet == null:
		return null
	var atlas := AtlasTexture.new()
	atlas.atlas = sheet
	var region: Rect2 = ICON_REGIONS[entry["slot"]]
	var scale := sheet.get_width() / 96.0
	# Region di luar gambar (jeruk) dipotong ke tepi atas.
	var top := maxf(region.position.y, 0.0)
	atlas.region = Rect2(Vector2(region.position.x, top) * scale, Vector2(region.size.x, region.end.y - top) * scale)
	return atlas


## Item per slot yang benar-benar tampil: slot yang ditutupi item lain disembunyikan.
static func visible_by_slot(ids: Array) -> Dictionary:
	var by_slot := {}
	for id: StringName in ids:
		var entry := item(id)
		if not entry.is_empty():
			by_slot[entry["slot"]] = id
	for id: StringName in by_slot.values():
		for hidden: int in item(id).get("hides", []):
			by_slot.erase(hidden)
	return by_slot


## Seberapa tinggi jeruk dinaikkan (piksel 96) mengikuti topi atau kostum yang menutup kepala.
static func orange_lift(by_slot: Dictionary) -> float:
	var lift := 0.0
	for slot in [Slot.HAT, Slot.OUTFIT]:
		if by_slot.has(slot):
			lift = minf(lift, item(by_slot[slot]).get("lift", 0.0))
	return lift


## Pasang item di atas sprite Masbro. Mengembalikan node penampung item.
static func dress(parent: Node2D, ids: Array, flip := false) -> Node2D:
	var holder := Node2D.new()
	parent.add_child(holder)
	var by_slot := visible_by_slot(ids)
	for slot in DRAW_ORDER:
		if not by_slot.has(slot):
			continue
		var sprite := SpriteLibrary.sprite("acc_%s" % by_slot[slot])
		if sprite:
			sprite.flip_h = flip
			if slot == Slot.ORANGE:
				# offset dalam piksel tekstur; tekstur SVG = 96 piksel per frame.
				sprite.offset.y = orange_lift(by_slot) * sprite.texture.get_height() / 96.0
			holder.add_child(sprite)
	return holder


## Ikuti naik-turun tubuh Masbro (density 2 untuk SVG bawaan).
static func sync_bob(holder: Node2D, body: AnimatedSprite2D) -> void:
	var offsets: Array = BOB.get(body.animation, [0])
	var density := 1.0 / maxf(body.scale.y, 0.001)
	holder.position.y = offsets[body.frame % offsets.size()] / density


static func set_flip(holder: Node2D, flip: bool) -> void:
	for sprite in holder.get_children():
		(sprite as Sprite2D).flip_h = flip
