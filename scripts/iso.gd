class_name Iso
extends RefCounted
## The isometric 2:1 view of the plan (docs/plans/visual-2d-isometrico.md),
## shared by the camera, the sprites and the ground. The scene is still 3D
## (ADR 0005): an orthographic camera looks down 30 degrees, turned 45
## degrees, so the map tile (x, z) lands on screen at
## ((x - z) * 64, (x + z) * 32) pixels at zoom 1, like the plan's formula.

const TILE_W := 128.0
const TILE_H := 64.0
## Screen pixels per world unit at zoom 1 (a tile's diagonal is 128 px).
const PX_PER_UNIT := TILE_W / sqrt(2.0)
## Game sprites are painted at twice the zoom-1 size (assets/jogo/).
const SPRITE_SCALE := 2.0
## World units per sprite pixel.
const PIXEL_SIZE := 1.0 / (SPRITE_SCALE * PX_PER_UNIT)
## Camera elevation: 30 degrees gives the 2:1 diamond.
const ELEVATION := deg_to_rad(30.0)
## The ground is drawn this far below y = 0, so sprite parts painted under
## their foot point (roots, the post's stone base) are not cut by it. The
## ground shader moves its texture back so it still lines up with y = 0.
const GROUND_DROP := 4.0


## Direction the camera looks (from the +x +z side toward -x -z).
static func view_dir() -> Vector3:
	var h := cos(ELEVATION) / sqrt(2.0)
	return Vector3(-h, -sin(ELEVATION), -h)


static func camera_basis() -> Basis:
	return Basis.looking_at(view_dir(), Vector3.UP)


## Map point (x, z) to zoom-1 screen pixels, relative to the map origin.
static func to_screen(p: Vector2) -> Vector2:
	return Vector2((p.x - p.y) * TILE_W * 0.5, (p.x + p.y) * TILE_H * 0.5)


static func from_screen(s: Vector2) -> Vector2:
	var a := s.x / (TILE_W * 0.5)
	var b := s.y / (TILE_H * 0.5)
	return Vector2((a + b) * 0.5, (b - a) * 0.5)


## Ground point that a screen direction moves the view toward: right is
## (1, -1) and down is (1, 1) on the map. Down counts twice, because a
## screen pixel up or down covers twice the ground of one sideways.
static func screen_dir_to_ground(dir: Vector2) -> Vector2:
	return (Vector2(1, -1) * dir.x + Vector2(1, 1) * dir.y * 2.0) / sqrt(2.0)


## How far the dropped ground is shifted on x and z to line up with y = 0.
static func ground_shift() -> float:
	return GROUND_DROP / (tan(ELEVATION) * sqrt(2.0))
