extends Node2D
## Entry point: builds the scene in code and wires the pieces together.
## See docs/ARCHITECTURE.md for how the scripts relate.

var game: Match
var cam: RtsCamera
var fx: Effects
var input: PlayerInput
var hud: Hud
var overlay: Overlay
var world: Node2D


func _ready() -> void:
	# The 2D world (ADR 0007): map, entities and effects sorted together by
	# foot point. Sprites are painted at twice the zoom-1 size, so they are
	# drawn with mipmaps to stay smooth when zoomed out.
	world = Node2D.new()
	world.name = "World"
	world.y_sort_enabled = true
	world.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(world)
	game = Match.new()
	game.name = "Match"
	world.add_child(game)
	cam = RtsCamera.new()
	cam.name = "Camera"
	cam.bounds = Rect2(4, 6, Rules.MAP_SIZE - 8, Rules.MAP_SIZE - 6)
	add_child(cam)
	fx = Effects.new()
	fx.map = game.map
	fx.name = "Effects"
	world.add_child(fx)

	input = PlayerInput.new()
	input.game = game
	input.cam = cam
	input.fx = fx
	hud = Hud.new()
	hud.layer = 2
	hud.game = game
	hud.input = input
	hud.cam = cam
	input.hud = hud
	add_child(input)

	var overlay_layer := CanvasLayer.new()
	overlay_layer.layer = 1
	add_child(overlay_layer)
	overlay = Overlay.new()
	overlay.game = game
	overlay.cam = cam
	overlay.input = input
	overlay_layer.add_child(overlay)

	game.shot.connect(fx.shot)
	game.tree_felled.connect(fx.tree_fall)
	game.entity_removed.connect(fx.death)
	game.start()
	add_child(hud)
	hud.build()
	cam.look_at_ground(game.keep.pos + Vector2(6, -4))
	_preview_from_env()


## Developer aid for screenshots (tools/preview.sh): MW_FOCUS="x,y" (map tiles),
## MW_ZOOM (visible height in tiles, 5.5 to 26), MW_SELECT_ALL=1, and
## MW_DEMO=1 (a watch tower, a knight and an archer near the post and four
## lizards coming at them, to see a fight). Ignored unless the variables are set.
func _preview_from_env() -> void:
	var focus := OS.get_environment("MW_FOCUS")
	if focus != "":
		var parts := focus.split(",")
		cam.look_at_ground(Vector2(float(parts[0]), float(parts[1])))
	var zoom := OS.get_environment("MW_ZOOM")
	if zoom != "":
		cam.view_size = float(zoom)
		cam._apply()
	if OS.get_environment("MW_DEMO") == "1":
		game.resources[Rules.PLAYER] = {"wood": 500, "gold": 500}
		game.buy("knight")
		game.buy("archer")
		game.place_tower(game.map.player_base + Vector2i(4, -6))
		for i in 4:
			var kind := "lizard_shaman" if i == 3 else "lizard_warrior"
			game.spawn_unit(kind, game.keep.pos + Vector2(7.0 + i * 0.6, -6.0 + i * 0.5))
	if OS.get_environment("MW_SELECT_ALL") == "1":
		input.select(game.units_of(Rules.PLAYER))
