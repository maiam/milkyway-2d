class_name Sprites
extends RefCounted
## Painted sprites from assets/jogo/ (cleaned by tools/clean_art.py) shown as
## camera-facing quads in the 3D scene (ADR 0005). Each sprite has a foot
## point: the pixel that stands on the map position. Quads face the
## isometric camera, so the depth buffer sorts them like the plan's painter
## order (nearer foot draws in front).

const DIR := "res://assets/jogo/"
## id -> [file under assets/jogo/, foot point in pixels (x, y from the
## top-left)]. Foot points come from tools/clean_art.py's output.
const CATALOG := {
	# Lote 1
	"pine": ["lote-1/pinheiro_1.png", Vector2(121, 377)],
	"round_tree": ["lote-1/copa_redonda_1.png", Vector2(146, 342)],
	"stump": ["lote-1/toco.png", Vector2(119, 135)],
	"rock_1": ["lote-1/rocha_1.png", Vector2(120, 190)],
	"rock_2": ["lote-1/rocha_2.png", Vector2(136, 209)],
	"gold": ["lote-1/ouro_cheio.png", Vector2(251, 330)],
	"keep": ["lote-1/posto_do_alvorecer.png", Vector2(393, 484)],
	# Lote 2
	"pine_2": ["lote-2/pinheiro_2.png", Vector2(134, 352)],
	"pine_3": ["lote-2/pinheiro_3.png", Vector2(107, 374)],
	"round_tree_2": ["lote-2/copa_redonda_2.png", Vector2(108, 255)],
	"round_tree_3": ["lote-2/copa_redonda_3.png", Vector2(161, 336)],
	"rock_3": ["lote-2/rocha_3.png", Vector2(116, 229)],
	"rock_low": ["lote-2/rocha_baixa.png", Vector2(135, 143)],
	"gold_low": ["lote-2/ouro_com_pouco.png", Vector2(251, 326)],
	"gold_empty": ["lote-2/ouro_vazio.png", Vector2(251, 326)],
	# Lote 2, N-15 decorations (no collision, drawn on open ground)
	"flowers_white": ["lote-2/flores_brancas.png", Vector2(46, 65)],
	"flowers_yellow": ["lote-2/flores_amarelas.png", Vector2(44, 65)],
	"flowers_pink": ["lote-2/flores_rosa.png", Vector2(45, 64)],
	"tuft_tall": ["lote-2/tufo_alto.png", Vector2(40, 60)],
	"tuft_short": ["lote-2/tufo_baixo.png", Vector2(42, 46)],
	"mushrooms_big": ["lote-2/cogumelos_grandes.png", Vector2(42, 63)],
	"mushrooms_small": ["lote-2/cogumelos_pequenos.png", Vector2(31, 49)],
	"pebbles_1": ["lote-2/pedrinhas_1.png", Vector2(38, 41)],
	"pebbles_2": ["lote-2/pedrinhas_2.png", Vector2(34, 39)],
	"wood_chips": ["lote-2/lascas.png", Vector2(39, 41)],
}

## Drawings that can stand for one kind of map cell. WorldMap picks one per
## cell by a hash of the cell, so the choice never changes the map itself.
const PINES: Array[String] = ["pine", "pine_2", "pine_3"]
const ROUND_TREES: Array[String] = ["round_tree", "round_tree_2", "round_tree_3"]

static var _meshes := {}
static var _material: ShaderMaterial


static func texture(id: String) -> Texture2D:
	return load(DIR + CATALOG[id][0])


static func material() -> ShaderMaterial:
	if _material == null:
		_material = ShaderMaterial.new()
		_material.shader = load("res://shaders/sprite.gdshader")
	return _material


## A quad the size of the sprite, offset so its foot point sits at the origin.
static func quad(id: String) -> QuadMesh:
	if not _meshes.has(id):
		var tex := texture(id)
		var px := Vector2(tex.get_width(), tex.get_height())
		var foot: Vector2 = CATALOG[id][1]
		var mesh := QuadMesh.new()
		mesh.size = px * Iso.PIXEL_SIZE
		mesh.center_offset = Vector3((px.x * 0.5 - foot.x) * Iso.PIXEL_SIZE, (foot.y - px.y * 0.5) * Iso.PIXEL_SIZE, 0.0)
		mesh.material = material_for(id)
		_meshes[id] = mesh
	return _meshes[id]


## Material for one sprite. `tinted` reads the multimesh instance color.
static func material_for(id: String, tinted := false) -> ShaderMaterial:
	var key := "mat_%s_%s" % [id, tinted]
	if not _meshes.has(key):
		var mat := material().duplicate() as ShaderMaterial
		mat.set_shader_parameter("sprite", texture(id))
		mat.set_shader_parameter("tinted", tinted)
		_meshes[key] = mat
	return _meshes[key]


## Basis that makes a quad face the camera, optionally mirrored and scaled.
static func basis(flip := false, scale := 1.0) -> Basis:
	return Iso.camera_basis() * Basis.from_scale(Vector3(-scale if flip else scale, scale, scale))


## One sprite as a node, standing at the parent's origin.
static func node(id: String, flip := false, scale := 1.0, node_name := "") -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = quad(id)
	mi.basis = basis(flip, scale)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if node_name != "":
		mi.name = node_name
	return mi
