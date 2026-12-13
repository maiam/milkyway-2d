class_name RtsCamera
extends Node3D
## Isometric 2:1 orthographic camera (ADR 0005): pan, zoom toward the cursor
## and ground picking. Controls are wired in player_input.gd.
## See docs/domains/mapa-e-camera.md.

## Visible world height in units; smaller is closer. At about 7.96 on a
## 720 px tall screen the sprites show at their painted 2x size.
const MIN_VIEW := 5.5
const MAX_VIEW := 26.0
const DEFAULT_VIEW := 13.0
const KEY_SPEED := 14.0
const EDGE_MARGIN := 14.0
const BACK_OFF := 80.0

var focus := Vector2(20, 76)
var view_size := DEFAULT_VIEW
var bounds := Rect2(0, 0, 96, 96)
var camera: Camera3D


func _ready() -> void:
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.near = 1.0
	camera.far = 200.0
	add_child(camera)
	camera.make_current()
	_apply()


func _apply() -> void:
	focus.x = clampf(focus.x, bounds.position.x, bounds.end.x)
	focus.y = clampf(focus.y, bounds.position.y, bounds.end.y)
	view_size = clampf(view_size, MIN_VIEW, MAX_VIEW)
	camera.size = view_size
	var target := Vector3(focus.x, 0.0, focus.y)
	camera.transform = Transform3D(Iso.camera_basis(), target - Iso.view_dir() * BACK_OFF)


func look_at_ground(p: Vector2) -> void:
	focus = p
	_apply()


## Ground point (x, z) under a screen position, or null when the ray misses.
func ground_point(screen: Vector2) -> Variant:
	var origin := camera.project_ray_origin(screen)
	var dir := camera.project_ray_normal(screen)
	if absf(dir.y) < 0.0001:
		return null
	var t := -origin.y / dir.y
	if t < 0.0:
		return null
	var hit := origin + dir * t
	return Vector2(hit.x, hit.z)


func pan_screen(from_screen: Vector2, to_screen: Vector2) -> void:
	var a: Variant = ground_point(from_screen)
	var b: Variant = ground_point(to_screen)
	if a == null or b == null:
		return
	focus += a - b
	_apply()


## Keeps `anchor` (a ground point) under `screen` after the view changed.
func keep_under(anchor: Vector2, screen: Vector2) -> void:
	var now: Variant = ground_point(screen)
	if now == null:
		return
	focus += anchor - now
	_apply()


func zoom_at(factor: float, screen: Vector2) -> void:
	var anchor: Variant = ground_point(screen)
	view_size *= factor
	_apply()
	if anchor != null:
		keep_under(anchor, screen)


## `dir` is a screen direction (x right, y down), as from arrow keys.
func move_by(dir: Vector2, delta: float) -> void:
	if dir == Vector2.ZERO:
		return
	focus += Iso.screen_dir_to_ground(dir.normalized()) * KEY_SPEED * delta * (view_size / DEFAULT_VIEW)
	_apply()


## Ground footprint corners of the view, for the minimap.
func view_corners() -> Array:
	var size := get_viewport().get_visible_rect().size
	var out := []
	for s in [Vector2(0, 0), Vector2(size.x, 0), size, Vector2(0, size.y)]:
		var p: Variant = ground_point(s)
		if p == null:
			p = focus
		out.append(p)
	return out
