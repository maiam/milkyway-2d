class_name Effects
extends Node2D
## Short-lived feedback: order markers, projectiles, falling trees, puffs
## and the tower placement ghost. All in 2D world pixels (Iso). Markers lie
## on the ground under everything; shots and puffs float above; the falling
## tree is Y-sorted with the map like a living one.

const Z_GROUND := -4
const Z_AIR := 2

var map: WorldMap
var _ghost: Figure


func _init() -> void:
	y_sort_enabled = true


func marker(p: Vector2, kind: String) -> void:
	var color: Color = {"attack": Color("ff4545"), "gather": Color("ffd24a")}.get(kind, Color("7dff6a"))
	var ring := Node2D.new()
	ring.position = Iso.to_screen(p)
	ring.z_index = Z_GROUND
	ring.draw.connect(func() -> void:
		var e := Iso.ground_ellipse(0.42)
		ring.draw_polyline(Figure.ellipse(Vector2.ZERO, e, 28), Figure.OUTLINE, 6.0, true)
		ring.draw_polyline(Figure.ellipse(Vector2.ZERO, e, 28), color, 3.5, true))
	add_child(ring)
	var tw := create_tween()
	tw.tween_property(ring, "scale", Vector2(0.2, 0.2), 0.45).from(Vector2(1.4, 1.4)) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.tween_callback(ring.queue_free)


## `from` and `to` are (map x, height in map units, map y), as Match.shot
## sends them.
func shot(from: Vector3, to: Vector3, style: String) -> void:
	var node := Node2D.new()
	node.z_index = Z_AIR
	node.draw.connect(_draw_shot.bind(node, style))
	add_child(node)
	var a := Vector2(from.x, from.z)
	var b := Vector2(to.x, to.z)
	var time := clampf(a.distance_to(b) / 14.0, 0.12, 0.45)
	var arc := 0.6 if style != "bolt" else 0.2
	var point := func(t: float) -> Vector2:
		return Iso.to_screen_at(a.lerp(b, t), lerpf(from.y, to.y, t) + sin(t * PI) * arc)
	node.position = point.call(0.0)
	var tw := create_tween()
	tw.tween_method(func(t: float) -> void:
		var p: Vector2 = point.call(t)
		if style == "arrow":
			var ahead: Vector2 = point.call(minf(1.0, t + 0.05))
			if ahead.distance_squared_to(p) > 0.01:
				node.rotation = (ahead - p).angle()
		node.position = p, 0.0, 1.0, time)
	tw.tween_callback(func() -> void:
		puff(b, Color("b46cff") if style == "magic" else Color("fff2b0"), 0.25)
		node.queue_free())


func _draw_shot(node: Node2D, style: String) -> void:
	match style:
		"arrow":
			node.draw_line(Vector2(-14, 0), Vector2(14, 0), Figure.OUTLINE, 5.0, true)
			node.draw_line(Vector2(-13, 0), Vector2(10, 0), Color("8a5a2b"), 2.5, true)
			node.draw_colored_polygon(PackedVector2Array([Vector2(16, 0), Vector2(9, -4), Vector2(9, 4)]), Color("c9ccd6"))
		"magic":
			node.draw_circle(Vector2.ZERO, 11.0, Figure.OUTLINE)
			node.draw_circle(Vector2.ZERO, 8.5, Color("b46cff"))
			node.draw_circle(Vector2(-2.5, -2.5), 3.0, Color("e6c8ff"))
		_:
			node.draw_circle(Vector2.ZERO, 9.0, Figure.OUTLINE)
			node.draw_circle(Vector2.ZERO, 6.5, Color("ffe066"))


func puff(p: Vector2, color: Color, size := 0.5) -> void:
	var center := Iso.to_screen_at(p, 0.3)
	for i in 5:
		var ball := Node2D.new()
		ball.z_index = Z_AIR
		ball.position = center
		var r := size * 0.35 * Iso.PX_PER_UNIT
		ball.draw.connect(func() -> void:
			ball.draw_circle(Vector2.ZERO, r + 2.5, Figure.OUTLINE)
			ball.draw_circle(Vector2.ZERO, r, color))
		add_child(ball)
		var dir := Vector2(cos(i * 1.26), sin(i * 1.26) * 0.5 - 0.6) * size * Iso.PX_PER_UNIT
		var tw := create_tween().set_parallel()
		tw.tween_property(ball, "position", ball.position + dir, 0.35).set_ease(Tween.EASE_OUT)
		tw.tween_property(ball, "scale", Vector2.ONE * 0.05, 0.35)
		tw.chain().tween_callback(ball.queue_free)


## The felled tree's sprite tips over to one side and shrinks away.
func tree_fall(c: Vector2i) -> void:
	var sprite := Sprites.node(map.tree_sprite(c) if map else "pine")
	sprite.position = Iso.to_screen(WorldMap.cell_center(c))
	add_child(sprite)
	var base_scale := sprite.scale
	var side := 1.0 if (hash(c) & 1) == 0 else -1.0
	var tw := create_tween()
	tw.tween_method(func(t: float) -> void:
		var shrink := 1.0 - maxf(0.0, t - 0.7) * 3.0
		sprite.rotation = side * t * PI * 0.45
		sprite.scale = base_scale * shrink, 0.0, 1.0, 0.7) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func() -> void:
		puff(WorldMap.cell_center(c), Color("a8d86a"), 0.6)
		sprite.queue_free())


func death(e: Entity) -> void:
	var color := Color("e8dcc0") if not e.is_unit() else Color("ffffff")
	puff(e.pos, color, 0.6 if e.is_unit() else 1.4)


## Translucent tower where it would be built: green if the spot is free.
func show_ghost(origin: Vector2i, ok: bool) -> void:
	if _ghost == null:
		_ghost = Figure.new().setup("tower")
		_ghost.z_index = 1
		add_child(_ghost)
	_ghost.modulate = Color(0.55, 1.0, 0.5, 0.6) if ok else Color(1.0, 0.4, 0.4, 0.6)
	_ghost.visible = true
	_ghost.position = Iso.to_screen(Vector2(origin) + Vector2.ONE)


func hide_ghost() -> void:
	if _ghost:
		_ghost.visible = false
