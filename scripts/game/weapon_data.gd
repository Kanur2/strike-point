class_name WeaponData
extends RefCounted
## The whole arsenal in one table. Tune the game here.

const TABLE := {
	"knife": {
		"name": "Tactical Knife", "category": "Melee", "price": 0,
		"damage": 58.0, "head_mult": 2.2, "rpm": 120.0, "mag": -1, "reserve": -1,
		"pellets": 1, "spread": 0.0, "spread_ads": 0.0, "move_spread": 0.0,
		"recoil_v": 0.2, "recoil_h": 0.1, "range": 2.5, "falloff": 1.0,
		"reload": 0.0, "auto": false, "zoom_fov": 0.0, "speed": 1.08,
		"armor_pen": 1.0, "sound": "impact", "reward": 1500,
		"desc": "Silent. Lethal up close.",
	},
	"p2000": {
		"name": "P2000", "category": "Pistols", "price": 0,
		"damage": 27.0, "head_mult": 4.0, "rpm": 352.0, "mag": 13, "reserve": 52,
		"pellets": 1, "spread": 0.85, "spread_ads": 0.45, "move_spread": 0.012,
		"recoil_v": 1.05, "recoil_h": 0.35, "range": 55.0, "falloff": 0.55,
		"reload": 2.0, "auto": false, "zoom_fov": 0.0, "speed": 1.05,
		"armor_pen": 0.5, "sound": "pistol_shot", "reward": 300,
		"desc": "Reliable sidearm. Free on spawn.",
	},
	"deagle": {
		"name": "Hand Cannon", "category": "Pistols", "price": 700,
		"damage": 56.0, "head_mult": 4.0, "rpm": 267.0, "mag": 7, "reserve": 35,
		"pellets": 1, "spread": 1.15, "spread_ads": 0.7, "move_spread": 0.016,
		"recoil_v": 2.5, "recoil_h": 0.85, "range": 70.0, "falloff": 0.62,
		"reload": 2.2, "auto": false, "zoom_fov": 0.0, "speed": 1.02,
		"armor_pen": 0.9, "sound": "pistol_shot", "reward": 300,
		"desc": "Handheld artillery. Punishing recoil.",
	},
	"ak47": {
		"name": "AKR-47", "category": "Rifles", "price": 2700,
		"damage": 34.0, "head_mult": 4.0, "rpm": 600.0, "mag": 30, "reserve": 90,
		"pellets": 1, "spread": 1.15, "spread_ads": 0.6, "move_spread": 0.014,
		"recoil_v": 1.95, "recoil_h": 0.62, "range": 85.0, "falloff": 0.58,
		"reload": 2.4, "auto": true, "zoom_fov": 0.0, "speed": 1.0,
		"armor_pen": 0.77, "sound": "rifle_shot", "reward": 300,
		"desc": "The people's rifle. Heavy damage, wild spray.",
	},
	"m4a1": {
		"name": "M4 Falcon", "category": "Rifles", "price": 2900,
		"damage": 30.0, "head_mult": 4.0, "rpm": 666.0, "mag": 30, "reserve": 90,
		"pellets": 1, "spread": 0.92, "spread_ads": 0.5, "move_spread": 0.012,
		"recoil_v": 1.45, "recoil_h": 0.5, "range": 90.0, "falloff": 0.6,
		"reload": 2.2, "auto": true, "zoom_fov": 0.0, "speed": 1.0,
		"armor_pen": 0.72, "sound": "rifle_shot", "reward": 300,
		"desc": "Flat recoil, fast fire. The professional's pick.",
	},
	"nova": {
		"name": "Nova-12", "category": "Shotguns", "price": 1200,
		"damage": 10.0, "head_mult": 2.0, "rpm": 68.0, "mag": 8, "reserve": 32,
		"pellets": 8, "spread": 4.4, "spread_ads": 3.4, "move_spread": 0.02,
		"recoil_v": 3.0, "recoil_h": 1.15, "range": 24.0, "falloff": 0.28,
		"reload": 3.4, "auto": false, "zoom_fov": 0.0, "speed": 1.02,
		"armor_pen": 0.45, "sound": "shotgun_shot", "reward": 900,
		"desc": "Pump-action room clearer. One tap in a doorway.",
	},
	"sweeper": {
		"name": "Street Sweeper", "category": "Shotguns", "price": 2000,
		"damage": 9.0, "head_mult": 2.0, "rpm": 185.0, "mag": 8, "reserve": 32,
		"pellets": 9, "spread": 5.2, "spread_ads": 4.2, "move_spread": 0.024,
		"recoil_v": 2.2, "recoil_h": 1.4, "range": 20.0, "falloff": 0.25,
		"reload": 3.8, "auto": true, "zoom_fov": 0.0, "speed": 1.0,
		"armor_pen": 0.4, "sound": "shotgun_shot", "reward": 900,
		"desc": "Semi-auto devastation. Hold the trigger, own the choke.",
	},
	"scout": {
		"name": "Scout SSG", "category": "Snipers", "price": 2000,
		"damage": 78.0, "head_mult": 2.6, "rpm": 85.0, "mag": 10, "reserve": 40,
		"pellets": 1, "spread": 0.4, "spread_ads": 0.03, "move_spread": 0.01,
		"recoil_v": 3.0, "recoil_h": 0.5, "range": 140.0, "falloff": 0.85,
		"reload": 3.2, "auto": false, "zoom_fov": 32.0, "speed": 1.06,
		"armor_pen": 0.8, "sound": "sniper_shot", "reward": 300,
		"desc": "Light, fast, mobile. Scope in, pick them off.",
	},
	"awm": {
		"name": "Longbow M98", "category": "Snipers", "price": 4750,
		"damage": 145.0, "head_mult": 2.2, "rpm": 41.0, "mag": 5, "reserve": 25,
		"pellets": 1, "spread": 0.5, "spread_ads": 0.015, "move_spread": 0.014,
		"recoil_v": 5.2, "recoil_h": 0.95, "range": 180.0, "falloff": 0.92,
		"reload": 4.4, "auto": false, "zoom_fov": 14.0, "speed": 0.82,
		"armor_pen": 0.97, "sound": "sniper_shot", "reward": 300,
		"desc": "The delete key. One shot ends the round.",
	},
}

const CATEGORIES := ["Pistols", "Rifles", "Shotguns", "Snipers"]

static func stats(id: String) -> Dictionary:
	return TABLE.get(id, TABLE["p2000"])

static func by_category(category: String) -> Array:
	var out: Array = []
	for id in TABLE:
		if TABLE[id].category == category:
			out.append(id)
	return out

static func display_name(id: String) -> String:
	return str(stats(id).name)
