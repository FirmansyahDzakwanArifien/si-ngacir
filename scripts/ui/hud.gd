class_name GameHud
extends CanvasLayer
## Bar atas in-game (hari, kondisi paket, ETA, tujuan) dan kartu dialog
## untuk intro hari, pause, hasil pengiriman, dan paket hancur.

signal start_requested
signal resume_requested
signal retry_requested
signal next_requested
signal menu_requested
## Lanjut dari Pos setelah paket hancur.
signal checkpoint_requested
## Tombol pause di layar sentuh.
signal pause_pressed
## Tip tutorial selesai ditampilkan.
signal tip_finished

const TIP_TIME := 4.5
## Lama pesan earpiece Bos Koko tampil.
const RADIO_TIME := 2.6

const BAR_HEIGHT := 48.0
# Alias lama, dipakai beberapa layar lain.
const INK := Palette.NIGHT
const GOLD := Palette.YELLOW
const RED := Palette.CORAL
const GREEN := Palette.TEAL

var _day: DayData
var _endless := false
var _badge_label: Label
var _icons_box: HBoxContainer
var _time_label: Label
var _time_pill: PanelContainer
var _time_pulse: Tween
var _package_icons: Array[Control] = []
var _route: RouteMeter
## Isi dompet (sama dengan angka di Masbro Shop), bertambah saat koin dipungut.
var _coin_label: Label
var _coin_pill: PanelContainer
## Skor berjalan khusus Mode Endless.
var _score_label: Label
var _score_pill: PanelContainer
var _shown_score := 0
## Spanduk melayang tanpa pause (dipakai Mode Endless saat order selesai & lanjut ke order berikutnya).
var _banner: PanelContainer
var _banner_title: Label
var _banner_sub: Label
var _banner_tween: Tween
## Teks tujuan di bar atas: "ambil di <pengirim>" lalu "ke <pelanggan>".
var _objective: Label
## Hari ini paket diambil dulu di titik jemput.
var _has_pickup := false
var _tip: PanelContainer
## Pesan earpiece Bos Koko (di bawah bar atas, terpisah dari antrean tips).
var _radio: PanelContainer
var _radio_label: Label
var _radio_tween: Tween
var _tip_label: Label
var _tip_tween: Tween
var _overlay: ColorRect
var _panel: PanelContainer
var _panel_box: VBoxContainer
var _panel_scroll: ScrollContainer


func _init() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS


func setup(day: DayData, endless := false) -> void:
	_day = day
	_endless = endless
	_build_top_bar()
	_build_tip()
	_build_radio()
	if _endless:
		_build_banner()
	_build_overlay()
	update_timer(day.eta_seconds)
	if _endless:
		update_score(GameState.endless_score)


func update_timer(seconds_left: float) -> void:
	var fill := Palette.TEAL
	var text_color := Palette.WHITE
	if _endless:
		var clamped := maxf(0.0, seconds_left)
		_time_label.text = tr("ETA %s") % format_time(clamped)
		if clamped <= 5.0:
			fill = Palette.CORAL
		elif clamped <= 10.0:
			fill = Palette.YELLOW
			text_color = Palette.TEXT
	elif seconds_left < 0.0:
		_time_label.text = tr("TELAT +%s") % format_time(-seconds_left)
		fill = Palette.CORAL
	else:
		_time_label.text = tr("ETA %s") % format_time(seconds_left)
		if seconds_left <= 10.0:
			fill = Palette.YELLOW
			text_color = Palette.TEXT
	_time_pill.add_theme_stylebox_override("panel", UiTheme.pill(fill))
	_time_label.add_theme_color_override("font_color", text_color)
	# Pil ETA berdenyut saat waktu menipis.
	var hurry := seconds_left <= 10.0 and seconds_left > (-1.0 if not _endless else 0.0) and not Accessibility.reduce_motion
	if hurry and _time_pulse == null:
		_time_pill.pivot_offset = _time_pill.size / 2.0
		_time_pulse = _time_pill.create_tween().set_loops()
		_time_pulse.tween_property(_time_pill, "scale", Vector2(1.08, 1.08), 0.25)
		_time_pulse.tween_property(_time_pill, "scale", Vector2.ONE, 0.25)
	elif not hurry and _time_pulse:
		_time_pulse.kill()
		_time_pulse = null
		_time_pill.scale = Vector2.ONE


## Perbarui angka skor di bar atas (khusus Mode Endless).
func update_score(total: int) -> void:
	if _score_label == null:
		return
	var grew := total > _shown_score
	_shown_score = total
	_score_label.text = tr("%d pts") % total
	if grew and not Accessibility.reduce_motion:
		_score_pill.pivot_offset = _score_pill.size / 2.0
		_score_pill.scale = Vector2(1.18, 1.18)
		_score_pill.create_tween().tween_property(_score_pill, "scale", Vector2.ONE, 0.2)


## Ganti nomor order di bar atas secara langsung tanpa muat ulang scene (Mode Endless).
func set_order_badge(order_num: int) -> void:
	if _badge_label == null:
		return
	_badge_label.text = tr("ORDER #%d") % order_num


## Ganti ikon kondisi paket di bar atas saat Masbro ganti paket di Mode Endless.
func set_package_hud(pkg: PackageData, current_damage := 0) -> void:
	_day.package = pkg
	if _icons_box == null:
		return
	for child in _icons_box.get_children():
		_icons_box.remove_child(child)
		child.queue_free()
	_package_icons.clear()
	for i in pkg.max_damage:
		var icon := _package_icon(Vector2(30, 22))
		icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		_icons_box.add_child(icon)
		_package_icons.append(icon)
	update_package(current_damage)


## Perbarui target pengirim / pelanggan pada bar atas untuk order Endless baru.
func set_endless_order(day: DayData, pickup_fraction := -1.0) -> void:
	_day = day
	set_order_badge(day.day)
	set_package_hud(day.package, 0)
	if pickup_fraction >= 0.0:
		set_pickup(pickup_fraction)
	else:
		set_objective_delivery()
	update_progress(0.0)


## Spanduk melayang sebentar tanpa menghentikan permainan (perayaan selesai order di Mode Endless).
func show_banner(title: String, subtitle: String, accent := Palette.TEAL) -> void:
	if _banner == null:
		return
	var style := UiTheme.card(Palette.WHITE, accent)
	style.set_content_margin_all(10)
	style.set_corner_radius_all(16)
	_banner.add_theme_stylebox_override("panel", style)
	_banner_title.text = title
	_banner_title.add_theme_color_override("font_color", accent)
	_banner_sub.text = subtitle
	_banner_sub.visible = subtitle != ""
	_banner.visible = true
	_banner.modulate.a = 0.0
	_banner.reset_size()
	_place_banner.call_deferred()
	if _banner_tween:
		_banner_tween.kill()
	_banner_tween = _banner.create_tween()
	_banner_tween.tween_property(_banner, "modulate:a", 1.0, 0.15)
	_banner_tween.tween_interval(2.4)
	_banner_tween.tween_property(_banner, "modulate:a", 0.0, 0.3)
	_banner_tween.tween_callback(_banner.hide)


func _build_banner() -> void:
	_banner = PanelContainer.new()
	_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner.visible = false
	UiTheme.attach(_banner)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 2)
	_banner.add_child(col)
	_banner_title = _label("", 18, Palette.TEAL_DARK, false, 700)
	_banner_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_title.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	col.add_child(_banner_title)
	_banner_sub = _label("", 14, Palette.TEXT, false, 600)
	_banner_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_sub.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	col.add_child(_banner_sub)
	add_child(_banner)
	_banner.resized.connect(_place_banner)
	get_viewport().size_changed.connect(_place_banner)


func _place_banner() -> void:
	if _banner == null:
		return
	var view := get_viewport().get_visible_rect().size
	_banner.position = Vector2((view.x - _banner.size.x) / 2.0, BAR_HEIGHT + 10.0)


## Kartu tip kecil di bawah bar atas; tidak menghentikan permainan.
func show_tip(text: String) -> void:
	_tip_label.text = text
	_tip.visible = true
	_tip.modulate.a = 0.0
	_tip.position.y = BAR_HEIGHT - 10.0
	if _tip_tween:
		_tip_tween.kill()
	_tip_tween = _tip.create_tween()
	_tip_tween.set_parallel()
	_tip_tween.tween_property(_tip, "modulate:a", 1.0, 0.2)
	_tip_tween.tween_property(_tip, "position:y", BAR_HEIGHT + 8.0, 0.25).set_trans(Tween.TRANS_BACK)
	_tip_tween.chain().tween_interval(TIP_TIME)
	_tip_tween.chain().tween_property(_tip, "modulate:a", 0.0, 0.3)
	_tip_tween.chain().tween_callback(func() -> void:
		_tip.visible = false
		tip_finished.emit())


## Teriakan Bos Koko lewat earpiece: muncul sebentar di bawah bar atas.
func show_radio(text: String) -> void:
	_radio_label.text = text
	_radio.visible = true
	_radio.modulate.a = 0.0
	_radio.reset_size()
	_place_radio.call_deferred()
	if _radio_tween:
		_radio_tween.kill()
	_radio_tween = _radio.create_tween()
	_radio_tween.tween_property(_radio, "modulate:a", 1.0, 0.15)
	_radio_tween.tween_interval(RADIO_TIME)
	_radio_tween.tween_property(_radio, "modulate:a", 0.0, 0.3)
	_radio_tween.tween_callback(_radio.hide)


func _build_radio() -> void:
	_radio = PanelContainer.new()
	var style := UiTheme.card(Palette.WHITE, Palette.YELLOW)
	style.set_content_margin_all(10)
	style.set_corner_radius_all(16)
	_radio.add_theme_stylebox_override("panel", style)
	_radio.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_radio.visible = false
	UiTheme.attach(_radio)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	_radio.add_child(row)
	var portrait := Speakers.portrait("koko", "marah")
	if portrait:
		var icon := TextureRect.new()
		icon.texture = portrait
		icon.custom_minimum_size = Vector2(40, 40)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		row.add_child(icon)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 0)
	row.add_child(column)
	column.add_child(_label(tr("BOS KOKO (earpiece)"), 12, Palette.TEXT_SOFT, false, 600))
	_radio_label = _label("", 16, Palette.TEXT, true, 600)
	_radio_label.custom_minimum_size = Vector2(Screen.card_width(380, 100), 0)
	column.add_child(_radio_label)
	add_child(_radio)
	_radio.resized.connect(_place_radio)
	get_viewport().size_changed.connect(_place_radio)


## Di bawah bar atas (area Masbro ada di tengah-bawah layar); turun lagi bila tips sedang tampil.
func _place_radio() -> void:
	var view := get_viewport().get_visible_rect().size
	var y := BAR_HEIGHT + 8.0
	if _tip.visible:
		y = _tip.position.y + _tip.size.y + 8.0
	_radio.position = Vector2((view.x - _radio.size.x) / 2.0, y)


func _build_tip() -> void:
	_tip = PanelContainer.new()
	var style := UiTheme.card(Palette.WHITE, Palette.TEAL)
	style.set_content_margin_all(12)
	style.set_corner_radius_all(16)
	_tip.add_theme_stylebox_override("panel", style)
	_tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tip.visible = false
	UiTheme.attach(_tip)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	_tip.add_child(row)
	var badge := _label("TIPS", 14, Palette.WHITE, false, 600)
	row.add_child(_pill(badge, Palette.TEAL))
	_tip_label = _label("", 16)
	_tip_label.custom_minimum_size = Vector2(Screen.card_width(420, 60), 0)
	row.add_child(_tip_label)
	add_child(_tip)
	_tip.resized.connect(func() -> void:
		var view := get_viewport().get_visible_rect().size
		_tip.position.x = (view.x - _tip.size.x) / 2.0)


## Hari dengan titik jemput: bar atas menunjuk ke pengirim, garis rute diberi tanda paket.
func set_pickup(fraction: float) -> void:
	_has_pickup = true
	_route.pickup = fraction
	_objective.text = tr("ambil di %s") % tr(_day.sender_name)
	_fit_objective()


## Paket sudah diambil: tujuan berikutnya rumah pelanggan.
func set_objective_delivery() -> void:
	_route.pickup = -1.0
	_objective.text = tr("ke %s") % _day.customer_name
	_fit_objective()
	# Teks tujuan berkedip toska sebentar supaya pemain sadar tujuannya berganti.
	_objective.modulate = Palette.TEAL
	_objective.create_tween().tween_property(_objective, "modulate", Color.WHITE, 0.6)


func _fit_objective() -> void:
	var natural := UiTheme.font(600).get_string_size(_objective.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
	_objective.custom_minimum_size.x = minf(150.0, natural + 2.0)


## Kemajuan perjalanan dari gudang (0) ke rumah pelanggan (1).
func update_progress(fraction: float) -> void:
	_route.value = clampf(fraction, 0.0, 1.0)


func update_package(damage: int) -> void:
	var remaining := _day.package.max_damage - damage
	for i in _package_icons.size():
		var icon := _package_icons[i]
		var lost := i >= remaining
		if lost and icon.modulate.a > 0.5:
			# Ikon yang baru hilang meletup kecil dulu.
			icon.pivot_offset = icon.size / 2.0
			var tween := icon.create_tween()
			tween.tween_property(icon, "scale", Vector2(1.5, 1.5), 0.08)
			tween.tween_property(icon, "scale", Vector2.ONE, 0.12)
		icon.modulate = Color(1, 1, 1, 0.25) if lost else Color.WHITE


func show_intro() -> void:
	var pkg := _day.package
	var rows: Array[Control] = [
		_package_picture(),
		_label(tr("Paket: %s") % tr(pkg.display_name), 20, Palette.TEXT, true, 600),
		_label(pkg.description, 16, Palette.TEXT_SOFT),
		_label(tr("Lokasi: %s") % tr(_day.city.display_name if _day.city else "Kota Ngacir"), 15, Palette.TEXT_SOFT, true, 600),
		_pickup_row(),
		_customer_row(),
		_label(tr("Target ETA: %s   Upah dasar: %s") % [
				format_time(_day.eta_seconds), GameState.rupiah(_day.base_wage)], 17),
	]
	for warning in _day_warnings():
		rows.append(_label("! " + warning, 15, Palette.TEAL_DARK, true, 600))
	rows.append(_label("Gerak: WASD / panah / swipe   Pause: P / tombol II", 14, Palette.TEXT_SOFT))
	_open(tr("Hari %d: %s") % [_day.day, tr(_day.title)], Palette.YELLOW, rows, [["Trobos Ajalah!", start_requested.emit]])


func _day_warnings() -> PackedStringArray:
	var warnings := PackedStringArray()
	if _day.strict_customer:
		warnings.append(tr("%s teliti: denda kerusakan 2x. Paket sempurna dan tepat waktu dapat tip %s.") % [
				_day.customer_name, GameState.rupiah(_day.perfect_tip)])
	if _day.impatient_customer:
		warnings.append(tr("%s tidak sabaran: potongan telat 2x. Paket sempurna dan tepat waktu dapat tip %s.") % [
				_day.customer_name, GameState.rupiah(_day.perfect_tip)])
	if _day.rainy:
		warnings.append(tr("Hujan deras: jarak pandang terbatas dan aspal licin."))
	if _day.cat_count > 0:
		warnings.append(tr("Kucing jalanan suka menghalangi jalan. Cari jalur lain!"))
	if _day.rival_interval > 0.0:
		warnings.append(tr("Kuro, kurir rival, suka ngebut tiba-tiba dan membuang kulit pisang. Hati-hati!")
				if _day.peel_chance > 0.0 else tr("Kuro, kurir rival, suka ngebut tiba-tiba. Hati-hati!"))
	if _day.buldog_count > 0:
		warnings.append(tr("Pak Buldog menjaga komplek. Lewat dekat dia, Masbro panik dan gampang tergelincir!"))
	return warnings


func show_pause() -> void:
	_open("PAUSE", Palette.YELLOW, [], [
		["Lanjut", resume_requested.emit],
		["Ulangi Endless" if _endless else "Ulangi Hari", retry_requested.emit],
		["Pengaturan", _open_settings],
		["Menu Utama", menu_requested.emit],
	])


func show_endless_intro(order_num: int, total_score: int, best_score: int) -> void:
	var pkg := _day.package
	var rows: Array[Control] = [
		_package_picture(),
		_label("Jalanan terus menyambung ke atas tanpa henti! Ambil paket di kios, antar ke pelanggan, dan dapatkan tambahan waktu ETA + koin!", 16, Palette.TEXT, true, 600),
		_label(tr("Order pertama: %s → %s") % [tr(pkg.display_name), _day.customer_name], 16, Palette.TEAL_DARK, true, 600),
		_label("Paket yang makin sulit (Kue Ultah, Laptop, Kristal) memberi bonus skor ekstra!", 15, Palette.TEXT_SOFT),
		_label("Awas: paket hancur atau waktu ETA habis = Game Over!", 15, Palette.CORAL_DARK, true, 600),
	]
	if best_score > 0:
		rows.append(_label(tr("Rekor tertinggi: %d pts (%d order)") % [best_score, GameState.endless_best_orders], 15, Palette.TEAL_DARK, true, 600))
	rows.append(_label("Gerak: WASD / panah / swipe   Pause: P / tombol II", 14, Palette.TEXT_SOFT))
	_open("MODE ENDLESS", Palette.TEAL, rows, [["Trobos Ajalah!", start_requested.emit]])


func show_endless_result(order_num: int, score_data: Dictionary, total_score: int, is_new_record: bool) -> void:
	var rows: Array[Control] = []
	if is_new_record:
		var badge := _pill(_label("REKOR BARU!", 16, Palette.TEXT, false, 700), Palette.YELLOW)
		badge.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		rows.append(badge)
	rows.append(_stat_row("Skor dasar", "+%d" % score_data["base"]))
	rows.append(_stat_row("Bonus sisa waktu", "+%d" % score_data["time_bonus"]))
	rows.append(_stat_row("Bonus kondisi paket", "+%d" % score_data["integrity_bonus"]))
	if int(score_data["coin_bonus"]) > 0:
		rows.append(_stat_row("Bonus koin", "+%d" % score_data["coin_bonus"]))
	rows.append(_stat_row("Pengali streak", "x%.2f" % float(score_data["multiplier"]), Palette.TEAL_DARK, 600))
	rows.append(HSeparator.new())
	rows.append(_stat_row("SKOR ORDER INI", "+%d pts" % score_data["total"], Palette.TEAL_DARK, 700))
	rows.append(_stat_row("Total skor", tr("%d pts") % total_score, Palette.TEXT, 600))
	rows.append(_label(tr("+%d koin bonus streak masuk ke dompet!") % score_data["streak_coins"], 15, Palette.YELLOW_DARK, true, 600))
	_open(tr("ORDER #%d SELESAI!") % order_num, Palette.TEAL, rows, [
		[tr("Lanjut Order #%d") % (order_num + 1), next_requested.emit],
		["Menu Utama", menu_requested.emit],
	])


func show_endless_game_over(timed_out: bool, delivered: int, final_score: int,
		best_score: int, best_orders: int, run_coins: int, is_new_record: bool) -> void:
	var rows: Array[Control] = [
		_package_picture(not timed_out),
	]
	if is_new_record and final_score > 0:
		var badge := _pill(_label("REKOR BARU!", 16, Palette.TEXT, false, 700), Palette.YELLOW)
		badge.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		rows.append(badge)
	var reason := tr("Waktu ETA habis! Pelanggan keburu membatalkan pesanan.") if timed_out \
			else tr("Paket hancur di jalan! Shift Lembur berakhir.")
	rows.append(_label(reason, 16, Palette.TEXT, true, 600))
	rows.append(HSeparator.new())
	rows.append(_stat_row("Order berhasil diantar", str(delivered), Palette.TEXT, 600))
	rows.append(_stat_row("Skor akhir", tr("%d pts") % final_score, Palette.CORAL_DARK, 700))
	rows.append(_stat_row("Rekor tertinggi", tr("%d pts (%d order)") % [best_score, best_orders], Palette.TEAL_DARK, 600))
	rows.append(_stat_row("Koin didapat", tr("+%d koin") % run_coins, Palette.YELLOW_DARK, 600))
	var heading := "WAKTU HABIS!" if timed_out else "PAKET HANCUR!"
	_open(heading, Palette.CORAL, rows, [
		["Main Lagi", retry_requested.emit],
		["Menu Utama", menu_requested.emit],
	])


func _open_settings() -> void:
	_overlay.hide()
	var settings := SettingsPanel.new()
	settings.closed.connect(show_pause)
	add_child(settings)


func show_result(report: DeliveryReport, next_text: String, rewards: Array[StringName] = []) -> void:
	var rows: Array[Control] = [
		StarRow.new(report.stars),
		_quote(report.comment, report.customer),
		_label(tr("Kondisi paket: %d%%   Tabrakan: %d") % [roundi(report.integrity * 100.0), report.collisions], 16),
		_label(tr("Waktu: %s (ETA %s)") % [format_time(report.elapsed), format_time(_day.eta_seconds)], 16),
		HSeparator.new(),
		_money_row("Upah dasar", report.base_wage),
		_money_row("Bonus tepat waktu", report.eta_bonus),
		_money_row("Tip pelanggan", report.tip) if report.strict or report.impatient else null,
		_money_row(tr("Bonus koin (%d, sudah masuk dompet)") % report.coins, report.coin_bonus) if report.coins > 0 else null,
		_money_row(tr("Denda kerusakan") + (" (2x)" if report.strict else ""), -report.damage_penalty),
		_money_row(tr("Potongan telat") + (" (2x)" if report.impatient else ""), -report.late_penalty),
		_money_row(tr("Ganti paket di Pos (%dx)") % report.checkpoint_uses, -report.checkpoint_penalty)
				if report.checkpoint_uses > 0 else null,
		HSeparator.new(),
		_counting_money_row("UPAH HARI INI", report.wage),
		_label(tr("Tabungan sewa: %s / %s") % [
				GameState.rupiah(GameState.total_savings()), GameState.rupiah(GameState.RENT_DUE)],
				14, Palette.TEXT_SOFT),
	]
	for id in rewards:
		rows.append(_reward_row(id))
	_open("PAKET SAMPAI!", Palette.TEAL, rows, [
		[next_text, next_requested.emit],
		["Ulangi Hari", retry_requested.emit],
	])


## Baris hadiah Masbro Shop: ikon item dan namanya.
func _reward_row(id: StringName) -> Control:
	var pill := PanelContainer.new()
	pill.add_theme_stylebox_override("panel", UiTheme.pill(Palette.YELLOW))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	pill.add_child(row)
	var icon := TextureRect.new()
	icon.texture = Cosmetics.icon(id)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(32, 32)
	row.add_child(icon)
	var text := _label(tr("Hadiah baru: %s! Pakai di Masbro Shop.") % tr(Cosmetics.item(id)["name"]), 15, Palette.TEXT, false, 600)
	text.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(text)
	return pill


## checkpoint_penalty > 0: tawarkan lanjut dari Pos dengan denda tersebut.
func show_failed(is_replay: bool, checkpoint_penalty := 0) -> void:
	var leave: Array = ["Kembali ke Rekap", next_requested.emit] if is_replay \
			else ["Menu Utama", menu_requested.emit]
	var buttons: Array = [["Ulangi Hari", retry_requested.emit], leave]
	var rows: Array[Control] = [
		_package_picture(true),
		_quote(DeliveryReport.FAILED_COMMENT, _day.customer_name),
		_quote(DeliveryReport.KOKO_FAILED_COMMENT, tr("Bos Koko")),
	]
	if checkpoint_penalty > 0:
		rows.append(_label("Kamu sudah sampai di Pos. Ambil paket pengganti dan lanjutkan perjalanan?", 16))
		buttons.push_front([tr("Lanjut dari Pos (-%s)") % GameState.rupiah(checkpoint_penalty), checkpoint_requested.emit])
	else:
		rows.append(_label("Pengiriman gagal. Upah hari ini hangus untuk ganti rugi.", 16))
	_open("PAKET HANCUR!", Palette.CORAL, rows, buttons)


func hide_overlay() -> void:
	_overlay.hide()
	get_viewport().gui_release_focus()


static func format_time(seconds: float) -> String:
	var total := ceili(seconds)
	return "%02d:%02d" % [total / 60, total % 60]


func _build_top_bar() -> void:
	var bar := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Palette.CREAM
	style.border_color = Palette.OUTLINE
	style.border_width_bottom = 3
	style.content_margin_left = 10
	style.content_margin_right = 10
	bar.add_theme_stylebox_override("panel", style)
	bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	bar.offset_bottom = BAR_HEIGHT
	UiTheme.attach(bar)
	add_child(bar)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	bar.add_child(row)

	var badge_text := tr("ORDER #%d") % _day.day if _endless else tr("HARI %d") % _day.day
	var badge_color := Palette.TEAL if _endless else Palette.CORAL
	_badge_label = _label(badge_text, 17, Palette.WHITE, false, 600)
	_badge_label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	row.add_child(_pill(_badge_label, badge_color))
	if _endless:
		_score_label = _label(tr("%d pts") % GameState.endless_score, 16, Palette.TEXT, false, 600)
		_score_label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		_score_pill = _pill(_score_label, Palette.YELLOW)
		_score_pill.visible = not Screen.is_compact()
		row.add_child(_score_pill)
	_icons_box = HBoxContainer.new()
	_icons_box.add_theme_constant_override("separation", 3)
	for i in _day.package.max_damage:
		var icon := _package_icon(Vector2(30, 22))
		icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		_icons_box.add_child(icon)
		_package_icons.append(icon)
	row.add_child(_icons_box)

	_route = RouteMeter.new()
	_route.custom_minimum_size.x = 40.0 if Screen.is_compact() else 70.0
	_route.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(_route)
	_coin_pill = _coin_counter()
	row.add_child(_coin_pill)
	_time_label = _label("", 17, Palette.WHITE, false, 600)
	_time_pill = _pill(_time_label, Palette.TEAL)
	row.add_child(_time_pill)
	# Nama pelanggan panjang dipotong dengan "..." supaya bar tidak meluber.
	var customer := _label(tr("ke %s") % _day.customer_name, 16, Palette.TEXT, false, 600)
	customer.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	customer.clip_text = true
	customer.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	# Layar sempit: nama pelanggan sudah ada di kartu intro, bar atas cukup ringkas.
	customer.visible = not Screen.is_compact()
	row.add_child(customer)
	_objective = customer
	_fit_objective()
	# Tombol pause selalu tampil (desktop, web fullscreen, maupun layar sentuh) supaya pemain
	# tidak perlu menekan Esc yang di browser mengecilkan layar penuh.
	var pause := Button.new()
	pause.text = "II"
	pause.tooltip_text = tr("Pause (P)")
	pause.focus_mode = Control.FOCUS_NONE
	pause.custom_minimum_size = Vector2(40, 0)
	pause.add_theme_font_size_override("font_size", 16)
	pause.pressed.connect(pause_pressed.emit)
	row.add_child(pause)


func _coin_counter() -> PanelContainer:
	var content := HBoxContainer.new()
	content.add_theme_constant_override("separation", 4)
	var coin := TextureRect.new()
	coin.texture = SpriteLibrary.hires("icon_coin", 1.0)
	coin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	coin.custom_minimum_size = Vector2(20, 20)
	coin.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	content.add_child(coin)
	_coin_label = _label(str(GameState.wallet), 17, Palette.TEXT, false, 600)
	_coin_label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	content.add_child(_coin_label)
	return _pill(content, Palette.CREAM_DARK)


## Angka koin di bar atas; berdenyut kecil setiap koin baru masuk dompet.
func update_coins(total: int) -> void:
	if _coin_label == null:
		return
	var grew := total > int(_coin_label.text)
	_coin_label.text = str(total)
	if grew and not Accessibility.reduce_motion:
		_coin_pill.pivot_offset = _coin_pill.size / 2.0
		_coin_pill.scale = Vector2(1.2, 1.2)
		_coin_pill.create_tween().tween_property(_coin_pill, "scale", Vector2.ONE, 0.2)


func _build_overlay() -> void:
	_overlay = ColorRect.new()
	_overlay.color = Color(0.1, 0.09, 0.2, 0.5)
	_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	UiTheme.attach(_overlay)
	add_child(_overlay)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_overlay.add_child(center)

	_panel = PanelContainer.new()
	center.add_child(_panel)

	# Kartu yang lebih tinggi dari layar (teks besar, HP mendatar) bisa digulir.
	_panel_scroll = ScrollContainer.new()
	_panel_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_panel.add_child(_panel_scroll)
	_panel_box = VBoxContainer.new()
	_panel_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_panel_box.add_theme_constant_override("separation", 6)
	_panel_scroll.add_child(_panel_box)
	_overlay.hide()


func _open(title: String, title_color: Color, rows: Array, buttons: Array) -> void:
	_panel.custom_minimum_size.x = Screen.card_width(460)
	for child in _panel_box.get_children():
		_panel_box.remove_child(child)
		child.queue_free()
	var heading := _label(title, 30, title_color, true, 600)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_color_override("font_outline_color", Palette.OUTLINE)
	heading.add_theme_constant_override("outline_size", 9)
	_panel_box.add_child(heading)
	for row: Control in rows:
		if row:
			_panel_box.add_child(row)

	var first_button: Button = null
	var buttons_box := VBoxContainer.new()
	buttons_box.add_theme_constant_override("separation", 10)
	for entry: Array in buttons:
		var button := Button.new()
		button.text = entry[0]
		button.custom_minimum_size = Vector2(0, 44)
		button.pressed.connect(entry[1])
		buttons_box.add_child(button)
		if first_button == null:
			first_button = button
	if buttons_box.get_child_count() > 0:
		var gap := Control.new()
		gap.custom_minimum_size = Vector2(0, 4)
		_panel_box.add_child(gap)
		_panel_box.add_child(buttons_box)
		UiTheme.make_primary(first_button)
	_overlay.show()
	_fit_panel.call_deferred()
	_pop_in.call_deferred()
	if first_button:
		first_button.grab_focus.call_deferred()


## Tinggi kartu mengikuti isinya, maksimal setinggi layar.
func _fit_panel() -> void:
	var available := get_viewport().get_visible_rect().size.y - 24.0 - 44.0
	_panel_scroll.custom_minimum_size.y = minf(_panel_box.get_combined_minimum_size().y, maxf(160.0, available))
	_panel_scroll.scroll_vertical = 0


func _pop_in() -> void:
	# Kartu muncul memantul kecil.
	if Accessibility.reduce_motion:
		return
	_panel.pivot_offset = _panel.size / 2.0
	_panel.scale = Vector2(0.85, 0.85)
	var tween := _panel.create_tween()
	tween.tween_property(_panel, "scale", Vector2.ONE, 0.25) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _label(text: String, size: int, color := Palette.TEXT, wrap := true, weight := 500) -> Label:
	var label := Label.new()
	label.text = text
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if wrap:
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if weight != 500:
		label.add_theme_font_override("font", UiTheme.font(weight))
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label


func _quote(comment: String, customer: String) -> Control:
	var box := PanelContainer.new()
	var style := UiTheme.pill(Color.WHITE)
	style.set_corner_radius_all(16)
	style.set_content_margin_all(10)
	box.add_theme_stylebox_override("panel", style)
	var label := _label("\"%s\"\n- %s" % [tr(comment), customer], 16, Palette.TEXT, true, 500)
	box.add_child(label)
	return box


func _pill(content: Control, fill: Color) -> PanelContainer:
	var pill := PanelContainer.new()
	pill.add_theme_stylebox_override("panel", UiTheme.pill(fill))
	pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pill.add_child(content)
	return pill


func _package_icon(size: Vector2) -> Control:
	var texture := SpriteLibrary.texture("package_%s" % _day.package.id)
	if texture == null:
		var box := ColorRect.new()
		box.color = _day.package.color
		box.custom_minimum_size = size * 0.6
		return box
	var icon := TextureRect.new()
	icon.texture = texture
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = size
	return icon


## "Ambil di: <pengirim>" (hari dengan titik jemput), dengan gambar kios kecil.
func _pickup_row() -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.visible = _has_pickup
	var stall := SpriteLibrary.hires("pickup_stall", 1.0)
	if stall:
		var picture := TextureRect.new()
		picture.texture = stall
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.custom_minimum_size = Vector2(44, 44)
		row.add_child(picture)
	var label := _label(tr("Ambil di: %s") % tr(_day.sender_name), 17)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
	return row


## "Antar ke: <nama>" dengan potret kecil pelanggan.
func _customer_row() -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var portrait := SpriteLibrary.hires("customer_%s" % _day.customer_id, 1.0)
	if portrait:
		var picture := TextureRect.new()
		picture.texture = portrait
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.custom_minimum_size = Vector2(44, 44)
		row.add_child(picture)
	# Label di dalam HBox harus melebar; tanpa ini lebarnya 0 dan teks pecah per huruf.
	var label := _label(tr("Antar ke: %s") % _day.customer_name, 17)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
	return row


func _package_picture(broken := false) -> Control:
	var icon := _package_icon(Vector2(96, 72))
	if icon is TextureRect:
		(icon as TextureRect).texture = SpriteLibrary.hires("package_%s" % _day.package.id, 2.5)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	if broken:
		icon.modulate = Color(1, 1, 1, 0.45)
		icon.rotation_degrees = -12.0
		icon.pivot_offset = Vector2(48, 36)
	return icon


## Baris upah yang angkanya menghitung naik dari Rp0.
func _counting_money_row(caption: String, amount: int) -> Control:
	var row := _money_row(caption, 0, Palette.TEAL_DARK, 600)
	var value := row.get_child(1) as Label
	var tween := value.create_tween()
	tween.tween_interval(0.5)
	tween.tween_method(func(v: float) -> void: value.text = GameState.rupiah(roundi(v)),
			0.0, float(amount), 0.7).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	return row


func _money_row(caption: String, amount: int, color := Palette.TEXT, weight := 500) -> Control:
	var row := HBoxContainer.new()
	var left := _label(caption, 16, color, false, weight)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(left)
	row.add_child(_label(GameState.rupiah(amount), 16, color, false, weight))
	return row


func _stat_row(caption: String, value_text: String, color := Palette.TEXT, weight := 500) -> Control:
	var row := HBoxContainer.new()
	var left := _label(caption, 16, color, false, weight)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(left)
	var right := _label(value_text, 16, color, false, weight)
	right.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	row.add_child(right)
	return row


## Garis rute kecil di bar atas: titik Masbro bergerak menuju rumah pelanggan.
class RouteMeter extends Control:
	var value := 0.0:
		set(v):
			if not is_equal_approx(v, value):
				value = v
				queue_redraw()
	## Posisi titik jemput di rute (0–1); negatif = tidak ada / sudah diambil.
	var pickup := -1.0:
		set(v):
			pickup = v
			queue_redraw()

	func _init() -> void:
		custom_minimum_size = Vector2(70, 26)

	func _draw() -> void:
		var y := size.y / 2.0
		var left := 10.0
		var right := size.x - 14.0
		draw_line(Vector2(left, y), Vector2(right, y), Palette.CREAM_DARK, 8.0, true)
		var x := lerpf(left, right, value)
		draw_line(Vector2(left, y), Vector2(x, y), Palette.TEAL, 8.0, true)
		# Rumah tujuan di ujung kanan.
		draw_colored_polygon(PackedVector2Array([Vector2(right - 7, y - 1), Vector2(right, y - 9),
				Vector2(right + 7, y - 1)]), Palette.CORAL)
		draw_rect(Rect2(right - 5, y - 1, 10, 8), Palette.CREAM)
		draw_rect(Rect2(right - 5, y - 1, 10, 8), Palette.OUTLINE, false, 2.0)
		# Titik jemput paket: kotak cokelat kecil.
		if pickup >= 0.0:
			var px := lerpf(left, right, pickup)
			draw_rect(Rect2(px - 6, y - 6, 12, 12), Color("c98b52"))
			draw_rect(Rect2(px - 6, y - 6, 12, 12), Palette.OUTLINE, false, 2.0)
			draw_line(Vector2(px, y - 6), Vector2(px, y + 6), Palette.OUTLINE, 1.5)
		# Masbro.
		draw_circle(Vector2(x, y), 7.0, Palette.OUTLINE)
		draw_circle(Vector2(x, y), 5.0, Palette.YELLOW)


## Bintang rating digambar manual supaya tidak bergantung pada font emoji.
class StarRow extends Control:
	var stars := 0

	var _shown := 0
	var _pop := 1.0

	func _init(p_stars: int) -> void:
		stars = p_stars
		custom_minimum_size = Vector2(0, 46)

	func _ready() -> void:
		# Bintang muncul satu per satu sambil memantul.
		var tween := create_tween()
		for i in stars:
			tween.tween_interval(0.16)
			tween.tween_callback(_show_next_star)
			tween.tween_method(_set_pop, 1.6, 1.0, 0.18).set_trans(Tween.TRANS_BACK)

	func _show_next_star() -> void:
		_shown += 1
		AudioManager.play_sfx(&"star")

	func _set_pop(value: float) -> void:
		_pop = value
		queue_redraw()

	func _draw() -> void:
		var spacing := 50.0
		var start_x := size.x / 2.0 - spacing * 2.0
		for i in 5:
			var lit := i < _shown
			var scale := _pop if i == _shown - 1 else 1.0
			var points := _star_points(Vector2(start_x + i * spacing, 23), 19.0 * scale, 8.5 * scale)
			draw_colored_polygon(points, Palette.YELLOW if lit else Palette.CREAM_DARK)
			points.append(points[0])
			draw_polyline(points, Palette.OUTLINE, 3.0, true)

	func _star_points(center: Vector2, outer: float, inner: float) -> PackedVector2Array:
		var points := PackedVector2Array()
		for i in 10:
			var radius := outer if i % 2 == 0 else inner
			var angle := -PI / 2.0 + i * PI / 5.0
			points.append(center + Vector2(cos(angle), sin(angle)) * radius)
		return points
