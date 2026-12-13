class_name Effects
extends Node3D
## Short-lived feedback: order markers, projectiles, falling trees, puffs
## and the tower placement ghost.

var map: WorldMap
var _ghost: Node3D
var _ghost_ok := true


func marker(p: Vector2, kind: String) -> void:
	var color: Color = {"attack": Color("ff4545"), "gather": Color("ffd24a")}.get(kind, Color("7dff6a"))
	var ring := MeshInstance3D.new()
	ring.mesh = Art.ring_mesh(0.32, 0.42)
	ring.material_override = Art.flat_material(color, 0.95)
	ring.position = Vector3(p.x, 0.06, p.y)
	add_child(ring)
	var tw := create_tween()
	tw.tween_property(ring, "scale", Vector3(0.2, 1, 0.2), 0.45).from(Vector3(1.4, 1, 1.4)) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.tween_callback(ring.queue_free)


func shot(from: Vector3, to: Vector3, style: String) -> void:
	var node := MeshInstance3D.new()
	match style:
		"arrow":
			var c := CylinderMesh.new()
			c.top_radius = 0.025
			c.bottom_radius = 0.025
			c.height = 0.45
			c.radial_segments = 4
			node.mesh = c
			node.material_override = Art.flat_material(Color("8a5a2b"))
		"magic":
			node.mesh = Art.sphere(0.13, 8)
			node.material_override = Art.flat_material(Color("b46cff"))
		_:
			node.mesh = Art.sphere(0.11, 8)
			node.material_override = Art.flat_material(Color("ffe066"))
	add_child(node)
	node.position = from
	var time := clampf(from.distance_to(to) / 14.0, 0.12, 0.45)
	if style == "arrow":
		node.look_at_from_position(from, to, Vector3.UP)
		node.rotate_object_local(Vector3.RIGHT, PI * 0.5)
	var tw := create_tween()
	tw.tween_method(func(t: float) -> void:
		var p := from.lerp(to, t)
		p.y += sin(t * PI) * (0.6 if style != "bolt" else 0.2)
		node.position = p, 0.0, 1.0, time)
	tw.tween_callback(func() -> void:
		puff(Vector2(to.x, to.z), Color("b46cff") if style == "magic" else Color("fff2b0"), 0.25)
		node.queue_free())


func puff(p: Vector2, color: Color, size := 0.5) -> void:
	for i in 5:
		var ball := MeshInstance3D.new()
		ball.mesh = Art.sphere(size * 0.35, 6)
		ball.material_override = Art.flat_material(color)
		ball.position = Vector3(p.x, 0.3, p.y)
		add_child(ball)
		var dir := Vector3(cos(i * 1.26), 0.6, sin(i * 1.26)) * size
		var tw := create_tween().set_parallel()
		tw.tween_property(ball, "position", ball.position + dir, 0.35).set_ease(Tween.EASE_OUT)
		tw.tween_property(ball, "scale", Vector3.ONE * 0.05, 0.35)
		tw.chain().tween_callback(ball.queue_free)


## The felled tree's sprite tips over in the screen plane and shrinks away.
func tree_fall(c: Vector2i) -> void:
	var species: int = map.tree_species.get(c, 0) if map else 0
	var holder := Node3D.new()
	holder.position = Vector3(c.x + 0.5, 0, c.y + 0.5)
	add_child(holder)
	var sprite := Sprites.node("pine" if species == 0 else "round_tree")
	holder.add_child(sprite)
	var start := sprite.basis
	var axis := Iso.view_dir()
	var side := 1.0 if (hash(c) & 1) == 0 else -1.0
	var tw := create_tween()
	tw.tween_method(func(t: float) -> void:
		var shrink := 1.0 - maxf(0.0, t - 0.7) * 3.0
		sprite.basis = Basis(axis, side * t * PI * 0.45) * start * Basis.from_scale(Vector3.ONE * shrink), 0.0, 1.0, 0.7) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func() -> void:
		puff(Vector2(c.x + 0.5, c.y + 0.5), Color("a8d86a"), 0.6)
		holder.queue_free())


func death(e: Entity) -> void:
	var color := Color("e8dcc0") if not e.is_unit() else Color("ffffff")
	puff(e.pos, color, 0.6 if e.is_unit() else 1.4)


func show_ghost(origin: Vector2i, ok: bool) -> void:
	if _ghost == null:
		_ghost = Art.tower_model()
		add_child(_ghost)
	if ok != _ghost_ok or _ghost.get_meta("styled", false) == false:
		_ghost_ok = ok
		_ghost.set_meta("styled", true)
		var mat := Art.flat_material(Color("7dff6a") if ok else Color("ff4545"), 0.45)
		for child in _ghost.find_children("*", "MeshInstance3D", true, false):
			child.material_override = mat
	_ghost.visible = true
	_ghost.position = Vector3(origin.x + 1.0, 0.0, origin.y + 1.0)


func hide_ghost() -> void:
	if _ghost:
		_ghost.visible = false
