class_name Figure
extends Node2D
## Provisional 2D art drawn in code (ADR 0007): flat chibi figures for the
## seven units and isometric blocks for the lizard fort and the watch tower,
## with the style guide's plum outline and light from the top left. They
## stand in until the painted sheets arrive (plan, stages 4 and 5). The
## origin is the foot point (units) or the footprint center (buildings), so
## Y-sort works as for the painted sprites. Sizes are zoom-1 pixels.
## See docs/domains/arte-e-assets.md.

const OUTLINE := Color("2a1b2e")
const LINE := 3.0
const TEAM := {"humans": Color("3d8bff"), "lizards": Color("ff4545"), "neutral": Color("ffe14a")}
const P := {
	"skin": Color("eb9a72"), "boot": Color("6b4a33"), "trunk": Color("7d4f2a"), "wood_cut": Color("f0cf8f"),
	"vest": Color("ff7a1a"), "shirt": Color("355fa8"), "hat": Color("f6b91e"),
	"metal": Color("a9b4c8"), "metal_dark": Color("6f7a92"), "blue": Color("2c64dc"), "red": Color("c92a36"),
	"hood": Color("2f9443"), "scarf": Color("ffcf2e"), "khaki": Color("a88c5c"),
	"lizard": Color("2b9a62"), "belly": Color("f1e3a0"), "bone": Color("e9dcb8"), "thatch": Color("d1a043"),
	"leather": Color("7a4a2a"), "stone": Color("8f97a8"), "gold": Color("ffd23a"), "mud": Color("6b5236"),
	"palisade": Color("c98a4b"), "tower_stone": Color("c9c6bd"), "roof_blue": Color("3a6fe0"),
	"eye": Color("1b1420"), "eye_yellow": Color("ffd23a"),
}
## Height of each drawing above its origin, for health bars and clicks.
const HEIGHTS := {"unit": 74.0, "lizard_chief": 100.0, "fort": 190.0, "tower": 230.0}

var kind := ""
## Units: tool angle added to the rest pose (swing), back view, cargo.
var tool_angle := 0.0
var back := false
var cargo := ""
## Buildings: 0 (whole) to 1 (destroyed).
var hurt := 0.0


func setup(figure_kind: String) -> Figure:
	kind = figure_kind
	return self


func set_pose(angle: float, is_back: bool, carried: String) -> void:
	if angle != tool_angle or is_back != back or carried != cargo:
		tool_angle = angle
		back = is_back
		cargo = carried
		queue_redraw()


func set_hurt(value: float) -> void:
	if absf(value - hurt) > 0.01:
		hurt = value
		queue_redraw()


static func height_of(figure_kind: String) -> float:
	if HEIGHTS.has(figure_kind):
		return HEIGHTS[figure_kind]
	return HEIGHTS.unit


func _draw() -> void:
	match kind:
		"fort":
			_draw_fort()
		"tower":
			_draw_tower()
		_:
			_draw_unit()


# --- Shapes -----------------------------------------------------------------

static func ellipse(c: Vector2, r: Vector2, n := 20, from := 0.0, to := TAU) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in n + 1 if to - from < TAU else n:
		var a := from + (to - from) * i / n
		pts.append(c + Vector2(cos(a) * r.x, sin(a) * r.y))
	return pts


## Filled shape with a soft top-left light and the plum outline.
func shape(pts: PackedVector2Array, fill: Color, line := LINE) -> void:
	var top := INF
	var bottom := -INF
	for p in pts:
		top = minf(top, p.y)
		bottom = maxf(bottom, p.y)
	var span := maxf(1.0, bottom - top)
	var colors := PackedColorArray()
	for p in pts:
		var t := (p.y - top) / span
		colors.append(fill.lightened(0.22 * (1.0 - t)).darkened(0.18 * t))
	draw_polygon(pts, colors)
	if line > 0.0:
		var closed := pts.duplicate()
		closed.append(pts[0])
		draw_polyline(closed, OUTLINE, line, true)


func blob(c: Vector2, r: Vector2, fill: Color, line := LINE) -> void:
	shape(ellipse(c, r), fill, line)


func stick(a: Vector2, b: Vector2, width: float, fill: Color) -> void:
	draw_line(a, b, OUTLINE, width + LINE * 2.0, true)
	draw_line(a, b, fill, width, true)


# --- Units --------------------------------------------------------------------

func _is_lizard() -> bool:
	return kind.begins_with("lizard")


func _draw_unit() -> void:
	var s := 1.3 if kind == "lizard_chief" else 1.0
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(s, s))
	var lizard := _is_lizard()
	var body_color: Color = {
		"worker": P.vest, "knight": P.metal, "archer": P.hood, "lizard_fisher": P.lizard,
		"lizard_warrior": P.lizard, "lizard_shaman": P.lizard, "lizard_chief": P.lizard,
	}.get(kind, P.khaki)
	# Behind the body: cape, tail, cargo on the back.
	if kind in ["knight", "lizard_chief"] and not back:
		shape(PackedVector2Array([Vector2(-14, -40), Vector2(14, -40), Vector2(19, -8), Vector2(-19, -8)]), P.red)
	if lizard:
		shape(PackedVector2Array([Vector2(-8, -12), Vector2(-30, -4), Vector2(-36, -12), Vector2(-10, -22)]), P.lizard.darkened(0.1))
	if cargo != "" and not back:
		_draw_cargo(Vector2(-10, -34))
	if back:
		_draw_tool()
	# Feet and body.
	blob(Vector2(-7, -4), Vector2(7, 4.5), P.boot if not lizard else P.lizard.darkened(0.2))
	blob(Vector2(7, -4), Vector2(7, 4.5), P.boot if not lizard else P.lizard.darkened(0.2))
	blob(Vector2(0, -22), Vector2(15, 16), body_color)
	if lizard and not back:
		blob(Vector2(2, -20), Vector2(8, 10), P.belly, 2.0)
	match kind:
		"worker":
			if not back:
				shape(PackedVector2Array([Vector2(-5, -36), Vector2(5, -36), Vector2(4, -9), Vector2(-4, -9)]), P.shirt, 2.0)
		"archer":
			shape(PackedVector2Array([Vector2(-13, -33), Vector2(13, -33), Vector2(12, -27), Vector2(-12, -27)]), P.scarf, 2.0)
		"knight":
			if back:
				shape(PackedVector2Array([Vector2(-14, -40), Vector2(14, -40), Vector2(19, -8), Vector2(-19, -8)]), P.red)
		"lizard_chief":
			if back:
				shape(PackedVector2Array([Vector2(-14, -40), Vector2(14, -40), Vector2(19, -8), Vector2(-19, -8)]), P.red)
	# Arms.
	var hand: Color = P.skin if not lizard else P.lizard.lightened(0.1)
	blob(Vector2(-15, -22), Vector2(5, 5), hand)
	if not back:
		_draw_tool()
	blob(Vector2(14, -23), Vector2(5, 5), hand)
	if kind in ["knight", "lizard_warrior"] and not back:
		var shield: Color = P.blue if kind == "knight" else P.stone
		blob(Vector2(-16, -22), Vector2(9, 11), shield)
		blob(Vector2(-16, -22), Vector2(3, 3.5), P.gold if kind == "knight" else P.bone, 2.0)
	# Head.
	if lizard:
		_draw_lizard_head()
	else:
		_draw_human_head()
	if cargo != "" and back:
		_draw_cargo(Vector2(0, -30))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_human_head() -> void:
	blob(Vector2(0, -50), Vector2(16, 15), P.skin)
	if not back:
		_eyes(Vector2(0, -48), 5.5, P.eye)
	match kind:
		"worker":
			shape(ellipse(Vector2(0, -54), Vector2(17, 13), 12, PI, TAU), P.hat)
			shape(PackedVector2Array([Vector2(-20, -55), Vector2(20, -55), Vector2(20, -51), Vector2(-20, -51)]), P.hat.darkened(0.15), 2.0)
		"knight":
			shape(ellipse(Vector2(0, -52), Vector2(17, 15), 12, PI, TAU), P.metal)
			if not back:
				shape(PackedVector2Array([Vector2(-12, -48), Vector2(12, -48), Vector2(12, -44), Vector2(-12, -44)]), P.metal_dark, 2.0)
			shape(PackedVector2Array([Vector2(-3, -66), Vector2(3, -66), Vector2(8, -80), Vector2(0, -76)]), P.red, 2.0)
		"archer":
			shape(PackedVector2Array([Vector2(-18, -48), Vector2(-14, -62), Vector2(2, -70), Vector2(16, -60), Vector2(18, -48), Vector2(10, -56), Vector2(-10, -56)]), P.hood)
			stick(Vector2(10, -64), Vector2(22, -76), 2.5, P.scarf)


func _draw_lizard_head() -> void:
	# Crest spikes, round head and a snout toward the front.
	var crest: Color = P.red if kind != "lizard_fisher" else P.lizard.darkened(0.25)
	shape(PackedVector2Array([Vector2(-10, -60), Vector2(-6, -72), Vector2(-1, -62), Vector2(4, -73), Vector2(8, -61)]), crest, 2.0)
	blob(Vector2(0, -50), Vector2(15, 14), P.lizard)
	if not back:
		blob(Vector2(9, -45), Vector2(11, 7), P.lizard.lightened(0.08))
		draw_line(Vector2(2, -42), Vector2(17, -43), OUTLINE, 2.0, true)
		_eyes(Vector2(-1, -52), 5.0, P.eye_yellow)
	match kind:
		"lizard_fisher":
			shape(ellipse(Vector2(0, -61), Vector2(24, 6), 18), P.thatch)
			shape(ellipse(Vector2(0, -63), Vector2(11, 8), 12, PI, TAU), P.thatch.lightened(0.1))
		"lizard_warrior":
			if not back:
				shape(PackedVector2Array([Vector2(-15, -57), Vector2(15, -57), Vector2(15, -53), Vector2(-15, -53)]), P.red, 2.0)
		"lizard_shaman":
			if not back:
				shape(PackedVector2Array([Vector2(-12, -60), Vector2(12, -60), Vector2(10, -42), Vector2(0, -38), Vector2(-10, -42)]), P.red)
				blob(Vector2(-5, -52), Vector2(3, 3.5), P.bone, 1.5)
				blob(Vector2(5, -52), Vector2(3, 3.5), P.bone, 1.5)
		"lizard_chief":
			var colors: Array[Color] = [P.red, P.gold, P.blue, P.gold, P.red]
			for i in colors.size():
				var a := deg_to_rad(-150.0 + i * 30.0)
				var tip := Vector2(0, -58) + Vector2(cos(a), sin(a)) * 22.0
				shape(PackedVector2Array([Vector2(0, -58) + Vector2(cos(a - 0.25), sin(a - 0.25)) * 8.0, tip,
					Vector2(0, -58) + Vector2(cos(a + 0.25), sin(a + 0.25)) * 8.0]), colors[i], 2.0)
			shape(PackedVector2Array([Vector2(-14, -60), Vector2(14, -60), Vector2(14, -55), Vector2(-14, -55)]), P.gold, 2.0)


func _eyes(center: Vector2, spread: float, color: Color) -> void:
	for side in [-1.0, 1.0]:
		var c: Vector2 = center + Vector2(spread * side, 0)
		if color == P.eye:
			draw_circle(c, 2.8, OUTLINE)
			draw_circle(c + Vector2(-0.8, -0.9), 0.9, Color.WHITE)
		else:
			draw_circle(c, 3.4, OUTLINE)
			draw_circle(c, 2.4, color)
			draw_line(c + Vector2(0, -1.8), c + Vector2(0, 1.8), OUTLINE, 1.2)


## Tool in the right hand: drawn rotated about the hand by the rest angle
## plus the swing.
func _draw_tool() -> void:
	var pivot := Vector2(14, -23)
	var scale := 1.3 if kind == "lizard_chief" else 1.0
	draw_set_transform(pivot * scale, tool_angle - 0.35, Vector2(scale, scale))
	match kind:
		"worker":
			stick(Vector2(0, 6), Vector2(0, -26), 3.0, P.trunk)
			shape(PackedVector2Array([Vector2(-9, -32), Vector2(9, -32), Vector2(9, -22), Vector2(-9, -22)]), P.metal_dark)
		"knight":
			stick(Vector2(0, 4), Vector2(0, -6), 3.0, P.leather)
			shape(PackedVector2Array([Vector2(-8, -6), Vector2(8, -6), Vector2(8, -9), Vector2(-8, -9)]), P.gold, 2.0)
			shape(PackedVector2Array([Vector2(-3, -9), Vector2(3, -9), Vector2(3, -36), Vector2(0, -42), Vector2(-3, -36)]), P.metal)
		"archer":
			var bow := ellipse(Vector2(-4, -8), Vector2(10, 22), 14, -PI * 0.5, PI * 0.5)
			draw_polyline(bow, OUTLINE, 6.0, true)
			draw_polyline(bow, P.trunk.lightened(0.2), 3.0, true)
			draw_line(bow[0], bow[bow.size() - 1], Color("fff6dc"), 1.2, true)
		"lizard_fisher":
			stick(Vector2(0, 8), Vector2(0, -36), 2.5, P.trunk)
			shape(PackedVector2Array([Vector2(-4, -36), Vector2(0, -46), Vector2(4, -36)]), P.bone, 2.0)
		"lizard_warrior":
			stick(Vector2(0, 10), Vector2(0, -40), 3.0, P.trunk)
			shape(PackedVector2Array([Vector2(-5, -40), Vector2(0, -54), Vector2(5, -40)]), P.stone, 2.0)
		"lizard_shaman":
			stick(Vector2(0, 10), Vector2(0, -34), 3.0, P.leather)
			blob(Vector2(0, -38), Vector2(7, 8), P.khaki)
			blob(Vector2(0, -38), Vector2(3, 3), Color("b46cff"), 1.5)
		"lizard_chief":
			stick(Vector2(0, 10), Vector2(0, -36), 3.5, P.gold)
			blob(Vector2(0, -40), Vector2(7, 7), P.gold)
			blob(Vector2(0, -40), Vector2(3, 3), P.red, 1.5)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(scale, scale))


func _draw_cargo(at: Vector2) -> void:
	if cargo == "wood":
		shape(PackedVector2Array([at + Vector2(-9, -5), at + Vector2(9, -9), at + Vector2(11, -2), at + Vector2(-7, 2)]), P.trunk)
		blob(at + Vector2(10, -5), Vector2(3, 4), P.wood_cut, 2.0)
	elif cargo == "gold":
		shape(PackedVector2Array([at + Vector2(-7, 2), at + Vector2(-8, -6), at + Vector2(0, -11), at + Vector2(8, -6), at + Vector2(6, 3)]), P.gold)


# --- Buildings ----------------------------------------------------------------

## Points of an isometric box: footprint half size (hw, hh) and wall height h.
## Returns [left, front, right, back] at the base and the same on top.
static func box(hw: float, hh: float, h: float) -> Array:
	var base := [Vector2(-hw, 0), Vector2(0, hh), Vector2(hw, 0), Vector2(0, -hh)]
	var top := []
	for p: Vector2 in base:
		top.append(p - Vector2(0, h))
	return [base, top]


## Two visible walls (left one in light, right one in shade) of a box.
func walls(b: Array, fill: Color) -> void:
	var base: Array = b[0]
	var top: Array = b[1]
	shape(PackedVector2Array([base[0], base[1], top[1], top[0]]), fill.lightened(0.08))
	shape(PackedVector2Array([base[1], base[2], top[2], top[1]]), fill.darkened(0.18))


## Pyramid roof over a box top, `rise` pixels high; the eaves stick out.
func roof(b: Array, rise: float, fill: Color, eave := 1.12) -> void:
	var top: Array = b[1]
	var c: Vector2 = (top[0] + top[2]) * 0.5
	var pts: Array[Vector2] = []
	for p: Vector2 in top:
		pts.append(c + (p - c) * eave + Vector2(0, 6))
	var apex := c - Vector2(0, rise)
	shape(PackedVector2Array([pts[0], pts[1], apex]), fill.lightened(0.05))
	shape(PackedVector2Array([pts[1], pts[2], apex]), fill.darkened(0.15))


func _draw_fort() -> void:
	# Palisade of pointed logs around a thatched hall, with a red banner.
	# The hall's walls go first: the palisade hides their lower part.
	var hall := box(100.0, 50.0, 62.0 + 26.0)
	walls(hall, P.mud.lightened(0.15))
	var b := box(165.0, 82.0, 62.0)
	walls(b, P.palisade)
	var base: Array = b[0]
	var top: Array = b[1]
	for side in [[0, 1], [1, 2]]:
		var a: Vector2 = top[side[0]]
		var c: Vector2 = top[side[1]]
		var lb: Vector2 = base[side[0]]
		for i in range(1, 12):
			var t := i / 12.0
			draw_line(lb.lerp(base[side[1]], t), a.lerp(c, t), OUTLINE, 2.0, true)
		for i in 12:
			var p0 := a.lerp(c, i / 12.0)
			var p1 := a.lerp(c, (i + 1) / 12.0)
			shape(PackedVector2Array([p0, (p0 + p1) * 0.5 - Vector2(0, 14), p1]), P.palisade.lightened(0.1), 2.0)
	# Gate on the right wall.
	var g0: Vector2 = base[1].lerp(base[2], 0.38)
	var g1: Vector2 = base[1].lerp(base[2], 0.62)
	shape(PackedVector2Array([g0, g1, g1 - Vector2(0, 46), g0 - Vector2(0, 46)]), P.mud.darkened(0.35))
	# Hall roof, lower and darker as it is hurt.
	var stage := clampf(hurt * 1.4 - 0.2, 0.0, 1.0)
	roof(hall, 96.0 * (1.0 - 0.45 * stage), P.thatch.lerp(P.mud, stage * 0.6))
	var apex: Vector2 = (hall[1][0] + hall[1][2]) * 0.5 - Vector2(0, 96.0 * (1.0 - 0.45 * stage))
	stick(apex, apex - Vector2(0, 44), 3.0, P.trunk)
	shape(PackedVector2Array([apex - Vector2(0, 44), apex - Vector2(-30, 36), apex - Vector2(0, 26)]), P.red, 2.0)
	blob(apex - Vector2(0, 2), Vector2(7, 6), P.bone, 2.0)
	_cracks(stage, Vector2(-90, -40), 1.0)


func _draw_tower() -> void:
	# Square stone tower on a 2 x 2 footprint with a blue cone roof.
	var b := box(62.0, 31.0, 150.0)
	walls(b, P.tower_stone)
	var base: Array = b[0]
	var top: Array = b[1]
	for row in range(1, 6):
		var y := 150.0 * row / 6.0
		draw_line(base[0] - Vector2(0, y), base[1] - Vector2(0, y), OUTLINE.lightened(0.3), 1.5, true)
		draw_line(base[1] - Vector2(0, y), base[2] - Vector2(0, y), OUTLINE.lightened(0.3), 1.5, true)
	# Door and a window slit.
	var d0: Vector2 = base[0].lerp(base[1], 0.35)
	var d1: Vector2 = base[0].lerp(base[1], 0.65)
	shape(PackedVector2Array([d0, d1, d1 - Vector2(0, 44), (d0 + d1) * 0.5 - Vector2(0, 54), d0 - Vector2(0, 44)]), P.trunk.darkened(0.3))
	var w: Vector2 = base[1].lerp(base[2], 0.5) - Vector2(0, 100)
	shape(PackedVector2Array([w + Vector2(-3, -10), w + Vector2(3, -12), w + Vector2(3, 8), w + Vector2(-3, 10)]), OUTLINE, 0.0)
	# Battlement ring and roof.
	var crown := box(72.0, 36.0, 150.0 + 16.0)
	var crown_base: Array = []
	for p: Vector2 in top:
		crown_base.append(p * Vector2(72.0 / 62.0, 36.0 / 31.0) + Vector2(0, 0))
	walls([crown_base, crown[1]], P.tower_stone.darkened(0.05))
	var stage := clampf(hurt * 1.4 - 0.2, 0.0, 1.0)
	roof(crown, 78.0 * (1.0 - 0.4 * stage), P.roof_blue.lerp(P.mud, stage * 0.5), 1.18)
	_cracks(stage, Vector2(-40, -80), 0.7)


func _cracks(stage: float, at: Vector2, size: float) -> void:
	if stage <= 0.0:
		return
	var n := int(ceil(stage * 3.0))
	for i in n:
		var o := at + Vector2(i * 46.0, i * 18.0) * size
		var pts := PackedVector2Array([o, o + Vector2(8, 10) * size, o + Vector2(2, 20) * size, o + Vector2(12, 32) * size])
		draw_polyline(pts, OUTLINE, 3.0, true)
