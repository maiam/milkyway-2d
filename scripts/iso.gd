class_name Iso
extends RefCounted
## The isometric 2:1 projection of the plan (docs/plans/visual-2d-isometrico.md,
## ADR 0007): the single place that turns map tiles into 2D world pixels
## and back. The 2D world uses zoom-1 pixels, so the map tile (x, y) sits at
## ((x - y) * 64, (x + y) * 32) and a tile is a 128 x 64 diamond.

const TILE_W := 128.0
const TILE_H := 64.0
## Pixels per map unit along a tile's side (its diagonal on screen): a
## circle of radius r on the ground shows as an ellipse of r * PX_PER_UNIT
## by r * PX_PER_UNIT / 2. Heights above the ground use the same scale.
const PX_PER_UNIT := TILE_W / sqrt(2.0)
## Game sprites are painted at twice the zoom-1 size (assets/jogo/).
const SPRITE_SCALE := 2.0


## Map point (x, y) to 2D world pixels at zoom 1.
static func to_screen(p: Vector2) -> Vector2:
	return Vector2((p.x - p.y) * TILE_W * 0.5, (p.x + p.y) * TILE_H * 0.5)


static func from_screen(s: Vector2) -> Vector2:
	var a := s.x / (TILE_W * 0.5)
	var b := s.y / (TILE_H * 0.5)
	return Vector2((a + b) * 0.5, (b - a) * 0.5)


## Map point plus a height in map units (projectiles, health bars).
static func to_screen_at(p: Vector2, height: float) -> Vector2:
	return to_screen(p) - Vector2(0.0, height * PX_PER_UNIT)


## Half axes of the screen ellipse for a ground circle of radius r.
static func ground_ellipse(r: float) -> Vector2:
	return Vector2(r * PX_PER_UNIT, r * PX_PER_UNIT * 0.5)


## Ground direction that a screen direction moves the view toward: right is
## (1, -1) and down is (1, 1) on the map. Down counts twice, because a
## screen pixel up or down covers twice the ground of one sideways.
static func screen_dir_to_ground(dir: Vector2) -> Vector2:
	return (Vector2(1, -1) * dir.x + Vector2(1, 1) * dir.y * 2.0) / sqrt(2.0)
