class_name Sprites
extends RefCounted
## Painted sprites from assets/jogo/ (cleaned by tools/clean_art.py) in the
## 2D isometric world (ADR 0007). Each sprite has a foot point: the pixel
## that stands on the map position. A sprite node's origin is that foot
## point, so Y-sort draws nearer feet in front.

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
	# Lote 2, N-15 decorations (no collision, drawn flat under everything)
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

static var _shadow: Texture2D


static func texture(id: String) -> Texture2D:
	return load(DIR + CATALOG[id][0])


static func foot(id: String) -> Vector2:
	return CATALOG[id][1]


## Height of the drawing above its foot point, in zoom-1 pixels.
static func height(id: String) -> float:
	return foot(id).y / Iso.SPRITE_SCALE


## One sprite node whose origin is its foot point, at zoom-1 size.
static func node(id: String, flip := false, scale := 1.0, node_name := "") -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = texture(id)
	s.centered = false
	s.offset = -foot(id)
	s.flip_h = flip
	if flip:
		# flip_h mirrors the image inside its rect: move the rect so the
		# foot point stays on the origin.
		s.offset.x = foot(id).x - s.texture.get_width()
	s.scale = Vector2.ONE * scale / Iso.SPRITE_SCALE
	if node_name != "":
		s.name = node_name
	return s


## Soft round shadow texture, stretched into a ground ellipse when drawn.
static func shadow_texture() -> Texture2D:
	if _shadow == null:
		var g := Gradient.new()
		g.set_color(0, Color(0.12, 0.06, 0.18, 0.45))
		g.set_color(1, Color(0.12, 0.06, 0.18, 0.0))
		g.add_point(0.6, Color(0.12, 0.06, 0.18, 0.32))
		var t := GradientTexture2D.new()
		t.gradient = g
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(1.0, 0.5)
		t.width = 64
		t.height = 64
		_shadow = t
	return _shadow


## A ground shadow of radius r (map units) centered at `at` (pixels).
static func draw_shadow(ci: CanvasItem, at: Vector2, r: float) -> void:
	var e := Iso.ground_ellipse(r)
	ci.draw_texture_rect(shadow_texture(), Rect2(at - e, e * 2.0), false)
