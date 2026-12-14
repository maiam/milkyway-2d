class_name Match
extends Node2D
## Match rules: economy, orders, combat, lizard raids, victory and defeat.
## Values come from Rules; this file only decides what happens with them.
## See docs/domains/partida-e-inimigo.md, economia.md, unidades-e-combate.md.

signal notice(text: String)
signal resources_changed
signal shot(from: Vector3, to: Vector3, style: String)
signal entity_removed(entity: Entity)
signal tree_felled(cell: Vector2i)
signal ended(won: bool)

var map: WorldMap
var entities: Array[Entity] = []
var resources := {}
var time := 0.0
var next_raid := Rules.FIRST_RAID
var raids_sent := 0
var over := false
var won := false
var paused := false
var keep: Entity
var fort: Entity
var mines: Array[Entity] = []
var _told_delivery := false


func _init() -> void:
	# Entities and the map's trees and rocks are sorted together by their
	# foot point (ADR 0007).
	y_sort_enabled = true
	map = WorldMap.new()
	map.name = "WorldMap"
	add_child(map)


func start(seed_text: String = Rules.MAP_SEED) -> void:
	for e in entities:
		e.queue_free()
	entities.clear()
	mines.clear()
	time = 0.0
	next_raid = Rules.FIRST_RAID
	raids_sent = 0
	over = false
	won = false
	paused = false
	_told_delivery = false
	resources = {
		Rules.PLAYER: Rules.START_RESOURCES.duplicate(),
		Rules.ENEMY: Rules.START_RESOURCES.duplicate(),
	}
	map.generate(seed_text)
	keep = _spawn_building("keep", map.player_base - Vector2i.ONE, Rules.PLAYER)
	fort = _spawn_building("fort", map.enemy_base - Vector2i.ONE, Rules.ENEMY)
	for spot in map.mine_spots:
		var mine := Entity.new()
		mine.setup_mine(spot)
		_add(mine)
		mines.append(mine)
	_spawn_group(Rules.PLAYER, Rules.START_UNITS[Rules.PLAYER])
	_spawn_group(Rules.ENEMY, Rules.START_UNITS[Rules.ENEMY])
	for u in units_of(Rules.ENEMY):
		if u.data.gatherer:
			u.resource = "wood"
			u.order = "gather"
	resources_changed.emit()
	notice.emit("Selecione um operário e dê uma ordem sobre uma árvore ou um veio de ouro.")


# --- Spawning --------------------------------------------------------------

func _add(e: Entity) -> void:
	entities.append(e)
	add_child(e)


func _spawn_building(kind: String, origin: Vector2i, owner: String) -> Entity:
	var b := Entity.new()
	b.setup_building(kind, origin, owner)
	map.occupy(origin, b.extent)
	_add(b)
	return b


func spawn_unit(kind: String, at: Vector2) -> Entity:
	var u := Entity.new()
	var cell := map._walkable_near(map.world_to_cell(at))
	if cell != Vector2i(-1, -1) and not map.is_walkable(map.world_to_cell(at)):
		at = WorldMap.cell_center(cell)
	u.setup_unit(kind, at)
	_add(u)
	return u


func _spawn_group(side: String, kinds: Array) -> void:
	var hall := hall_of(side)
	var toward := (Vector2(map.size, map.size) * 0.5 - hall.pos).normalized()
	for i in kinds.size():
		var row := i / 4
		var col := i % 4
		var across := toward.orthogonal() * (col - 1.5) * 1.15
		var at := hall.pos + toward * (2.8 + row * 1.0) + across
		var u := spawn_unit(kinds[i], at)
		u.face(at + toward)


func hall_of(side: String) -> Entity:
	return keep if side == Rules.PLAYER else fort


func units_of(side: String) -> Array[Entity]:
	var out: Array[Entity] = []
	for e in entities:
		if e.alive and e.is_unit() and e.side == side:
			out.append(e)
	return out


# --- Queries ---------------------------------------------------------------

func entity_at(p: Vector2, extra := 0.25) -> Entity:
	var best: Entity = null
	var best_d := INF
	for e in entities:
		if not e.alive:
			continue
		var d := e.edge_distance(p)
		var limit := extra + (0.05 if e.is_unit() else 0.0)
		if d <= limit and d < best_d:
			best = e
			best_d = d
	return best


func can_afford(kind: String) -> bool:
	var cost: Dictionary = Rules.COSTS[kind]
	var bank: Dictionary = resources[Rules.PLAYER]
	return bank.wood >= cost.wood and bank.gold >= cost.gold


# --- Player orders ---------------------------------------------------------

func command(units: Array[Entity], point: Vector2) -> String:
	if units.is_empty() or over:
		return ""
	var target := entity_at(point)
	var cell := map.world_to_cell(point)
	if target and target.side == Rules.ENEMY:
		for u in units:
			_order_attack(u, target)
		return "attack"
	var gatherers := units.filter(func(u: Entity) -> bool: return u.data.gatherer)
	if target and target.category == Entity.Kind.MINE and not gatherers.is_empty():
		for u in gatherers:
			_order_gather(u, "gold", target)
		_move_group(units.filter(func(u: Entity) -> bool: return not u.data.gatherer), point)
		return "gather"
	if map.get_cell(cell) == WorldMap.Cell.TREE and not gatherers.is_empty():
		for u in gatherers:
			u.tree_cell = cell
			_order_gather(u, "wood", null)
		_move_group(units.filter(func(u: Entity) -> bool: return not u.data.gatherer), point)
		return "gather"
	if target == keep and not gatherers.is_empty():
		for u in gatherers:
			if u.cargo > 0:
				_set_order(u, "deliver")
	_move_group(units, point)
	return "move"


func _move_group(units: Array, point: Vector2) -> void:
	var n := units.size()
	for i in n:
		var u: Entity = units[i]
		if u.order == "deliver" and u.cargo > 0:
			continue
		var row := i / 4
		var col := i % 4
		var cols := mini(4, n - row * 4)
		var offset := Vector2((col - (cols - 1) * 0.5) * 0.72, row * 0.7)
		var dest := point + offset if n > 1 else point
		_set_order(u, "move")
		u.goal = dest
		u.path = map.find_path(u.pos, dest)


func _order_attack(u: Entity, target: Entity) -> void:
	_set_order(u, "attack")
	u.target = target
	u.path = PackedVector2Array()


func _order_gather(u: Entity, resource: String, mine: Entity) -> void:
	_set_order(u, "gather")
	u.resource = resource
	u.mine = mine
	if resource == "wood" and u.tree_cell == Vector2i(-1, -1):
		u.tree_cell = map.nearest_tree(u.pos, Rules.NEXT_TREE_RADIUS)
	if u.cargo > 0 and u.cargo_type != resource:
		u.cargo = 0
		u.set_cargo_visual()


func _set_order(u: Entity, order: String) -> void:
	u.order = order
	u.target = null
	u.path = PackedVector2Array()
	u.work_timer = 0.0
	u.stuck_timer = 0.0
	u.last_progress_pos = u.pos


func buy(kind: String) -> bool:
	if over or not can_afford(kind) or not Rules.is_unit_kind(kind):
		return false
	_pay(kind)
	var toward := (Vector2(map.size, map.size) * 0.5 - keep.pos).normalized()
	var u := spawn_unit(kind, keep.pos + toward * 2.4 + toward.orthogonal() * randf_range(-0.8, 0.8))
	u.face(u.pos + toward)
	notice.emit("%s pronto para receber ordens." % u.display_name())
	return true


func _pay(kind: String) -> void:
	var cost: Dictionary = Rules.COSTS[kind]
	resources[Rules.PLAYER].wood -= cost.wood
	resources[Rules.PLAYER].gold -= cost.gold
	resources_changed.emit()


func tower_fits(origin: Vector2i) -> bool:
	if not map.area_free(origin, 2):
		return false
	var center := Vector2(origin) + Vector2.ONE
	return center.distance_to(keep.pos) <= Rules.TOWER_BUILD_RADIUS


func place_tower(origin: Vector2i) -> bool:
	if over or not can_afford("tower") or not tower_fits(origin):
		return false
	_pay("tower")
	_spawn_building("tower", origin, Rules.PLAYER)
	notice.emit("A torre vigia e dispara automaticamente.")
	return true


# --- Simulation ------------------------------------------------------------

func _physics_process(delta: float) -> void:
	if paused or over or keep == null:
		return
	time += delta
	_raids()
	for e in entities.duplicate():
		if not e.alive:
			continue
		if e.is_unit():
			_think(e, delta)
		elif e.kind == "tower":
			_tower(e, delta)
	_separate()
	for e in entities:
		if e.alive and e.is_unit():
			e.pos = map.collide_circle(e.pos, e.radius)
	_cleanup()


func _process(delta: float) -> void:
	for e in entities:
		if e.alive:
			e.animate(0.0 if paused else delta)


func _raids() -> void:
	if time < next_raid:
		return
	next_raid += Rules.RAID_INTERVAL
	raids_sent += 1
	var kinds: Array = []
	for i in Rules.RAID_SIZE:
		kinds.append("lizard_warrior")
	if raids_sent >= Rules.SHAMAN_FROM_RAID:
		kinds.append("lizard_shaman")
	var toward := (keep.pos - fort.pos).normalized()
	for i in kinds.size():
		var u := spawn_unit(kinds[i], fort.pos + toward * 2.6 + toward.orthogonal() * (i - 0.5) * 0.8)
		u.raider = true
		_order_attack(u, keep)
	notice.emit("Os homens-lagarto saíram do forte rumo ao seu posto!")


func _think(u: Entity, delta: float) -> void:
	u.cooldown_left = maxf(0.0, u.cooldown_left - delta)
	u.moving = false
	if u.side == Rules.ENEMY or u.data.aggro > 0.0:
		_auto_target(u)
	match u.order:
		"move":
			if _follow(u, delta) and u.path.is_empty():
				_set_order(u, "idle")
		"attack":
			_attack(u, delta)
		"gather":
			_gather(u, delta)
		"deliver":
			_deliver(u, delta)
		_:
			if u.kind == "lizard_chief" and u.pos.distance_to(u.home) > 1.0:
				_set_order(u, "move")
				u.goal = u.home
				u.path = map.find_path(u.pos, u.home)


## Fighters pick up nearby enemies on their own; raiders peel off toward
## units that come close, then go back to the keep.
func _auto_target(u: Entity) -> void:
	if u.data.aggro <= 0.0:
		return
	var busy := u.order == "attack" and u.target and u.target.alive and u.target.is_unit()
	if busy or u.order == "move" and u.side == Rules.PLAYER:
		return
	if u.order not in ["idle", "attack"]:
		return
	var best: Entity = null
	var best_d: float = u.data.aggro
	for e in entities:
		if not e.alive or e.side == u.side or e.side == Rules.NEUTRAL or not e.is_unit():
			continue
		var d := e.edge_distance(u.pos)
		if d < best_d:
			best = e
			best_d = d
	if best:
		if u.data.has("leash") and best.pos.distance_to(u.home) > u.data.leash:
			return
		_order_attack(u, best)


func _reach(u: Entity) -> float:
	return u.data.range if u.data.range > 0.0 else u.radius + Rules.MELEE_REACH


func _attack(u: Entity, delta: float) -> void:
	var t := u.target
	if t == null or not t.alive:
		if u.raider and keep.alive:
			_order_attack(u, keep)
		else:
			_set_order(u, "idle")
		return
	if u.data.has("leash") and u.pos.distance_to(u.home) > u.data.leash:
		_set_order(u, "idle")
		return
	if t.edge_distance(u.pos) <= _reach(u):
		u.path = PackedVector2Array()
		u.face(t.pos)
		if u.cooldown_left <= 0.0:
			u.cooldown_left = u.data.cooldown
			u.swing()
			_hit(u, t, u.data.damage)
		return
	if u.path.is_empty() or u.goal.distance_to(t.pos) > 0.8:
		u.goal = t.pos
		u.path = map.path_to_rect(u.pos, t.rect()) if not t.is_unit() else map.find_path(u.pos, t.pos)
	_follow(u, delta)


func _hit(attacker: Entity, t: Entity, damage: float) -> void:
	var style := ""
	match attacker.kind:
		"archer":
			style = "arrow"
		"lizard_shaman":
			style = "magic"
		"tower":
			style = "bolt"
	if style != "":
		var height := 2.3 if attacker.kind == "tower" else 0.7
		shot.emit(Vector3(attacker.pos.x, height, attacker.pos.y), Vector3(t.pos.x, 0.6, t.pos.y), style)
	t.take_damage(damage)
	if t.health <= 0.0:
		_kill(t)


func _tower(t: Entity, delta: float) -> void:
	t.cooldown_left = maxf(0.0, t.cooldown_left - delta)
	if t.cooldown_left > 0.0:
		return
	var best: Entity = null
	var best_d: float = t.data.range
	for e in entities:
		if e.alive and e.is_unit() and e.side == Rules.ENEMY:
			var d := e.edge_distance(t.pos)
			if d < best_d:
				best = e
				best_d = d
	if best:
		t.cooldown_left = t.data.cooldown
		_hit(t, best, t.data.damage)


# --- Gathering -------------------------------------------------------------

func _gather(u: Entity, delta: float) -> void:
	if u.cargo >= Rules.CARGO:
		_set_order(u, "deliver")
		return
	if u.resource == "gold":
		if u.mine == null or u.mine.stock <= 0:
			u.mine = _next_mine(u.mine.pos if u.mine else u.pos)
			if u.mine == null:
				_idle_with_cargo(u, "O ouro por perto acabou.")
				return
		if u.mine.edge_distance(u.pos) <= u.radius + Rules.REACH:
			_work(u, delta, u.mine.pos)
		else:
			_walk_to_rect(u, u.mine.rect(), delta)
		return
	if map.get_cell(u.tree_cell) != WorldMap.Cell.TREE:
		u.tree_cell = map.nearest_tree(WorldMap.cell_center(u.tree_cell) if u.tree_cell.x >= 0 else u.pos, Rules.NEXT_TREE_RADIUS)
		u.path = PackedVector2Array()
		if u.tree_cell == Vector2i(-1, -1):
			_idle_with_cargo(u, "Não há mais árvores por perto.")
			return
	var rect := Rect2i(u.tree_cell, Vector2i.ONE)
	var lo := Vector2(u.tree_cell)
	var closest := Vector2(clampf(u.pos.x, lo.x, lo.x + 1), clampf(u.pos.y, lo.y, lo.y + 1))
	if u.pos.distance_to(closest) <= u.radius + Rules.REACH:
		_work(u, delta, WorldMap.cell_center(u.tree_cell))
	else:
		_walk_to_rect(u, rect, delta)


## Three swings fill the basket; each swing takes CHOP_TIME.
func _work(u: Entity, delta: float, spot: Vector2) -> void:
	u.path = PackedVector2Array()
	u.face(spot)
	if u.work_timer == 0.0:
		u.swing()
	u.work_timer += delta
	if u.work_timer < Rules.CHOP_TIME:
		return
	u.work_timer = 0.0
	var amount := Rules.CARGO / 3
	var got := 0
	if u.resource == "gold":
		got = mini(amount, u.mine.stock)
		u.mine.stock -= got
		u.mine.refresh_mine()
	else:
		got = map.harvest_tree(u.tree_cell, amount)
		if map.get_cell(u.tree_cell) == WorldMap.Cell.STUMP:
			tree_felled.emit(u.tree_cell)
	u.cargo = mini(Rules.CARGO, u.cargo + got)
	u.cargo_type = u.resource
	u.set_cargo_visual()
	if u.cargo >= Rules.CARGO:
		_set_order(u, "deliver")


func _deliver(u: Entity, delta: float) -> void:
	var hall := hall_of(u.side)
	if not hall.alive:
		_set_order(u, "idle")
		return
	if hall.edge_distance(u.pos) > u.radius + Rules.REACH:
		_walk_to_rect(u, hall.rect(), delta)
		return
	u.face(hall.pos)
	u.deliver_timer += delta
	if u.deliver_timer < Rules.DELIVER_COOLDOWN:
		return
	u.deliver_timer = 0.0
	if u.cargo > 0:
		resources[u.side][u.cargo_type] += u.cargo
		u.cargo = 0
		u.set_cargo_visual()
		if u.side == Rules.PLAYER:
			resources_changed.emit()
			if not _told_delivery:
				_told_delivery = true
				notice.emit("Operários coletam e entregam recursos automaticamente.")
	if u.resource != "":
		_set_order(u, "gather")
	else:
		_set_order(u, "idle")


func _idle_with_cargo(u: Entity, message: String) -> void:
	if u.cargo > 0:
		u.resource = ""
		_set_order(u, "deliver")
	else:
		_set_order(u, "idle")
	if u.side == Rules.PLAYER:
		notice.emit(message)


func _next_mine(near: Vector2) -> Entity:
	var best: Entity = null
	var best_d: float = Rules.NEXT_MINE_RADIUS
	for m in mines:
		if m.stock > 0:
			var d := m.pos.distance_to(near)
			if d < best_d:
				best = m
				best_d = d
	return best


# --- Movement --------------------------------------------------------------

func _walk_to_rect(u: Entity, rect: Rect2i, delta: float) -> void:
	if u.path.is_empty() or u.goal != Vector2(rect.get_center()):
		u.goal = Vector2(rect.get_center())
		u.path = map.path_to_rect(u.pos, rect)
		if u.path.is_empty():
			_set_order(u, "idle")
			return
	_follow(u, delta)


## Moves along the path. Returns true while the unit is free to move.
func _follow(u: Entity, delta: float) -> bool:
	if u.path.is_empty():
		return true
	var step: float = u.data.speed * delta
	while step > 0.0 and not u.path.is_empty():
		var next := u.path[0]
		var to := next - u.pos
		var d := to.length()
		if d <= step or d < 0.06:
			u.pos = next
			step -= d
			u.path.remove_at(0)
		else:
			u.pos += to / d * step
			u.face(next)
			step = 0.0
	u.moving = true
	u.stuck_timer += delta
	if u.stuck_timer >= 1.0:
		if u.pos.distance_to(u.last_progress_pos) < 0.25 and not u.path.is_empty():
			var end := u.path[u.path.size() - 1]
			u.path = map.find_path(u.pos, end)
		u.stuck_timer = 0.0
		u.last_progress_pos = u.pos
	return true


func _separate() -> void:
	var units: Array[Entity] = []
	for e in entities:
		if e.alive and e.is_unit():
			units.append(e)
	for i in units.size():
		var a := units[i]
		for j in range(i + 1, units.size()):
			var b := units[j]
			var delta := b.pos - a.pos
			var min_d := a.radius + b.radius
			var d2 := delta.length_squared()
			if d2 >= min_d * min_d:
				continue
			var d := sqrt(d2)
			var push := (delta / d if d > 0.0001 else Vector2.RIGHT.rotated(i)) * (min_d - d)
			# Units at work hold their ground; walkers make way.
			var wa := 0.2 if a.work_timer > 0.0 or not a.moving else 0.5
			var wb := 0.2 if b.work_timer > 0.0 or not b.moving else 0.5
			var total := wa + wb
			a.pos -= push * (wa / total)
			b.pos += push * (wb / total)


# --- Deaths and the end ----------------------------------------------------

func _kill(e: Entity) -> void:
	if not e.alive:
		return
	e.alive = false
	if e.is_building():
		map.release(e.cell, e.extent)
	if e == fort:
		_finish(true)
	elif e == keep:
		_finish(false)


func _cleanup() -> void:
	for e in entities.duplicate():
		if not e.alive:
			entities.erase(e)
			entity_removed.emit(e)
			e.queue_free()


func _finish(victory: bool) -> void:
	if over:
		return
	over = true
	won = victory
	ended.emit(victory)
