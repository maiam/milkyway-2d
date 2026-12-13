class_name Entity
extends Node3D
## One unit, building or gold mine. Holds the state the match rules work on
## (all on the 2D ground plane: `pos.x` is world X, `pos.y` is world Z) and
## animates its procedural model. The rules themselves live in match.gd.

enum Kind { UNIT, BUILDING, MINE }

var kind := ""
var category := Kind.UNIT
var side := Rules.NEUTRAL
var data: Dictionary = {}
var health := 1.0
var max_health := 1.0
var radius := 0.4
var pos := Vector2.ZERO
var alive := true
var selected := false

# Buildings and mines
var cell := Vector2i.ZERO
var extent := 1
var stock := 0
var cooldown_left := 0.0

# Units
var order := "idle" # idle, move, gather, deliver, attack
var target: Entity = null
var path := PackedVector2Array()
var goal := Vector2.ZERO
var resource := "" # wood or gold, what the unit gathers
var tree_cell := Vector2i(-1, -1)
var mine: Entity = null
var cargo := 0
var cargo_type := ""
var work_timer := 0.0
var deliver_timer := 0.0
var home := Vector2.ZERO
var stuck_timer := 0.0
var last_progress_pos := Vector2.ZERO
var moving := false
var raider := false

# Visuals
var model: Node3D
var body: Node3D
var tool: Node3D
var ring: MeshInstance3D
var _walk_phase := 0.0
var _swing := 0.0
var _hit := 0.0
var _facing := 0.0
var _face_goal := 0.0
var _tool_rest := Vector3.ZERO


func setup_unit(unit_kind: String, at: Vector2) -> void:
	kind = unit_kind
	category = Kind.UNIT
	data = Rules.UNITS[unit_kind]
	side = data.side
	max_health = data.health
	health = max_health
	radius = data.radius
	pos = at
	home = at
	last_progress_pos = at
	model = Art.unit_model(unit_kind)
	add_child(model)
	body = model.get_node("Body")
	tool = body.get_node("Tool")
	_tool_rest = tool.rotation
	_facing = PI if side == Rules.ENEMY else 0.0
	_face_goal = _facing
	var shadow := Art.shadow_quad(radius * 3.6)
	add_child(shadow)
	_add_ring(radius * 1.5)
	# Models are drawn a bit larger than their collision circle so they
	# read well from the top-down camera on a phone.
	model.scale = Vector3.ONE * (1.4 if kind == "lizard_chief" else 1.18)
	_sync()


func setup_building(building_kind: String, origin: Vector2i, owner: String) -> void:
	kind = building_kind
	category = Kind.BUILDING
	data = Rules.BUILDINGS[building_kind]
	side = owner
	extent = data.size
	cell = origin
	max_health = data.health
	health = max_health
	radius = extent * 0.5
	pos = Vector2(origin) + Vector2(extent, extent) * 0.5
	match building_kind:
		"keep":
			model = _sprite_model({"Body": Sprites.node("keep")})
		"fort":
			model = Art.fort_model()
		_:
			model = Art.tower_model()
	add_child(model)
	body = model.get_node("Body")
	# The painted post has its own stone base; the 3D buildings get a shadow.
	if building_kind != "keep":
		add_child(Art.shadow_quad(extent * 1.5))
	_add_ring(extent * 0.78)
	_sync()


func setup_mine(origin: Vector2i) -> void:
	kind = "gold"
	category = Kind.MINE
	data = Rules.BUILDINGS.gold
	extent = 2
	cell = origin
	stock = data.stock
	radius = 1.0
	pos = Vector2(origin) + Vector2.ONE
	# Painted gold pile; a smaller pile when low; a rock heap when empty
	# (there is no art for those two states yet, see assets/ORIGEM.md).
	model = _sprite_model({
		"Rich": Sprites.node("gold"),
		"Low": Sprites.node("gold", true, 0.8),
		"Empty": Sprites.node("rock_2", false, 1.5),
	})
	add_child(model)
	body = model.get_node("Body")
	_add_ring(1.6)
	refresh_mine()
	_sync()


## A model made of painted sprites (scripts/sprites.gd). A "Body" node holds
## them, so the hit squash in `animate` works as for the 3D models.
func _sprite_model(parts: Dictionary) -> Node3D:
	var root := Node3D.new()
	var holder := Node3D.new()
	holder.name = "Body"
	root.add_child(holder)
	for part_name in parts:
		var part: Node3D = parts[part_name]
		if part_name != "Body":
			part.name = part_name
		holder.add_child(part)
	return root


func _add_ring(r: float) -> void:
	ring = MeshInstance3D.new()
	ring.mesh = Art.ring_mesh(r * 0.86, r)
	ring.position.y = 0.04
	ring.visible = false
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ring)
	set_selected(false)


func set_selected(value: bool) -> void:
	selected = value
	if not ring:
		return
	ring.visible = value
	var color: Color = Color("ffe14a") if category == Kind.MINE else Art.TEAM.get(side, Color.WHITE)
	ring.material_override = Art.flat_material(color, 0.9)


func is_unit() -> bool:
	return category == Kind.UNIT


func is_building() -> bool:
	return category == Kind.BUILDING


func display_name() -> String:
	return Rules.display_name(kind)


func rect() -> Rect2i:
	return Rect2i(cell, Vector2i(extent, extent))


## Distance from `p` to this entity's edge (footprint for buildings/mines).
func edge_distance(p: Vector2) -> float:
	if is_unit():
		return maxf(0.0, p.distance_to(pos) - radius)
	var lo := Vector2(cell)
	var hi := lo + Vector2(extent, extent)
	var closest := Vector2(clampf(p.x, lo.x, hi.x), clampf(p.y, lo.y, hi.y))
	return p.distance_to(closest)


func take_damage(amount: float) -> void:
	health = maxf(0.0, health - amount)
	_hit = 1.0
	if is_building():
		_update_damage_look()


func refresh_mine() -> void:
	if category != Kind.MINE:
		return
	body.get_node("Rich").visible = stock > Rules.GOLD_LOW
	body.get_node("Low").visible = stock > 0 and stock <= Rules.GOLD_LOW
	body.get_node("Empty").visible = stock <= 0


func set_cargo_visual() -> void:
	if not body.has_node("CargoWood"):
		return
	body.get_node("CargoWood").visible = cargo > 0 and cargo_type == "wood"
	body.get_node("CargoGold").visible = cargo > 0 and cargo_type == "gold"


func swing() -> void:
	_swing = 1.0


func face(point: Vector2) -> void:
	var d := point - pos
	if d.length_squared() > 0.0001:
		_face_goal = atan2(d.x, d.y)


func _update_damage_look() -> void:
	if not model.has_node("Roof"):
		return
	var roof: Node3D = model.get_node("Roof")
	var hurt := 1.0 - health / max_health
	roof.rotation = Vector3(0.0, 0.0, -0.32 * clampf(hurt * 1.6 - 0.4, 0.0, 1.0))
	roof.position.x = 0.15 * clampf(hurt * 1.6 - 0.4, 0.0, 1.0)


# --- Animation -------------------------------------------------------------

func animate(delta: float) -> void:
	_hit = maxf(0.0, _hit - delta * 5.0)
	if is_unit():
		_animate_unit(delta)
	elif body:
		var squash := 1.0 - 0.06 * sin(_hit * PI)
		body.scale = Vector3(2.0 - squash, squash, 2.0 - squash)
	_sync()


func _animate_unit(delta: float) -> void:
	_facing = lerp_angle(_facing, _face_goal, minf(1.0, delta * 12.0))
	model.rotation.y = _facing
	var waddle := 0.0
	var bob := 0.0
	if moving:
		_walk_phase += delta * (9.0 + data.speed * 2.0)
		bob = absf(sin(_walk_phase)) * 0.07
		waddle = sin(_walk_phase) * 0.12
	else:
		_walk_phase = lerpf(_walk_phase, roundf(_walk_phase / PI) * PI, minf(1.0, delta * 8.0))
		bob = sin(Time.get_ticks_msec() * 0.003 + get_instance_id()) * 0.012
	body.position.y = bob
	body.rotation.z = waddle
	var squash := 1.0 - 0.14 * sin(_hit * PI)
	body.scale = Vector3(2.0 - squash, squash, 2.0 - squash)
	if _swing > 0.0:
		_swing = maxf(0.0, _swing - delta / maxf(0.2, data.attack_time))
		var t := 1.0 - _swing
		# Wind up, then a fast chop down and a small recovery.
		var angle := -1.5 * sin(t * PI * 0.5) if t < 0.45 else lerpf(-1.5, 1.1, minf(1.0, (t - 0.45) / 0.2))
		if t > 0.65:
			angle = lerpf(1.1, 0.0, (t - 0.65) / 0.35)
		tool.rotation = _tool_rest + Vector3(angle, 0, 0)
	else:
		tool.rotation = _tool_rest + Vector3(sin(_walk_phase) * 0.25 if moving else 0.0, 0, 0)


func _sync() -> void:
	position = Vector3(pos.x, 0.0, pos.y)
