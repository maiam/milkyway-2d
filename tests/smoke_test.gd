extends SceneTree
## Headless smoke test of the match rules and the map.
## Run: godot --headless --script res://tests/smoke_test.gd
## Exits with code 1 when a check fails. See docs/OPERATIONS.md.

const EXPECTED_CHECKS := 31

var failures: Array[String] = []
var checks := 0
var game: Match


func _initialize() -> void:
	game = Match.new()
	root.add_child(game)
	game.start()
	_check_map()
	_check_iso_view()
	_check_ground()
	_check_gathering()
	_check_buying_and_tower()
	_check_raid_and_fight()
	_check_victory()
	if checks != EXPECTED_CHECKS:
		failures.append("rodaram %d de %d verificações (erro de script no meio?)" % [checks, EXPECTED_CHECKS])
	if failures.is_empty():
		print("SMOKE OK")
		quit(0)
	else:
		for f in failures:
			printerr("FAIL: " + f)
		quit(1)


func check(ok: bool, what: String) -> void:
	checks += 1
	print(("ok   " if ok else "FAIL ") + what)
	if not ok:
		failures.append(what)


func run(seconds: float) -> void:
	var dt := 1.0 / 30.0
	for i in int(seconds / dt):
		game._physics_process(dt)
		if game.over:
			return


func _count(kind: int) -> int:
	var n := 0
	for c in game.map.cells:
		if c == kind:
			n += 1
	return n


func _check_map() -> void:
	var map := game.map
	check(map.size == 96, "mapa tem 96x96 células")
	check(_count(WorldMap.Cell.TREE) > 1500, "mapa tem floresta densa (%d árvores)" % _count(WorldMap.Cell.TREE))
	check(_count(WorldMap.Cell.ROCK) > 300, "mapa tem rochas (%d)" % _count(WorldMap.Cell.ROCK))
	check(game.mines.size() >= 6, "mapa tem minas de ouro espalhadas (%d)" % game.mines.size())
	var path := map.path_to_rect(game.keep.pos + Vector2(3, 0), game.fort.rect())
	check(not path.is_empty(), "existe caminho do posto ao forte pelo labirinto")
	var again := WorldMap.new()
	root.add_child(again)
	again.generate()
	var same := again.cells.size() == map.cells.size()
	for i in map.cells.size():
		var kind := map.cells[i]
		if kind == WorldMap.Cell.BUILDING:
			kind = WorldMap.Cell.OPEN
		if same and again.cells[i] != kind:
			same = false
	check(same, "o mapa é sempre o mesmo para a mesma semente")
	again.queue_free()
	var decor_ok := map.decorations.size() > 100
	for c in map.decorations:
		if map.get_cell(c) != WorldMap.Cell.OPEN or Vector2(c).distance_to(map.player_base) < 6.5:
			decor_ok = false
	check(decor_ok, "enfeites só em chão livre e fora da praça do posto (%d)" % map.decorations.size())


func _first(kind: String, side := Rules.PLAYER) -> Entity:
	for u in game.units_of(side):
		if u.kind == kind:
			return u
	return null


## The 2D scene must match the plan's 2:1 tiles (ADR 0007).
func _check_iso_view() -> void:
	var p := Vector2(13.5, 71.25)
	check(Iso.from_screen(Iso.to_screen(p)).distance_to(p) < 0.0001, "conversão mapa <-> tela isométrica ida e volta")
	var x_on_screen := Iso.to_screen(Vector2(1, 0)) - Iso.to_screen(Vector2.ZERO)
	check(x_on_screen.distance_to(Vector2(64, 32)) < 0.01, "um tile em x vira (64, 32) px na cena 2D (%s)" % x_on_screen)
	var cam := RtsCamera.new()
	cam.look_at_ground(Vector2(40, 50))
	var screen := cam.map_to_screen(p)
	check(cam.ground_point(screen).distance_to(p) < 0.001, "câmera acha o ponto do chão sob o toque (ida e volta)")
	cam.free()
	var tree_node: Node = null
	for chunk in game.map.get_children():
		if chunk.name.begins_with("Chunk_") and chunk.get_child_count() > 0:
			tree_node = chunk.get_child(0)
			break
	check(game.y_sort_enabled and game.map.y_sort_enabled and tree_node is Sprite2D,
		"árvores e unidades se ordenam juntas pelo pé (Y-sort)")
	var sprites_ok := true
	for id in Sprites.CATALOG:
		var tex := Sprites.texture(id)
		var foot: Vector2 = Sprites.CATALOG[id][1]
		if tex == null or not Rect2(Vector2.ZERO, tex.get_size()).has_point(foot):
			sprites_ok = false
	check(sprites_ok, "sprites pintados carregam e o pé fica dentro da imagem")
	var looks_ok := true
	var units: Array[Entity] = game.units_of(Rules.PLAYER) + game.units_of(Rules.ENEMY)
	for unit in units:
		var look := unit.body as UnitLook
		if look == null or look.get_node("Front").texture == null or look.get_node("Back").texture == null:
			looks_ok = false
			continue
		look.set_look(-1.0, true, "wood")
		var back_node: Sprite2D = look.get_node("Back")
		if look.get_node("Front").visible or not back_node.visible or not back_node.flip_h:
			looks_ok = false
		look.set_look(1.0, false, "")
	check(looks_ok and units.size() > 0, "unidades usam as folhas pintadas, com costas e espelho (%d)" % units.size())
	var mine: Entity = game.mines[0]
	var shown: Array[String] = []
	for amount in [mine.stock, Rules.GOLD_LOW, 0]:
		var saved: int = mine.stock
		mine.stock = amount
		mine.refresh_mine()
		for part in ["Rich", "Low", "Empty"]:
			if mine.body.get_node(part).visible:
				shown.append(part)
		mine.stock = saved
	mine.refresh_mine()
	check(shown == ["Rich", "Low", "Empty"], "mina troca de desenho conforme o ouro acaba (%s)" % ", ".join(shown))


## The ground shader has to fit a phone's texture units (see
## WorldMap.GROUND_LAYERS), and every ground layer has to be built, the
## human plaza included (it came out lavender on the iPhone before).
func _check_ground() -> void:
	var code: String = (load("res://shaders/ground.gdshader") as Shader).code
	var samplers := RegEx.create_from_string("(?m)^\\s*uniform\\s+sampler").search_all(code).size()
	check(samplers <= WorldMap.MAX_SHADER_SAMPLERS,
		"shader do chão usa %d texturas próprias (máximo %d no celular)" % [samplers, WorldMap.MAX_SHADER_SAMPLERS])
	var layers := WorldMap.ground_layer_images()
	var plaza: Image = layers[7] if layers.size() == WorldMap.GROUND_LAYERS.size() else null
	var same := true
	for img in layers:
		same = same and img.get_format() == Image.FORMAT_RGB8 and img.has_mipmaps() and img.get_width() == WorldMap.GROUND_LAYER_SIZE
	var center := plaza.get_pixel(512, 512) if plaza and same else Color.BLACK
	var lavender := plaza != null and center.b > center.r + 0.2 and center.b > center.g + 0.2
	check(plaza != null and not lavender and center.v > 0.3,
		"texturas do chão em uma só lista, com a praça do posto em pedra (%d camadas, centro %s)" % [layers.size(), center.to_html(false)])


func _check_gathering() -> void:
	var worker := _first("worker")
	var wood_before: int = game.resources[Rules.PLAYER].wood
	var tree := game.map.nearest_tree(worker.pos, 12)
	check(tree != Vector2i(-1, -1), "há árvore perto do posto")
	game.command([worker] as Array[Entity], WorldMap.cell_center(tree))
	check(worker.order == "gather", "operário aceita ordem de cortar árvore")
	var gold_worker: Entity = game.units_of(Rules.PLAYER).filter(func(u: Entity) -> bool: return u.kind == "worker")[1]
	var mine: Entity = null
	for m in game.mines:
		if mine == null or m.pos.distance_to(game.keep.pos) < mine.pos.distance_to(game.keep.pos):
			mine = m
	var gold_before: int = game.resources[Rules.PLAYER].gold
	game.command([gold_worker] as Array[Entity], mine.pos)
	run(40.0)
	check(game.resources[Rules.PLAYER].wood > wood_before, "madeira entra no estoque (%d -> %d)" % [wood_before, game.resources[Rules.PLAYER].wood])
	check(game.resources[Rules.PLAYER].gold > gold_before, "ouro entra no estoque (%d -> %d)" % [gold_before, game.resources[Rules.PLAYER].gold])


func _check_buying_and_tower() -> void:
	game.resources[Rules.PLAYER] = {"wood": 500, "gold": 500}
	for kind in ["worker", "knight", "archer"]:
		check(game.buy(kind), "compra de %s" % Rules.display_name(kind))
	var placed := false
	for dy in range(-8, 9):
		for dx in range(-8, 9):
			var origin := game.map.player_base + Vector2i(dx, dy)
			if not placed and game.tower_fits(origin):
				placed = game.place_tower(origin)
	check(placed, "torre cabe e é construída perto do posto")
	check(not game.tower_fits(game.map.enemy_base), "torre não pode ser construída longe do posto")


func _check_raid_and_fight() -> void:
	if game.time < Rules.FIRST_RAID:
		run(Rules.FIRST_RAID - game.time + 0.5)
	var raiders := game.units_of(Rules.ENEMY).filter(func(u: Entity) -> bool: return u.raider)
	check(raiders.size() >= Rules.RAID_SIZE, "ataque lagarto sai do forte aos %ds" % int(Rules.FIRST_RAID))
	check(_first("lizard_chief", Rules.ENEMY) != null, "chefe lagarto guarda o forte")
	check(_first("lizard_fisher", Rules.ENEMY) != null, "pescadores lagarto trabalham no forte")
	var knight := _first("knight")
	var lizard := game.spawn_unit("lizard_warrior", knight.pos + Vector2(1.2, 0))
	var archer := _first("archer")
	archer.pos = knight.pos + Vector2(-1.5, 0.5)
	run(10.0)
	check(not lizard.alive, "cavaleiro e arqueiro derrubam um guerreiro lagarto")


func _check_victory() -> void:
	var won := [false]
	game.ended.connect(func(v: bool) -> void: won[0] = v)
	var knight := _first("knight")
	game.fort.health = 1.0
	game._hit(knight, game.fort, 20)
	check(game.over and won[0], "derrubar o forte vence a partida")
	game.start()
	check(not game.over and game.fort.alive, "recomeçar gera uma partida nova")
