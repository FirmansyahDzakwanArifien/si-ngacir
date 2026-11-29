class_name SettingsPanel
extends ColorRect
## Panel pengaturan: suara, layar, bahasa, tips, dan aksesibilitas.
## Dipakai di menu utama dan menu pause.

signal closed

const LANGUAGES := [["id", "Bahasa Indonesia"], ["en", "English"]]

## Tampilkan pilihan bahasa (hanya dari menu utama; mengganti bahasa memuat ulang layar).
var allow_language := false

var _scroll: ScrollContainer


func _init() -> void:
	color = Color(0.1, 0.09, 0.2, 0.55)
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP


func _ready() -> void:
	UiTheme.attach(self)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(Screen.card_width(420), 0)
	center.add_child(panel)

	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 12)
	panel.add_child(outer)

	var title := Label.new()
	title.text = "PENGATURAN"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", UiTheme.font(600))
	title.add_theme_font_size_override("font_size", 30)
	title.add_theme_color_override("font_color", Palette.YELLOW)
	title.add_theme_color_override("font_outline_color", Palette.OUTLINE)
	title.add_theme_constant_override("outline_size", 9)
	outer.add_child(title)

	# Isi panel bisa digulir bila layar pendek (HP mendatar).
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	outer.add_child(_scroll)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 12)
	_scroll.add_child(column)

	var music := _slider_row(column, "Musik", AudioManager.music_volume, AudioManager.set_music_volume)
	_slider_row(column, "Efek Suara", AudioManager.sfx_volume, _on_sfx_changed)
	_slider_row(column, "Suara NPC", AudioManager.voice_volume, _on_voice_changed)
	var mute := CheckButton.new()
	mute.text = "Bisukan semua suara (M)"
	mute.button_pressed = AudioManager.muted
	mute.toggled.connect(AudioManager.set_muted)
	# Tombol M di keyboard ikut memperbarui kotak ini (koneksi putus otomatis saat panel ditutup).
	AudioManager.muted_changed.connect(mute.set_pressed_no_signal)
	column.add_child(mute)

	if not OS.has_feature("web"):
		var fullscreen := CheckButton.new()
		fullscreen.text = "Layar Penuh"
		fullscreen.button_pressed = AudioManager.fullscreen
		fullscreen.toggled.connect(AudioManager.set_fullscreen)
		column.add_child(fullscreen)

	if allow_language:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		var label := Label.new()
		label.text = "Bahasa"
		label.custom_minimum_size = Vector2(110, 0)
		row.add_child(label)
		var picker := OptionButton.new()
		picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		for i in LANGUAGES.size():
			picker.add_item(LANGUAGES[i][1], i)
			if LANGUAGES[i][0] == AudioManager.language:
				picker.select(i)
		picker.item_selected.connect(_on_language_selected)
		row.add_child(picker)
		column.add_child(row)

	if AudioManager.can_vibrate():
		var vibration := CheckButton.new()
		vibration.text = "Getar saat menabrak"
		vibration.button_pressed = AudioManager.vibration
		vibration.toggled.connect(func(on: bool) -> void:
			AudioManager.vibration = on
			AudioManager.vibrate(60))
		column.add_child(vibration)

	column.add_child(_section("Aksesibilitas"))
	_option_row(column, "Ukuran teks", Accessibility.TEXT_SCALE_NAMES, Accessibility.text_size,
			Accessibility.set_text_size)
	_option_row(column, "Buta warna", Accessibility.COLOR_MODE_NAMES, Accessibility.color_mode,
			Accessibility.set_color_mode)
	var motion := CheckButton.new()
	motion.text = "Kurangi efek gerak"
	motion.button_pressed = Accessibility.reduce_motion
	motion.toggled.connect(Accessibility.set_reduce_motion)
	column.add_child(motion)
	var lighting := CheckButton.new()
	lighting.text = "Efek cahaya (matikan bila HP lambat)"
	lighting.button_pressed = Accessibility.lighting
	lighting.toggled.connect(Accessibility.set_lighting)
	column.add_child(lighting)

	column.add_child(_section("Lainnya"))
	if GameState.supports_3d():
		var view_3d := CheckButton.new()
		view_3d.text = "Tampilan 3D (beta, lebih berat)"
		view_3d.button_pressed = AudioManager.view_3d
		view_3d.toggled.connect(func(on: bool) -> void:
			AudioManager.view_3d = on
			AudioManager.save_settings())
		column.add_child(view_3d)
	var tips := CheckButton.new()
	tips.text = "Tips tutorial (nyalakan untuk mengulang)"
	tips.button_pressed = GameState.tips_enabled
	tips.toggled.connect(GameState.set_tips_enabled)
	column.add_child(tips)

	if Updater.is_supported():
		column.add_child(_section("Update"))
		var version := Label.new()
		version.text = tr("Versi %s") % Updater.current_version + 				(tr(" (update konten terpasang)") if Updater.active_patch != "" else "")
		version.add_theme_font_size_override("font_size", 15)
		version.add_theme_color_override("font_color", Palette.TEXT_SOFT)
		column.add_child(version)
		var auto_check := CheckButton.new()
		auto_check.text = "Cek update otomatis saat online"
		auto_check.button_pressed = Updater.auto_check()
		auto_check.toggled.connect(Updater.set_auto_check)
		column.add_child(auto_check)
		var auto_download := CheckButton.new()
		auto_download.text = "Unduh update konten otomatis (hemat kuota: matikan)"
		auto_download.button_pressed = Updater.auto_download()
		auto_download.toggled.connect(Updater.set_auto_download)
		column.add_child(auto_download)
		var check_now := Button.new()
		check_now.text = "Cek update sekarang"
		check_now.custom_minimum_size = Vector2(0, 36)
		check_now.add_theme_font_size_override("font_size", 16)
		check_now.pressed.connect(func() -> void:
			check_now.text = tr("Mengecek...")
			check_now.disabled = true
			Updater.check(true))
		Updater.state_changed.connect(func() -> void:
			if Updater.state == Updater.State.CHECKING:
				return
			check_now.disabled = false
			check_now.text = tr("Versi terbaru sudah terpasang") if Updater.state == Updater.State.IDLE 					and Updater.kind == Updater.Kind.NONE else tr("Update ditemukan, lihat menu utama"))
		column.add_child(check_now)

	var back := Button.new()
	back.text = "Kembali"
	back.custom_minimum_size = Vector2(0, 36)
	back.pressed.connect(close)
	outer.add_child(back)
	music.grab_focus.call_deferred()
	_fit_scroll.call_deferred(column)


## Tinggi area gulir: setinggi isinya, tapi tidak melebihi layar.
func _fit_scroll(column: Control) -> void:
	var available := get_viewport().get_visible_rect().size.y - 190.0
	_scroll.custom_minimum_size.y = minf(column.get_combined_minimum_size().y, maxf(120.0, available))


func close() -> void:
	AudioManager.save_settings()
	closed.emit()
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func _on_language_selected(index: int) -> void:
	AudioManager.set_language(LANGUAGES[index][0])
	AudioManager.save_settings()
	# Muat ulang layar supaya semua teks memakai bahasa baru.
	get_tree().reload_current_scene()


func _on_sfx_changed(value: float) -> void:
	AudioManager.set_sfx_volume(value)
	AudioManager.play_sfx(&"star")


func _on_voice_changed(value: float) -> void:
	AudioManager.set_voice_volume(value)
	# Contoh suara supaya terdengar seberapa kerasnya; tidak diulang selama masih berbunyi
	# (slider mengirim banyak nilai saat digeser).
	if not AudioManager.is_voice_playing():
		AudioManager.play_voice(&"customer_1", 0.0, 99)


func _section(caption: String) -> Label:
	var label := Label.new()
	label.text = caption
	label.add_theme_font_override("font", UiTheme.font(600))
	label.add_theme_color_override("font_color", Palette.TEAL_DARK)
	return label


func _option_row(parent: Control, caption: String, items: Array, selected: int, on_selected: Callable) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var label := Label.new()
	label.text = caption
	label.custom_minimum_size = Vector2(110, 0)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	row.add_child(label)
	var picker := OptionButton.new()
	picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	picker.clip_text = true
	for i in items.size():
		picker.add_item(tr(items[i]), i)
	picker.select(selected)
	picker.item_selected.connect(on_selected)
	row.add_child(picker)
	parent.add_child(row)


func _slider_row(parent: Control, caption: String, value: float, on_changed: Callable) -> HSlider:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var label := Label.new()
	label.text = caption
	label.custom_minimum_size = Vector2(110, 0)
	row.add_child(label)
	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = value
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.value_changed.connect(on_changed)
	row.add_child(slider)
	parent.add_child(row)
	return slider
