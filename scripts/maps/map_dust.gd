class_name DustBazaarMap
extends RefCounted
## Desert bazaar: central plaza, market hall, warehouse, two elevated mid platforms.

static func build(mb: MapBuilder) -> void:
	mb.map_name = "DUST BAZAAR"

	# terrain
	mb.box(Vector3(0, -0.35, 0), Vector3(74, 0.7, 74), "sand")
	mb.box(Vector3(0, 0.02, 0), Vector3(24, 0.08, 24), "plaster")
	mb.box(Vector3(0, 0.03, 0), Vector3(3.2, 0.09, 26), "stone_dark")
	mb.box(Vector3(0, 0.03, 0), Vector3(26, 0.09, 3.2), "stone_dark")

	# perimeter
	mb.wall(Vector3(-37, 0, -37), Vector3(37, 0, -37), 8.0, 0.8, "plaster")
	mb.wall(Vector3(37, 0, -37), Vector3(37, 0, 37), 8.0, 0.8, "plaster")
	mb.wall(Vector3(37, 0, 37), Vector3(-37, 0, 37), 8.0, 0.8, "plaster")
	mb.wall(Vector3(-37, 0, 37), Vector3(-37, 0, -37), 8.0, 0.8, "plaster")

	# market hall (west)
	mb.wall(Vector3(-28, 0, 4), Vector3(-12, 0, 4), 4.2, 0.5, "plaster", 3.2)
	mb.wall(Vector3(-28, 0, -12), Vector3(-12, 0, -12), 4.2, 0.5, "plaster", 3.2)
	mb.wall(Vector3(-28, 0, -12), Vector3(-28, 0, 4), 4.2, 0.5, "plaster")
	mb.wall(Vector3(-12, 0, -12), Vector3(-12, 0, 4), 4.2, 0.5, "plaster", 3.0)
	mb.box(Vector3(-20, 4.4, -4), Vector3(17.2, 0.5, 17.2), "wood_dark")
	mb.box(Vector3(-20, 4.85, -4), Vector3(18.0, 0.4, 18.0), "plaster_dark")
	mb.crate(Vector3(-25, 0, -8), 1.6)
	mb.crate(Vector3(-23.3, 0, -8), 1.2, "wood", 0.35)
	mb.crate(Vector3(-24.15, 1.6, -8), 1.2, "wood_dark", 0.15)
	mb.crate(Vector3(-15, 0, 1), 1.8)
	mb.barrel(Vector3(-26, 0, 1.5))
	mb.barrel(Vector3(-24.8, 0, 2.1))

	# warehouse (east)
	mb.wall(Vector3(12, 0, -10), Vector3(28, 0, -10), 5.2, 0.5, "concrete", 3.4)
	mb.wall(Vector3(28, 0, -10), Vector3(28, 0, 10), 5.2, 0.5, "concrete", 3.4)
	mb.wall(Vector3(28, 0, 10), Vector3(12, 0, 10), 5.2, 0.5, "concrete", 3.4)
	mb.wall(Vector3(12, 0, 10), Vector3(12, 0, -10), 5.2, 0.5, "concrete", 3.4)
	mb.box(Vector3(20, 5.5, 0), Vector3(17.4, 0.5, 21.4), "metal_dark")
	for corner in [Vector3(13, 0, -9), Vector3(27, 0, -9), Vector3(13, 0, 9), Vector3(27, 0, 9)]:
		mb.box(corner + Vector3(0, 2.6, 0), Vector3(0.9, 5.2, 0.9), "concrete_dark")
	mb.crate(Vector3(16, 0, -5), 1.6)
	mb.crate(Vector3(17.7, 0, -5), 1.2, "wood", 0.4)
	mb.crate(Vector3(16.85, 1.6, -5), 1.2, "wood_dark", 0.2)
	mb.crate(Vector3(25, 0, -6), 1.7, "wood_dark", 0.25)
	mb.barrel(Vector3(24, 0, 6))
	mb.barrel(Vector3(25.3, 0, 6.7))
	mb.barrel(Vector3(24.5, 0, 7.8))

	# elevated mid platforms + ramps
	mb.box(Vector3(-10, 1.1, -6), Vector3(8, 2.2, 8), "sand_dark")
	mb.ramp(Vector3(-10, 0, 1.4), 6.4, 6.0, 2.2, "sand_dark", PI)
	mb.box(Vector3(10, 1.1, 6), Vector3(8, 2.2, 8), "sand_dark")
	mb.ramp(Vector3(10, 0, -1.4), 6.4, 6.0, 2.2, "sand_dark", 0.0)
	mb.strip(Vector3(-10, 2.23, -6), Vector3(7.6, 0.05, 0.22), Color("#f0e2b8"), 1.2)
	mb.strip(Vector3(10, 2.23, 6), Vector3(7.6, 0.05, 0.22), Color("#f0e2b8"), 1.2)

	# central fountain
	mb.cylinder(Vector3(0, 0.5, 0), 3.2, 1.0, "stone_dark")
	mb.cylinder(Vector3(0, 1.5, 0), 1.2, 2.2, "plaster")
	for p in [Vector3(6, 0, 6), Vector3(-6, 0, 6), Vector3(6, 0, -6), Vector3(-6, 0, -6)]:
		mb.cylinder(p + Vector3(0, 2.1, 0), 0.55, 4.2, "plaster_dark")

	# site A (north-east)
	mb.box(Vector3(19, 0.55, -19), Vector3(13, 1.1, 13), "sand_dark")
	mb.wall(Vector3(13, 1.1, -25), Vector3(25, 1.1, -25), 2.2, 0.5, "sand_dark")
	mb.wall(Vector3(25, 1.1, -25), Vector3(25, 1.1, -13), 2.2, 0.5, "sand_dark", 3.0)
	mb.crate(Vector3(16, 1.1, -17), 1.6)
	mb.crate(Vector3(17.7, 1.1, -17), 1.2, "wood", 0.3)
	mb.crate(Vector3(22, 1.1, -22), 1.8, "wood_dark", 0.5)
	mb.barrel(Vector3(24, 1.1, -16))
	mb.strip(Vector3(19, 1.12, -19), Vector3(3.4, 0.06, 3.4), Color("#c4463c"), 1.4)

	# site B (south-west)
	mb.wall(Vector3(-25, 0, 13), Vector3(-13, 0, 13), 3.0, 0.5, "plaster", 3.0)
	mb.wall(Vector3(-25, 0, 13), Vector3(-25, 0, 25), 3.0, 0.5, "plaster")
	mb.wall(Vector3(-13, 0, 13), Vector3(-13, 0, 25), 3.0, 0.5, "plaster", 3.0)
	mb.box(Vector3(-19, 3.2, 19), Vector3(13, 0.4, 13), "wood_dark")
	mb.crate(Vector3(-22, 0, 17), 1.7)
	mb.crate(Vector3(-20.2, 0, 17), 1.2, "wood", 0.35)
	mb.crate(Vector3(-21.1, 1.7, 17), 1.2, "wood_dark", 0.15)
	mb.crate(Vector3(-16, 0, 22), 1.5, "wood_dark", 0.6)
	mb.barrel(Vector3(-15, 0, 16))
	mb.strip(Vector3(-19, 0.08, 19), Vector3(3.4, 0.06, 3.4), Color("#c4463c"), 1.4)

	# sightline breakers
	mb.wall(Vector3(-2, 0, -26), Vector3(-2, 0, -14), 3.4, 0.5, "plaster", 3.2)
	mb.wall(Vector3(2, 0, 14), Vector3(2, 0, 26), 3.4, 0.5, "plaster", 3.2)
	mb.wall(Vector3(-26, 0, -2), Vector3(-14, 0, -2), 3.4, 0.5, "plaster", 3.2)
	mb.wall(Vector3(14, 0, 2), Vector3(26, 0, 2), 3.4, 0.5, "plaster", 3.2)
	for p in [Vector3(-30, 0, -18), Vector3(30, 0, 18), Vector3(-14, 0, 30), Vector3(14, 0, -30)]:
		mb.crate(p, 1.6, "wood_dark", randf() * PI)
		mb.crate(p + Vector3(1.8, 0, 0.6), 1.2, "wood", randf() * PI)

	# lighting & air
	mb.sun(Vector3(-52, -28, 0), Color("#ffd9a8"), 1.35)
	mb.environment(
		Color(0.20, 0.42, 0.70), Color(0.88, 0.79, 0.62), Color(0.52, 0.43, 0.29),
		Color(0.60, 0.55, 0.46), Color(0.82, 0.73, 0.58), 0.0045, 0.38, 0.0, 1.02)

	# spawns & bot waypoints
	for i in 6:
		mb.spawn(Vector3(-27 + i * 3.0, 0, 28), 0.0, 0)
	for i in 6:
		mb.spawn(Vector3(27 - i * 3.0, 0, -28), 180.0, 1)
	for p in [
		Vector3(0, 0, 0), Vector3(-10, 2.2, -6), Vector3(10, 2.2, 6),
		Vector3(-20, 0, -4), Vector3(20, 0, 0), Vector3(19, 1.1, -19),
		Vector3(-19, 0, 19), Vector3(-15, 0, 22), Vector3(16, 0, -6),
		Vector3(-6, 0, 8), Vector3(6, 0, -8), Vector3(24, 0, 4),
	]:
		mb.waypoint(p)
