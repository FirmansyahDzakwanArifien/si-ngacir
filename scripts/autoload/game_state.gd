extends Node
## Status satu run masa percobaan: hari aktif dan upah yang sudah terkumpul.

## Apa yang terjadi kalau tabungan belum cukup setelah Hari 5.
enum ShortfallRule {
	## Pemain boleh mengulang hari mana pun untuk memperbaiki upah.
	REPLAY_DAYS,
	## Masa percobaan langsung berakhir dengan ending gagal.
	BAD_ENDING,
}

const DAYS: Array[String] = [
	"res://resources/days/day_01.tres",
	"res://resources/days/day_02.tres",
	"res://resources/days/day_03.tres",
	"res://resources/days/day_04.tres",
	"res://resources/days/day_05.tres",
]
## Tunggakan sewa Kedai Chill yang harus lunas setelah masa percobaan (docs/STORY.md).
## Upah maksimal 5 hari = Rp530.000 (upah dasar + bonus tepat waktu + tip, tanpa koin).
const RENT_DUE := 350000
## Tabungan kurang setelah Hari 5: Pemilik Lahan masih memberi waktu, jadi hari boleh diulang.
const SHORTFALL_RULE := ShortfallRule.REPLAY_DAYS
const LEVEL_SCENE := "res://scenes/game/level.tscn"
const ENDLESS_SCENE := "res://scenes/game/endless_level.tscn"
const ENDING_SCENE := "res://scenes/ending.tscn"
const MENU_SCENE := "res://scenes/main.tscn"
const CUTSCENE_SCENE := "res://scenes/cutscene.tscn"
const OPENING_STORY := "res://resources/story/opening.tres"
const ENDING_SUCCESS_STORY := "res://resources/story/ending_success.tres"
const ENDING_BAD_STORY := "res://resources/story/ending_bad.tres"
const SAVE_PATH := "user://save.cfg"
## Dompet koin dan koleksi aksesori; tidak terhapus oleh "Mulai Baru".
const PROFILE_PATH := "user://profile.cfg"
const SHOP_SCENE := "res://scenes/shop.tscn"
## Item bawaan (GDD: Masbro Santai + jeruk standar). Dimiliki dan dipakai sejak awal (bisa dilepas).
## Kacamata piksel dulu bawaan; profil lama tetap memilikinya, pemain baru membukanya lewat pencapaian.
const STARTER_ITEMS: Array[StringName] = [&"jeruk", &"outfit_santai"]
const ALBUM_SCENE := "res://scenes/album.tscn"
## Ringkasan "Sebelumnya…" saat melanjutkan, per hari: [teks, gambar].
const RECAPS := [
	["Sebelumnya… Pemilik Lahan menagih tunggakan sewa Kedai Chill sebesar {target}. Masbro mendaftar jadi kurir masa percobaan di Ngacir Express.", "sp3"],
	["Sebelumnya… Gorengan Nana sudah terantar. Kuro, kurir rival dari CepatKilat, mulai mengincar rute Masbro.", "depot"],
	["Sebelumnya… Jalan utama ditutup galian pipa. Hari ini Masbro harus lewat Gang Tiga, wilayah Pak Buldog.", "gang"],
	["Sebelumnya… Es krim Pak Budi sudah lewat. Hari ini badai turun, dan Nana menunggu laptop VIP-nya.", "rain"],
	["Sebelumnya… Tinggal satu hari. Patung Kristal Jeruk Pak Wali Kota menentukan lolos atau tidaknya masa percobaan.", "kristal"],
]

const INPUT_KEYS := {
	&"move_up": [KEY_W, KEY_UP],
	&"move_down": [KEY_S, KEY_DOWN],
	&"move_left": [KEY_A, KEY_LEFT],
	&"move_right": [KEY_D, KEY_RIGHT],
	&"pause": [KEY_ESCAPE, KEY_P],
	# Bisukan / nyalakan semua suara (ditangani AudioManager).
	&"mute": [KEY_M],
}

var current_day_index := 0
## true saat pemain mengulang satu hari dari layar rekap; selesai hari kembali ke rekap.
var is_replay := false
## Upah terbaik per hari (key: nomor hari). Hari yang gagal tercatat Rp0.
var wages := {}
## true setelah Hari 5 selesai; "Lanjutkan" langsung membuka layar rekap.
var probation_done := false
## Mode Endless terbuka setelah Hari 5 pernah diselesaikan (tidak terkunci lagi oleh Mulai Baru).
var endless_unlocked := false
## Koin di dompet (dibelanjakan di toko).
var wallet := 0
## Id aksesori yang sudah dibeli.
var owned: Array[StringName] = []
## Aksesori yang dipakai, key: Cosmetics.Slot.
var equipped := {}
## Tips tutorial yang sudah pernah tampil, dan apakah tips ditampilkan.
var seen_tips: Array[StringName] = []
var tips_enabled := true
## Cutscene yang pernah diputar (path resource), untuk Album Cerita.
var seen_stories: Array[String] = []
## Cutscene maju sendiri setelah teks selesai.
var story_auto := false
## Aksesori bawaan yang sudah pernah diberikan (supaya pemain tetap bisa melepasnya).
var starters_given: Array[StringName] = []
## Cutscene yang akan diputar dan scene tujuan setelahnya (lihat play_story).
var pending_story: StoryData
var pending_scene := ""
## Kondisi paket pada pengiriman terakhir cukup baik (memilih cutscene malam).
var last_day_good := true

## Status Mode Endless (Shift Lembur): order beruntun tanpa batas.
var is_endless := false
var endless_order := 1
var endless_score := 0
var endless_delivered := 0
var endless_coins := 0
var endless_last_package := &""
var endless_last_city := &""
var endless_new_record := false
## Rekor permanen Mode Endless (disimpan di profil, tidak terhapus oleh Mulai Baru).
var endless_best_score := 0
var endless_best_orders := 0


func _ready() -> void:
	_setup_input()
	UiTheme.apply(get_tree().root)
	load_game()
	load_profile()
	# Pemain yang sudah menamatkan Hari 5 sebelum ada kunci tetap bisa masuk Endless.
	if probation_done:
		unlock_endless()
	_give_starter()


func reset_run() -> void:
	current_day_index = 0
	is_replay = false
	is_endless = false
	probation_done = false
	wages.clear()


func current_day() -> DayData:
	if is_endless:
		var order := EndlessGenerator.generate(endless_order, endless_last_package, endless_last_city)
		if order.package:
			endless_last_package = order.package.id
		if order.city:
			endless_last_city = StringName(order.city.display_name)
		return order
	return load(DAYS[current_day_index]) as DayData


## Mulai sesi Mode Endless dari Order #1 (jalanan terus menyambung ke atas).
func start_endless() -> void:
	is_endless = true
	is_replay = false
	endless_order = 1
	endless_score = 0
	endless_delivered = 0
	endless_coins = 0
	endless_last_package = &""
	endless_last_city = &""
	endless_new_record = false
	Transition.change_scene(ENDLESS_SCENE)


## Lanjut ke order Endless berikutnya dengan streak tetap berjalan.
func next_endless_order() -> void:
	endless_order += 1
	Transition.change_scene(LEVEL_SCENE)


## Catat satu pengiriman Endless yang selesai; mengembalikan true bila mencetak rekor baru.
func record_endless_delivery(points: int, order_coins: int, streak_coins: int) -> bool:
	endless_delivered += 1
	endless_score += points
	endless_coins += order_coins + streak_coins
	if streak_coins > 0:
		add_coins(streak_coins, false)
	var broke := false
	if endless_score > endless_best_score:
		endless_best_score = endless_score
		broke = true
	if endless_delivered > endless_best_orders:
		endless_best_orders = endless_delivered
		broke = true
	if broke:
		endless_new_record = true
	save_profile()
	return broke


## Catat koin yang sempat diambil sebelum kalah di Endless, lalu simpan profil.
func finish_endless_run(order_coins: int) -> void:
	endless_coins += order_coins
	save_profile()


func exit_endless() -> void:
	is_endless = false


func has_next_day() -> bool:
	return current_day_index + 1 < DAYS.size()


func advance_day() -> bool:
	if is_replay or not has_next_day():
		return false
	current_day_index += 1
	save_game()
	return true


func finish_probation() -> void:
	if is_replay:
		return
	probation_done = true
	save_game()
	unlock_endless()


func unlock_endless() -> void:
	if endless_unlocked:
		return
	endless_unlocked = true
	save_profile()


func replay_day(index: int) -> void:
	current_day_index = index
	is_replay = true
	Transition.change_scene(LEVEL_SCENE)


func record_delivery(day: DayData, wage: int) -> void:
	wages[day.day] = maxi(wage, wages.get(day.day, 0))
	save_game()


func total_savings() -> int:
	var total := 0
	for wage: int in wages.values():
		total += wage
	return total


func savings_enough() -> bool:
	return total_savings() >= RENT_DUE


## Build ini punya modul 3D (web, Windows, Android). Build tanpa 3D menyembunyikan opsi Tampilan 3D.
func supports_3d() -> bool:
	return ClassDB.class_exists(&"MeshInstance3D")


## Putar cutscene lalu pindah ke next_scene. Tanpa cerita, langsung pindah.
func play_story(story: StoryData, next_scene: String) -> void:
	mark_story_seen(story)
	if story == null or story.pages.is_empty():
		Transition.change_scene(next_scene)
		return
	pending_story = story
	pending_scene = next_scene
	Transition.change_scene(CUTSCENE_SCENE)


## Putar beberapa cutscene berurutan (misalnya malam lalu pagi hari berikutnya).
func play_stories(stories: Array, next_scene: String) -> void:
	for story: StoryData in stories:
		mark_story_seen(story)
	play_story(StoryData.combine(stories), next_scene)


func mark_story_seen(story: StoryData) -> void:
	if story == null or story.resource_path == "" or story.resource_path in seen_stories:
		return
	seen_stories.append(story.resource_path)
	save_profile()


func is_story_seen(path: String) -> bool:
	return path in seen_stories


func set_story_auto(value: bool) -> void:
	story_auto = value
	save_profile()


## Ringkasan singkat untuk pemain yang melanjutkan progres: kejadian sebelumnya dan tabungan.
func recap_story() -> StoryData:
	var recap := StoryData.new()
	var entry: Array = RECAPS[clampi(current_day_index, 0, RECAPS.size() - 1)]
	recap.pages.append(tr(entry[0]))
	recap.images.append(entry[1])
	recap.speakers.append("")
	if total_savings() > 0:
		recap.pages.append(tr("Tabungan sewa Kedai Chill: {saved} dari {target}. Sudah cukup, tinggal lolos masa percobaan!")
				if savings_enough() else tr("Tabungan sewa Kedai Chill: {saved} dari {target}. Kurang {left} lagi."))
		recap.images.append("kedai_night")
		recap.speakers.append("")
	recap.pages.append(tr("Hari %d. Trobos Ajalah!") % (current_day_index + 1))
	recap.images.append("road")
	recap.speakers.append("masbro:mantap")
	return recap


## Teks cutscene yang sudah diterjemahkan, dengan token tabungan diganti angka.
func story_text(text: String) -> String:
	return tr(text).format({
		"saved": rupiah(total_savings()),
		"target": rupiah(RENT_DUE),
		"left": rupiah(maxi(0, RENT_DUE - total_savings())),
	})


## Cutscene penutup sesuai hasil masa percobaan (null bila pemain masih boleh mengulang hari).
func ending_story() -> StoryData:
	if savings_enough():
		return load(ENDING_SUCCESS_STORY)
	if SHORTFALL_RULE == ShortfallRule.BAD_ENDING:
		return load(ENDING_BAD_STORY)
	return null


## Koin langsung masuk dompet. save = false saat masih di jalan (disimpan saat hari selesai,
## gagal, atau ditinggalkan) supaya tidak menulis file setiap koin.
func add_coins(amount: int, save := true) -> void:
	wallet += amount
	if save:
		save_profile()


## Beli item dengan koin bila cukup. Mengembalikan true bila berhasil (atau sudah punya).
## Item Free (hadiah pencapaian) dan Legend (eksklusif) tidak bisa dibeli dengan koin.
func buy(id: StringName) -> bool:
	if id in owned:
		return true
	var entry := Cosmetics.item(id)
	if entry.is_empty() or entry["tier"] == Cosmetics.Tier.FREE or entry["tier"] == Cosmetics.Tier.LEGEND:
		return false
	if wallet < entry["price"]:
		return false
	wallet -= entry["price"]
	owned.append(id)
	save_profile()
	return true


## Pakai item milik sendiri; memakai lagi yang sedang dipakai akan melepasnya.
## Bila slotnya sedang tertutup kostum (misalnya helm Ojol menutupi topi), kostum itu dilepas
## supaya item baru terlihat. Mengembalikan id kostum yang dilepas, atau &"".
func toggle_equip(id: StringName) -> StringName:
	var entry := Cosmetics.item(id)
	if entry.is_empty() or not id in owned:
		return &""
	var slot: int = entry["slot"]
	var removed := &""
	if equipped.get(slot) == id:
		equipped.erase(slot)
	else:
		equipped[slot] = id
		for other_slot: int in equipped.keys():
			var other: StringName = equipped[other_slot]
			if other_slot != slot and slot in Cosmetics.item(other).get("hides", []):
				equipped.erase(other_slot)
				removed = other
	save_profile()
	return removed


## Buka item hadiah dari hasil satu pengiriman Story Mode. Mengembalikan id item yang baru terbuka.
func grant_rewards(day_number: int, damage: int, collisions: int, checkpoint_uses: int) -> Array[StringName]:
	var achieved: Array[StringName] = []
	if day_number == 1:
		achieved.append(&"day1")
	if damage == 0 and checkpoint_uses == 0:
		achieved.append(&"perfect")
	if collisions == 0:
		achieved.append(&"no_hit")
	var unlocked: Array[StringName] = []
	for achievement in achieved:
		for id in Cosmetics.rewards_for(achievement):
			if not id in owned:
				owned.append(id)
				unlocked.append(id)
	if not unlocked.is_empty():
		save_profile()
	return unlocked


func equipped_ids() -> Array:
	return equipped.values()


func mark_tip_seen(id: StringName) -> void:
	if not id in seen_tips:
		seen_tips.append(id)
		save_profile()


## Hidupkan/matikan tips. Menghidupkan kembali akan menampilkan ulang semua tips.
func set_tips_enabled(value: bool) -> void:
	tips_enabled = value
	if value:
		seen_tips.clear()
	save_profile()


## Beri tiap aksesori bawaan sekali per profil (juga untuk profil lama), dan pakai bila slotnya kosong.
func _give_starter() -> void:
	var changed := false
	for id in STARTER_ITEMS:
		if id in starters_given:
			continue
		starters_given.append(id)
		changed = true
		if not id in owned:
			owned.append(id)
		var slot: int = Cosmetics.item(id)["slot"]
		if not equipped.has(slot):
			equipped[slot] = id
	if changed:
		save_profile()


func save_profile() -> void:
	var config := ConfigFile.new()
	config.set_value("profile", "wallet", wallet)
	config.set_value("profile", "owned", owned)
	config.set_value("profile", "equipped", equipped)
	config.set_value("profile", "seen_tips", seen_tips)
	config.set_value("profile", "tips_enabled", tips_enabled)
	config.set_value("profile", "seen_stories", seen_stories)
	config.set_value("profile", "story_auto", story_auto)
	config.set_value("profile", "starters_given", starters_given)
	config.set_value("profile", "endless_unlocked", endless_unlocked)
	config.set_value("profile", "endless_best_score", endless_best_score)
	config.set_value("profile", "endless_best_orders", endless_best_orders)
	config.save(PROFILE_PATH)


func load_profile() -> void:
	var config := ConfigFile.new()
	if config.load(PROFILE_PATH) != OK:
		return
	wallet = config.get_value("profile", "wallet", 0)
	owned.assign(config.get_value("profile", "owned", []))
	equipped = config.get_value("profile", "equipped", {})
	seen_tips.assign(config.get_value("profile", "seen_tips", []))
	tips_enabled = config.get_value("profile", "tips_enabled", true)
	seen_stories.assign(config.get_value("profile", "seen_stories", []))
	story_auto = config.get_value("profile", "story_auto", false)
	starters_given.assign(config.get_value("profile", "starters_given", []))
	endless_unlocked = config.get_value("profile", "endless_unlocked", false)
	endless_best_score = int(config.get_value("profile", "endless_best_score", 0))
	endless_best_orders = int(config.get_value("profile", "endless_best_orders", 0))
	# Profil lama (sebelum jeruk) hanya mencatat kacamata bawaan sebagai bool.
	if config.get_value("profile", "starter_given", false) and not &"kacamata_piksel" in starters_given:
		starters_given.append(&"kacamata_piksel")
	_migrate_equipped()


## Profil sebelum v0.17 menyimpan jeruk di slot topi; kini jeruk punya slot sendiri.
## Item yang tidak dikenal lagi (atau tidak dimiliki) dilepas.
func _migrate_equipped() -> void:
	for slot: int in equipped.keys():
		var id: StringName = equipped[slot]
		var entry := Cosmetics.item(id)
		if entry.is_empty() or not id in owned:
			equipped.erase(slot)
		elif entry["slot"] != slot:
			equipped.erase(slot)
			if not equipped.has(entry["slot"]):
				equipped[entry["slot"]] = id


func reset_profile() -> void:
	wallet = 0
	owned.clear()
	equipped.clear()
	seen_tips.clear()
	tips_enabled = true
	seen_stories.clear()
	story_auto = false
	starters_given.clear()
	endless_unlocked = false
	endless_best_score = 0
	endless_best_orders = 0
	if FileAccess.file_exists(PROFILE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(PROFILE_PATH))


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func save_game() -> void:
	var config := ConfigFile.new()
	config.set_value("run", "day_index", current_day_index)
	config.set_value("run", "probation_done", probation_done)
	config.set_value("run", "wages", wages)
	config.save(SAVE_PATH)


func load_game() -> bool:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return false
	current_day_index = clampi(config.get_value("run", "day_index", 0), 0, DAYS.size() - 1)
	probation_done = config.get_value("run", "probation_done", false)
	wages = config.get_value("run", "wages", {})
	is_replay = false
	return true


func delete_save() -> void:
	reset_run()
	if has_save():
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))


func rupiah(amount: int) -> String:
	var digits := str(absi(amount))
	var grouped := ""
	while digits.length() > 3:
		grouped = "." + digits.right(3) + grouped
		digits = digits.left(digits.length() - 3)
	return ("-" if amount < 0 else "") + "Rp" + digits + grouped


func _setup_input() -> void:
	for action: StringName in INPUT_KEYS:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		for key: Key in INPUT_KEYS[action]:
			var event := InputEventKey.new()
			event.physical_keycode = key
			InputMap.action_add_event(action, event)
