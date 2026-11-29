extends Control
## Masbro Shop (GDD bagian 12): kustomisasi kosmetik Masbro dengan koin dari pengiriman.
## Ketuk item milik sendiri = pakai/lepas. Ketuk item lain = coba di pratinjau, lalu beli lewat
## tombol aksi (tidak ada pembelian tak sengaja). Item Legend (Cosmetic IAP) bisa dicoba, belum dijual.

var _slot: int = Cosmetics.Slot.OUTFIT
## Item yang sedang dilihat di panel detail dan dicoba di pratinjau.
var _selected := &""
var _wallet_label: Label
var _grid: GridContainer
var _scroll: ScrollContainer
var _tabs: Array[Button] = []
var _preview_holder: Node2D
var _preview_body: AnimatedSprite2D
var _preview_accessories: Node2D
var _try_label: Label
var _detail_name: Label
var _detail_tier: Label
var _detail_tier_pill: PanelContainer
var _detail_desc: Label
var _action: Button
var _message: Label


func _ready() -> void:
	AudioManager.play_music(&"menu")
	add_child(MenuBackdrop.new())

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var card := PanelContainer.new()
	var card_style := UiTheme.card()
	card_style.set_content_margin_all(16)
	card.add_theme_stylebox_override("panel", card_style)
	center.add_child(card)
	var column := VBoxContainer.new()
	column.custom_minimum_size = Vector2(Screen.card_width(620, 28), 0)
	column.add_theme_constant_override("separation", 8)
	card.add_child(column)

	var header := HBoxContainer.new()
	column.add_child(header)
	var title := Label.new()
	title.text = "MASBRO SHOP"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_override("font", UiTheme.font(600))
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Palette.YELLOW)
	title.add_theme_color_override("font_outline_color", Palette.OUTLINE)
	title.add_theme_constant_override("outline_size", 9)
	header.add_child(title)
	header.add_child(_wallet_pill())

	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 4)
	column.add_child(tabs)
	for slot: int in Cosmetics.SLOT_ORDER:
		var tab := Button.new()
		tab.text = Cosmetics.SLOT_NAMES[slot]
		tab.toggle_mode = true
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab.clip_text = true
		tab.custom_minimum_size = Vector2(0, 40)
		tab.add_theme_font_size_override("font_size", 14 if Screen.is_compact() else 16)
		for state in ["normal", "hover", "pressed", "hover_pressed"]:
			var box := UiTheme.pill(Palette.TEAL if state.contains("pressed") else Palette.CREAM_DARK)
			box.content_margin_left = 4
			box.content_margin_right = 4
			tab.add_theme_stylebox_override(state, box)
		tab.add_theme_color_override("font_pressed_color", Palette.WHITE)
		tab.add_theme_color_override("font_hover_pressed_color", Palette.WHITE)
		tab.pressed.connect(_select_slot.bind(slot))
		tabs.add_child(tab)
		_tabs.append(tab)

	var body: BoxContainer = VBoxContainer.new() if Screen.is_compact() else HBoxContainer.new()
	body.add_theme_constant_override("separation", 10)
	column.add_child(body)
	body.add_child(_build_preview())

	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.custom_minimum_size = Vector2(0, 216 if Screen.is_compact() else 230)
	body.add_child(_scroll)
	_grid = GridContainer.new()
	_grid.columns = 2
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.add_theme_constant_override("h_separation", 6)
	_grid.add_theme_constant_override("v_separation", 6)
	_scroll.add_child(_grid)

	column.add_child(_build_detail())

	_message = Label.new()
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_message.add_theme_color_override("font_color", Palette.TEXT_SOFT)
	_message.add_theme_font_size_override("font_size", 14)
	_message.text = "Semua item kosmetik murni: tidak mengubah kecepatan atau ketahanan paket."
	column.add_child(_message)

	var back := Button.new()
	back.text = "Kembali"
	back.custom_minimum_size = Vector2(0, 44)
	back.pressed.connect(Transition.change_scene.bind(GameState.MENU_SCENE))
	column.add_child(back)

	_select_slot(Cosmetics.Slot.OUTFIT)
	back.grab_focus.call_deferred()


func _wallet_pill() -> Control:
	var pill := PanelContainer.new()
	pill.add_theme_stylebox_override("panel", UiTheme.pill(Palette.CREAM_DARK))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	pill.add_child(row)
	var coin := TextureRect.new()
	coin.texture = SpriteLibrary.hires("icon_coin", 1.0)
	coin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	coin.custom_minimum_size = Vector2(24, 24)
	coin.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(coin)
	_wallet_label = Label.new()
	_wallet_label.add_theme_font_override("font", UiTheme.font(600))
	_wallet_label.add_theme_font_size_override("font_size", 20)
	row.add_child(_wallet_label)
	return pill


## Masbro besar yang memakai item terpasang, ditambah item yang sedang dicoba.
func _build_preview() -> Control:
	var box := PanelContainer.new()
	var style := UiTheme.card(Palette.SKY, Palette.OUTLINE)
	style.set_content_margin_all(6)
	box.add_theme_stylebox_override("panel", style)
	var compact := Screen.is_compact()
	box.custom_minimum_size = Vector2(200, 150 if compact else 230)
	box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var anchor := Control.new()
	box.add_child(anchor)
	_preview_holder = Node2D.new()
	var zoom := 2.4 if compact else 3.4
	_preview_holder.scale = Vector2(zoom, zoom)
	# Masbro 48 x 48 di tengah kotak; jeruk/topi tinggi diberi ruang di atas.
	_preview_holder.position = Vector2(94 - 24 * zoom, (150.0 if compact else 230.0) - 12 - 46 * zoom)
	anchor.add_child(_preview_holder)
	var frames := SpriteLibrary.frames({&"idle": "masbro_idle", &"walk": "masbro_walk"}, Vector2i(48, 48), 6.0)
	if frames:
		_preview_body = SpriteLibrary.animated(frames)
		_preview_holder.add_child(_preview_body)
		_preview_body.play(&"idle")
		_preview_body.frame_changed.connect(func() -> void:
			if _preview_accessories:
				Cosmetics.sync_bob(_preview_accessories, _preview_body))
	_try_label = Label.new()
	_try_label.text = "Mencoba"
	_try_label.add_theme_font_override("font", UiTheme.font(600))
	_try_label.add_theme_font_size_override("font_size", 13)
	_try_label.add_theme_color_override("font_color", Palette.WHITE)
	_try_label.add_theme_color_override("font_outline_color", Palette.OUTLINE)
	_try_label.add_theme_constant_override("outline_size", 5)
	_try_label.position = Vector2(4, 0)
	anchor.add_child(_try_label)
	return box


## Panel detail item terpilih: nama, tier, deskripsi, dan tombol aksi.
func _build_detail() -> Control:
	var panel := PanelContainer.new()
	var style := UiTheme.pill(Color.WHITE)
	style.set_corner_radius_all(16)
	style.set_content_margin_all(10)
	panel.add_theme_stylebox_override("panel", style)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	panel.add_child(row)
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 2)
	row.add_child(info)
	var title_row := HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 8)
	info.add_child(title_row)
	_detail_name = Label.new()
	_detail_name.add_theme_font_override("font", UiTheme.font(600))
	_detail_name.add_theme_font_size_override("font_size", 17)
	_detail_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_row.add_child(_detail_name)
	_detail_tier_pill = PanelContainer.new()
	_detail_tier_pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_detail_tier = Label.new()
	_detail_tier.add_theme_font_override("font", UiTheme.font(600))
	_detail_tier.add_theme_font_size_override("font_size", 12)
	_detail_tier.add_theme_color_override("font_color", Palette.WHITE)
	_detail_tier_pill.add_child(_detail_tier)
	title_row.add_child(_detail_tier_pill)
	_detail_desc = Label.new()
	_detail_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail_desc.add_theme_font_size_override("font_size", 13)
	_detail_desc.add_theme_color_override("font_color", Palette.TEXT_SOFT)
	info.add_child(_detail_desc)
	_action = Button.new()
	_action.custom_minimum_size = Vector2(130, 46)
	_action.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_action.add_theme_font_size_override("font_size", 16)
	_action.pressed.connect(_on_action_pressed)
	row.add_child(_action)
	return panel


func _refresh_preview() -> void:
	if _preview_accessories:
		_preview_accessories.queue_free()
	var ids := GameState.equipped_ids()
	var trying := _is_trying()
	if trying:
		var slot: int = Cosmetics.item(_selected)["slot"]
		ids = ids.filter(func(id: StringName) -> bool: return Cosmetics.item(id)["slot"] != slot)
		ids.append(_selected)
	_try_label.visible = trying
	_preview_accessories = Cosmetics.dress(_preview_holder, ids)
	if _preview_body:
		Cosmetics.sync_bob(_preview_accessories, _preview_body)


## Item terpilih belum dimiliki: sedang dicoba di pratinjau, belum terpasang.
func _is_trying() -> bool:
	return _selected != &"" and not _selected in GameState.owned


func _select_slot(slot: int) -> void:
	_slot = slot
	for i in _tabs.size():
		_tabs[i].button_pressed = Cosmetics.SLOT_ORDER[i] == slot
	# Pilih item yang sedang dipakai di slot ini, atau item pertama.
	var items := Cosmetics.items_for(slot)
	_selected = GameState.equipped.get(slot, items[0]["id"] if not items.is_empty() else &"")
	_scroll.scroll_vertical = 0
	_refresh_all()


func _refresh_all() -> void:
	_wallet_label.text = str(GameState.wallet)
	for child in _grid.get_children():
		child.queue_free()
	for entry: Dictionary in Cosmetics.items_for(_slot):
		_grid.add_child(_item_button(entry))
	_refresh_detail()
	_refresh_preview()


func _status_text(entry: Dictionary) -> String:
	var id: StringName = entry["id"]
	if GameState.equipped.get(entry["slot"]) == id:
		return tr("Dipakai")
	if id in GameState.owned:
		return tr("Milikmu")
	match entry["tier"]:
		Cosmetics.Tier.LEGEND:
			return tr("Eksklusif")
		Cosmetics.Tier.FREE:
			return tr("Terkunci")
	return tr("%d koin") % entry["price"]


func _item_button(entry: Dictionary) -> Button:
	var id: StringName = entry["id"]
	var owned: bool = id in GameState.owned
	var worn: bool = GameState.equipped.get(entry["slot"]) == id
	var tier_color: Color = Cosmetics.TIER_COLORS[entry["tier"]]
	var button := Button.new()
	button.custom_minimum_size = Vector2(0, 62)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.icon = Cosmetics.icon(id)
	button.expand_icon = true
	button.add_theme_constant_override("icon_max_width", 40)
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	button.clip_text = true
	button.add_theme_font_size_override("font_size", 14)
	button.text = "%s\n%s" % [tr(entry["name"]), _status_text(entry)]
	button.tooltip_text = tr(entry["name"])
	var fill := Palette.TEAL if worn else (Palette.CREAM if owned else Color("fffaf0"))
	for state in ["normal", "hover", "pressed"]:
		var box := UiTheme.pill(fill.lightened(0.12) if state == "hover" else fill)
		box.set_corner_radius_all(14)
		box.content_margin_left = 8
		box.content_margin_right = 6
		# Garis kiri berwarna tier (Free/Standard/Rare/Legend).
		box.border_width_left = 7
		box.border_color = tier_color
		if id == _selected:
			box.border_width_top = 4
			box.border_width_right = 4
			box.border_width_bottom = 4
		button.add_theme_stylebox_override(state, box)
	if worn:
		for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			button.add_theme_color_override(state, Palette.WHITE)
	elif not owned and (entry["tier"] != Cosmetics.Tier.STANDARD and entry["tier"] != Cosmetics.Tier.RARE
			or GameState.wallet < entry["price"]):
		button.modulate = Color(1, 1, 1, 0.72)
	button.pressed.connect(_on_item_pressed.bind(id))
	return button


func _refresh_detail() -> void:
	var entry := Cosmetics.item(_selected)
	if entry.is_empty():
		return
	_detail_name.text = tr(entry["name"])
	_detail_tier.text = tr(Cosmetics.TIER_NAMES[entry["tier"]])
	_detail_tier_pill.add_theme_stylebox_override("panel", UiTheme.pill(Cosmetics.TIER_COLORS[entry["tier"]]))
	var desc := tr(entry["desc"])
	var hides: Array = entry.get("hides", [])
	if not hides.is_empty():
		var names := hides.map(func(slot: int) -> String: return tr(Cosmetics.SLOT_NAMES[slot]))
		desc += " " + tr("(Menutupi: %s)") % ", ".join(names)
	_detail_desc.text = desc

	var id: StringName = entry["id"]
	_action.disabled = false
	UiTheme.reset_button(_action)
	if id in GameState.owned:
		var worn: bool = GameState.equipped.get(entry["slot"]) == id
		_action.text = tr("Lepas") if worn else tr("Pakai")
		if not worn:
			UiTheme.make_accent(_action)
	elif entry["tier"] == Cosmetics.Tier.FREE:
		_action.text = tr("Terkunci")
		_action.disabled = true
		_detail_desc.text = desc + "\n" + tr("Cara membuka: %s") % tr(Cosmetics.unlock_text(id))
	elif entry["tier"] == Cosmetics.Tier.LEGEND:
		_action.text = tr("Segera Hadir")
		_action.disabled = true
		_detail_desc.text = desc + "\n" + tr("Item Legend akan tersedia lewat pembelian dalam aplikasi di versi Play Store.")
	else:
		_action.text = tr("Beli %d koin") % entry["price"]
		UiTheme.make_primary(_action)
	_action.add_theme_font_size_override("font_size", 16)
	_action.custom_minimum_size = Vector2(130, 46)


func _on_item_pressed(id: StringName) -> void:
	_selected = id
	if id in GameState.owned:
		_toggle(id)
		return
	var entry := Cosmetics.item(id)
	match entry["tier"]:
		Cosmetics.Tier.FREE:
			_message.text = tr("Terkunci. %s untuk membukanya.") % tr(Cosmetics.unlock_text(id))
		Cosmetics.Tier.LEGEND:
			_message.text = tr("Item eksklusif. Sementara ini bisa dicoba di pratinjau.")
		_:
			_message.text = tr("Sedang mencoba %s. Tekan Beli kalau suka.") % tr(entry["name"])
	AudioManager.play_sfx(&"pickup")
	_refresh_all()


func _on_action_pressed() -> void:
	var entry := Cosmetics.item(_selected)
	if entry.is_empty():
		return
	if _selected in GameState.owned:
		_toggle(_selected)
		return
	if not GameState.buy(_selected):
		if GameState.wallet < entry["price"]:
			_message.text = tr("Koin belum cukup. Butuh %d koin lagi.") % (entry["price"] - GameState.wallet)
		AudioManager.play_sfx(&"hit")
		return
	GameState.toggle_equip(_selected)
	_message.text = tr("%s terbeli dan langsung dipakai!") % tr(entry["name"])
	AudioManager.play_sfx(&"delivery")
	_refresh_all()


func _toggle(id: StringName) -> void:
	var entry := Cosmetics.item(id)
	var removed := GameState.toggle_equip(id)
	if GameState.equipped.get(entry["slot"]) == id:
		_message.text = tr("%s dipakai.") % tr(entry["name"])
		if removed != &"":
			_message.text += " " + tr("%s dilepas supaya terlihat.") % tr(Cosmetics.item(removed)["name"])
	else:
		_message.text = tr("%s dilepas.") % tr(entry["name"])
	AudioManager.play_sfx(&"star")
	_refresh_all()
