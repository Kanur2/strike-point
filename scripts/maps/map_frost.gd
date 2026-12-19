class_name FrostlineDepotMap
extends RefCounted
## Frozen freight depot: container maze, warehouse, east catwalk.

static func build(mb: MapBuilder) -> void:
	mb.map_name = "FROSTLINE DEPOT"

	# terrain
	mb.box(Vector3(0, -0.35, 0), Vector3(74, 0.7, 74), "snow")
	mb.box(Vector3(0, 0.02, 0), Vector3(30, 0.08, 30), "asphalt")
	mb.box(Vector3(0, 0.03, 0), Vector3(3.0, 0.09, 68), "concrete_dark", Vector3.ZERO, false)
	mb.box(Vector3(0, 0.03, 0), Vector3(68, 0.09, 3.0), "concrete_dark", Vector3.ZERO, false)

	# perimeter
	mb.wall(Vector3(-37, 0, -37), Vector3(37, 0, -37), 7.0, 0.7, "concrete")
	mb.wall(Vector3(37, 0, -37), Vector3(37, 0, 37), 7.0, 0.7, "concrete")
	mb.wall(Vector3(37, 0, 37), Vector3(-37, 0, 37), 7.0, 0.7, "concrete")
	mb.wall(Vector3(-37, 0, 37), Vector3(-37, 0, -37), 7.0, 0.7, "concrete")

	# north warehouse: pillars + roof + half walls
	mb.box(Vector3(0, 9.1, -26), Vector3(44, 0.6, 16), "metal_dark")
	for x in [-20, -10, 0, 10, 20]:
		for z in [-32, -20]:
			mb.box(Vector3(x, 4.55, z), Vector3(1.0, 9.1, 1.0), "concrete_dark")
	mb.wall(Vector3(-22, 0, -34), Vector3(22, 0, -34), 5.0, 0.5, "concrete")
	mb.wall(Vector3(-22, 0, -18), Vector3(22, 0, -18), 1.4, 0.5, "concrete", 6.0)
	mb.strip(Vector3(0, 8.75, -26), Vector3(38, 0.12, 0.5), Color("#cfe6ff"), 1.6)

	# container maze (centre / east)
	var red := Color("#a2423a")
	var blue := Color("#3b6ea5")
	var green := Color("#4c7a52")
	var orange := Color("#b07a34")
	mb.container(Vector3(-13, 0, -8), 0.0, blue)
	mb.container(Vector3(-13, 2.62, -8), 0.0, red)
	mb.container(Vector3(-6, 0, -12), PI * 0.5, green)
	mb.container(Vector3(4, 0, -6), 0.0, orange)
	mb.container(Vector3(4, 2.62, -6), 0.0, blue)
	mb.container(Vector3(11, 0, -2), PI * 0.5, red)
	mb.container(Vector3(-2, 0, 2), PI * 0.5, green)
	mb.container(Vector3(8, 0, 8), 0.0, orange)
	mb.container(Vector3(8, 2.62, 8), 0.0, red)
	mb.container(Vector3(-12, 0, 8), 0.0, blue)
	mb.container(Vector3(16, 0, 14), PI * 0.5, green)

	# east catwalk + ramp + rails
	mb.box(Vector3(26, 3.55, 4), Vector3(8, 0.4, 28), "metal")
	for z in [-9, -3, 3, 9, 15]:
		mb.box(Vector3(22.4, 4.35, z), Vector3(0.16, 1.2, 0.16), "metal_dark", Vector3.ZERO, false)
		mb.box(Vector3(29.6, 4.35, z), Vector3(0.16, 1.2, 0.16), "metal_dark", Vector3.ZERO, false)
	mb.box(Vector3(22.4, 4.85, 4), Vector3(0.14, 0.14, 27), "metal_dark", Vector3.ZERO, false)
	mb.box(Vector3(29.6, 4.85, 4), Vector3(0.14, 0.14, 27), "metal_dark", Vector3.ZERO, false)
	mb.ramp(Vector3(26, 0, -12.5), 7.0, 6.0, 3.6, "metal", 0.0)
	mb.box(Vector3(26, 3.75, 18), Vector3(8, 3.6, 1.2), "concrete_dark")

	# loading dock (south-west) with trucks
	mb.box(Vector3(-22, 0.5, 22), Vector3(18, 1.0, 16), "concrete")
	mb.box(Vector3(-27, 1.9, 19), Vector3(8, 1.8, 3.0), "mark_white")     # trailer
	mb.box(Vector3(-27, 1.9, 24), Vector3(8, 1.8, 3.0), "mark_blue")
	mb.box(Vector3(-16, 1.6, 25), Vector3(4.6, 1.6, 2.6), "mark_white")   # cab
	mb.crate(Vector3(-18, 1.0, 18), 1.6)
	mb.crate(Vector3(-16.3, 1.0, 18), 1.2, "wood", 0.3)
	mb.crate(Vector3(-17.15, 2.6, 18), 1.2, "wood_dark", 0.2)
	mb.barrel(Vector3(-25, 1.0, 27))
	mb.barrel(Vector3(-23.7, 1.0, 27.6))

	# site B platform (north-east of maze)
	mb.box(Vector3(17, 0.7, 17), Vector3(14, 1.4, 14), "concrete")
	mb.wall(Vector3(10, 1.4, 24), Vector3(24, 1.4, 24), 2.0, 0.5, "concrete_dark", 3.2)
	mb.crate(Vector3(13, 1.4, 14), 1.6)
	mb.crate(Vector3(14.7, 1.4, 14), 1.2, "wood", 0.3)
	mb.crate(Vector3(21, 1.4, 20), 1.8, "wood_dark", 0.5)
	mb.strip(Vector3(17, 1.42, 17), Vector3(3.2, 0.06, 3.2), Color("#c4463c"), 1.4)

	# site A cluster (north-west of maze)
	mb.strip(Vector3(-17, 1.02, 22), Vector3(3.2, 0.06, 3.2), Color("#c4463c"), 1.4)

	# lamps
	for p in [Vector3(-14, 7.4, -26), Vector3(0, 7.4, -26), Vector3(14, 7.4, -26),
			Vector3(-24, 6.0, 8), Vector3(24, 6.0, -6), Vector3(6, 5.4, 12)]:
		mb.lamp(p, Color("#cfe4ff"), 3.4, 16.0)

	mb.sun(Vector3(-38, 24, 0), Color("#dceaff"), 1.15)
	mb.environment(
		Color(0.30, 0.42, 0.62), Color(0.74, 0.80, 0.88), Color(0.42, 0.47, 0.55),
		Color(0.52, 0.58, 0.68), Color(0.80, 0.85, 0.93), 0.011, 0.55, 0.009, 1.05)

	# spawns & waypoints
	for i in 6:
		mb.spawn(Vector3(-27 + i * 3.0, 1.0, 30), 0.0, 0)
	for i in 6:
		mb.spawn(Vector3(24 - i * 3.0, 0, -30), 180.0, 1)
	for p in [
		Vector3(0, 0, 0), Vector3(-13, 0, -8), Vector3(4, 0, -6), Vector3(8, 0, 8),
		Vector3(26, 3.75, 4), Vector3(17, 1.4, 17), Vector3(-22, 1.0, 22),
		Vector3(-20, 0, -26), Vector3(12, 0, 2), Vector3(-6, 0, 14),
	]:
		mb.waypoint(p)
