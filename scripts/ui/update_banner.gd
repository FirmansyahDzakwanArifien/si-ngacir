class_name UpdateBanner
extends PanelContainer
## Pemberitahuan update di menu utama (lihat Updater). Tersembunyi bila tidak ada yang perlu
## disampaikan; muncul sendiri saat game kembali online dan menemukan versi baru.

var _title: Label
var _detail: Label
var _bar: ProgressBar
var _primary: Button
var _secondary: Button
var _primary_action := Callable()
var _secondary_action := Callable()


func _ready() -> void:
	var style := UiTheme.pill(Color("e8fbf8"))
	style.border_color = Palette.TEAL
	style.set_corner_radius_all(16)
	style.set_content_margin_all(10)
	add_theme_stylebox_override("panel", style)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 6)
	add_child(column)
	_title = Label.new()
	_title.add_theme_font_override("font", UiTheme.font(600))
	_title.add_theme_font_size_override("font_size", 16)
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_title)
	_detail = Label.new()
	_detail.add_theme_font_size_override("font_size", 13)
	_detail.add_theme_color_override("font_color", Palette.TEXT_SOFT)
	_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_detail)
	_bar = ProgressBar.new()
	_bar.max_value = 1.0
	_bar.custom_minimum_size = Vector2(0, 14)
	_bar.show_percentage = false
	var fill := StyleBoxFlat.new()
	fill.bg_color = Palette.TEAL
	fill.set_corner_radius_all(7)
	var track := StyleBoxFlat.new()
	track.bg_color = Palette.CREAM_DARK
	track.set_corner_radius_all(7)
	_bar.add_theme_stylebox_override("fill", fill)
	_bar.add_theme_stylebox_override("background", track)
	column.add_child(_bar)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 8)
	column.add_child(buttons)
	_primary = _make_button(buttons)
	UiTheme.make_accent(_primary)
	_primary.add_theme_font_size_override("font_size", 16)
	_primary.custom_minimum_size.y = 40
	_primary.pressed.connect(func() -> void: if _primary_action.is_valid(): _primary_action.call())
	_secondary = _make_button(buttons)
	_secondary.pressed.connect(func() -> void: if _secondary_action.is_valid(): _secondary_action.call())
	Updater.state_changed.connect(_refresh)
	_refresh()


func _make_button(parent: Control) -> Button:
	var button := Button.new()
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size = Vector2(0, 40)
	button.add_theme_font_size_override("font_size", 16)
	parent.add_child(button)
	return button


func _process(_delta: float) -> void:
	if visible and Updater.state == Updater.State.DOWNLOADING:
		var value := Updater.progress()
		_bar.value = value
		_title.text = tr("Mengunduh update v%s... %d%%") % [Updater.available_version, roundi(value * 100.0)]


func _refresh() -> void:
	visible = Updater.should_notify()
	if not visible:
		return
	_bar.visible = false
	_secondary.visible = true
	var version := Updater.available_version
	var android := Updater.platform() == "android"
	var state: int = Updater.state
	if state == Updater.State.AVAILABLE and Updater.kind == Updater.Kind.CONTENT:
		_set_text(tr("Update v%s tersedia") % version,
				tr("Ukuran %s. Langsung dari dalam game, tanpa pasang ulang. Progres dan koin tetap aman.")
				% Updater.format_size(Updater.download_size))
		_set_buttons(tr("Unduh"), Updater.download, tr("Nanti"), Updater.snooze)
	elif state == Updater.State.AVAILABLE:
		_set_text(tr("Versi baru v%s tersedia") % version,
				tr("Unduh lalu pasang APK baru di atas yang lama, tanpa uninstall. Progres dan koin tetap aman.")
				if android else tr("Unduh versi baru dari halaman rilis. Progres dan koin tetap aman."))
		_set_buttons(tr("Unduh"), Updater.open_app_download, tr("Nanti"), Updater.snooze)
	elif state == Updater.State.DOWNLOADING:
		_bar.visible = true
		_set_text(tr("Mengunduh update v%s...") % version,
				tr("Boleh sambil main. Unduhan berjalan di latar belakang."))
		_set_buttons("", Callable(), tr("Batal"), Updater.cancel_download)
	elif state == Updater.State.READY:
		if Updater.can_restart():
			_set_text(tr("Update v%s siap!") % version, tr("Mulai ulang game untuk memakainya."))
			_set_buttons(tr("Mulai Ulang"), Updater.restart_now, tr("Nanti"), hide)
		else:
			_set_text(tr("Update v%s siap!") % version,
					tr("Tutup game lalu buka lagi untuk memakainya. Progres dan koin tetap aman."))
			_set_buttons(tr("Oke"), hide, "", Callable())
	elif state == Updater.State.FAILED:
		_set_text(tr("Update v%s belum terpasang") % version, tr(Updater.error_text))
		_set_buttons(tr("Coba Lagi"), Updater.download, tr("Nanti"), Updater.snooze)


func _set_text(title: String, detail: String) -> void:
	_title.text = title
	_detail.text = detail


func _set_buttons(primary: String, on_primary: Callable, secondary: String, on_secondary: Callable) -> void:
	_primary.visible = primary != ""
	_primary.text = primary
	_primary_action = on_primary
	_secondary.visible = secondary != ""
	_secondary.text = secondary
	_secondary_action = on_secondary
