class_name Minimap
extends Control
## Whole-map overview: terrain, units, buildings and the camera view.
## Click or drag on it to move the camera.

var game: Match
var cam: RtsCamera
var _texture: ImageTexture
var _dirty := true
var _timer := 0.0
var _dragging := false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	game.map.cell_changed.connect(func(_c: Vector2i) -> void: _dirty = true)


func refresh() -> void:
	_dirty = true


func _process(delta: float) -> void:
	_timer -= delta
	if _dirty and _timer <= 0.0:
		_texture = ImageTexture.create_from_image(game.map.minimap_image())
		_dirty = false
		_timer = 0.5
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_dragging = event.pressed
		if event.pressed:
			_jump(event.position)
		accept_event()
	elif event is InputEventMouseMotion and _dragging:
		_jump(event.position)
		accept_event()
	elif event is InputEventScreenTouch or event is InputEventScreenDrag:
		_jump(event.position)
		accept_event()


func _jump(local: Vector2) -> void:
	var scale := size.x / game.map.size
	cam.look_at_ground(local / scale)


func _draw() -> void:
	if _texture == null:
		return
	var scale := size.x / game.map.size
	draw_texture_rect(_texture, Rect2(Vector2.ZERO, size), false)
	for e in game.entities:
		if not e.alive:
			continue
		var color := Color("ffd24a")
		if e.side == Rules.PLAYER:
			color = Color("3d8bff")
		elif e.side == Rules.ENEMY:
			color = Color("ff4545")
		if e.is_unit():
			draw_circle(e.pos * scale, 2.6, Color("2a1b2e"))
			draw_circle(e.pos * scale, 1.8, color)
		elif e.category == Entity.Kind.MINE:
			if e.stock > 0:
				draw_rect(Rect2(Vector2(e.cell) * scale, Vector2.ONE * 2.0 * scale), color)
		else:
			var r := Rect2(Vector2(e.cell) * scale, Vector2.ONE * e.extent * scale)
			draw_rect(r.grow(1), Color("2a1b2e"))
			draw_rect(r, color)
	var corners := cam.view_corners()
	var pts := PackedVector2Array()
	for p in corners:
		pts.append((p as Vector2) * scale)
	pts.append(pts[0])
	draw_polyline(pts, Color.WHITE, 1.5)
