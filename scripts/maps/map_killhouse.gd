class_name KillhouseMap
extends RefCounted
## Indoor CQB grid: nine rooms, neon strips, warm lamps, heavy glow.

static func build(mb: MapBuilder) -> void:
	mb.map_name = "KILLHOUSE"

	# shell
	mb.box(Vector3(0, -0.35, 0), Vector3(46, 0.7, 46), "wood_dark")
	mb.box(Vector3(0, 3.85, 0), Vector3(46, 0.7, 46), "concrete_dark")
	mb.wall(Vector3(-23, 0, -23), Vector3(23, 0, -23), 4.2, 0.7, "concrete_dark")
	mb.wall(Vector3(23, 0, -23), Vector3(23, 0, 23), 4.2, 0.7, "concrete_dark")
	mb.wall(Vector3(23, 0, 23), Vector3(-23, 0, 23), 4.2, 0.7, "concrete_dark")
	mb.wall(Vector3(-23, 0, 23), Vector3(-23, 0, -23), 4.2, 0.7, "concrete_dark")

	# interior grid with doorways
	mb.wall(Vector3(-8, 0, -23), Vector3(-8, 0, 23), 3.6, 0.5, "wood", 3.4)
	mb.wall(Vector3(8, 0, -23), Vector3(8, 0, 23), 3.6, 0.5, "wood", 3.4)
	mb.wall(Vector3(-23, 0, -8), Vector3(23, 0, -8), 3.6, 0.5, "wood", 3.4)
	mb.wall(Vector3(-23, 0, 8), Vector3(23, 0, 8), 3.6, 0.5, "wood", 3.4)

	# room accents & cover
	mb.box(Vector3(-15.5, 1.05, -15.5), Vector3(7, 2.1, 7), "wood_dark")    # raised corner
	mb.ramp(Vector3(-15.5, 0, -11.2), 4.4, 5.0, 2.1, "wood_dark", 0.0)
	mb.box(Vector3(15.5, 1.05, 15.5), Vector3(7, 2.1, 7), "wood_dark")
	mb.ramp(Vector3(15.5, 0, 11.2), 4.4, 5.0, 2.1, "wood_dark", PI)
	mb.box(Vector3(-15.5, 2.25, -15.5), Vector3(7.2, 0.2, 7.2), "metal_dark", Vector3.ZERO, false)

	for p in [Vector3(-18, 0, -2), Vector3(-18, 0, 2), Vector3(-2, 0, -18),
			Vector3(2, 0, -18), Vector3(18, 0, -2), Vector3(18, 0, 2),
			Vector3(-2, 0, 18), Vector3(2, 0, 18), Vector3(-4, 0, -4),
			Vector3(4, 0, 4), Vector3(-12, 0, 12), Vector3(12, 0, -12)]:
		mb.crate(p, 1.5, "wood", randf() * PI)
	for p in [Vector3(-16, 0, 16), Vector3(16, 0, -16), Vector3(0, 0, 12),
			Vector3(0, 0, -12), Vector3(-12, 0, -16), Vector3(12, 0, 16)]:
		mb.barrel(p)

	# centre kill-box pillars
	for p in [Vector3(-4.5, 0, -4.5), Vector3(4.5, 0, -4.5), Vector3(-4.5, 0, 4.5), Vector3(4.5, 0, 4.5)]:
		mb.box(p + Vector3(0, 1.75, 0), Vector3(0.8, 3.5, 0.8), "concrete_dark")

	# neon strips along the ceiling + floor markers
	for z in [-21.6, -8, 8, 21.6]:
		mb.strip(Vector3(0, 3.35, z), Vector3(44, 0.12, 0.3), Color("#3fd6ff"), 2.4)
	for x in [-21.6, -8, 8, 21.6]:
		mb.strip(Vector3(x, 3.35, 0), Vector3(0.3, 0.12, 44), Color("#ff4d5e"), 2.2)
	mb.strip(Vector3(-15.5, 2.37, -15.5), Vector3(6.6, 0.05, 6.6), Color("#3fd6ff"), 1.6)
	mb.strip(Vector3(15.5, 2.37, 15.5), Vector3(6.6, 0.05, 6.6), Color("#ff4d5e"), 1.6)

	# lamps
	for p in [Vector3(-15, 3.2, -15), Vector3(0, 3.2, -15), Vector3(15, 3.2, -15),
			Vector3(-15, 3.2, 0), Vector3(0, 3.2, 0), Vector3(15, 3.2, 0),
			Vector3(-15, 3.2, 15), Vector3(0, 3.2, 15), Vector3(15, 3.2, 15)]:
		mb.lamp(p, Color("#ffd9b0"), 2.6, 11.0)

	mb.environment(
		Color(0.015, 0.02, 0.035), Color(0.05, 0.055, 0.08), Color(0.03, 0.03, 0.04),
		Color(0.22, 0.25, 0.33), Color(0.06, 0.075, 0.11), 0.017, 0.9, 0.02, 1.1)

	# spawns & waypoints
	for i in 6:
		mb.spawn(Vector3(-19 + (i % 3) * 2.4, 0, -19 + int(i / 3.0) * 2.4), -45.0, 0)
	for i in 6:
		mb.spawn(Vector3(19 - (i % 3) * 2.4, 0, 19 - int(i / 3.0) * 2.4), 135.0, 1)
	for p in [
		Vector3(0, 0, 0), Vector3(-15, 0, -15), Vector3(15, 0, 15),
		Vector3(-15, 0, 15), Vector3(15, 0, -15), Vector3(0, 0, -15),
		Vector3(0, 0, 15), Vector3(-15, 0, 0), Vector3(15, 0, 0),
	]:
		mb.waypoint(p)
