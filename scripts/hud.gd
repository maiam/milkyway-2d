class_name Hud
extends CanvasLayer
## The on-screen interface, built in code: resources, objective, notices,
## action cards with costs and shortcuts, selection info, minimap and the
## pause/end overlay. All text in Brazilian Portuguese.
## See docs/domains/interface-e-controles.md.

const INK := Color("2a1b2e")
const CREAM := Color("fff6dc")

var game: Match
var input: PlayerInput
var cam: RtsCamera

var _wood: Label
var _gold: Label
var _clock: Label
var _raid: Label
var _notice: Label
var _notice_panel: PanelContainer
var _notice_tween: Tween
var _cards := {}
var _info: Label
var _info_panel: PanelContainer
var _pause_button: Button
var _overlay: Control
var _overlay_title: Label
var _overlay_text: Label
var _blockers: Array[Control] = []
var minimap: Minimap


func build() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = _theme()
	add_child(root)

	# Top left: resources, clock and objective.
	var top_left := _panel(Color("3b2a4a"))
	top_left.position = Vector2(12, 12)
	root.add_child(top_left)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 2)
	top_left.add_child(col)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	col.add_child(row)
	_wood = _resource(row, Color("b5763a"), "Madeira")
	_gold = _resource(row, Color("ffcc33"), "Ouro")
	_clock = Label.new()
	row.add_child(_clock)
	_raid = Label.new()
	_raid.add_theme_color_override("font_color", Color("ffb3a8"))
	_raid.add_theme_font_size_override("font_size", 15)
	col.add_child(_raid)
	var goal := Label.new()
	goal.text = "Objetivo: derrube o Forte dos lagartos, a nordeste."
	goal.add_theme_font_size_override("font_size", 15)
	goal.add_theme_color_override("font_color", Color("d9f7a8"))
	col.add_child(goal)
	_blockers.append(top_left)

	# Top right: match buttons.
	var top_right := HBoxContainer.new()
	top_right.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	top_right.position = Vector2(-12, 12)
	top_right.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	top_right.add_theme_constant_override("separation", 8)
	root.add_child(top_right)
	_pause_button = _button(top_right, "Pausar", Color("4f7bd9"), toggle_pause)
	_button(top_right, "Recomeçar", Color("d9774f"), _restart)
	_button(top_right, "Tela cheia", Color("6a5acd"), _fullscreen)
	_blockers.append(top_right)

	# Top center: notices.
	_notice_panel = _panel(Color("2a1b2e", 0.88))
	_notice_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_notice_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_notice_panel.position.y = 70
	_notice_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_notice = Label.new()
	_notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_notice.custom_minimum_size = Vector2(420, 0)
	_notice_panel.add_child(_notice)
	_notice_panel.visible = false
	root.add_child(_notice_panel)

	# Bottom left: minimap.
	var map_panel := _panel(Color("3b2a4a"))
	map_panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	map_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	map_panel.position = Vector2(12, -12)
	minimap = Minimap.new()
	minimap.custom_minimum_size = Vector2(176, 176)
	minimap.game = game
	minimap.cam = cam
	map_panel.add_child(minimap)
	root.add_child(map_panel)
	_blockers.append(map_panel)

	# Bottom center: action cards.
	var cards := HBoxContainer.new()
	cards.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	cards.grow_horizontal = Control.GROW_DIRECTION_BOTH
	cards.grow_vertical = Control.GROW_DIRECTION_BEGIN
	cards.position.y = -12
	cards.add_theme_constant_override("separation", 8)
	root.add_child(cards)
	for kind in ["worker", "knight", "archer", "tower"]:
		_cards[kind] = _card(cards, kind)
	_button(cards, "Exército\n(A)", Color("3d8bff"), input.select_army).custom_minimum_size = Vector2(92, 86)
	_blockers.append(cards)

	# Bottom right: selection.
	_info_panel = _panel(Color("3b2a4a"))
	_info_panel.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_info_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_info_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_info_panel.position = Vector2(-12, -12)
	_info = Label.new()
	_info.custom_minimum_size = Vector2(210, 0)
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_info_panel.add_child(_info)
	root.add_child(_info_panel)
	_blockers.append(_info_panel)

	# Pause and end overlay.
	_overlay = ColorRect.new()
	_overlay.color = Color(0.08, 0.05, 0.12, 0.55)
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.visible = false
	root.add_child(_overlay)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.add_child(center)
	var box := _panel(Color("3b2a4a"))
	center.add_child(box)
	var col2 := VBoxContainer.new()
	col2.alignment = BoxContainer.ALIGNMENT_CENTER
	col2.add_theme_constant_override("separation", 12)
	box.add_child(col2)
	_overlay_title = Label.new()
	_overlay_title.add_theme_font_size_override("font_size", 40)
	_overlay_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col2.add_child(_overlay_title)
	_overlay_text = Label.new()
	_overlay_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col2.add_child(_overlay_text)
	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation", 10)
	col2.add_child(buttons)
	_button(buttons, "Continuar", Color("4f7bd9"), toggle_pause).name = "Resume"
	_button(buttons, "Jogar de novo", Color("3fae4f"), _restart)

	game.resources_changed.connect(_refresh)
	game.notice.connect(show_notice)
	game.ended.connect(_on_ended)
	input.selection_changed.connect(_on_selection)
	_on_selection([], null)
	_refresh()
	show_notice("Selecione um operário e dê uma ordem sobre uma árvore ou um veio de ouro.")


func blocks(screen: Vector2) -> bool:
	if _overlay.visible:
		return true
	for c in _blockers:
		if c.visible and c.get_global_rect().grow(4).has_point(screen):
			return true
	return false


func _process(_delta: float) -> void:
	if game == null or game.keep == null:
		return
	var t := int(game.time)
	_clock.text = "%d:%02d" % [t / 60, t % 60]
	if game.over:
		_raid.text = ""
	else:
		var left := maxi(0, ceili(game.next_raid - game.time))
		_raid.text = "Próximo ataque lagarto em %ds" % left
	for kind in _cards:
		var card: Button = _cards[kind]
		card.disabled = game.over or not game.can_afford(kind)
	if input.focus_entity or not input.selection.is_empty():
		_on_selection(input.selection, input.focus_entity)


func _refresh() -> void:
	var bank: Dictionary = game.resources.get(Rules.PLAYER, {"wood": 0, "gold": 0})
	_wood.text = "Madeira %d" % bank.wood
	_gold.text = "Ouro %d" % bank.gold


func show_notice(text: String) -> void:
	_notice.text = text
	_notice_panel.visible = true
	_notice_panel.modulate.a = 1.0
	if _notice_tween:
		_notice_tween.kill()
	_notice_tween = create_tween()
	_notice_tween.tween_interval(4.5)
	_notice_tween.tween_property(_notice_panel, "modulate:a", 0.0, 0.6)


func try_buy(kind: String) -> void:
	if kind == "tower":
		input.start_placement()
		return
	if not game.buy(kind):
		show_notice("Recursos insuficientes: %s custa %s." % [Rules.display_name(kind), Rules.cost_text(kind)])


func toggle_pause() -> void:
	if game.over:
		return
	game.paused = not game.paused
	_pause_button.text = "Continuar" if game.paused else "Pausar"
	_overlay.visible = game.paused
	_overlay_title.text = "Partida pausada"
	_overlay_text.text = "Espaço ou Continuar volta ao jogo."
	_overlay.find_child("Resume", true, false).visible = true


func _on_ended(victory: bool) -> void:
	input.cancel_placement(true)
	_overlay.visible = true
	_overlay_title.text = "O vale é seu!" if victory else "O posto caiu"
	_overlay_text.text = "O Forte dos lagartos foi derrubado." if victory else "Os homens-lagarto derrubaram o Posto do Alvorecer."
	_overlay.find_child("Resume", true, false).visible = false


func _restart() -> void:
	_overlay.visible = false
	_pause_button.text = "Pausar"
	input.cancel_placement(true)
	input.select([])
	game.start()
	minimap.refresh()
	cam.look_at_ground(game.keep.pos + Vector2(6, -4))


func _fullscreen() -> void:
	var mode := DisplayServer.window_get_mode()
	if mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


func _on_selection(units: Array[Entity], focus: Entity) -> void:
	var e := focus
	if e == null and units.is_empty():
		_info.text = "Nada selecionado.\nClique ou toque num operário."
		return
	if e == null:
		var counts := {}
		for u in units:
			counts[u.display_name()] = counts.get(u.display_name(), 0) + 1
		var parts: Array[String] = []
		for name in counts:
			parts.append("%d %s" % [counts[name], name])
		_info.text = "%d unidades\n%s" % [units.size(), ", ".join(parts)]
		return
	var lines: Array[String] = [e.display_name()]
	if e.category == Entity.Kind.MINE:
		lines.append("Ouro restante: %d" % e.stock)
	else:
		lines.append("Vida %d / %d" % [ceili(e.health), e.max_health])
		lines.append(Rules.FACTION_NAMES.get(e.side, ""))
	if e.is_unit() and e.data.gatherer:
		if e.cargo > 0:
			lines.append("Carregando %d de %s" % [e.cargo, "madeira" if e.cargo_type == "wood" else "ouro"])
		lines.append(_order_text(e))
	elif e.is_unit():
		lines.append(_order_text(e))
	_info.text = "\n".join(lines)


func _order_text(e: Entity) -> String:
	match e.order:
		"gather":
			return "Coletando " + ("madeira" if e.resource == "wood" else "ouro")
		"deliver":
			return "Levando recursos ao posto"
		"attack":
			return "Atacando"
		"move":
			return "Andando"
	return "Parado"


# --- Widgets ---------------------------------------------------------------

func _theme() -> Theme:
	var theme := Theme.new()
	theme.default_font_size = 18
	theme.set_color("font_color", "Label", CREAM)
	theme.set_color("font_outline_color", "Label", INK)
	theme.set_constant("outline_size", "Label", 5)
	theme.set_color("font_color", "Button", CREAM)
	theme.set_color("font_outline_color", "Button", INK)
	theme.set_constant("outline_size", "Button", 5)
	theme.set_color("font_disabled_color", "Button", Color(1, 1, 1, 0.55))
	return theme


func _style(bg: Color, radius := 14) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.set_corner_radius_all(radius)
	s.set_border_width_all(3)
	s.border_color = INK
	s.shadow_color = Color(0, 0, 0, 0.35)
	s.shadow_size = 0
	s.shadow_offset = Vector2(0, 4)
	s.content_margin_left = 12
	s.content_margin_right = 12
	s.content_margin_top = 8
	s.content_margin_bottom = 8
	return s


func _panel(bg: Color) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _style(bg))
	return p


func _resource(parent: Control, color: Color, _name: String) -> Label:
	var dot := Panel.new()
	dot.custom_minimum_size = Vector2(18, 18)
	var s := _style(color, 9)
	s.set_border_width_all(2)
	dot.add_theme_stylebox_override("panel", s)
	var box := HBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	var center := CenterContainer.new()
	center.add_child(dot)
	box.add_child(center)
	var label := Label.new()
	box.add_child(label)
	parent.add_child(box)
	return label


func _button(parent: Control, text: String, color: Color, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	var normal := _style(color)
	normal.border_width_bottom = 6
	var hover := _style(color.lightened(0.15))
	hover.border_width_bottom = 6
	var pressed := _style(color.darkened(0.1))
	pressed.content_margin_top = 11
	pressed.content_margin_bottom = 5
	var disabled := _style(color.lerp(Color("6b6470"), 0.7))
	disabled.border_width_bottom = 6
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("disabled", disabled)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.pressed.connect(action)
	parent.add_child(b)
	return b


func _card(parent: Control, kind: String) -> Button:
	var colors := {"worker": Color("e8962a"), "knight": Color("4f7bd9"), "archer": Color("3fae4f"), "tower": Color("8a6a4a")}
	var b := _button(parent, "%s (%s)\n%s" % [Rules.display_name(kind), Rules.HOTKEYS[kind], Rules.cost_text(kind)],
		colors[kind], try_buy.bind(kind))
	b.custom_minimum_size = Vector2(150, 86)
	b.add_theme_font_size_override("font_size", 16)
	b.tooltip_text = "Treinar" if kind != "tower" else "Construir perto do posto"
	return b
