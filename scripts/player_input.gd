class_name PlayerInput
extends Node
## Mouse, keyboard and touch: selection, orders, tower placement and the
## camera. See docs/domains/interface-e-controles.md for the control table.

signal selection_changed(units: Array[Entity], focus: Entity)
signal placing_changed(active: bool)

const DRAG_THRESHOLD := 10.0
const TAP_THRESHOLD := 14.0

var game: Match
var cam: RtsCamera
var hud: Hud
var fx: Effects

var selection: Array[Entity] = []
var focus_entity: Entity = null
var placing := false
var last_was_touch := false
var _mouse_seen := false # edge scrolling waits for a real mouse move

var _box_start := Vector2.ZERO
var _box_active := false
var _left_down := false
var _middle_down := false
var _middle_last := Vector2.ZERO
var _touches := {} # index -> position
var _touch_start := {} # index -> position
var _touch_panned := false
var _pinch_distance := 0.0
var _pinch_anchor := Vector2.ZERO
var _hover_screen := Vector2.ZERO


func box_rect() -> Rect2:
	if not _box_active:
		return Rect2()
	return Rect2(_box_start, _hover_screen - _box_start).abs()


func _process(delta: float) -> void:
	_drop_dead()
	if game.paused:
		return
	var dir := Vector2.ZERO
	if Input.is_key_pressed(KEY_LEFT):
		dir.x -= 1
	if Input.is_key_pressed(KEY_RIGHT):
		dir.x += 1
	if Input.is_key_pressed(KEY_UP):
		dir.y -= 1
	if Input.is_key_pressed(KEY_DOWN):
		dir.y += 1
	if _mouse_seen and not last_was_touch and not _left_down and not _middle_down and DisplayServer.window_is_focused():
		var size := get_viewport().get_visible_rect().size
		var m := get_viewport().get_mouse_position()
		var inside := Rect2(Vector2.ZERO, size).has_point(m)
		if inside and not hud.blocks(m):
			if m.x < RtsCamera.EDGE_MARGIN:
				dir.x -= 1
			elif m.x > size.x - RtsCamera.EDGE_MARGIN:
				dir.x += 1
			if m.y < RtsCamera.EDGE_MARGIN:
				dir.y -= 1
			elif m.y > size.y - RtsCamera.EDGE_MARGIN:
				dir.y += 1
	cam.move_by(dir, delta)
	if placing:
		_update_ghost(_hover_screen)


func _drop_dead() -> void:
	var before := selection.size()
	selection = selection.filter(func(e: Entity) -> bool: return is_instance_valid(e) and e.alive)
	if focus_entity and (not is_instance_valid(focus_entity) or not focus_entity.alive):
		focus_entity = null
		before = -1
	if selection.size() != before:
		_emit_selection()


# --- Keyboard --------------------------------------------------------------

func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	match key.keycode:
		KEY_SPACE:
			hud.toggle_pause()
		KEY_ESCAPE:
			if placing:
				cancel_placement()
			else:
				select([])
		KEY_A:
			select_army()
		KEY_E:
			start_placement()
		_:
			for kind in Rules.HOTKEYS:
				if Rules.HOTKEYS[kind] == OS.get_keycode_string(key.keycode) and kind != "tower":
					hud.try_buy(kind)


# --- Pointer ---------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		last_was_touch = true
		_touch(event)
		return
	if event is InputEventMouse and event.device == InputEvent.DEVICE_ID_EMULATION:
		return # touch already handled above
	if event is InputEventMouseMotion:
		last_was_touch = false
		_mouse_seen = true
		_hover_screen = event.position
		if _middle_down:
			cam.pan_screen(_middle_last, event.position)
			_middle_last = event.position
		if _left_down and not _box_active and event.position.distance_to(_box_start) > DRAG_THRESHOLD:
			_box_active = true
		return
	var mb := event as InputEventMouseButton
	if mb == null:
		return
	last_was_touch = false
	_hover_screen = mb.position
	match mb.button_index:
		MOUSE_BUTTON_WHEEL_UP:
			if mb.pressed:
				cam.zoom_at(0.88, mb.position)
		MOUSE_BUTTON_WHEEL_DOWN:
			if mb.pressed:
				cam.zoom_at(1.14, mb.position)
		MOUSE_BUTTON_MIDDLE:
			_middle_down = mb.pressed
			_middle_last = mb.position
		MOUSE_BUTTON_LEFT:
			if mb.pressed:
				if placing:
					_place_at(mb.position)
					return
				_left_down = true
				_box_start = mb.position
				_box_active = false
			elif _left_down:
				_left_down = false
				if _box_active:
					_box_select(box_rect(), mb.shift_pressed)
					_box_active = false
				else:
					_click_select(mb.position, mb.shift_pressed)
		MOUSE_BUTTON_RIGHT:
			if mb.pressed:
				if placing:
					cancel_placement()
				else:
					_command(mb.position)


func _touch(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		if t.pressed:
			if _touches.is_empty() and hud.blocks(t.position):
				return
			_touches[t.index] = t.position
			_touch_start[t.index] = t.position
			if _touches.size() == 1:
				_touch_panned = false
			elif _touches.size() == 2:
				_touch_panned = true
				_start_pinch()
		else:
			if not _touches.has(t.index):
				return
			var start: Vector2 = _touch_start[t.index]
			_touches.erase(t.index)
			_touch_start.erase(t.index)
			if _touches.size() == 1:
				_start_pinch()
			if _touches.is_empty() and not _touch_panned and t.position.distance_to(start) < TAP_THRESHOLD:
				_tap(t.position)
		return
	var d := event as InputEventScreenDrag
	if not _touches.has(d.index):
		return
	var previous: Vector2 = _touches[d.index]
	_touches[d.index] = d.position
	if _touches.size() == 1:
		if not _touch_panned and d.position.distance_to(_touch_start[d.index]) > TAP_THRESHOLD:
			_touch_panned = true
		if _touch_panned:
			cam.pan_screen(previous, d.position)
	elif _touches.size() >= 2:
		var pts: Array = _touches.values()
		var mid: Vector2 = (pts[0] + pts[1]) * 0.5
		var dist: float = pts[0].distance_to(pts[1])
		if _pinch_distance > 1.0 and dist > 1.0:
			cam.view_size *= _pinch_distance / dist
			cam._apply()
		cam.keep_under(_pinch_anchor, mid)
		_pinch_distance = dist


func _start_pinch() -> void:
	var pts: Array = _touches.values()
	if pts.size() >= 2:
		var mid: Vector2 = (pts[0] + pts[1]) * 0.5
		_pinch_distance = pts[0].distance_to(pts[1])
		var anchor: Variant = cam.ground_point(mid)
		_pinch_anchor = anchor if anchor != null else cam.focus
	elif pts.size() == 1:
		_pinch_distance = 0.0


## A tap selects your own unit, otherwise it gives the selected units an order.
func _tap(screen: Vector2) -> void:
	_hover_screen = screen
	if placing:
		_place_at(screen)
		return
	var p: Variant = pick_point(screen)
	if p == null:
		return
	var e := game.entity_at(p, 0.45)
	if e and e.side == Rules.PLAYER and e.is_unit():
		select([e])
		return
	if not selection.is_empty():
		_command(screen)
	else:
		_click_select(screen, false)


# --- Selection and orders --------------------------------------------------

## Ground point for a click. Everything stands up above its foot point in
## the isometric view, so a click on a unit's body or on the upper part of a
## building picks it instead of the ground behind it; the frontmost wins.
func pick_point(screen: Vector2) -> Variant:
	var p: Variant = cam.ground_point(screen)
	if p != null and game.entity_at(p, 0.3) != null:
		return p
	var best: Entity = null
	var best_depth := -INF
	for e in game.entities:
		if not e.alive:
			continue
		if _screen_box(e).has_point(screen):
			var depth := e.pos.x + e.pos.y
			if depth > best_depth:
				best = e
				best_depth = depth
	return best.pos if best else p


## Screen rectangle around an entity's drawing: its footprint (or foot
## circle) on the ground up to the top of its art.
func _screen_box(e: Entity) -> Rect2:
	var top := cam.map_to_screen(e.pos, e.top_height())
	if e.is_unit():
		var foot := cam.map_to_screen(e.pos, 0.0)
		var half := Iso.ground_ellipse(e.radius * 1.2).x * cam.scale_factor()
		return Rect2(Vector2(foot.x - half, top.y), Vector2(half * 2.0, foot.y - top.y)).grow(4.0)
	var lo := Vector2(e.cell)
	var hi := lo + Vector2(e.extent, e.extent)
	var box := Rect2(cam.map_to_screen(lo, 0.0), Vector2.ZERO)
	for c: Vector2 in [Vector2(hi.x, lo.y), hi, Vector2(lo.x, hi.y)]:
		box = box.expand(cam.map_to_screen(c, 0.0))
	return box.expand(top)


func select(units: Array[Entity], info: Entity = null) -> void:
	for e in selection:
		if is_instance_valid(e):
			e.set_selected(false)
	if focus_entity and is_instance_valid(focus_entity):
		focus_entity.set_selected(false)
	selection = units
	focus_entity = info if info else (units[0] if units.size() == 1 else null)
	for e in selection:
		e.set_selected(true)
	if focus_entity:
		focus_entity.set_selected(true)
	_emit_selection()


func _emit_selection() -> void:
	selection_changed.emit(selection, focus_entity)


func select_army() -> void:
	var army: Array[Entity] = []
	for u in game.units_of(Rules.PLAYER):
		if not u.data.gatherer:
			army.append(u)
	if army.is_empty():
		army = game.units_of(Rules.PLAYER)
	select(army)


func _click_select(screen: Vector2, additive: bool) -> void:
	var p: Variant = pick_point(screen)
	if p == null:
		return
	var e := game.entity_at(p, 0.3)
	if e == null:
		if not additive:
			select([])
		return
	if e.side == Rules.PLAYER and e.is_unit():
		var units: Array[Entity] = selection.duplicate() if additive else []
		if additive and e in units:
			units.erase(e)
		else:
			units.append(e)
		select(units)
	else:
		select([], e)


func _box_select(rect: Rect2, additive: bool) -> void:
	var units: Array[Entity] = selection.duplicate() if additive else []
	for u in game.units_of(Rules.PLAYER):
		var s := cam.map_to_screen(u.pos, 0.35)
		if rect.has_point(s) and u not in units:
			units.append(u)
	select(units)


func _command(screen: Vector2) -> void:
	if selection.is_empty():
		return
	var p: Variant = pick_point(screen)
	if p == null:
		return
	var kind := game.command(selection, p)
	fx.marker(p, kind)


# --- Tower placement -------------------------------------------------------

func start_placement() -> void:
	if not game.can_afford("tower"):
		hud.show_notice("Madeira insuficiente para a torre (%s)." % Rules.cost_text("tower"))
		return
	placing = true
	placing_changed.emit(true)
	hud.show_notice("Escolha terreno livre perto do seu posto. Esc ou botão direito cancela.")


func cancel_placement(silent := false) -> void:
	if not placing:
		return
	placing = false
	fx.hide_ghost()
	placing_changed.emit(false)
	if not silent:
		hud.show_notice("Posicionamento cancelado.")


func _origin_under(screen: Vector2) -> Variant:
	var p: Variant = cam.ground_point(screen)
	if p == null:
		return null
	return Vector2i(roundi(p.x - 1.0), roundi(p.y - 1.0))


func _update_ghost(screen: Vector2) -> void:
	var origin: Variant = _origin_under(screen)
	if origin == null:
		fx.hide_ghost()
		return
	fx.show_ghost(origin, game.tower_fits(origin))


func _place_at(screen: Vector2) -> void:
	var origin: Variant = _origin_under(screen)
	if origin == null:
		return
	if game.place_tower(origin):
		cancel_placement(true)
	else:
		hud.show_notice("Aqui não dá: escolha terreno livre perto do seu posto.")


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_MOUSE_EXIT or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_mouse_seen = false
