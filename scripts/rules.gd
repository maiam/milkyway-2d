class_name Rules
extends RefCounted
## Single source of truth for match rules and balance numbers.
##
## Values marked "Phaser" were ported from the original prototype (game.js at
## commit abd1489). Distances there were in pixels; here 1 tile = 32 px, so
## px values are converted with PX. Anything else is new in the Godot version
## and documented in docs/domains/.

const PX := 1.0 / 32.0

# --- World -----------------------------------------------------------------
const MAP_SIZE := 96 # tiles per side
const MAP_SEED := "alvorecer"
const MAZE_CELL := 8 # tiles per maze room
const MAZE_LOOP_CHANCE := 0.22 # extra connections so there is more than one route
const ROCK_THRESHOLD := 0.28 # noise level above which a wall tile is rock instead of forest
const DECOR_EDGE_CHANCE := 0.16 # open tiles next to forest or rock that get a decoration (visual only)
const DECOR_OPEN_CHANCE := 0.06 # open tiles in the middle of a room that get flowers or a tuft

# --- Sides -----------------------------------------------------------------
const PLAYER := "humans"
const ENEMY := "lizards"
const NEUTRAL := "neutral"
const FACTION_NAMES := {"humans": "Humanos", "lizards": "Homens-lagarto"}

# --- Economy (Phaser) ------------------------------------------------------
const START_RESOURCES := {"wood": 100, "gold": 65}
const CARGO := 15
const TREE_STOCK := 120
const GOLD_STOCK := 160
const GOLD_LOW := 80 # at or below this a mine shows as "low"
const CHOP_TIME := 0.6 # 6 frames at 10 fps
const DELIVER_COOLDOWN := 0.45
const NEXT_TREE_RADIUS := 7 # new: workers move on to a nearby tree
const NEXT_MINE_RADIUS := 16 # new: workers move on to a nearby mine
const REACH := 0.45 # how close a unit must get to a building or resource edge

const COSTS := {
	"worker": {"wood": 0, "gold": 40}, # Phaser
	"knight": {"wood": 35, "gold": 30}, # Phaser "guard"
	"archer": {"wood": 30, "gold": 25}, # new
	"tower": {"wood": 75, "gold": 0}, # Phaser
}
const HOTKEYS := {"worker": "Q", "knight": "W", "tower": "E", "archer": "R"}

# --- Units -----------------------------------------------------------------
## range 0 means melee: reach = radius + MELEE_REACH.
const MELEE_REACH := 10.0 * PX
const UNITS := {
	"worker": {"name": "Operário", "side": "humans", "health": 48, "radius": 12.0 * PX,
		"speed": 69.0 * PX, "damage": 5, "cooldown": 0.65, "range": 0.0, "aggro": 0.0,
		"gatherer": true, "attack_time": 0.6},
	"knight": {"name": "Cavaleiro", "side": "humans", "health": 90, "radius": 13.0 * PX,
		"speed": 78.0 * PX, "damage": 20, "cooldown": 0.65, "range": 0.0, "aggro": 88.0 * PX,
		"gatherer": false, "attack_time": 0.6},
	"archer": {"name": "Arqueiro", "side": "humans", "health": 55, "radius": 12.0 * PX,
		"speed": 2.3, "damage": 9, "cooldown": 1.1, "range": 4.0, "aggro": 4.5,
		"gatherer": false, "attack_time": 0.45},
	"lizard_fisher": {"name": "Pescador lagarto", "side": "lizards", "health": 48, "radius": 12.0 * PX,
		"speed": 2.0, "damage": 5, "cooldown": 0.65, "range": 0.0, "aggro": 0.0,
		"gatherer": true, "attack_time": 0.6},
	"lizard_warrior": {"name": "Guerreiro lagarto", "side": "lizards", "health": 63, "radius": 13.0 * PX,
		"speed": 51.0 * PX, "damage": 9, "cooldown": 0.65, "range": 0.0, "aggro": 130.0 * PX,
		"gatherer": false, "attack_time": 0.6},
	"lizard_shaman": {"name": "Xamã lagarto", "side": "lizards", "health": 50, "radius": 12.0 * PX,
		"speed": 1.7, "damage": 7, "cooldown": 1.2, "range": 3.6, "aggro": 4.5,
		"gatherer": false, "attack_time": 0.45},
	# Leader: one per match, holds the fort and never joins raids (new).
	"lizard_chief": {"name": "Chefe lagarto", "side": "lizards", "health": 220, "radius": 15.0 * PX,
		"speed": 1.6, "damage": 16, "cooldown": 1.0, "range": 0.0, "aggro": 5.0,
		"gatherer": false, "attack_time": 0.6, "leash": 7.0},
}

# --- Buildings and mines ---------------------------------------------------
const BUILDINGS := {
	"keep": {"name": "Posto do Alvorecer", "health": 350, "size": 3}, # Phaser
	"fort": {"name": "Forte dos lagartos", "health": 310, "size": 3}, # Phaser "enemy"
	"tower": {"name": "Torre de vigia", "health": 170, "size": 2, "damage": 23,
		"cooldown": 0.95, "range": 159.0 * PX}, # Phaser
	"gold": {"name": "Veio de ouro", "size": 2, "stock": GOLD_STOCK},
}
const TOWER_BUILD_RADIUS := 14.0 # new: towers go up within this distance of the keep

# --- Match (Phaser) --------------------------------------------------------
const FIRST_RAID := 38.0
const RAID_INTERVAL := 31.0
const RAID_SIZE := 2
const SHAMAN_FROM_RAID := 3 # new: from this wave on, one lizard shaman joins each raid
const START_UNITS := {
	"humans": ["worker", "worker", "worker", "knight"],
	"lizards": ["lizard_warrior", "lizard_warrior", "lizard_warrior", "lizard_fisher", "lizard_fisher", "lizard_chief"],
}

const NAMES := {"tree": "Árvore", "rock": "Rocha"}


static func display_name(kind: String) -> String:
	if UNITS.has(kind):
		return UNITS[kind].name
	if BUILDINGS.has(kind):
		return BUILDINGS[kind].name
	return NAMES.get(kind, kind)


static func is_unit_kind(kind: String) -> bool:
	return UNITS.has(kind)


static func cost_text(kind: String) -> String:
	var parts: PackedStringArray = []
	for resource in ["wood", "gold"]:
		var amount: int = COSTS[kind][resource]
		if amount > 0:
			parts.append("%d %s" % [amount, "madeira" if resource == "wood" else "ouro"])
	return " + ".join(parts)
