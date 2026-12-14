class_name UnitLook
extends Node2D
## Painted look of a unit (character sheets P-01 to P-07, ADR 0007): a
## front sprite (facing down and right) and a back sprite (facing up and
## right), mirrored with flip_h to face left, plus the carried wood or gold,
## drawn in code on the back with Figure's palette. The origin is the foot
## point. See docs/domains/arte-e-assets.md.

## Cargo size, as a multiple of the old drawn figure's (74 px tall).
const CARGO_SCALE := 1.45

var kind := ""
var back := false
var cargo := ""
var _face_x := 1.0
var _front: Sprite2D
var _back: Sprite2D
var _cargo: Node2D


func setup(unit_kind: String) -> UnitLook:
	kind = unit_kind
	_cargo = Node2D.new()
	_cargo.name = "Cargo"
	_cargo.draw.connect(_draw_cargo)
	add_child(_cargo)
	_front = Sprites.node(kind + "_front", false, 1.0, "Front")
	_back = Sprites.node(kind + "_back", false, 1.0, "Back")
	_back.visible = false
	add_child(_front)
	add_child(_back)
	return self


## Height of the drawing above the foot point, zoom-1 pixels.
static func height_of(unit_kind: String) -> float:
	return Sprites.height(unit_kind + "_front")


## Faces left (-1) or right (1), shows the back or the front, and draws the
## cargo on the back: behind the body seen from the front, over it seen
## from behind.
func set_look(face_x: float, is_back: bool, carried: String) -> void:
	if face_x == _face_x and is_back == back and carried == cargo:
		return
	_face_x = face_x
	back = is_back
	cargo = carried
	_front.visible = not back
	_back.visible = back
	Sprites.set_flip(_front, kind + "_front", face_x < 0.0)
	Sprites.set_flip(_back, kind + "_back", face_x < 0.0)
	move_child(_cargo, get_child_count() - 1 if back else 0)
	_cargo.queue_redraw()


func _draw_cargo() -> void:
	if cargo == "":
		return
	# Polygons only: a mirrored transform is fine for them (not for
	# textures, see CURRENT_STATE debt 10). The back is on the left of a
	# figure that faces right; seen from behind it is in the middle.
	var size := CARGO_SCALE * height_of(kind) / 105.0
	var at := Vector2(0, -36) if back else Vector2(-27, -42)
	_cargo.draw_set_transform(Vector2.ZERO, 0.0, Vector2(_face_x, 1.0) * size)
	var line := Figure.LINE / size
	if cargo == "wood":
		Figure.shape_on(_cargo, PackedVector2Array([at + Vector2(-9, -5), at + Vector2(9, -9), at + Vector2(11, -2), at + Vector2(-7, 2)]), Figure.P.trunk, line)
		Figure.shape_on(_cargo, Figure.ellipse(at + Vector2(10, -5), Vector2(3, 4)), Figure.P.wood_cut, line * 0.7)
	elif cargo == "gold":
		Figure.shape_on(_cargo, PackedVector2Array([at + Vector2(-7, 2), at + Vector2(-8, -6), at + Vector2(0, -11), at + Vector2(8, -6), at + Vector2(6, 3)]), Figure.P.gold, line)
