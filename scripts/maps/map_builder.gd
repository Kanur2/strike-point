class_name MapBuilder
extends RefCounted
## Geometry toolkit every map is built with. Everything is code-generated:
## meshes, collision, procedural textures, lighting and environment.

var world: Node3D
var body: StaticBody3D
var mats := {}
var spawns_a: Array[Transform3D] = []
var spawns_b: Array[Transform3D] = []
var waypoints: Array[Vector3] = []
var map_name := "MAP"

func _init(parent: Node3D) -> void:
	world = Node3D.new()
	world.name = "World"
	parent.add_child(world)
	body = StaticBody3D.new()
	body.name = "WorldGeometry"
	body.collision_layer = 1
	body.collision_mask = 0
	world.add_child(body)

# ---------------------------------------------------------------- geometry

func box(pos: Vector3, size: Vector3, mat_key: String, rot := Vector3.ZERO,
		coll_ide := true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = mat(mat_key)
	mi.mesh = mesh
	mi.position = pos
	mi.rotation = rot
	world.add_child(mi)
	if coll_ide:
		var cs := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		cs.shape = shape
		cs.position = pos
		cs.rotation = rot
		body.add_child(cs)
	return mi

func wall(a: Vector3, b: Vector3, height := 3.6, thick := 0.45,
		mat_key := "concrete", gap := 0.0, coll_ide := true) -> void:
	var m_id := (a + b) * 0.5
	var dir := b - a
	var length := dir.length()
	if length < 0.05:
		return
	var yaw := atan2(dir.x, dir.z)
	var seg_len := length
	if gap <= 0.01:
		box(Vector3(m_id.x, height * 0.5, m_id.z), Vector3(thick, height, seg_len),
			mat_key, Vector3(0, yaw, 0), coll_ide)
		return
	var unit := dir.normalized()
	var seg := (length - gap) * 0.5
	var c :Vector3
	for sgn in [-1.0, 1.0]:
		c = m_id + unit * sgn * (gap * 0.5 + seg * 0.5)
		box(Vector3(c.x, height * 0.5, c.z), Vector3(thick, height, seg),
			mat_key, Vector3(0, yaw, 0), coll_ide)

func ramp(pos: Vector3, length: float, w_idth: float, rise: float,
		mat_key := "concrete", yaw := 0.0) -> void:
	var angle := atan2(rise, length)
	var hyp := sqrt(length * length + rise * rise)
	box(pos + Vector3(0, rise * 0.5, 0), Vector3(w_idth, 0.4, hyp),
		mat_key, Vector3(-angle, yaw, 0))

func cylinder(pos: Vector3, radius: float, height: float, mat_key: String,
		coll_ide := true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.material = mat(mat_key)
	mi.mesh = mesh
	mi.position = pos
	world.add_child(mi)
	if coll_ide:
		var cs := CollisionShape3D.new()
		var shape := CylinderShape3D.new()
		shape.radius = radius
		shape.height = height
		cs.shape = shape
		cs.position = pos
		body.add_child(cs)
	return mi

func crate(pos: Vector3, s := 1.4, mat_key := "wood", rot := 0.0) -> void:
	box(pos + Vector3(0, s * 0.5, 0), Vector3(s, s, s), mat_key, Vector3(0, rot, 0))
	box(pos + Vector3(0, s + 0.015, 0), Vector3(s * 0.92, 0.03, s * 0.92),
		"wood_dark", Vector3(0, rot, 0), false)

func barrel(pos: Vector3, mat_key := "metal_red") -> void:
	cylinder(pos + Vector3(0, 0.55, 0), 0.45, 1.1, mat_key)
	cylinder(pos + Vector3(0, 1.12, 0), 0.47, 0.08, "metal_dark", false)

func container(pos: Vector3, yaw: float, color: Color) -> void:
	var key := "cont_" + color.to_html()
	if not mats.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_color = color
		m.metallic = 0.55
		m.roughness = 0.52
		mats[key] = m
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(2.44, 2.62, 6.06)
	mesh.material = mats[key]
	mi.mesh = mesh
	mi.position = pos + Vector3(0, 1.31, 0)
	mi.rotation = Vector3(0, yaw, 0)
	world.add_child(mi)
	var cs := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.44, 2.62, 6.06)
	cs.shape = shape
	cs.position = mi.position
	cs.rotation = mi.rotation
	body.add_child(cs)
	box(mi.position + Vector3(0, 1.34, 0), Vector3(2.5, 0.12, 6.12),
		"metal_dark", mi.rotation, false)

func strip(pos: Vector3, size: Vector3, color: Color, energy := 2.2) -> void:
	var key := "strip_" + color.to_html() + str(energy)
	if not mats.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_color = color
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = energy
		m.roughness = 1.0
		mats[key] = m
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = mats[key]
	mi.mesh = mesh
	mi.position = pos
	world.add_child(mi)

# ---------------------------------------------------------------- lighting

func lamp(pos: Vector3, color: Color, energy := 3.2, radius := 13.0) -> void:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = color
	l.light_energy = energy
	l.omni_range = radius
	l.shadow_enabled = true
	world.add_child(l)

func sun(rotation_degrees: Vector3, color: Color, energy := 1.3) -> DirectionalLight3D:
	var l := DirectionalLight3D.new()
	l.rotation_degrees = rotation_degrees
	l.light_color = color
	l.light_energy = energy
	l.shadow_enabled = true
	l.directional_shadow_max_distance = 120.0
	world.add_child(l)
	return l

func environment(sky_top: Color, sky_horizon: Color, ground: Color, ambient: Color,
		fog_color: Color, fog_density: float, __glow = 0.45,
		volumetric = 0.0, exposure = 1.0) -> void:
	var env = Environment.new()
	var sky = Sky.new()
	var sky_mat = ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = sky_top
	sky_mat.sky_horizon_color = sky_horizon
	sky_mat.ground_bottom_color = ground
	sky_mat.ground_horizon_color = sky_horizon
	sky_mat.sun_angle_max = 18.0
	sky.sky_material = sky_mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = ambient
	env.ambient_light_energy = 1.0
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = exposure
	env.glow_enabled = true
	env.glow_intensity = 0.75
	env.glow_bloom = 0.06
	env.glow_hdr_threshold = 0.85
	env.ssao_enabled = true
	env.ssao_radius = 1.4
	env.ssao_intensity = 2.1
	env.fog_enabled = true
	env.fog_light_color = fog_color
	env.fog_density = fog_density
	if volumetric > 0.0:
		env.volumetric_fog_enabled = true
		env.volumetric_fog_density = volumetric
		env.volumetric_fog_albedo = fog_color
	env.adjustment_enabled = true
	env.adjustment_brightness = GameState.brightness
	env.adjustment_contrast = 1.05
	env.adjustment_saturation = 1.08
	var we := WorldEnvironment.new()
	we.environment = env
	world.add_child(we)

# ---------------------------------------------------------------- markers

func spawn(pos: Vector3, yaw_deg: float, team: int) -> void:
	var t := Transform3D(Basis.from_euler(Vector3(0, deg_to_rad(yaw_deg), 0)), pos)
	if team == 0:
		spawns_a.append(t)
	else:
		spawns_b.append(t)

func waypoint(pos: Vector3) -> void:
	waypoints.append(pos)

# ---------------------------------------------------------------- materials

func mat(key: String) -> StandardMaterial3D:
	if mats.has(key):
		return mats[key]
	var m := StandardMaterial3D.new()
	match key:
		"sand":
			m.albedo_texture = noise_tex(Color("#c9ad7c"), Color("#a98d5e"), 26.0, 128, 3)
			m.roughness = 1.0
			m.uv1_scale = Vector3(14, 14, 14)
		"sand_dark":
			m.albedo_texture = noise_tex(Color("#a5865a"), Color("#836a45"), 20.0, 128, 9)
			m.roughness = 1.0
			m.uv1_scale = Vector3(8, 8, 8)
		"plaster":
			m.albedo_texture = noise_tex(Color("#d8c49a"), Color("#bfa477"), 32.0, 128, 5)
			m.roughness = 0.95
			m.uv1_scale = Vector3(6, 6, 6)
		"plaster_dark":
			m.albedo_color = Color("#8d7448")
			m.roughness = 0.95
		"stone_dark":
			m.albedo_texture = noise_tex(Color("#6d6455"), Color("#4c453a"), 16.0, 128, 11)
			m.roughness = 1.0
			m.uv1_scale = Vector3(10, 10, 10)
		"concrete":
			m.albedo_texture = noise_tex(Color("#8f9299"), Color("#6c7076"), 30.0, 128, 7)
			m.roughness = 0.92
			m.uv1_scale = Vector3(7, 7, 7)
		"concrete_dark":
			m.albedo_color = Color("#54585f")
			m.roughness = 0.9
		"metal":
			m.albedo_color = Color("#6a7078")
			m.metallic = 0.85
			m.roughness = 0.38
		"metal_dark":
			m.albedo_color = Color("#3a3e45")
			m.metallic = 0.75
			m.roughness = 0.45
		"metal_red":
			m.albedo_color = Color("#8c3b31")
			m.metallic = 0.6
			m.roughness = 0.5
		"wood":
			m.albedo_texture = noise_tex(Color("#8a6238"), Color("#6b4a28"), 12.0, 128, 13)
			m.roughness = 0.85
			m.uv1_scale = Vector3(3, 3, 3)
		"wood_dark":
			m.albedo_texture = noise_tex(Color("#5b3f24"), Color("#3f2c18"), 10.0, 128, 17)
			m.roughness = 0.88
			m.uv1_scale = Vector3(4, 4, 4)
		"snow":
			m.albedo_texture = noise_tex(Color("#e9eef6"), Color("#c3cfe0"), 34.0, 128, 19)
			m.roughness = 0.85
			m.uv1_scale = Vector3(16, 16, 16)
		"asphalt":
			m.albedo_texture = noise_tex(Color("#3d4147"), Color("#2b2e33"), 24.0, 128, 23)
			m.roughness = 1.0
			m.uv1_scale = Vector3(12, 12, 12)
		"neon_cyan":
			m.albedo_color = Color("#1d2b33")
			m.emission_enabled = true
			m.emission = Color("#3fd6ff")
			m.emission_energy_multiplier = 2.6
		"neon_red":
			m.albedo_color = Color("#33171d")
			m.emission_enabled = true
			m.emission = Color("#ff4d5e")
			m.emission_energy_multiplier = 2.6
		"mark_white":
			m.albedo_color = Color("#d9d3c3")
			m.roughness = 0.9
		"mark_red":
			m.albedo_color = Color("#b0433a")
			m.roughness = 0.9
		"mark_blue":
			m.albedo_color = Color("#3f6f9c")
			m.roughness = 0.9
		_:
			m.albedo_color = Color("#7c7c7c")
			m.roughness = 0.9
	mats[key] = m
	return m

static func noise_tex(c1: Color, c2: Color, frequency := 28.0,
		size = 128, noise_seed = 7) -> ImageTexture:
	var noise = FastNoiseLite.new()
	noise_seed = noise_seed
	noise.frequency = 1.0 / frequency
	noise.fractal_octaves = 4
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	for y in size:
		for x in size:
			var n := noise.get_noise_2d(x, y) * 0.5 + 0.5
			img.set_pixel(x, y, c1.lerp(c2, clampf(n, 0.0, 1.0)))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)
