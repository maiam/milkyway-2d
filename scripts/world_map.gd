class_name WorldMap
extends Node2D
## The big map: a deterministic labyrinth of forest and rock with open
## rooms, gold mines and two base clearings. Owns the tile grid, the A*
## grid, tile collision, the instanced nature sprites and the ground.
## See docs/domains/mapa-e-camera.md.

signal cell_changed(cell: Vector2i)

enum Cell { OPEN, TREE, ROCK, BUILDING, GOLD, STUMP }

const CHUNK := 16
## Ground textures, in the layer order of the ground shader's texture
## array (constants L_* in shaders/ground.gdshader), as files under
## assets/jogo/ (cleaned by tools/clean_art.py). They go to the shader as
## one Texture2DArray, not one sampler each: WebGL 2 on phones (iPhone)
## has only 16 texture units and Godot's Compatibility renderer keeps the
## top 8 for itself, so a canvas shader may use at most 7 samplers of its
## own. With one sampler per texture the human plaza read Godot's default
## normal map (a flat lavender) on the phone. See docs/domains and ADR 0007.
const GROUND_LAYERS := [
	"lote-1/grama_1.jpg", # 0 grass_a
	"lote-1/grama_2.jpg", # 1 grass_b
	"lote-2/grama_3.jpg", # 2 grass_c
	"lote-2/grama_4.jpg", # 3 grass_d
	"lote-2/grama_escura.jpg", # 4 grass_dark
	"lote-2/chao_de_floresta.jpg", # 5 forest_floor
	"lote-1/caminho.jpg", # 6 path
	"lote-2/praca_humana.jpg", # 7 human_plaza
	"lote-2/praca_lagarta.jpg", # 8 lizard_plaza
]
## Side of every ground layer, in pixels (the cleaned textures are 1024).
const GROUND_LAYER_SIZE := 1024
## Samplers a canvas shader may declare and still work on phones.
const MAX_SHADER_SAMPLERS := 7

static var _ground_layers: Texture2DArray

var size := Rules.MAP_SIZE
var cells := PackedByteArray()
var tree_stock := {} # Vector2i -> int
var tree_species := {} # Vector2i -> int
var rock_variant := {} # Vector2i -> int
var mine_spots: Array[Vector2i] = [] # top-left cells of 2x2 mines
var decorations := {} # Vector2i -> sprite id (flowers, tufts...), visual only
var player_base := Vector2i(11, 84)
var enemy_base := Vector2i(84, 11)
var astar := AStarGrid2D.new()

var _rng := RandomNumberGenerator.new()
var _chunks := {} # Vector2i chunk -> Node2D with the chunk's sprites
var _flats := {} # Vector2i chunk -> Node2D drawing shadows and decorations
var _dirty_chunks := {}
var _ground: Polygon2D


func _init() -> void:
	# Trees, rocks and stumps are sorted with the units by foot point.
	y_sort_enabled = true


func generate(seed_text: String = Rules.MAP_SEED) -> void:
	_rng.seed = hash(seed_text)
	cells.resize(size * size)
	cells.fill(Cell.TREE)
	tree_stock.clear()
	tree_species.clear()
	rock_variant.clear()
	mine_spots.clear()
	decorations.clear()
	_carve_maze()
	_clear_disc(player_base, 8.5)
	_clear_disc(enemy_base, 8.5)
	_clear_disc(Vector2i(size / 2 - 1, size / 2 - 1), 6.5)
	_erode()
	_scatter_rock()
	_frame_border()
	_place_mines()
	_fill_unreachable()
	for y in size:
		for x in size:
			var c := Vector2i(x, y)
			match get_cell(c):
				Cell.TREE:
					tree_stock[c] = Rules.TREE_STOCK
					tree_species[c] = 0 if _rng.randf() < 0.55 else 1
				Cell.ROCK:
					rock_variant[c] = _rng.randi_range(0, 2)
	_place_decorations()
	_build_astar()
	_rebuild_visuals()


# --- Generation ------------------------------------------------------------

func _carve_maze() -> void:
	var rooms := size / Rules.MAZE_CELL
	var visited := {}
	var stack: Array[Vector2i] = [Vector2i(rooms / 2, rooms / 2)]
	visited[stack[0]] = true
	var dirs := [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]
	var edges: Array = []
	while not stack.is_empty():
		var cur: Vector2i = stack.back()
		var options: Array[Vector2i] = []
		for d: Vector2i in dirs:
			var n := cur + d
			if n.x >= 0 and n.y >= 0 and n.x < rooms and n.y < rooms and not visited.has(n):
				options.append(n)
		if options.is_empty():
			stack.pop_back()
			continue
		var next: Vector2i = options[_rng.randi_range(0, options.size() - 1)]
		visited[next] = true
		edges.append([cur, next])
		stack.append(next)
	# Extra links so the maze has loops and more than one route to each base.
	for y in rooms:
		for x in rooms:
			for d: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN]:
				var n := Vector2i(x, y) + d
				if n.x < rooms and n.y < rooms and _rng.randf() < Rules.MAZE_LOOP_CHANCE:
					edges.append([Vector2i(x, y), n])
	for y in rooms:
		for x in rooms:
			var center := _room_center(Vector2i(x, y))
			var half := _rng.randi_range(1, 2)
			_clear_rect(center - Vector2i(half, half), Vector2i(half * 2 + 2, half * 2 + 2))
	for e in edges:
		var a := _room_center(e[0])
		var b := _room_center(e[1])
		var width := _rng.randi_range(3, 4)
		var lo := Vector2i(mini(a.x, b.x), mini(a.y, b.y))
		var hi := Vector2i(maxi(a.x, b.x), maxi(a.y, b.y))
		_clear_rect(lo - Vector2i(width / 2, width / 2), hi - lo + Vector2i(width, width))


func _room_center(room: Vector2i) -> Vector2i:
	return room * Rules.MAZE_CELL + Vector2i(Rules.MAZE_CELL / 2, Rules.MAZE_CELL / 2)


func _clear_rect(origin: Vector2i, extent: Vector2i) -> void:
	for y in range(origin.y, origin.y + extent.y):
		for x in range(origin.x, origin.x + extent.x):
			set_cell_raw(Vector2i(x, y), Cell.OPEN)


func _clear_disc(center: Vector2i, radius: float) -> void:
	var r := ceili(radius)
	for y in range(center.y - r, center.y + r + 1):
		for x in range(center.x - r, center.x + r + 1):
			if Vector2(x - center.x, y - center.y).length() <= radius:
				set_cell_raw(Vector2i(x, y), Cell.OPEN)


## Nibbles corridor edges so walls look hand-painted rather than ruled.
func _erode() -> void:
	var flips: Array[Vector2i] = []
	for y in range(1, size - 1):
		for x in range(1, size - 1):
			var c := Vector2i(x, y)
			if get_cell(c) != Cell.TREE:
				continue
			var open := 0
			for d in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]:
				if get_cell(c + d) == Cell.OPEN:
					open += 1
			if open >= 1 and _rng.randf() < 0.18 * open:
				flips.append(c)
	for c in flips:
		set_cell_raw(c, Cell.OPEN)
	# A few lone trees inside open rooms break up the floor.
	for i in 160:
		var c := Vector2i(_rng.randi_range(2, size - 3), _rng.randi_range(2, size - 3))
		if get_cell(c) == Cell.OPEN and not _near_base(c, 11.0):
			set_cell_raw(c, Cell.TREE)


func _scatter_rock() -> void:
	var noise := FastNoiseLite.new()
	noise.seed = _rng.randi()
	noise.frequency = 0.075
	for y in size:
		for x in size:
			var c := Vector2i(x, y)
			if get_cell(c) == Cell.TREE and noise.get_noise_2d(x, y) > Rules.ROCK_THRESHOLD:
				set_cell_raw(c, Cell.ROCK)


func _frame_border() -> void:
	for y in size:
		for x in size:
			if x < 2 or y < 2 or x >= size - 2 or y >= size - 2:
				set_cell_raw(Vector2i(x, y), Cell.ROCK)


func _place_mines() -> void:
	var wanted: Array[Vector2i] = [
		player_base + Vector2i(6, -5), enemy_base + Vector2i(-7, 5),
		Vector2i(size / 2 - 1, size / 2 - 1),
	]
	# Dead ends of the labyrinth get the rest.
	var rooms := size / Rules.MAZE_CELL
	var candidates: Array[Vector2i] = []
	for y in rooms:
		for x in rooms:
			var c := _room_center(Vector2i(x, y))
			if not _near_base(c, 16.0) and c.distance_to(Vector2i(size / 2, size / 2)) > 10:
				candidates.append(c)
	for i in range(candidates.size() - 1, 0, -1): # seeded shuffle
		var j := _rng.randi_range(0, i)
		var tmp := candidates[i]
		candidates[i] = candidates[j]
		candidates[j] = tmp
	for c in candidates:
		if wanted.size() >= 11:
			break
		var far := true
		for w in wanted:
			if w.distance_to(c) < 14:
				far = false
		if far:
			wanted.append(c)
	for spot in wanted:
		var placed := _find_mine_spot(spot)
		if placed != Vector2i(-1, -1):
			mine_spots.append(placed)
			for d in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
				set_cell_raw(placed + d, Cell.GOLD)


func _find_mine_spot(near: Vector2i) -> Vector2i:
	for radius in 6:
		for dy in range(-radius, radius + 1):
			for dx in range(-radius, radius + 1):
				var c := near + Vector2i(dx, dy)
				if _block_is(c, Vector2i(2, 2), Cell.OPEN) and _block_is(c - Vector2i.ONE, Vector2i(4, 4), Cell.OPEN, true):
					return c
	return Vector2i(-1, -1)


func _block_is(origin: Vector2i, extent: Vector2i, kind: int, allow_trees := false) -> bool:
	for y in range(origin.y, origin.y + extent.y):
		for x in range(origin.x, origin.x + extent.x):
			var k := get_cell(Vector2i(x, y))
			if k != kind and not (allow_trees and k == Cell.TREE):
				return false
	return true


## Open pockets that cannot be reached from the player's base become forest.
func _fill_unreachable() -> void:
	var seen := {player_base: true}
	var queue: Array[Vector2i] = [player_base]
	while not queue.is_empty():
		var c: Vector2i = queue.pop_back()
		for d in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]:
			var n: Vector2i = c + d
			if not seen.has(n) and in_bounds(n) and get_cell(n) in [Cell.OPEN, Cell.GOLD]:
				seen[n] = true
				queue.append(n)
	for y in size:
		for x in size:
			var c := Vector2i(x, y)
			if get_cell(c) == Cell.OPEN and not seen.has(c):
				set_cell_raw(c, Cell.TREE)


func _near_base(c: Vector2i, radius: float) -> bool:
	return c.distance_to(player_base) < radius or c.distance_to(enemy_base) < radius


## Small painted decorations (N-15) on open ground, chosen once from the
## generated map: mushrooms and wood chips at the forest edge, pebbles by
## the rocks, flowers and grass tufts in the open rooms. They never block
## and stay off the base plazas. Uses cell hashes, not the map's RNG, so the
## map itself is the same as before they existed.
func _place_decorations() -> void:
	var center := Vector2(size, size) * 0.5
	for y in range(2, size - 2):
		for x in range(2, size - 2):
			var c := Vector2i(x, y)
			if get_cell(c) != Cell.OPEN:
				continue
			if Vector2(c).distance_to(player_base) < 6.5 or Vector2(c).distance_to(enemy_base) < 6.5 \
					or Vector2(c).distance_to(center) < 4.5:
				continue
			var trees := 0
			var rocks := 0
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					match get_cell(c + Vector2i(dx, dy)):
						Cell.TREE:
							trees += 1
						Cell.ROCK:
							rocks += 1
			var roll := (hash(Vector3i(x, y, 7)) & 1023) / 1024.0
			var pick := (hash(Vector3i(x, y, 11)) & 1023) / 1024.0
			var id := ""
			if trees > 0 and roll < Rules.DECOR_EDGE_CHANCE:
				id = _pick(pick, ["mushrooms_big", "mushrooms_small", "tuft_tall", "tuft_short", "wood_chips", "flowers_white"])
			elif rocks > 0 and roll < Rules.DECOR_EDGE_CHANCE:
				id = _pick(pick, ["pebbles_1", "pebbles_2", "pebbles_1", "tuft_short"])
			elif trees == 0 and rocks == 0 and roll < Rules.DECOR_OPEN_CHANCE:
				id = _pick(pick, ["flowers_white", "flowers_yellow", "flowers_pink", "tuft_tall", "tuft_short"])
			if id != "":
				decorations[c] = id


static func _pick(t: float, ids: Array) -> String:
	return ids[mini(int(t * ids.size()), ids.size() - 1)]


## Painted drawing for a tree cell: the species picks pine or round tree,
## a hash of the cell picks one of its three drawings.
func tree_sprite(c: Vector2i) -> String:
	var list: Array[String] = Sprites.PINES if tree_species.get(c, 0) == 0 else Sprites.ROUND_TREES
	return list[hash(Vector3i(c.x, c.y, 3)) % list.size()]


## Painted drawing for a rock cell. The rock pile (rock_2) stays the most
## common, since it reads best as a labyrinth wall.
func rock_sprite(c: Vector2i) -> String:
	var roll := hash(Vector3i(c.x, c.y, 5)) % 10
	if rock_variant.get(c, 0) == 1:
		return "rock_1" if roll < 6 else "rock_low"
	return "rock_2" if roll < 7 else "rock_3"


# --- Grid access -----------------------------------------------------------

func in_bounds(c: Vector2i) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < size and c.y < size


func get_cell(c: Vector2i) -> int:
	if not in_bounds(c):
		return Cell.ROCK
	return cells[c.y * size + c.x]


func set_cell_raw(c: Vector2i, kind: int) -> void:
	if in_bounds(c):
		cells[c.y * size + c.x] = kind


func is_walkable(c: Vector2i) -> bool:
	return get_cell(c) in [Cell.OPEN, Cell.STUMP]


func world_to_cell(p: Vector2) -> Vector2i:
	return Vector2i(floori(p.x), floori(p.y))


static func cell_center(c: Vector2i) -> Vector2:
	return Vector2(c.x + 0.5, c.y + 0.5)


func set_cell(c: Vector2i, kind: int) -> void:
	set_cell_raw(c, kind)
	astar.set_point_solid(c, not is_walkable(c))
	_dirty_chunks[c / CHUNK] = true
	cell_changed.emit(c)


func occupy(origin: Vector2i, extent: int) -> void:
	for y in extent:
		for x in extent:
			set_cell(origin + Vector2i(x, y), Cell.BUILDING)


func release(origin: Vector2i, extent: int) -> void:
	for y in extent:
		for x in extent:
			set_cell(origin + Vector2i(x, y), Cell.OPEN)


func area_free(origin: Vector2i, extent: int) -> bool:
	for y in extent:
		for x in extent:
			if get_cell(origin + Vector2i(x, y)) != Cell.OPEN:
				return false
	return true


# --- Trees -----------------------------------------------------------------

## Takes up to `amount` wood; returns what was taken. Empty trees become stumps.
func harvest_tree(c: Vector2i, amount: int) -> int:
	if get_cell(c) != Cell.TREE:
		return 0
	var left: int = tree_stock.get(c, 0)
	var taken := mini(amount, left)
	left -= taken
	if left <= 0:
		tree_stock.erase(c)
		set_cell(c, Cell.STUMP)
	else:
		tree_stock[c] = left
	return taken


## A tree a unit can stand next to, nearest to `from` (Chebyshev rings).
func nearest_tree(from: Vector2, radius: int) -> Vector2i:
	var origin := world_to_cell(from)
	var best := Vector2i(-1, -1)
	var best_d := INF
	for r in range(0, radius + 1):
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if maxi(absi(dx), absi(dy)) != r:
					continue
				var c := origin + Vector2i(dx, dy)
				if get_cell(c) != Cell.TREE or not _has_walkable_neighbor(c):
					continue
				var d := from.distance_to(cell_center(c))
				if d < best_d:
					best_d = d
					best = c
		if best != Vector2i(-1, -1) and r >= 2:
			return best
	return best


func _has_walkable_neighbor(c: Vector2i) -> bool:
	for d in [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.DOWN, Vector2i.UP]:
		if is_walkable(c + d):
			return true
	return false


# --- Pathfinding -----------------------------------------------------------

func _build_astar() -> void:
	astar.region = Rect2i(0, 0, size, size)
	astar.cell_size = Vector2.ONE
	astar.offset = Vector2(0.5, 0.5)
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	astar.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	astar.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	astar.update()
	for y in size:
		for x in size:
			var c := Vector2i(x, y)
			astar.set_point_solid(c, not is_walkable(c))


## Path in world units from `from` to any walkable cell touching the rect.
func path_to_rect(from: Vector2, rect: Rect2i) -> PackedVector2Array:
	var start := _walkable_near(world_to_cell(from))
	if start == Vector2i(-1, -1):
		return PackedVector2Array()
	var goals: Array[Vector2i] = []
	for y in range(rect.position.y - 1, rect.end.y + 1):
		for x in range(rect.position.x - 1, rect.end.x + 1):
			var c := Vector2i(x, y)
			if rect.has_point(c) or not is_walkable(c):
				continue
			goals.append(c)
	if goals.is_empty():
		return PackedVector2Array()
	var center := Vector2(rect.get_center())
	goals.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return from.distance_squared_to(cell_center(a)) + center.distance_squared_to(cell_center(a)) * 0.1 \
			< from.distance_squared_to(cell_center(b)) + center.distance_squared_to(cell_center(b)) * 0.1)
	for goal in goals.slice(0, 6):
		var path := _raw_path(start, goal)
		if not path.is_empty():
			return smooth(from, path)
	return PackedVector2Array()


func find_path(from: Vector2, to: Vector2) -> PackedVector2Array:
	var start := _walkable_near(world_to_cell(from))
	var goal := _walkable_near(world_to_cell(to))
	if start == Vector2i(-1, -1) or goal == Vector2i(-1, -1):
		return PackedVector2Array()
	var path := _raw_path(start, goal)
	if path.is_empty():
		return path
	if is_walkable(world_to_cell(to)):
		path[path.size() - 1] = to
	return smooth(from, path)


func _raw_path(start: Vector2i, goal: Vector2i) -> PackedVector2Array:
	if start == goal:
		return PackedVector2Array([cell_center(goal)])
	return astar.get_point_path(start, goal)


func _walkable_near(c: Vector2i) -> Vector2i:
	if is_walkable(c):
		return c
	for r in range(1, 5):
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				var n := c + Vector2i(dx, dy)
				if is_walkable(n):
					return n
	return Vector2i(-1, -1)


## String pulling: drop waypoints that are in plain sight of the last kept one.
func smooth(from: Vector2, path: PackedVector2Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	var anchor := from
	var i := 0
	while i < path.size():
		var j := path.size() - 1
		while j > i and not line_clear(anchor, path[j], 0.32):
			j -= 1
		out.append(path[j])
		anchor = path[j]
		i = j + 1
	return out


func line_clear(a: Vector2, b: Vector2, radius: float) -> bool:
	var dist := a.distance_to(b)
	var steps := maxi(1, ceili(dist / 0.25))
	var side := (b - a).normalized().orthogonal() * radius
	for s in steps + 1:
		var p := a.lerp(b, float(s) / steps)
		if not is_walkable(world_to_cell(p)) or not is_walkable(world_to_cell(p + side)) \
				or not is_walkable(world_to_cell(p - side)):
			return false
	return true


## Pushes a circle out of blocked tiles. Returns the corrected position.
func collide_circle(p: Vector2, radius: float) -> Vector2:
	var c := world_to_cell(p)
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			var n := c + Vector2i(dx, dy)
			if is_walkable(n):
				continue
			var closest := Vector2(clampf(p.x, n.x, n.x + 1), clampf(p.y, n.y, n.y + 1))
			var delta := p - closest
			var d := delta.length()
			if d < radius:
				if d < 0.0001:
					delta = p - cell_center(n)
					d = maxf(delta.length(), 0.0001)
				p += delta / d * (radius - d)
	return p


# --- Visuals ---------------------------------------------------------------

func _process(_delta: float) -> void:
	if _dirty_chunks.is_empty():
		return
	for key in _dirty_chunks:
		_build_chunk(key)
	_dirty_chunks.clear()


func _rebuild_visuals() -> void:
	for node in _chunks.values():
		node.queue_free()
	for node in _flats.values():
		node.queue_free()
	_chunks.clear()
	_flats.clear()
	if _ground:
		_ground.queue_free()
	_ground = _build_ground()
	add_child(_ground)
	for cy in ceili(float(size) / CHUNK):
		for cx in ceili(float(size) / CHUNK):
			_build_chunk(Vector2i(cx, cy))


## One Sprite2D per tree, rock and stump (Y-sorted with the units), and one
## flat node per chunk that draws the soft shadows and the decorations,
## which lie on the ground and never cover anything. Each cell gets a small
## jitter, flip, scale and tint from its hash, as before (ADR 0007: this is
## why there is no TileMapLayer).
func _build_chunk(key: Vector2i) -> void:
	if _chunks.has(key):
		_chunks[key].queue_free()
	if _flats.has(key):
		_flats[key].queue_free()
	var node := Node2D.new()
	node.name = "Chunk_%d_%d" % [key.x, key.y]
	node.y_sort_enabled = true
	var flat_items: Array = [] # [kind, screen point, id, flip, scale, tint]
	for y in range(key.y * CHUNK, mini((key.y + 1) * CHUNK, size)):
		for x in range(key.x * CHUNK, mini((key.x + 1) * CHUNK, size)):
			var c := Vector2i(x, y)
			var h := hash(c)
			var jitter := Vector2(((h & 255) / 255.0 - 0.5) * 0.3, (((h >> 8) & 255) / 255.0 - 0.5) * 0.3)
			var flip := ((h >> 16) & 1) == 1
			var scale := 0.9 + ((h >> 24) & 127) / 127.0 * 0.2
			var tint := 0.92 + (((h >> 4) & 63) / 63.0) * 0.12
			var id := ""
			var shadow := 0.0
			match get_cell(c):
				Cell.TREE:
					id = tree_sprite(c)
					shadow = 0.55
				Cell.ROCK:
					id = rock_sprite(c)
					scale = 0.95 + ((h >> 24) & 127) / 127.0 * 0.15
					shadow = 0.6
				Cell.STUMP:
					id = "stump"
					shadow = 0.38
				Cell.OPEN:
					if decorations.has(c):
						var at := Iso.to_screen(cell_center(c) + jitter * 2.0)
						flat_items.append(["decor", at, decorations[c], flip, 0.85 + ((h >> 24) & 127) / 127.0 * 0.3, tint])
					continue
				_:
					continue
			var foot := Iso.to_screen(cell_center(c) + jitter)
			var sprite := Sprites.node(id, flip, scale)
			sprite.position = foot
			sprite.modulate = Color(tint, tint, tint)
			node.add_child(sprite)
			flat_items.append(["shadow", foot, "", false, shadow * scale, 1.0])
	add_child(node)
	_chunks[key] = node
	var flat := Node2D.new()
	flat.name = "Flat_%d_%d" % [key.x, key.y]
	flat.z_index = -5
	# Shadows are drawn by the flat node itself, so its decoration sprites
	# (children, drawn after it) are never darkened by a tree's shadow.
	flat.draw.connect(_draw_shadows.bind(flat, flat_items))
	for item: Array in flat_items:
		if item[0] == "decor":
			var sprite := Sprites.node(item[2], item[3], item[4])
			sprite.position = item[1]
			var tint: float = item[5]
			sprite.modulate = Color(tint, tint, tint)
			flat.add_child(sprite)
	add_child(flat)
	_flats[key] = flat


func _draw_shadows(flat: Node2D, items: Array) -> void:
	for item: Array in items:
		if item[0] == "shadow":
			Sprites.draw_shadow(flat, item[1], item[4])


## One big polygon with the ground shader: grass in the rooms, path around
## the bases and the central plaza, darker floor under forest and rock. The
## terrain kinds go to the shader as a small data image; the shader blends
## them with noise, so there are no transition tiles (plan, section on the
## ground). It reaches well past the map so the screen edge is never empty.
func _build_ground() -> Polygon2D:
	var node := Polygon2D.new()
	node.name = "Ground"
	node.z_index = -10
	var lo := -float(size)
	var hi := float(size) * 2.0
	node.polygon = PackedVector2Array([
		Iso.to_screen(Vector2(lo, lo)), Iso.to_screen(Vector2(hi, lo)),
		Iso.to_screen(Vector2(hi, hi)), Iso.to_screen(Vector2(lo, hi)),
	])
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/ground.gdshader")
	mat.set_shader_parameter("terrain", ImageTexture.create_from_image(terrain_image()))
	mat.set_shader_parameter("terrain_b", ImageTexture.create_from_image(terrain_image_b()))
	mat.set_shader_parameter("map_size", float(size))
	mat.set_shader_parameter("tile_w", Iso.TILE_W)
	mat.set_shader_parameter("tile_h", Iso.TILE_H)
	mat.set_shader_parameter("ground", ground_layers())
	node.material = mat
	return node


## The ground textures as one Texture2DArray (see GROUND_LAYERS), built once
## and kept for later matches. Each layer is read back from the imported
## texture and given the same format and mipmaps, since the web build reads
## back RGBA8 without mipmaps and the desktop build keeps the imported ones.
static func ground_layers() -> Texture2DArray:
	if _ground_layers:
		return _ground_layers
	var array := Texture2DArray.new()
	var err := array.create_from_images(ground_layer_images())
	if err != OK:
		push_error("não deu para montar as texturas do chão (erro %d)" % err)
	_ground_layers = array
	return array


## The layers of ground_layers(), one Image per GROUND_LAYERS entry, all
## RGB8, GROUND_LAYER_SIZE square, with mipmaps.
static func ground_layer_images() -> Array[Image]:
	var images: Array[Image] = []
	for file: String in GROUND_LAYERS:
		var tex: Texture2D = load("res://assets/jogo/" + file)
		var img: Image = tex.get_image() if tex else null
		if img == null or img.is_empty():
			push_error("textura do chão não carregou: " + file)
			img = Image.create(GROUND_LAYER_SIZE, GROUND_LAYER_SIZE, false, Image.FORMAT_RGB8)
		if img.is_compressed():
			img.decompress()
		img.clear_mipmaps()
		img.convert(Image.FORMAT_RGB8)
		if img.get_size() != Vector2i(GROUND_LAYER_SIZE, GROUND_LAYER_SIZE):
			img.resize(GROUND_LAYER_SIZE, GROUND_LAYER_SIZE, Image.INTERPOLATE_LANCZOS)
		img.generate_mipmaps()
		images.append(img)
	return images


## Terrain kinds per cell for the ground shader: R path (central plaza),
## G forest floor, B rock floor, A lizard plaza.
func terrain_image() -> Image:
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var center := Vector2(size, size) * 0.5
	for y in size:
		for x in size:
			var c := Vector2i(x, y)
			var px := Color(0, 0, 0, 0)
			match get_cell(c):
				Cell.TREE, Cell.STUMP:
					px.g = 1.0
				Cell.ROCK:
					px.b = 1.0
			if Vector2(c).distance_to(center) < 4.0:
				px.r = 1.0
			if Vector2(c).distance_to(enemy_base) < 5.5:
				px.a = 1.0
			img.set_pixel(x, y, px)
	return img


## Second terrain image: R human plaza (flagstone around the Posto),
## G how close the cell is to forest or rock (dark grass), 1 next to it.
func terrain_image_b() -> Image:
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	for y in size:
		for x in size:
			var c := Vector2i(x, y)
			var px := Color(0, 0, 0, 1)
			if Vector2(c).distance_to(player_base) < 5.5:
				px.r = 1.0
			if get_cell(c) in [Cell.OPEN, Cell.GOLD, Cell.BUILDING]:
				var best := 9.0
				for dy in range(-2, 3):
					for dx in range(-2, 3):
						if get_cell(c + Vector2i(dx, dy)) in [Cell.TREE, Cell.STUMP, Cell.ROCK]:
							best = minf(best, Vector2(dx, dy).length())
				px.g = clampf(1.0 - (best - 1.0) / 1.9, 0.0, 1.0)
			img.set_pixel(x, y, px)
	return img


# --- Minimap ---------------------------------------------------------------

func minimap_image() -> Image:
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	for y in size:
		for x in size:
			var c := Vector2i(x, y)
			var color: Color
			match get_cell(c):
				Cell.TREE:
					color = Color("2f7a3a")
				Cell.ROCK:
					color = Color("6c6f86")
				Cell.GOLD:
					color = Color("ffd24a")
				Cell.STUMP:
					color = Color("8fb35a")
				Cell.BUILDING:
					color = Color("e8dcc0")
				_:
					color = Color("9ad65a")
			img.set_pixel(x, y, color)
	return img
