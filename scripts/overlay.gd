class_name Overlay
extends Control
## Screen-space overlay drawn under the HUD: health bars over hurt or
## selected entities, and the drag-selection box.

var game: Match
var cam: RtsCamera
var input: PlayerInput


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if game == null or cam == null:
		return
	for e in game.entities:
		if not e.alive or e.category == Entity.Kind.MINE:
			continue
		if e.health >= e.max_health and not e.selected:
			continue
		var height := 1.6 if e.is_unit() else (3.4 if e.kind != "tower" else 3.5)
		if e.kind == "lizard_chief":
			height = 2.0
		var world := Vector3(e.pos.x, height, e.pos.y)
		if cam.camera.is_position_behind(world):
			continue
		var s := cam.camera.unproject_position(world)
		var w := 40.0 if e.is_unit() else 84.0
		var rect := Rect2(s - Vector2(w * 0.5, 4), Vector2(w, 8))
		draw_rect(rect.grow(2), Color("2a1b2e"))
		var frac := e.health / e.max_health
		var color := Color("55e05a") if e.side == Rules.PLAYER else Color("ff5a4a")
		if frac < 0.35:
			color = color.lerp(Color("ffcc33"), 0.5)
		draw_rect(Rect2(rect.position, Vector2(w * frac, 8)), color)
	var box := input.box_rect()
	if box.size.length() > 2.0:
		draw_rect(box, Color(0.5, 1.0, 0.45, 0.15))
		draw_rect(box, Color("7dff6a"), false, 2.0)
