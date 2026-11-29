extends Node
## Update tanpa pasang ulang (Android & Windows).
##
## Dua jenis update, dibaca dari update.json di rilis GitHub terbaru:
## - KONTEN: paket .pck (musik, suara, level, script) diunduh ke user:// lalu dipakai saat game
##   dibuka lagi. Hanya bila "mesin" aplikasi sama (BuildInfo.COMPAT), karena .pck tidak bisa
##   mengubah versi Godot, pengaturan proyek, izin Android, atau daftar class_name.
## - APLIKASI: selain itu pemain diajak mengunduh APK/zip baru (dipasang menimpa, tanpa uninstall).
##
## Autoload ini harus PERTAMA di project.godot: paket konten dimuat di _init(), sebelum autoload lain
## dan scene utama dimuat, supaya semuanya terbaca dari paket baru.
## Pengaman: bila game gagal sampai menu utama MAX_FAILED_BOOTS kali berturut-turut setelah paket
## dipasang, paket itu dibuang dan game kembali ke versi bawaan aplikasi.
## Build web dan build lokal (BuildInfo.COMPAT kosong) tidak memakai fitur ini.

signal state_changed

enum State { IDLE, CHECKING, AVAILABLE, DOWNLOADING, READY, FAILED }
enum Kind { NONE, CONTENT, APP }

const BuildInfo := preload("res://scripts/autoload/build_info.gd")
const MANIFEST_URL := "https://github.com/FirmansyahDzakwanArifien/si-ngacir/releases/latest/download/update.json"
## Halaman unduhan cadangan bila manifest tidak menyebut file aplikasi.
const RELEASES_PAGE := "https://github.com/FirmansyahDzakwanArifien/si-ngacir/releases/latest"
const DIR := "user://update"
const STATE_PATH := "user://update/state.cfg"
const PREFS_PATH := "user://update/prefs.cfg"
const PART_PATH := "user://update/download.part"
const MAX_FAILED_BOOTS := 3
## Cek ulang paling cepat tiap 6 jam; saat offline dicoba lagi tiap 2 menit.
const CHECK_INTERVAL_MS := 6 * 60 * 60 * 1000
const RETRY_SECONDS := 120.0
## "Nanti" menyembunyikan pemberitahuan versi yang sama selama 24 jam.
const SNOOZE_SECONDS := 24 * 60 * 60

var state := State.IDLE
var kind := Kind.NONE
## Versi bawaan aplikasi (APK/exe) dan versi yang sedang berjalan (bisa lebih baru karena paket).
var base_version := ""
var current_version := ""
## Versi paket konten yang aktif di sesi ini ("" bila tidak ada).
var active_patch := ""
var available_version := ""
var download_size := 0
var error_text := ""

var _download_url := ""
var _download_sha := ""
var _download_compat := ""
var _app_url := ""
var _last_check_ms := -1
var _check_http: HTTPRequest
var _download_http: HTTPRequest
var _retry_timer: Timer
var _prefs := ConfigFile.new()


func _init() -> void:
	base_version = str(ProjectSettings.get_setting("application/config/version", "0"))
	current_version = base_version
	if not is_supported():
		return
	DirAccess.make_dir_recursive_absolute(DIR)
	_prefs.load(PREFS_PATH)
	_apply_installed()
	_cleanup_files()


func _ready() -> void:
	# Unduhan tetap jalan saat game dijeda.
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not is_supported():
		return
	_check_http = HTTPRequest.new()
	_check_http.timeout = 15.0
	_check_http.use_threads = true
	_check_http.request_completed.connect(_on_manifest_completed)
	add_child(_check_http)
	_download_http = HTTPRequest.new()
	_download_http.use_threads = true
	_download_http.download_chunk_size = 65536
	_download_http.request_completed.connect(_on_download_completed)
	add_child(_download_http)
	_retry_timer = Timer.new()
	_retry_timer.one_shot = true
	_retry_timer.wait_time = RETRY_SECONDS
	_retry_timer.timeout.connect(check.bind(true))
	add_child(_retry_timer)


## Fitur update aktif di build rilis Android dan Windows.
func is_supported() -> bool:
	return BuildInfo.COMPAT != "" and platform() != ""


func platform() -> String:
	if OS.has_feature("web"):
		return ""
	if OS.has_feature("android"):
		return "android"
	if OS.has_feature("windows"):
		return "windows"
	return ""


## Bisa memulai ulang game sendiri (desktop). Di Android pemain menutup lalu membuka lagi game.
func can_restart() -> bool:
	return platform() == "windows"


func auto_check() -> bool:
	return bool(_prefs.get_value("prefs", "auto_check", true))


func auto_download() -> bool:
	return bool(_prefs.get_value("prefs", "auto_download", false))


func set_auto_check(value: bool) -> void:
	_set_pref("auto_check", value)
	if value:
		check(true)


func set_auto_download(value: bool) -> void:
	_set_pref("auto_download", value)
	if value and state == State.AVAILABLE and kind == Kind.CONTENT:
		download()


## Pemberitahuan update perlu ditampilkan di menu.
func should_notify() -> bool:
	match state:
		State.AVAILABLE:
			var snoozed: bool = _prefs.get_value("prefs", "snooze_version", "") == available_version \
					and Time.get_unix_time_from_system() < float(_prefs.get_value("prefs", "snooze_until", 0.0))
			return not snoozed
		State.DOWNLOADING, State.READY:
			return true
		State.FAILED:
			return kind != Kind.NONE
	return false


## Cek update di latar belakang. force = abaikan jeda 6 jam (tombol "Cek sekarang", kembali online).
func check(force := false) -> void:
	if not is_supported() or _check_http == null:
		return
	if state in [State.CHECKING, State.DOWNLOADING, State.READY]:
		return
	if not force and (not auto_check() or (_last_check_ms >= 0 and Time.get_ticks_msec() - _last_check_ms < CHECK_INTERVAL_MS)):
		return
	_retry_timer.stop()
	_set_state(State.CHECKING)
	if _check_http.request(_manifest_url()) != OK:
		_check_failed()


func download() -> void:
	if kind != Kind.CONTENT or state == State.DOWNLOADING or _download_http == null:
		return
	_remove(PART_PATH)
	_download_http.download_file = PART_PATH
	error_text = ""
	if _download_http.request(_download_url) != OK:
		_download_failed("Unduhan gagal dimulai.")
		return
	_set_state(State.DOWNLOADING)


func cancel_download() -> void:
	if state != State.DOWNLOADING:
		return
	_download_http.cancel_request()
	_remove(PART_PATH)
	_set_state(State.AVAILABLE)


## 0..1 selama mengunduh.
func progress() -> float:
	if state != State.DOWNLOADING or download_size <= 0:
		return 0.0
	return clampf(float(_download_http.get_downloaded_bytes()) / download_size, 0.0, 1.0)


func snooze() -> void:
	_prefs.set_value("prefs", "snooze_version", available_version)
	_prefs.set_value("prefs", "snooze_until", Time.get_unix_time_from_system() + SNOOZE_SECONDS)
	_prefs.save(PREFS_PATH)
	if state == State.FAILED:
		_set_state(State.AVAILABLE)
	state_changed.emit()


## Buka unduhan aplikasi baru (APK menimpa yang lama tanpa uninstall, progres tetap aman).
func open_app_download() -> void:
	OS.shell_open(_app_url if _app_url != "" else RELEASES_PAGE)


func restart_now() -> void:
	if not can_restart():
		return
	OS.set_restart_on_exit(true, OS.get_cmdline_args())
	get_tree().quit()


## Dipanggil menu utama: game berhasil berjalan dengan paket yang terpasang.
func mark_boot_ok() -> void:
	if active_patch == "":
		return
	var config := ConfigFile.new()
	if config.load(STATE_PATH) == OK and int(config.get_value("patch", "failed_boots", 0)) != 0:
		config.set_value("patch", "failed_boots", 0)
		config.save(STATE_PATH)


## a lebih baru dari b (format angka bertitik, misalnya 0.17.1).
static func is_newer(a: String, b: String) -> bool:
	var pa := a.split(".")
	var pb := b.split(".")
	for i in maxi(pa.size(), pb.size()):
		var x := int(pa[i]) if i < pa.size() else 0
		var y := int(pb[i]) if i < pb.size() else 0
		if x != y:
			return x > y
	return false


static func format_size(bytes: int) -> String:
	return "%.1f MB" % (bytes / 1048576.0) if bytes >= 1048576 else "%d KB" % maxi(1, bytes / 1024)


# --- Pemasangan saat start ---------------------------------------------------------------------

func _apply_installed() -> void:
	var config := ConfigFile.new()
	if config.load(STATE_PATH) != OK:
		return
	var version := str(config.get_value("patch", "version", ""))
	var file := str(config.get_value("patch", "file", ""))
	var size := int(config.get_value("patch", "size", 0))
	var boots := int(config.get_value("patch", "failed_boots", 0))
	# Aplikasi sudah diperbarui (APK baru) atau paket tidak cocok: paket lama tidak dipakai lagi.
	if str(config.get_value("patch", "compat", "")) != BuildInfo.COMPAT or not is_newer(version, base_version):
		_clear_installed()
		return
	if boots >= MAX_FAILED_BOOTS:
		push_warning("Updater: paket %s gagal dibuka %d kali, kembali ke versi bawaan." % [version, boots])
		_set_pref("blocked_version", version)
		_clear_installed()
		return
	var handle := FileAccess.open(file, FileAccess.READ)
	if handle == null or handle.get_length() != size:
		_clear_installed()
		return
	handle.close()
	# Hitung sebagai gagal sampai menu utama memanggil mark_boot_ok().
	config.set_value("patch", "failed_boots", boots + 1)
	config.save(STATE_PATH)
	if not ProjectSettings.load_resource_pack(file, true):
		push_warning("Updater: paket %s tidak bisa dimuat di perangkat ini." % version)
		_set_pref("pack_unsupported", true)
		_clear_installed()
		return
	active_patch = version
	current_version = version
	ProjectSettings.set_setting("application/config/version", version)
	_reload_translations()


## Terjemahan sudah dimuat mesin sebelum autoload; muat ulang dari paket baru.
func _reload_translations() -> void:
	var paths: PackedStringArray = ProjectSettings.get_setting("internationalization/locale/translations", PackedStringArray())
	if paths.is_empty():
		return
	var locale := TranslationServer.get_locale()
	TranslationServer.clear()
	for path in paths:
		var translation := ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_REPLACE) as Translation
		if translation:
			TranslationServer.add_translation(translation)
	TranslationServer.set_locale(locale)


func _clear_installed() -> void:
	_remove(STATE_PATH)


## Hapus paket lama yang tidak dipakai lagi (paket yang sedang terbuka tetap aman).
func _cleanup_files() -> void:
	var keep := ""
	var config := ConfigFile.new()
	if config.load(STATE_PATH) == OK:
		keep = str(config.get_value("patch", "file", "")).get_file()
	for file in DirAccess.get_files_at(DIR):
		if file.ends_with(".pck") and file != keep:
			_remove(DIR.path_join(file))
	_remove(PART_PATH)


# --- Cek & unduh -------------------------------------------------------------------------------

func _manifest_url() -> String:
	# Untuk uji lokal: --update-manifest=http://127.0.0.1:8000/update.json
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--update-manifest="):
			return arg.trim_prefix("--update-manifest=")
	return MANIFEST_URL


func _on_manifest_completed(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or code != 200:
		_check_failed()
		return
	_last_check_ms = Time.get_ticks_msec()
	var data = JSON.parse_string(body.get_string_from_utf8())
	if not data is Dictionary or not data.has("version"):
		_set_state(State.IDLE)
		return
	var latest := str(data["version"])
	if not is_newer(latest, current_version):
		kind = Kind.NONE
		_set_state(State.IDLE)
		return
	available_version = latest
	var base_url := str(data.get("base_url", ""))
	var platforms: Dictionary = data.get("platforms", {}) if data.get("platforms") is Dictionary else {}
	var entry: Dictionary = platforms.get(platform(), {}) if platforms.get(platform()) is Dictionary else {}
	_app_url = base_url + str(entry["app"]) if entry.has("app") else str(data.get("page", RELEASES_PAGE))
	var content_ok: bool = str(data.get("compat", "")) == BuildInfo.COMPAT and entry.has("pck") \
			and entry.has("sha256") and int(entry.get("size", 0)) > 0 \
			and not bool(_prefs.get_value("prefs", "pack_unsupported", false)) \
			and str(_prefs.get_value("prefs", "blocked_version", "")) != latest
	if content_ok:
		kind = Kind.CONTENT
		_download_url = base_url + str(entry["pck"])
		_download_sha = str(entry["sha256"]).to_lower()
		_download_compat = str(data["compat"])
		download_size = int(entry["size"])
	else:
		kind = Kind.APP
		download_size = int(entry.get("app_size", 0))
	_set_state(State.AVAILABLE)
	if kind == Kind.CONTENT and auto_download():
		download()


func _check_failed() -> void:
	# Offline atau server tidak menjawab: coba lagi diam-diam nanti.
	_set_state(State.IDLE)
	if auto_check():
		_retry_timer.start()


func _on_download_completed(result: int, code: int, _headers: PackedStringArray, _body: PackedByteArray) -> void:
	if state != State.DOWNLOADING:
		return
	if result != HTTPRequest.RESULT_SUCCESS or code != 200:
		_remove(PART_PATH)
		_download_failed("Unduhan gagal. Cek koneksi internet lalu coba lagi.")
		return
	var handle := FileAccess.open(PART_PATH, FileAccess.READ)
	var length := handle.get_length() if handle else 0
	if handle:
		handle.close()
	if length != download_size:
		_remove(PART_PATH)
		_download_failed("File update tidak lengkap. Coba lagi.")
		return
	# Hash di thread lain supaya game tidak tersendat.
	WorkerThreadPool.add_task(func() -> void:
		var sha := FileAccess.get_sha256(PART_PATH)
		_on_verified.call_deferred(sha))


func _on_verified(sha: String) -> void:
	if state != State.DOWNLOADING:
		return
	if sha.to_lower() != _download_sha:
		_remove(PART_PATH)
		_download_failed("File update rusak. Coba lagi.")
		return
	var file := DIR.path_join("content-%s.pck" % available_version)
	_remove(file)
	if DirAccess.rename_absolute(PART_PATH, file) != OK:
		_download_failed("Tidak bisa menyimpan update.")
		return
	var config := ConfigFile.new()
	config.set_value("patch", "version", available_version)
	config.set_value("patch", "compat", _download_compat)
	config.set_value("patch", "file", file)
	config.set_value("patch", "size", download_size)
	config.set_value("patch", "sha256", _download_sha)
	config.set_value("patch", "failed_boots", 0)
	config.save(STATE_PATH)
	_set_state(State.READY)


func _download_failed(message: String) -> void:
	error_text = message
	_set_state(State.FAILED)


func _set_state(value: State) -> void:
	state = value
	state_changed.emit()


func _set_pref(key: String, value: Variant) -> void:
	_prefs.set_value("prefs", key, value)
	_prefs.save(PREFS_PATH)


func _remove(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
