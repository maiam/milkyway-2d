class_name Sprites
extends RefCounted
## Painted sprites from assets/jogo/ (cleaned by tools/clean_art.py) shown as
## camera-facing quads in the 3D scene (ADR 0005). Each sprite has a foot
## point: the pixel that stands on the map position. Quads face the
## isometric camera, so the depth buffer sorts them like the plan's painter
## order (nearer foot draws in front).

const DIR := "res://assets/jogo/lote-1/"
## id -> [file, foot point in pixels (x, y from the top-left)]
const CATALOG := {
	"pine": ["pinheiro_1.png", Vector2(121, 377)],
	"round_tree": ["copa_redonda_1.png", Vector2(146, 342)],
	"stump": ["toco.png", Vector2(119, 135)],
	"rock_1": ["rocha_1.png", Vector2(120, 190)],
	"rock_2": ["rocha_2.png", Vector2(136, 209)],
	"gold": ["ouro_cheio.png", Vector2(251, 330)],
	"keep": ["posto_do_alvorecer.png", Vector2(393, 484)],
}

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
