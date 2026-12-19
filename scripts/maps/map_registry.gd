class_name MapRegistry
extends RefCounted
## Map catalogue: metadata for the lobby + builder scripts for the match.

const MAPS := {
	"dust": {
		"name": "DUST BAZAAR",
		"subtitle": "Sun-bleached market town",
		"description": "Alleyways spill into a central plaza. Two bombsites flank a deadly mid — hold the high ground or get traded in the open.",
		"size": "MEDIUM · 74m",
		"accent": Color("#e0a45c"),
		"sites": [Vector2(19, -19), Vector2(-19, 19)],
		"preview": [
			Rect2(-28, -12, 16, 16), Rect2(12, -10, 16, 20),
			Rect2(-37, -37, 74, 2), Rect2(-37, 35, 74, 2),
			Rect2(-37, -37, 2, 74), Rect2(35, -37, 2, 74),
			Rect2(-10, -10, 8, 8), Rect2(6, 2, 8, 8),
			Rect2(13, -25, 12, 12), Rect2(-25, 13, 12, 12),
		],
		"builder": preload("res://scripts/maps/map_dust.gd"),
	},
	"frost": {
		"name": "FROSTLINE DEPOT",
		"subtitle": "Container yard, sub-zero",
		"description": "A frozen freight depot. Container mazes, a raised catwalk and an open warehouse make every angle a duel.",
		"size": "MEDIUM · 74m",
		"accent": Color("#7fc4e8"),
		"sites": [Vector2(17, 17), Vector2(-17, -17)],
		"preview": [
			Rect2(-37, -37, 74, 2), Rect2(-37, 35, 74, 2),
			Rect2(-37, -37, 2, 74), Rect2(35, -37, 2, 74),
			Rect2(-22, -34, 44, 16), Rect2(22, -12, 8, 28),
			Rect2(-22, -2, 10, 6), Rect2(-8, -12, 6, 12),
			Rect2(2, 2, 12, 6), Rect2(12, 10, 14, 14),
			Rect2(-26, -24, 12, 12),
		],
		"builder": preload("res://scripts/maps/map_frost.gd"),
	},
	"killhouse": {
		"name": "KILLHOUSE",
		"subtitle": "Close-quarters training block",
		"description": "Nine rooms, one grid, zero mercy. Neon strips and tight doorways reward pre-aim, timing and nerve.",
		"size": "SMALL · 44m",
		"accent": Color("#c9603f"),
		"sites": [Vector2(9, -9), Vector2(-9, 9)],
		"preview": [
			Rect2(-22, -22, 44, 2), Rect2(-22, 20, 44, 2),
			Rect2(-22, -22, 2, 44), Rect2(20, -22, 2, 44),
			Rect2(-8, -22, 1.4, 28), Rect2(7, -6, 1.4, 28),
			Rect2(-22, -8, 28, 1.4), Rect2(-6, 7, 28, 1.4),
			Rect2(-18, -18, 10, 10), Rect2(10, 10, 10, 10),
			Rect2(-4, -4, 8, 8),
		],
		"builder": preload("res://scripts/maps/map_killhouse.gd"),
	},
}

static func ids() -> Array:
	return MAPS.keys()

static func get_map(id: String) -> Dictionary:
	return MAPS.get(id, MAPS["dust"])
