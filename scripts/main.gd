extends Node3D
## Entry point: builds the scene in code and wires the pieces together.
## See docs/ARCHITECTURE.md for how the scripts relate.

var game: Match
var cam: RtsCamera
var fx: Effects
var input: PlayerInput
var hud: Hud
var overlay: Overlay


func _ready() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("2f5d34")
	e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.environment = e
	add_child(env)

	game = Match.new()
	game.name = "Match"
	add_child(game)
	cam = RtsCamera.new()
	cam.name = "Camera"
	cam.bounds = Rect2(4, 6, Rules.MAP_SIZE - 8, Rules.MAP_SIZE - 6)
	add_child(cam)
	fx = Effects.new()
	fx.map = game.map
	add_child(fx)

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

	# Phones and tablets render the 3D view at a lower resolution; the HUD
	# stays sharp because it is drawn separately.
	if OS.has_feature("web_android") or OS.has_feature("web_ios") or OS.has_feature("mobile"):
		get_viewport().scaling_3d_scale = 0.7


## Developer aid for screenshots (tools/preview.sh): MW_FOCUS="x,z",
## MW_ZOOM (visible height in tiles, 5.5 to 26), MW_SELECT_ALL=1. Ignored unless the variables are set.
func _preview_from_env() -> void:
	var focus := OS.get_environment("MW_FOCUS")
	if focus != "":
		var parts := focus.split(",")
		cam.look_at_ground(Vector2(float(parts[0]), float(parts[1])))
	var zoom := OS.get_environment("MW_ZOOM")
	if zoom != "":
		cam.view_size = float(zoom)
		cam._apply()
	if OS.get_environment("MW_SELECT_ALL") == "1":
		input.select(game.units_of(Rules.PLAYER))
