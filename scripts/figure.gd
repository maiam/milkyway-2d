class_name Figure
extends Node2D
## Provisional 2D art drawn in code (ADR 0007): isometric blocks for the
## lizard fort and the watch tower, with the style guide's plum outline and
## light from the top left, until their painted pieces arrive (lote 4). The
## units have painted sheets since lote 3 (scripts/unit_look.gd), which uses
## the palette and shape helpers here. The origin is the footprint center,
## so Y-sort works as for the painted sprites. Sizes are zoom-1 pixels.
## See docs/domains/arte-e-assets.md.

const OUTLINE := Color("2a1b2e")
const LINE := 3.0
const TEAM := {"humans": Color("3d8bff"), "lizards": Color("ff4545"), "neutral": Color("ffe14a")}
const P := {
	"trunk": Color("7d4f2a"), "wood_cut": Color("f0cf8f"), "red": Color("c92a36"), "bone": Color("e9dcb8"),
	"thatch": Color("d1a043"), "gold": Color("ffd23a"), "mud": Color("6b5236"),
	"palisade": Color("c98a4b"), "tower_stone": Color("c9c6bd"), "roof_blue": Color("3a6fe0"),
}
## Height of each drawing above its origin, for health bars and clicks.
const HEIGHTS := {"fort": 190.0, "tower": 230.0}

var kind := ""
## 0 (whole) to 1 (destroyed).
var hurt := 0.0


func setup(figure_kind: String) -> Figure:
	kind = figure_kind
	return self


func set_hurt(value: float) -> void:
	if absf(value - hurt) > 0.01:
		hurt = value
		queue_redraw()


static func height_of(figure_kind: String) -> float:
	return HEIGHTS[figure_kind]


func _draw() -> void:
	match kind:
		"fort":
			_draw_fort()
		"tower":
			_draw_tower()


# --- Shapes -----------------------------------------------------------------

static func ellipse(c: Vector2, r: Vector2, n := 20, from := 0.0, to := TAU) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in n + 1 if to - from < TAU else n:
		var a := from + (to - from) * i / n
		pts.append(c + Vector2(cos(a) * r.x, sin(a) * r.y))
	return pts


## Filled shape with a soft top-left light and the plum outline.
func shape(pts: PackedVector2Array, fill: Color, line := LINE) -> void:
	shape_on(self, pts, fill, line)


## `shape` on any canvas item (UnitLook draws the cargo with it).
static func shape_on(ci: CanvasItem, pts: PackedVector2Array, fill: Color, line := LINE) -> void:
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
	ci.draw_polygon(pts, colors)
	if line > 0.0:
		var closed := pts.duplicate()
		closed.append(pts[0])
		ci.draw_polyline(closed, OUTLINE, line, true)


func blob(c: Vector2, r: Vector2, fill: Color, line := LINE) -> void:
	shape(ellipse(c, r), fill, line)


func stick(a: Vector2, b: Vector2, width: float, fill: Color) -> void:
	draw_line(a, b, OUTLINE, width + LINE * 2.0, true)
	draw_line(a, b, fill, width, true)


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
