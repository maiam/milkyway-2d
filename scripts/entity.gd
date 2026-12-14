class_name Entity
extends Node2D
## One unit, building or gold mine. Holds the state the match rules work on
## (`pos` is the point on the map, in tiles) and animates its 2D look:
## painted sprites (UnitLook for units) or a provisional Figure (ADR 0007). The node sits at its
## foot point in 2D world pixels, so Y-sort orders it with the map. The
## rules themselves live in match.gd.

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
var body: Node2D # what squashes when hit: a UnitLook, a Figure or a holder of sprites
var look: UnitLook # units (painted sheets)
var figure: Figure # fort and tower (provisional art)
var ring: Node2D
var _walk_phase := 0.0
var _swing := 0.0
var _hit := 0.0
var _face_x := 1.0
var _back := false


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
	_add_shadow(radius * 1.5)
	_add_ring(radius * 1.5)
	look = UnitLook.new().setup(unit_kind)
	look.name = "Body"
	body = look
	add_child(look)
	# Lizards start facing the player's base (down-left on screen).
	_face_x = -1.0 if side == Rules.ENEMY else 1.0
	look.set_look(_face_x, false, "")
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
	# The painted post has its own stone base; the drawn ones get a shadow.
	if building_kind != "keep":
		_add_shadow(extent * 0.75)
	_add_ring(extent * 0.78)
	if building_kind == "keep":
		body = _sprite_body({"Keep": Sprites.node("keep")})
	else:
		figure = Figure.new().setup(building_kind)
		figure.name = "Body"
		body = figure
		add_child(figure)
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
	# Painted gold vein in three states with the same footprint (N-12,
	# N-13, N-14): swapped in place as it is mined, see refresh_mine.
	_add_ring(1.6)
	body = _sprite_body({
		"Rich": Sprites.node("gold"),
		"Low": Sprites.node("gold_low"),
		"Empty": Sprites.node("gold_empty"),
	})
	refresh_mine()
	_sync()


## A "Body" node holding painted sprites (scripts/sprites.gd), so the hit
## squash in `animate` works as for the drawn figures.
func _sprite_body(parts: Dictionary) -> Node2D:
	var holder := Node2D.new()
	holder.name = "Body"
	for part_name in parts:
		var part: Sprite2D = parts[part_name]
		part.name = part_name
		holder.add_child(part)
	add_child(holder)
	return holder


func _add_shadow(r: float) -> void:
	var shadow := Node2D.new()
	shadow.name = "Shadow"
	shadow.z_index = -5
	shadow.draw.connect(func() -> void: Sprites.draw_shadow(shadow, Vector2.ZERO, r))
	add_child(shadow)


## Selection ring on the ground, under everything that stands.
func _add_ring(r: float) -> void:
	ring = Node2D.new()
	ring.name = "Ring"
	ring.z_index = -4
	ring.visible = false
	ring.draw.connect(func() -> void:
		var color: Color = Figure.TEAM.neutral if category == Kind.MINE else Figure.TEAM.get(side, Color.WHITE)
		var pts := Figure.ellipse(Vector2.ZERO, Iso.ground_ellipse(r * 0.93), 36)
		ring.draw_polyline(pts, Figure.OUTLINE, 7.0, true)
		ring.draw_polyline(pts, color, 4.0, true))
	add_child(ring)


func set_selected(value: bool) -> void:
	selected = value
	if not ring:
		return
	ring.visible = value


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
	if look:
		look.set_look(_face_x, _back, cargo_type if cargo > 0 else "")


func swing() -> void:
	_swing = 1.0


## Turns the drawing toward a map point: it flips to face left or right on
## screen and shows its back when the point is up the screen.
func face(point: Vector2) -> void:
	var d := Iso.to_screen(point) - Iso.to_screen(pos)
	if absf(d.x) > 1.0:
		_face_x = signf(d.x)
	if d.length_squared() > 4.0:
		_back = d.y < -absf(d.x) * 0.35


func _update_damage_look() -> void:
	if figure:
		figure.set_hurt(1.0 - health / max_health)


## Height of the drawing's top above the foot point, in map units (for
## health bars and clicks).
func top_height() -> float:
	if kind == "keep":
		return Sprites.height("keep") / Iso.PX_PER_UNIT
	if category == Kind.MINE:
		return Sprites.height("gold") / Iso.PX_PER_UNIT
	if look:
		return UnitLook.height_of(kind) / Iso.PX_PER_UNIT
	return Figure.height_of(kind) / Iso.PX_PER_UNIT


# --- Animation -------------------------------------------------------------

func animate(delta: float) -> void:
	_hit = maxf(0.0, _hit - delta * 5.0)
	if is_unit():
		_animate_unit(delta)
	elif body:
		var squash := 1.0 - 0.06 * sin(_hit * PI)
		body.scale = Vector2(2.0 - squash, squash)
	_sync()


func _animate_unit(delta: float) -> void:
	var bob := 0.0
	var waddle := 0.0
	if moving:
		_walk_phase += delta * (9.0 + data.speed * 2.0)
		bob = absf(sin(_walk_phase)) * 6.0
		waddle = sin(_walk_phase) * 0.08
	else:
		_walk_phase = lerpf(_walk_phase, roundf(_walk_phase / PI) * PI, minf(1.0, delta * 8.0))
		bob = sin(Time.get_ticks_msec() * 0.003 + get_instance_id()) * 1.0
	var squash := 1.0 - 0.14 * sin(_hit * PI)
	# Strike: the painted sheet has no separate weapon yet, so the whole
	# body winds up (leans back), lunges forward and recovers.
	var lean := 0.0
	if _swing > 0.0:
		_swing = maxf(0.0, _swing - delta / maxf(0.2, data.attack_time))
		var t := 1.0 - _swing
		if t < 0.45:
			lean = -0.12 * sin(t / 0.45 * PI * 0.5)
		elif t < 0.65:
			lean = lerpf(-0.12, 0.22, (t - 0.45) / 0.2)
		else:
			lean = lerpf(0.22, 0.0, (t - 0.65) / 0.35)
	body.position = Vector2(lean * 30.0 * _face_x, -bob)
	body.rotation = waddle + lean * _face_x
	body.scale = Vector2(2.0 - squash, squash)
	look.set_look(_face_x, _back, cargo_type if cargo > 0 else "")


func _sync() -> void:
	position = Iso.to_screen(pos)
