class_name RtsCamera
extends Camera2D
## Camera of the 2D isometric world (ADR 0007): pan, zoom toward the cursor
## and ground picking. It keeps its focus in map tiles and its zoom as the
## visible height in map units, so the numbers match the earlier 3D view.
## Controls are wired in player_input.gd. See docs/domains/mapa-e-camera.md.

## Visible height in map units; smaller is closer. At about 7.96 on a 720 px
## tall screen the painted sprites show at their full 2x size.
const MIN_VIEW := 5.5
const MAX_VIEW := 26.0
const DEFAULT_VIEW := 13.0
const KEY_SPEED := 14.0
const EDGE_MARGIN := 14.0

var focus := Vector2(20, 76)
var view_size := DEFAULT_VIEW
var bounds := Rect2(0, 0, 96, 96)
## Screen size used when the camera is not in a viewport (tests).
var fallback_screen := Vector2(1280, 720)


func _ready() -> void:
	anchor_mode = Camera2D.ANCHOR_MODE_DRAG_CENTER
	position_smoothing_enabled = false
	make_current()
	get_viewport().size_changed.connect(_apply)
	_apply()


func screen_size() -> Vector2:
	if is_inside_tree():
		return get_viewport().get_visible_rect().size
	return fallback_screen


## Screen pixels per zoom-1 world pixel.
func scale_factor() -> float:
	return screen_size().y / (view_size * Iso.PX_PER_UNIT)


func _apply() -> void:
	focus.x = clampf(focus.x, bounds.position.x, bounds.end.x)
	focus.y = clampf(focus.y, bounds.position.y, bounds.end.y)
	view_size = clampf(view_size, MIN_VIEW, MAX_VIEW)
	zoom = Vector2.ONE * scale_factor()
	position = Iso.to_screen(focus)


func look_at_ground(p: Vector2) -> void:
	focus = p
	_apply()


## Screen position of a world pixel (computed here, so it is right at once
## after a camera move, before the viewport updates its transform).
func world_to_screen(world: Vector2) -> Vector2:
	return (world - Iso.to_screen(focus)) * scale_factor() + screen_size() * 0.5


func screen_to_world(screen: Vector2) -> Vector2:
	return (screen - screen_size() * 0.5) / scale_factor() + Iso.to_screen(focus)


## Screen position of a map point, `height` map units above the ground.
func map_to_screen(p: Vector2, height := 0.0) -> Vector2:
	return world_to_screen(Iso.to_screen_at(p, height))


## Ground point (map tiles) under a screen position.
func ground_point(screen: Vector2) -> Vector2:
	return Iso.from_screen(screen_to_world(screen))


func pan_screen(from_screen: Vector2, to_screen: Vector2) -> void:
	focus += ground_point(from_screen) - ground_point(to_screen)
	_apply()


## Keeps `anchor` (a ground point) under `screen` after the view changed.
func keep_under(anchor: Vector2, screen: Vector2) -> void:
	focus += anchor - ground_point(screen)
	_apply()


func zoom_at(factor: float, screen: Vector2) -> void:
	var anchor := ground_point(screen)
	view_size *= factor
	_apply()
	keep_under(anchor, screen)


## `dir` is a screen direction (x right, y down), as from arrow keys.
func move_by(dir: Vector2, delta: float) -> void:
	if dir == Vector2.ZERO:
		return
	focus += Iso.screen_dir_to_ground(dir.normalized()) * KEY_SPEED * delta * (view_size / DEFAULT_VIEW)
	_apply()


## Ground footprint corners of the view, for the minimap.
func view_corners() -> Array:
	var size := screen_size()
	var out := []
	for s in [Vector2(0, 0), Vector2(size.x, 0), size, Vector2(0, size.y)]:
		out.append(ground_point(s))
	return out
