class_name Art
extends RefCounted
## Procedural art in the project's style: chunky "vinyl toy" proportions,
## rounded (beveled) shapes, per-part painted gradients, toon shading and
## clean dark outlines. Every model is built from primitives in code, so the
## game ships no third-party art. See docs/domains/arte-e-assets.md.

const OUTLINE := Color("2a1b2e")
const P := {
	"grass": Color("74c043"), "grass_light": Color("98d65a"), "grass_dark": Color("68b93a"),
	"dirt": Color("e2b66c"), "plaza": Color("ecd39a"), "plaza_lizard": Color("b9a46a"),
	"forest_floor": Color("3f7d36"), "rock_floor": Color("75876d"),
	"trunk": Color("7d4f2a"), "trunk_light": Color("a8713b"), "wood_cut": Color("f0cf8f"),
	"pine": Color("17704a"), "pine_light": Color("3cc46c"),
	"leaf": Color("4a9f2b"), "leaf_light": Color("b2ea4f"),
	"rock": Color("6f7a99"), "rock_light": Color("c2cae0"),
	"mine_rock": Color("7b6f66"), "mine_rock_light": Color("c3b5a2"),
	"gold": Color("f29b11"), "gold_light": Color("ffe65c"),
	"stone": Color("c9b893"), "stone_light": Color("f6ecd3"),
	"blue": Color("2c64dc"), "blue_light": Color("62a8ff"),
	"red": Color("c92a36"), "red_light": Color("ff6656"),
	"metal": Color("7f8ca6"), "metal_light": Color("eef3fb"),
	"trim": Color("d9951a"), "trim_light": Color("ffd95c"),
	"skin": Color("eb9a72"), "skin_light": Color("ffcfa6"),
	"denim": Color("355fa8"), "denim_light": Color("6c95d8"),
	"vest": Color("ff7a1a"), "vest_light": Color("ffb03c"), "lime": Color("c9ff3a"),
	"hat": Color("f6b91e"), "hat_light": Color("ffe66a"),
	"plaid": Color("9a5733"), "plaid_light": Color("c98552"),
	"boot": Color("6b4a33"), "boot_light": Color("a4775a"),
	"hood": Color("2f9443"), "hood_light": Color("74d96b"), "khaki": Color("a88c5c"),
	"scarf": Color("ffcf2e"), "orange": Color("f07d1f"), "teal": Color("2b8f8f"),
	"lizard": Color("2b9a62"), "lizard_light": Color("8de07a"), "belly": Color("f1e3a0"),
	"bone": Color("e9dcb8"), "bone_light": Color("fffaf0"), "mud": Color("5e4b33"),
	"thatch": Color("b5862f"), "thatch_light": Color("f0cc72"), "leather": Color("7a4a2a"),
	"white": Color("ffffff"), "black": Color("1b1420"), "eye_yellow": Color("ffd23a"),
	"brown_hair": Color("5a331c"),
}
const TEAM := {"humans": Color("3d8bff"), "lizards": Color("ff4545"), "neutral": Color("ffffff")}

static var _meshes := {}
static var _materials := {}


# --- Materials -------------------------------------------------------------

static func toon_material() -> ShaderMaterial:
	var key := "toon"
	if not _materials.has(key):
		var mat := ShaderMaterial.new()
		mat.shader = load("res://shaders/toon.gdshader")
		var outline := ShaderMaterial.new()
		outline.shader = load("res://shaders/outline.gdshader")
		outline.set_shader_parameter("outline_color", OUTLINE)
		mat.next_pass = outline
		_materials[key] = mat
	return _materials[key]


static func ground_material() -> ShaderMaterial:
	if not _materials.has("ground"):
		var mat := ShaderMaterial.new()
		mat.shader = load("res://shaders/ground.gdshader")
		_materials["ground"] = mat
	return _materials["ground"]


static func shadow_material() -> ShaderMaterial:
	if not _materials.has("shadow"):
		var mat := ShaderMaterial.new()
		mat.shader = load("res://shaders/blob_shadow.gdshader")
		mat.render_priority = -1
		_materials["shadow"] = mat
	return _materials["shadow"]


static func flat_material(color: Color, alpha := 1.0) -> StandardMaterial3D:
	var key := "flat_%s_%.2f" % [color.to_html(false), alpha]
	if not _materials.has(key):
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = Color(color, alpha)
		if alpha < 1.0:
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			mat.no_depth_test = false
			mat.render_priority = 1
		_materials[key] = mat
	return _materials[key]


# --- Mesh kit --------------------------------------------------------------

class Kit:
	var _st := SurfaceTool.new()

	func _init() -> void:
		_st.begin(Mesh.PRIMITIVE_TRIANGLES)

	## Adds triangles with a vertical gradient from `bottom` to `top`.
	func shape(verts: PackedVector3Array, indices: PackedInt32Array, xf: Transform3D,
			bottom: Color, top: Color = Color(0, 0, 0, 0)) -> Kit:
		var gradient := top.a > 0.0
		var lo := INF
		var hi := -INF
		if gradient:
			for v in verts:
				lo = minf(lo, v.y)
				hi = maxf(hi, v.y)
		for i in indices:
			var v := verts[i]
			var c := bottom
			if gradient and hi > lo:
				c = bottom.lerp(top, (v.y - lo) / (hi - lo))
			_st.set_color(c)
			_st.add_vertex(xf * v)
		return self

	func prim(mesh: PrimitiveMesh, xf: Transform3D, bottom: Color, top: Color = Color(0, 0, 0, 0)) -> Kit:
		var arrays := mesh.get_mesh_arrays()
		return shape(arrays[Mesh.ARRAY_VERTEX], arrays[Mesh.ARRAY_INDEX], xf, bottom, top)

	func rbox(size: Vector3, xf: Transform3D, bottom: Color, top: Color = Color(0, 0, 0, 0), roundness := 0.3) -> Kit:
		var data := Art.rounded_box(size, roundness)
		return shape(data[0], data[1], xf, bottom, top)

	func ball(radius: float, xf: Transform3D, bottom: Color, top: Color = Color(0, 0, 0, 0), segments := 12) -> Kit:
		return prim(Art.sphere(radius, segments), xf, bottom, top)

	func cyl(top_r: float, bottom_r: float, height: float, xf: Transform3D, bottom: Color,
			top: Color = Color(0, 0, 0, 0), segments := 10) -> Kit:
		return prim(Art.cylinder(top_r, bottom_r, height, segments), xf, bottom, top)

	func rock(size: Vector3, seed: int, xf: Transform3D, bottom: Color, top: Color) -> Kit:
		var data := Art.rock_shape(size, seed)
		return shape(data[0], data[1], xf, bottom, top)

	func build() -> ArrayMesh:
		_st.index()
		_st.generate_normals()
		return _st.commit()


static func at(x: float, y: float, z: float, rot := Vector3.ZERO, scale := Vector3.ONE) -> Transform3D:
	var basis := Basis.from_euler(rot).scaled(scale)
	return Transform3D(basis, Vector3(x, y, z))


static func sphere(radius: float, segments := 12) -> SphereMesh:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = segments
	mesh.rings = maxi(segments / 2, 3)
	return mesh


static func cylinder(top_r: float, bottom_r: float, height: float, segments := 10) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_r
	mesh.bottom_radius = bottom_r
	mesh.height = height
	mesh.radial_segments = segments
	mesh.rings = 1
	return mesh


## Superellipsoid built from a sphere: a box with soft, beveled edges.
static func rounded_box(size: Vector3, roundness := 0.3) -> Array:
	var source := SphereMesh.new()
	source.radius = 0.5
	source.height = 1.0
	source.radial_segments = 16
	source.rings = 8
	var arrays := source.get_mesh_arrays()
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	for i in verts.size():
		var d := verts[i] * 2.0
		verts[i] = Vector3(_signed_pow(d.x, roundness), _signed_pow(d.y, roundness),
			_signed_pow(d.z, roundness)) * size * 0.5
	return [verts, arrays[Mesh.ARRAY_INDEX]]


## Lumpy low-poly boulder; vertices that share a position get the same push,
## so the surface stays closed and the outline has no cracks.
static func rock_shape(size: Vector3, seed: int) -> Array:
	var source := SphereMesh.new()
	source.radius = 0.5
	source.height = 1.0
	source.radial_segments = 9
	source.rings = 5
	var arrays := source.get_mesh_arrays()
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var rng := RandomNumberGenerator.new()
	for i in verts.size():
		var v := verts[i]
		var key := Vector3i(roundi(v.x * 1000.0), roundi(v.y * 1000.0), roundi(v.z * 1000.0))
		rng.seed = hash(key) ^ seed
		var push := 0.84 + rng.randf() * 0.3
		v *= push
		v.y = maxf(v.y, -0.22)
		verts[i] = v * size
	return [verts, arrays[Mesh.ARRAY_INDEX]]


static func _signed_pow(x: float, e: float) -> float:
	return signf(x) * pow(absf(x), e)


static func _cached(key: String, builder: Callable) -> ArrayMesh:
	if not _meshes.has(key):
		_meshes[key] = builder.call()
	return _meshes[key]


# --- Shared bits -----------------------------------------------------------

static func ring_mesh(inner: float, outer: float) -> TorusMesh:
	var mesh := TorusMesh.new()
	mesh.inner_radius = inner
	mesh.outer_radius = outer
	mesh.rings = 28
	mesh.ring_segments = 6
	return mesh


static func shadow_quad(size: float) -> MeshInstance3D:
	var quad := QuadMesh.new()
	quad.size = Vector2(size, size)
	quad.orientation = PlaneMesh.FACE_Y
	var node := MeshInstance3D.new()
	node.mesh = quad
	node.material_override = shadow_material()
	node.position.y = 0.02
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node


static func mesh_node(mesh: Mesh, name := "") -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = toon_material()
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if name != "":
		node.name = name
	return node


static func _eyes(kit: Kit, y: float, z: float, spread: float, size: float, pupil: Color) -> void:
	for side in [-1.0, 1.0]:
		kit.ball(size, at(side * spread, y, z), P.white, Color(0, 0, 0, 0), 8)
		kit.ball(size * 0.5, at(side * spread, y, z + size * 0.75), pupil, Color(0, 0, 0, 0), 6)


# --- Nature ----------------------------------------------------------------

static func tree_mesh(species: int) -> ArrayMesh:
	return _cached("tree_%d" % species, func() -> ArrayMesh:
		var kit := Kit.new()
		if species == 0:
			kit.cyl(0.1, 0.15, 0.55, at(0, 0.27, 0), P.trunk, P.trunk_light, 7)
			kit.cyl(0.0, 0.74, 0.85, at(0, 0.78, 0), P.pine, P.pine_light, 8)
			kit.cyl(0.0, 0.58, 0.75, at(0, 1.22, 0), P.pine, P.pine_light, 8)
			kit.cyl(0.0, 0.42, 0.62, at(0, 1.62, 0), P.pine, P.pine_light, 8)
		else:
			kit.cyl(0.11, 0.17, 0.85, at(0, 0.42, 0), P.trunk, P.trunk_light, 7)
			kit.ball(0.6, at(0, 1.2, 0), P.leaf, P.leaf_light, 10)
			kit.ball(0.42, at(0.33, 1.02, 0.14), P.leaf, P.leaf_light, 9)
			kit.ball(0.44, at(-0.3, 1.08, -0.12), P.leaf, P.leaf_light, 9)
			kit.ball(0.36, at(0.05, 1.62, 0.02), P.leaf, P.leaf_light, 9)
		return kit.build())


static func stump_mesh() -> ArrayMesh:
	return _cached("stump", func() -> ArrayMesh:
		var kit := Kit.new()
		kit.cyl(0.19, 0.25, 0.24, at(0, 0.12, 0), P.trunk, P.trunk_light, 8)
		kit.cyl(0.16, 0.16, 0.03, at(0, 0.245, 0), P.wood_cut, Color(0, 0, 0, 0), 8)
		return kit.build())


static func rock_mesh(variant: int) -> ArrayMesh:
	return _cached("rock_%d" % variant, func() -> ArrayMesh:
		var kit := Kit.new()
		match variant:
			0:
				kit.rock(Vector3(1.15, 0.95, 1.05), 11, at(0, 0.3, 0), P.rock, P.rock_light)
				kit.rock(Vector3(0.55, 0.5, 0.5), 23, at(0.38, 0.16, 0.3), P.rock, P.rock_light)
			1:
				kit.rock(Vector3(1.05, 1.3, 1.0), 37, at(0, 0.45, 0), P.rock, P.rock_light)
			_:
				kit.rock(Vector3(0.9, 0.75, 0.95), 51, at(-0.15, 0.25, 0), P.rock, P.rock_light)
				kit.rock(Vector3(0.6, 0.65, 0.6), 67, at(0.32, 0.25, -0.2), P.rock, P.rock_light)
				kit.rock(Vector3(0.42, 0.35, 0.42), 79, at(0.12, 0.12, 0.36), P.rock, P.rock_light)
		return kit.build())


static func mine_model() -> Node3D:
	var root := Node3D.new()
	var base := _cached("mine_base", func() -> ArrayMesh:
		var kit := Kit.new()
		kit.cyl(0.95, 1.0, 0.08, at(0, 0.04, 0), P.dirt, Color(0, 0, 0, 0), 14)
		kit.rock(Vector3(1.3, 1.05, 1.1), 101, at(-0.2, 0.35, -0.25), P.mine_rock, P.mine_rock_light)
		kit.rock(Vector3(0.8, 0.75, 0.8), 103, at(0.45, 0.25, -0.1), P.mine_rock, P.mine_rock_light)
		kit.rock(Vector3(0.6, 0.5, 0.6), 107, at(-0.55, 0.18, 0.4), P.mine_rock, P.mine_rock_light)
		return kit.build())
	root.add_child(mesh_node(base, "Base"))
	var nugget_sets := {
		"Low": [Vector3(0.1, 0.55, 0.3), Vector3(-0.25, 0.75, 0.1), Vector3(0.45, 0.5, 0.25)],
		"Rich": [Vector3(-0.5, 0.45, 0.45), Vector3(0.0, 0.95, -0.15), Vector3(0.6, 0.6, -0.15),
			Vector3(-0.1, 0.3, 0.6)],
	}
	for set_name in nugget_sets:
		var mesh := _cached("mine_" + set_name, func() -> ArrayMesh:
			var kit := Kit.new()
			var i := 0
			for spot: Vector3 in nugget_sets[set_name]:
				var size := 0.2 + 0.05 * (i % 3)
				kit.prim(sphere(size, 6), at(spot.x, spot.y, spot.z, Vector3(0.4 * i, 0.7 * i, 0.2)),
					P.gold, P.gold_light)
				i += 1
			return kit.build())
		root.add_child(mesh_node(mesh, set_name))
	return root


# --- Buildings -------------------------------------------------------------

static func keep_model() -> Node3D:
	var root := Node3D.new()
	var body := _cached("keep_body", func() -> ArrayMesh:
		var kit := Kit.new()
		kit.rbox(Vector3(2.8, 0.36, 2.8), at(0, 0.18, 0), P.stone, P.stone_light, 0.35)
		kit.rbox(Vector3(1.8, 1.15, 1.55), at(0, 0.9, 0), P.stone, P.stone_light, 0.22)
		kit.rbox(Vector3(0.55, 0.65, 0.12), at(0, 0.62, 0.78), P.trunk, P.trunk_light, 0.3)
		for x in [-1.05, 1.05]:
			for z in [-1.05, 1.05]:
				kit.cyl(0.36, 0.4, 1.55, at(x, 0.95, z), P.stone, P.stone_light, 10)
				kit.cyl(0.43, 0.43, 0.1, at(x, 1.72, z), P.trim, P.trim_light, 10)
				kit.cyl(0.0, 0.5, 0.75, at(x, 2.15, z), P.blue, P.blue_light, 10)
		kit.cyl(0.03, 0.03, 0.9, at(0, 2.55, 0), P.trunk, P.trunk_light, 6)
		kit.rbox(Vector3(0.05, 0.28, 0.42), at(0, 2.82, 0.2), P.blue, P.blue_light, 0.4)
		kit.ball(0.07, at(0, 3.02, 0), P.trim, P.trim_light, 8)
		return kit.build())
	root.add_child(mesh_node(body, "Body"))
	var roof := _cached("keep_roof", func() -> ArrayMesh:
		var kit := Kit.new()
		var prism := PrismMesh.new()
		prism.size = Vector3(2.0, 0.95, 1.75)
		kit.prim(prism, at(0, 0.48, 0), P.blue, P.blue_light)
		kit.rbox(Vector3(2.1, 0.12, 0.2), at(0, 0.02, 0.85), P.trim, P.trim_light, 0.4)
		return kit.build())
	var roof_node := mesh_node(roof, "Roof")
	roof_node.position.y = 1.47
	root.add_child(roof_node)
	return root


static func fort_model() -> Node3D:
	var root := Node3D.new()
	var body := _cached("fort_body", func() -> ArrayMesh:
		var kit := Kit.new()
		kit.rbox(Vector3(2.8, 0.3, 2.8), at(0, 0.15, 0), P.mud, P.thatch, 0.4)
		var logs := 16
		for i in logs:
			var angle := TAU * i / logs
			if absf(wrapf(angle - PI * 0.5, -PI, PI)) < 0.35:
				continue # gate facing +Z
			var h := 1.0 + 0.25 * float(i % 3)
			var x := sin(angle) * 1.22
			var z := cos(angle) * 1.22
			kit.cyl(0.13, 0.14, h, at(x, h * 0.5 + 0.2, z), P.trunk, P.trunk_light, 7)
			kit.cyl(0.0, 0.14, 0.25, at(x, h + 0.32, z), P.trunk_light, P.wood_cut, 7)
		kit.prim(sphere(1.0, 14), at(0, 0.55, -0.05, Vector3.ZERO, Vector3(1.0, 0.8, 1.0)), P.thatch, P.thatch_light)
		kit.rbox(Vector3(0.5, 0.55, 0.15), at(0, 0.55, 0.88), P.black, Color(0, 0, 0, 0), 0.4)
		for x in [-0.95, 0.95]:
			kit.cyl(0.04, 0.04, 1.7, at(x, 1.05, 0.95), P.trunk, P.trunk_light, 6)
			kit.rbox(Vector3(0.05, 0.55, 0.32), at(x, 1.6, 1.12), P.red, P.red_light, 0.4)
		kit.ball(0.2, at(0.0, 1.3, 1.12), P.bone, P.bone_light, 10)
		kit.rbox(Vector3(0.24, 0.1, 0.12), at(0.0, 1.13, 1.18), P.bone, P.bone_light, 0.4)
		return kit.build())
	root.add_child(mesh_node(body, "Body"))
	var roof := _cached("fort_roof", func() -> ArrayMesh:
		var kit := Kit.new()
		kit.cyl(0.0, 0.62, 0.8, at(0, 0.4, 0), P.red, P.red_light, 9)
		for i in 3:
			var angle := TAU * i / 3.0
			kit.cyl(0.0, 0.07, 0.4, at(sin(angle) * 0.3, 0.45, cos(angle) * 0.3, Vector3(cos(angle) * 0.5, 0, -sin(angle) * 0.5)),
				P.bone, P.bone_light, 6)
		return kit.build())
	var roof_node := mesh_node(roof, "Roof")
	roof_node.position.y = 1.25
	root.add_child(roof_node)
	return root


static func tower_model() -> Node3D:
	var root := Node3D.new()
	var body := _cached("tower_body", func() -> ArrayMesh:
		var kit := Kit.new()
		kit.rbox(Vector3(1.6, 0.3, 1.6), at(0, 0.15, 0), P.stone, P.stone_light, 0.35)
		kit.cyl(0.48, 0.58, 1.8, at(0, 1.1, 0), P.stone, P.stone_light, 12)
		kit.cyl(0.62, 0.62, 0.1, at(0, 2.02, 0), P.trim, P.trim_light, 12)
		kit.cyl(0.7, 0.62, 0.28, at(0, 2.2, 0), P.stone, P.stone_light, 12)
		kit.rbox(Vector3(0.24, 0.36, 0.1), at(0, 1.45, 0.53), P.black, Color(0, 0, 0, 0), 0.4)
		return kit.build())
	root.add_child(mesh_node(body, "Body"))
	var roof := _cached("tower_roof", func() -> ArrayMesh:
		var kit := Kit.new()
		kit.cyl(0.0, 0.82, 0.95, at(0, 0.47, 0), P.blue, P.blue_light, 12)
		kit.ball(0.08, at(0, 1.0, 0), P.trim, P.trim_light, 8)
		return kit.build())
	var roof_node := mesh_node(roof, "Roof")
	roof_node.position.y = 2.33
	root.add_child(roof_node)
	return root


# --- Characters ------------------------------------------------------------
# All characters face +Z, stand on y = 0 and are about 1.3 tall, with big
# heads and short legs. The "Tool" pivot sits at the hand and swings around X.

static func unit_model(kind: String) -> Node3D:
	var root := Node3D.new()
	root.add_child(mesh_node(_cached(kind + "_body", func() -> ArrayMesh: return _unit_body(kind)), "Body"))
	var pivot := Node3D.new()
	pivot.name = "Tool"
	var tool := _cached(kind + "_tool", func() -> ArrayMesh: return _unit_tool(kind))
	pivot.add_child(mesh_node(tool))
	pivot.position = _tool_pivot(kind)
	root.get_node("Body").add_child(pivot)
	if Rules.UNITS[kind].gatherer:
		var wood := _cached("cargo_wood", func() -> ArrayMesh:
			var kit := Kit.new()
			for i in 3:
				kit.cyl(0.08, 0.08, 0.5, at(-0.09 + 0.09 * i, 0.08 * (i % 2), 0, Vector3(0, 0, PI * 0.5)), P.trunk, P.trunk_light, 7)
			return kit.build())
		var gold := _cached("cargo_gold", func() -> ArrayMesh:
			var kit := Kit.new()
			kit.prim(sphere(0.16, 6), at(0, 0, 0, Vector3(0.3, 0.5, 0)), P.gold, P.gold_light)
			kit.prim(sphere(0.12, 6), at(0.13, -0.05, 0.05, Vector3(0.6, 0.1, 0)), P.gold, P.gold_light)
			return kit.build())
		for pair in [["CargoWood", wood], ["CargoGold", gold]]:
			var node := mesh_node(pair[1], pair[0])
			node.position = Vector3(0, 0.72, -0.3)
			node.visible = false
			root.get_node("Body").add_child(node)
	return root


static func _tool_pivot(kind: String) -> Vector3:
	match kind:
		"archer":
			return Vector3(-0.3, 0.55, 0.14)
		"lizard_chief":
			return Vector3(0.4, 0.5, 0.08)
		_:
			return Vector3(0.32, 0.5, 0.06)


static func _legs(kit: Kit, leg: Color, leg_top: Color, boot: Color, boot_top: Color, spread := 0.12) -> void:
	for side in [-1.0, 1.0]:
		kit.cyl(0.085, 0.095, 0.24, at(side * spread, 0.2, 0), leg, leg_top, 8)
		kit.rbox(Vector3(0.17, 0.13, 0.25), at(side * spread, 0.065, 0.03), boot, boot_top, 0.35)


static func _arms(kit: Kit, sleeve: Color, sleeve_top: Color, hand: Color, y := 0.58, spread := 0.3) -> void:
	for side in [-1.0, 1.0]:
		kit.prim(_capsule(0.08, 0.32), at(side * spread, y, 0.02, Vector3(0, 0, side * 0.25)), sleeve, sleeve_top)
		kit.ball(0.085, at(side * (spread + 0.04), y - 0.17, 0.04), hand, Color(0, 0, 0, 0), 8)


static func _capsule(radius: float, height: float) -> CapsuleMesh:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	mesh.radial_segments = 8
	mesh.rings = 3
	return mesh


static func _human_face(kit: Kit, head_y: float, mustache: bool) -> void:
	kit.ball(0.27, at(0, head_y, 0), P.skin, P.skin_light, 14)
	_eyes(kit, head_y + 0.04, 0.22, 0.095, 0.055, P.black)
	kit.ball(0.065, at(0, head_y - 0.03, 0.27), Color("f07f63"), Color(0, 0, 0, 0), 8)
	if mustache:
		for side in [-1.0, 1.0]:
			kit.rbox(Vector3(0.15, 0.06, 0.07), at(side * 0.075, head_y - 0.1, 0.24, Vector3(0, 0, side * -0.25)),
				P.brown_hair, Color(0, 0, 0, 0), 0.5)


## Lizard skins: [base, light, belly]. Each lizard role has its own palette,
## following the reference sheets Pedro shared (style reference only).
const SKINS := {
	"lizard_fisher": [Color("8cc63a"), Color("e3f06a"), Color("f3e6a8")],
	"lizard_warrior": [Color("1f9c9c"), Color("63d9cf"), Color("f2d9a6")],
	"lizard_shaman": [Color("6b4fb5"), Color("4fb0c9"), Color("dfe8b0")],
	"lizard_chief": [Color("3c9a2e"), Color("8fd65a"), Color("cfe9a0")],
}


static func _lizard_head(kit: Kit, skin: Array, head_y: float, crest: Color, grin := true) -> void:
	kit.ball(0.26, at(0, head_y, -0.02), skin[0], skin[1], 14)
	# Long rounded snout and a lighter jaw: reads as "lizard" from far above.
	kit.rbox(Vector3(0.32, 0.17, 0.32), at(0, head_y - 0.05, 0.21), skin[0], skin[1], 0.4)
	kit.rbox(Vector3(0.27, 0.06, 0.26), at(0, head_y - 0.14, 0.22), skin[2], Color(0, 0, 0, 0), 0.5)
	if grin:
		for side in [-1.0, 1.0]:
			kit.cyl(0.0, 0.025, 0.06, at(side * 0.08, head_y - 0.1, 0.34, Vector3(PI, 0, 0)), P.white, Color(0, 0, 0, 0), 5)
	for side in [-1.0, 1.0]:
		kit.ball(0.09, at(side * 0.13, head_y + 0.12, 0.09), P.white, Color(0, 0, 0, 0), 8)
		kit.ball(0.05, at(side * 0.13, head_y + 0.12, 0.165), P.black, Color(0, 0, 0, 0), 6)
		kit.ball(0.02, at(side * 0.11, head_y + 0.14, 0.2), P.white, Color(0, 0, 0, 0), 4)
	for i in 3:
		kit.cyl(0.0, 0.06, 0.18, at(0, head_y + 0.2 - i * 0.05, -0.12 - i * 0.1, Vector3(-0.6, 0, 0)), crest, crest.lightened(0.3), 6)


static func _lizard_body(kit: Kit, skin: Array, scale := 1.0) -> void:
	for side in [-1.0, 1.0]:
		kit.cyl(0.1 * scale, 0.12 * scale, 0.26, at(side * 0.13 * scale, 0.2, 0), skin[0], skin[1], 8)
		kit.rbox(Vector3(0.18, 0.1, 0.3) * scale, at(side * 0.13 * scale, 0.05, 0.06), skin[0], skin[1], 0.4)
		for toe in [-1.0, 1.0]:
			kit.cyl(0.0, 0.025, 0.07, at(side * 0.13 * scale + toe * 0.05, 0.04, 0.22, Vector3(PI * 0.5, 0, 0)), P.bone_light, Color(0, 0, 0, 0), 4)
	kit.cyl(0.0, 0.15 * scale, 0.7, at(0, 0.28, -0.42, Vector3(-1.25, 0, 0)), skin[0], skin[1], 8)
	kit.rbox(Vector3(0.5, 0.48, 0.4) * scale, at(0, 0.55, 0), skin[0], skin[1], 0.3)
	kit.rbox(Vector3(0.32, 0.36, 0.08) * scale, at(0, 0.53, 0.19 * scale), skin[2], Color(0, 0, 0, 0), 0.4)
	_arms(kit, skin[0], skin[1], skin[1], 0.62, 0.31 * scale)


static func _feathers(kit: Kit, y: float, z: float, colors: Array, spread := 0.5) -> void:
	var n := colors.size()
	for i in n:
		var t := (i - (n - 1) * 0.5) / maxf(1.0, (n - 1) * 0.5)
		kit.prim(sphere(0.07, 8), at(t * 0.22, y + 0.12 * (1.0 - absf(t)), z, Vector3(-0.25, 0, -t * spread), Vector3(1, 3.4, 0.45)),
			colors[i], colors[i].lightened(0.35))


static func _unit_body(kind: String) -> ArrayMesh:
	var kit := Kit.new()
	match kind:
		"worker":
			# Builder: hard hat, hi-vis vest, denim overalls, tool belt.
			_legs(kit, P.denim, P.denim_light, P.boot, P.boot_light)
			kit.rbox(Vector3(0.5, 0.44, 0.38), at(0, 0.53, 0), P.denim, P.denim_light, 0.3)
			kit.rbox(Vector3(0.53, 0.28, 0.41), at(0, 0.62, 0), P.vest, P.vest_light, 0.3)
			kit.rbox(Vector3(0.54, 0.05, 0.42), at(0, 0.6, 0), P.lime, Color(0, 0, 0, 0), 0.4)
			kit.rbox(Vector3(0.52, 0.07, 0.4), at(0, 0.35, 0), P.leather, P.boot_light, 0.4)
			kit.rbox(Vector3(0.16, 0.12, 0.1), at(0.2, 0.3, 0.16), Color("a9b3c2"), P.metal_light, 0.35)
			_arms(kit, P.plaid, P.plaid_light, Color("b88a55"))
			_human_face(kit, 0.98, true)
			kit.prim(_hemisphere(0.3), at(0, 1.08, 0), P.hat, P.hat_light)
			kit.cyl(0.35, 0.35, 0.04, at(0, 1.08, 0.02), P.hat, P.hat_light, 14)
			kit.cyl(0.06, 0.06, 0.06, at(0, 1.22, 0.25, Vector3(PI * 0.5, 0, 0)), P.white, Color("fff7c2"), 8)
		"knight":
			# Knight: silver armor with gold trim, red cape and plume, lion shield.
			_legs(kit, P.metal, P.metal_light, P.metal, P.metal_light)
			kit.rbox(Vector3(0.5, 0.62, 0.07), at(0, 0.5, -0.24, Vector3(0.18, 0, 0)), P.red, P.red_light, 0.3)
			kit.rbox(Vector3(0.52, 0.48, 0.4), at(0, 0.55, 0), P.metal, P.metal_light, 0.3)
			kit.rbox(Vector3(0.54, 0.06, 0.42), at(0, 0.66, 0), P.trim, P.trim_light, 0.4)
			kit.rbox(Vector3(0.54, 0.08, 0.42), at(0, 0.36, 0), P.leather, P.boot_light, 0.4)
			kit.rbox(Vector3(0.12, 0.1, 0.06), at(0, 0.36, 0.21), P.trim, P.trim_light, 0.4)
			kit.rbox(Vector3(0.2, 0.18, 0.05), at(0, 0.24, 0.19), P.red, P.red_light, 0.4)
			for side in [-1.0, 1.0]:
				kit.ball(0.15, at(side * 0.3, 0.74, 0), P.trim, P.trim_light, 10)
			_arms(kit, P.metal, P.metal_light, P.metal_light, 0.56, 0.32)
			_human_face(kit, 0.98, true)
			kit.prim(_hemisphere(0.31), at(0, 1.02, -0.02), P.metal, P.metal_light)
			for side in [-1.0, 1.0]:
				kit.rbox(Vector3(0.08, 0.26, 0.22), at(side * 0.27, 0.95, 0.02), P.metal, P.metal_light, 0.4)
			kit.cyl(0.05, 0.05, 0.1, at(0, 1.33, -0.02), P.trim, P.trim_light, 8)
			kit.prim(sphere(0.12, 8), at(0.0, 1.45, -0.14, Vector3(-0.7, 0, 0), Vector3(0.9, 2.2, 0.9)), P.red, P.red_light)
			kit.prim(sphere(0.09, 8), at(0.1, 1.42, -0.2, Vector3(-0.9, 0, -0.3), Vector3(0.9, 2.0, 0.9)), P.trim, P.trim_light)
			# Shield on the left arm: gold rim, blue field, lion medallion.
			kit.rbox(Vector3(0.07, 0.48, 0.4), at(-0.4, 0.52, 0.1, Vector3(0, -0.35, 0)), P.trim, P.trim_light, 0.35)
			kit.rbox(Vector3(0.06, 0.4, 0.32), at(-0.43, 0.53, 0.11, Vector3(0, -0.35, 0)), P.blue, P.blue_light, 0.35)
			kit.ball(0.08, at(-0.46, 0.55, 0.12), P.orange, P.trim_light, 8)
		"archer":
			# Archer: green cap with feather, hoodie, scarf, shorts, quiver.
			for side in [-1.0, 1.0]:
				kit.cyl(0.07, 0.07, 0.16, at(side * 0.12, 0.18, 0), P.skin, P.skin_light, 8)
				kit.rbox(Vector3(0.18, 0.06, 0.27), at(side * 0.12, 0.03, 0.03), P.hood, P.hood_light, 0.4)
				kit.rbox(Vector3(0.17, 0.1, 0.24), at(side * 0.12, 0.1, 0.03), P.white, Color("e9e2d2"), 0.35)
			kit.rbox(Vector3(0.46, 0.18, 0.34), at(0, 0.32, 0), P.khaki, Color("cdb07a"), 0.35)
			kit.rbox(Vector3(0.46, 0.38, 0.34), at(0, 0.56, 0), P.hood, P.hood_light, 0.3)
			kit.rbox(Vector3(0.48, 0.05, 0.36), at(0, 0.4, 0), P.leather, P.boot_light, 0.4)
			kit.cyl(0.21, 0.22, 0.07, at(0, 0.75, 0.01), P.scarf, Color("fff08a"), 12)
			kit.cyl(0.1, 0.11, 0.5, at(0.08, 0.68, -0.24, Vector3(0.25, 0, -0.3)), P.orange, P.teal, 10)
			for i in 3:
				kit.ball(0.055, at(0.0 + 0.06 * i, 0.98 + 0.03 * i, -0.33 + 0.02 * i), [P.red_light, P.blue_light, P.lime][i], Color(0, 0, 0, 0), 6)
			_arms(kit, P.hood, P.hood_light, P.skin_light, 0.58, 0.29)
			_human_face(kit, 0.98, false)
			kit.prim(sphere(0.275, 12), at(0, 1.02, -0.05), P.brown_hair, Color("7a4a2a"))
			kit.prim(_hemisphere(0.29), at(0, 1.06, -0.02), P.hood, P.hood_light)
			kit.rbox(Vector3(0.32, 0.04, 0.22), at(0, 1.08, 0.24, Vector3(0.15, 0, 0)), P.hood, P.hood_light, 0.4)
			kit.prim(sphere(0.06, 8), at(0.2, 1.32, -0.04, Vector3(0, 0, -0.5), Vector3(1, 3.2, 1)), P.scarf, Color("fff08a"))
		"lizard_fisher":
			# Fisher (gatherer): straw hat, denim vest over a white shirt, red
			# bandana, rolled-up shorts and a fish basket on the back.
			var skin: Array = SKINS[kind]
			_lizard_body(kit, skin)
			kit.rbox(Vector3(0.52, 0.2, 0.42), at(0, 0.34, 0), Color("6b5236"), Color("9a7a52"), 0.35)
			kit.rbox(Vector3(0.44, 0.3, 0.38), at(0, 0.58, 0.01), Color("f1ead8"), P.white, 0.35)
			for side in [-1.0, 1.0]:
				kit.rbox(Vector3(0.17, 0.32, 0.4), at(side * 0.17, 0.59, 0.0), P.denim, P.denim_light, 0.3)
			kit.rbox(Vector3(0.54, 0.06, 0.44), at(0, 0.43, 0), P.leather, P.boot_light, 0.4)
			kit.cyl(0.2, 0.08, 0.16, at(0, 0.8, 0.12, Vector3(0.4, 0, 0)), P.red, P.orange, 8)
			kit.cyl(0.2, 0.15, 0.28, at(0.05, 0.6, -0.3, Vector3(0.2, 0, 0)), P.thatch, P.thatch_light, 10)
			kit.prim(sphere(0.07, 8), at(0.0, 0.76, -0.3, Vector3(0, 0, 0.6), Vector3(1.6, 0.8, 0.8)), P.blue_light, P.lime)
			kit.prim(sphere(0.06, 8), at(0.12, 0.77, -0.27, Vector3(0, 0, -0.5), Vector3(1.6, 0.8, 0.8)), Color("ff6fb0"), P.scarf)
			_lizard_head(kit, skin, 0.98, Color("5fa82a"))
			kit.cyl(0.4, 0.42, 0.05, at(0, 1.14, 0.0, Vector3(0.12, 0, 0)), P.thatch, P.thatch_light, 14)
			kit.cyl(0.2, 0.24, 0.17, at(0, 1.24, -0.02, Vector3(0.12, 0, 0)), P.thatch, P.thatch_light, 12)
			kit.cyl(0.245, 0.245, 0.05, at(0, 1.18, -0.01, Vector3(0.12, 0, 0)), P.leather, P.boot_light, 12)
		"lizard_warrior":
			# Warrior: turquoise with orange markings, wooden pauldrons, tooth
			# necklace, leaf loincloth and a carved stone shield.
			var skin: Array = SKINS[kind]
			_lizard_body(kit, skin, 1.12)
			for spot in [Vector3(-0.15, 0.7, 0.2), Vector3(0.18, 0.5, 0.21), Vector3(0.22, 0.66, -0.15)]:
				kit.ball(0.05, at(spot.x, spot.y, spot.z, Vector3.ZERO, Vector3(1, 1, 0.4)), P.orange, Color(0, 0, 0, 0), 6)
			for side in [-1.0, 1.0]:
				kit.rbox(Vector3(0.26, 0.14, 0.34), at(side * 0.33, 0.8, 0, Vector3(0, 0, side * -0.35)), P.trunk, P.trunk_light, 0.25)
				kit.rbox(Vector3(0.27, 0.035, 0.35), at(side * 0.33, 0.8, 0, Vector3(0, 0, side * -0.35)), Color("c9a46a"), Color(0, 0, 0, 0), 0.4)
			for i in 5:
				var a := -0.6 + i * 0.3
				kit.cyl(0.0, 0.03, 0.09, at(sin(a) * 0.2, 0.68 - absf(sin(a)) * 0.04, 0.22, Vector3(PI, 0, 0)), P.bone_light, Color(0, 0, 0, 0), 5)
			kit.rbox(Vector3(0.56, 0.09, 0.46), at(0, 0.36, 0), P.leather, P.boot_light, 0.4)
			kit.cyl(0.08, 0.08, 0.04, at(0, 0.36, 0.23, Vector3(PI * 0.5, 0, 0)), Color("b07a45"), Color(0, 0, 0, 0), 10)
			kit.rbox(Vector3(0.3, 0.2, 0.05), at(0, 0.24, 0.2), P.leaf, P.leaf_light, 0.4)
			_lizard_head(kit, skin, 1.02, P.orange)
			# Stone shield on the left arm, with a carved face.
			kit.rock(Vector3(0.12, 0.62, 0.42), 307, at(-0.44, 0.55, 0.1, Vector3(0, -0.3, 0)), Color("8c8f96"), Color("d3d6dc"))
			kit.ball(0.07, at(-0.52, 0.6, 0.12), Color("6d7078"), Color(0, 0, 0, 0), 6)
			kit.rbox(Vector3(0.04, 0.05, 0.16), at(-0.52, 0.48, 0.13, Vector3(0, -0.3, 0)), Color("5a5d64"), Color(0, 0, 0, 0), 0.4)
		"lizard_shaman":
			# Shaman (ranged caster): painted wooden mask, feather crown, white
			# beard, purple poncho with gold fringe and a smoking gourd.
			var skin: Array = SKINS[kind]
			_lizard_body(kit, skin, 0.95)
			kit.cyl(0.18, 0.4, 0.26, at(0, 0.68, 0), Color("6a2a86"), Color("a04fc0"), 10)
			kit.cyl(0.41, 0.41, 0.04, at(0, 0.56, 0), P.trim, P.trim_light, 10)
			kit.rbox(Vector3(0.28, 0.26, 0.06), at(0, 0.34, 0.19), Color("6a2a86"), Color("a04fc0"), 0.35)
			kit.rbox(Vector3(0.54, 0.07, 0.44), at(0, 0.44, 0), P.leather, P.boot_light, 0.4)
			kit.cyl(0.07, 0.09, 0.12, at(0.22, 0.38, 0.12), Color("5fe36a"), P.lime, 8)
			kit.cyl(0.07, 0.09, 0.12, at(0.27, 0.38, -0.02), Color("4fc6ff"), Color("b6f0ff"), 8)
			_lizard_head(kit, skin, 0.98, P.teal)
			kit.ball(0.14, at(0, 0.84, 0.25, Vector3.ZERO, Vector3(1.4, 0.8, 0.6)), P.bone_light, P.white, 8)
			kit.rbox(Vector3(0.44, 0.3, 0.08), at(0, 1.14, 0.18, Vector3(-0.15, 0, 0)), P.red, P.red_light, 0.3)
			kit.rbox(Vector3(0.36, 0.05, 0.085), at(0, 1.2, 0.2, Vector3(-0.15, 0, 0)), P.teal, Color("67d6d0"), 0.4)
			for side in [-1.0, 1.0]:
				kit.ball(0.055, at(side * 0.1, 1.12, 0.23), P.black, Color(0, 0, 0, 0), 6)
			_feathers(kit, 1.32, -0.06, [Color("d93fa6"), P.orange, P.scarf, P.teal, Color("a14fd9")])
			# Gourd in the left hand with a puff of magic smoke.
			kit.ball(0.11, at(-0.38, 0.5, 0.16), Color("b8781f"), Color("f0b84a"), 10)
			kit.ball(0.07, at(-0.38, 0.62, 0.16), Color("b8781f"), Color("f0b84a"), 8)
			kit.ball(0.08, at(-0.36, 0.76, 0.16), Color("9a4fe0"), Color("7ff09a"), 8)
		"lizard_chief":
			# Chief (leader): bigger and broader, feather headdress with a skull,
			# patterned cape, bone belt and bracers.
			var skin: Array = SKINS[kind]
			_lizard_body(kit, skin, 1.25)
			kit.rbox(Vector3(0.66, 0.7, 0.08), at(0, 0.52, -0.3, Vector3(0.22, 0, 0)), Color("8a3a2a"), Color("d9744a"), 0.3)
			kit.rbox(Vector3(0.7, 0.1, 0.52), at(0, 0.82, -0.02), Color("8a3a2a"), Color("d9744a"), 0.4)
			for side in [-1.0, 1.0]:
				kit.ball(0.07, at(side * 0.24, 0.8, 0.2), P.trim, P.trim_light, 8)
			for i in 5:
				var a := -0.6 + i * 0.3
				kit.cyl(0.0, 0.03, 0.1, at(sin(a) * 0.22, 0.7 - absf(sin(a)) * 0.04, 0.26, Vector3(PI, 0, 0)), P.bone_light, Color(0, 0, 0, 0), 5)
			kit.rbox(Vector3(0.66, 0.1, 0.54), at(0, 0.38, 0), P.leather, P.boot_light, 0.4)
			kit.cyl(0.11, 0.11, 0.05, at(0, 0.38, 0.27, Vector3(PI * 0.5, 0, 0)), Color("9a6a3a"), Color("c99a5a"), 10)
			kit.rbox(Vector3(0.26, 0.05, 0.06), at(0, 0.38, 0.3, Vector3(0, 0, 0.5)), P.bone_light, Color(0, 0, 0, 0), 0.5)
			kit.rbox(Vector3(0.34, 0.24, 0.05), at(0, 0.24, 0.24), Color("8a3a2a"), Color("d9744a"), 0.4)
			_lizard_head(kit, skin, 1.08, Color("2c7a24"), false)
			for side in [-1.0, 1.0]:
				kit.cyl(0.0, 0.03, 0.07, at(side * 0.09, 0.97, 0.34, Vector3(0, 0, 0)), P.white, Color(0, 0, 0, 0), 5)
			_feathers(kit, 1.38, -0.1, [P.teal, Color("e04a7a"), P.scarf, Color("a14fd9"), P.teal, P.orange], 0.6)
			kit.ball(0.11, at(0, 1.33, 0.12), P.bone, P.bone_light, 10)
			for side in [-1.0, 1.0]:
				kit.ball(0.025, at(side * 0.04, 1.34, 0.22), P.black, Color(0, 0, 0, 0), 4)
				kit.rbox(Vector3(0.2, 0.04, 0.04), at(side * 0.12, 1.4, 0.1, Vector3(0, 0, side * 0.6)), P.bone, P.bone_light, 0.5)
	return kit.build()


static func _hemisphere(radius: float) -> SphereMesh:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius
	mesh.is_hemisphere = true
	mesh.radial_segments = 14
	mesh.rings = 5
	return mesh


static func _unit_tool(kind: String) -> ArrayMesh:
	var kit := Kit.new()
	match kind:
		"worker":
			# Big hazard-striped sledgehammer.
			kit.cyl(0.035, 0.035, 0.72, at(0, 0.3, 0), P.trunk, P.trunk_light, 6)
			kit.rbox(Vector3(0.34, 0.17, 0.17), at(0, 0.68, 0), P.hat, P.hat_light, 0.3)
			for x in [-0.1, 0.1]:
				kit.rbox(Vector3(0.05, 0.18, 0.18), at(x, 0.68, 0), P.black, Color(0, 0, 0, 0), 0.4)
			kit.rbox(Vector3(0.08, 0.15, 0.15), at(0.19, 0.68, 0), P.metal, P.metal_light, 0.3)
		"knight":
			kit.cyl(0.03, 0.03, 0.14, at(0, 0.02, 0), P.leather, P.boot_light, 6)
			kit.rbox(Vector3(0.26, 0.05, 0.07), at(0, 0.1, 0), P.trim, P.trim_light, 0.4)
			kit.ball(0.035, at(0, 0.1, 0.04), Color("3fd0ff"), Color(0, 0, 0, 0), 6)
			kit.rbox(Vector3(0.1, 0.62, 0.035), at(0, 0.43, 0), P.metal, P.metal_light, 0.25)
		"archer":
			# Compound bow, green limbs and orange grips.
			for i in 4:
				var angle := -0.75 + i * 0.5
				var y := sin(angle) * 0.42
				var z := cos(angle) * 0.18 - 0.12
				kit.prim(_capsule(0.035, 0.26), at(0, y, z, Vector3(-angle, 0, 0)), P.hood, P.lime)
			kit.rbox(Vector3(0.07, 0.14, 0.07), at(0, 0.0, 0.06), P.orange, Color("ffae5c"), 0.3)
			kit.cyl(0.008, 0.008, 0.78, at(0, 0, -0.14), P.bone_light, Color(0, 0, 0, 0), 4)
		"lizard_fisher":
			# Bamboo fishing rod with a striped float.
			kit.cyl(0.03, 0.04, 0.95, at(0, 0.4, -0.05, Vector3(-0.35, 0, 0)), P.thatch, P.thatch_light, 6)
			kit.cyl(0.004, 0.004, 0.3, at(0, 0.7, -0.33), P.white, Color(0, 0, 0, 0), 3)
			kit.ball(0.05, at(0, 0.55, -0.33), P.red, P.scarf, 6)
		"lizard_warrior":
			# Spear with a flaked stone head and a feather tassel.
			kit.cyl(0.03, 0.03, 0.9, at(0, 0.3, 0), P.trunk, P.trunk_light, 6)
			kit.rock(Vector3(0.12, 0.3, 0.06), 223, at(0, 0.85, 0), Color("a7aab2"), Color("eef0f4"))
			kit.prim(sphere(0.035, 6), at(0.06, 0.6, 0, Vector3(0, 0, -0.4), Vector3(1, 3, 1)), P.teal, P.orange)
		"lizard_shaman":
			# Curved wooden staff with a spiral top.
			kit.cyl(0.03, 0.035, 0.85, at(0, 0.28, 0), P.trunk, P.trunk_light, 6)
			kit.prim(ring_mesh(0.06, 0.12), at(0, 0.78, 0.06, Vector3(0, PI * 0.5, PI * 0.5)), P.trunk, P.trunk_light)
			kit.prim(sphere(0.035, 6), at(-0.05, 0.5, 0, Vector3(0, 0, 0.4), Vector3(1, 3, 1)), Color("d93fa6"), P.teal)
		"lizard_chief":
			# Golden scepter crowned by a lizard head with a green gem.
			kit.cyl(0.035, 0.035, 0.85, at(0, 0.3, 0), P.trunk, P.trunk_light, 6)
			kit.cyl(0.04, 0.05, 0.08, at(0, -0.12, 0), P.gold, P.gold_light, 6)
			kit.rbox(Vector3(0.24, 0.22, 0.18), at(0, 0.8, 0), P.gold, P.gold_light, 0.25)
			kit.rbox(Vector3(0.14, 0.1, 0.14), at(0, 0.78, 0.13), P.gold, P.gold_light, 0.35)
			for side in [-1.0, 1.0]:
				kit.cyl(0.0, 0.035, 0.08, at(side * 0.08, 0.95, 0), P.gold, P.gold_light, 5)
			kit.ball(0.045, at(0, 0.7, 0.1), Color("1ec98a"), Color("9cffd8"), 6)
	return kit.build()
