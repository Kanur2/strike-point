class_name FX
extends RefCounted
## Impact decals, tracers, muzzle flashes, blood puffs — all code-built.

static var hole_tex: ImageTexture

static func spread(dir: Vector3, deg: float) -> Vector3:
	if deg <= 0.001:
		return dir
	var a := randf() * TAU
	var r := sqrt(randf()) * deg_to_rad(deg)
	var up := Vector3.UP if absf(dir.dot(Vector3.UP)) < 0.99 else Vector3.RIGHT
	var right := dir.cross(up).normalized()
	up = right.cross(dir).normalized()
	return (dir + (right * cos(a) + up * sin(a)) * tan(r)).normalized()

static func tracer(parent: Node, from: Vector3, to: Vector3,
		color := Color(1.0, 0.85, 0.55)) -> void:
	var dist := from.distance_to(to)
	if dist < 0.25:
		return
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.02, 0.02, dist)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = color
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = 2.2
	mesh.material = mat
	mi.mesh = mesh
	parent.add_child(mi)
	var mid := (from + to) * 0.5
	var fwd := (to - from).normalized()
	var up := Vector3.UP if absf(fwd.dot(Vector3.UP)) < 0.95 else Vector3.RIGHT
	mi.look_at_from_position(mid, to, up)
	var tw := mi.create_tween()
	tw.tween_property(mat, "albedo_color", Color(color.r, color.g, color.b, 0.0), 0.075)
	tw.tween_callback(mi.queue_free)

static func impact(parent: Node, pos: Vector3, normal: Vector3) -> void:
	var p := GPUParticles3D.new()
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = 14
	p.lifetime = 0.5
	var pm := ParticleProcessMaterial.new()
	pm.direction = normal
	pm.spread = 58.0
	pm.initial_velocity_min = 1.5
	pm.initial_velocity_max = 3.6
	pm.gravity = Vector3(0, -10.5, 0)
	pm.scale_min = 0.035
	pm.scale_max = 0.11
	p.process_material = pm
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.05, 0.05, 0.05)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.72, 0.68, 0.6)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.material = mat
	p.draw_pass_1 = mesh
	parent.add_child(p)
	p.global_position = pos + normal * 0.03
	p.emitting = true
	p.finished.connect(p.queue_free)
	bullet_hole(parent, pos, normal)

static func blood(parent: Node, pos: Vector3, normal: Vector3) -> void:
	var p := GPUParticles3D.new()
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = 18
	p.lifetime = 0.45
	var pm := ParticleProcessMaterial.new()
	pm.direction = normal
	pm.spread = 62.0
	pm.initial_velocity_min = 1.2
	pm.initial_velocity_max = 3.0
	pm.gravity = Vector3(0, -11, 0)
	pm.scale_min = 0.05
	pm.scale_max = 0.14
	p.process_material = pm
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.055, 0.055, 0.055)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.55, 0.06, 0.05)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.material = mat
	p.draw_pass_1 = mesh
	parent.add_child(p)
	p.global_position = pos + normal * 0.04
	p.emitting = true
	p.finished.connect(p.queue_free)

static func muzzle(parent: Node, pos: Vector3, dir: Vector3) -> void:
	var light := OmniLight3D.new()
	light.light_color = Color(1.0, 0.72, 0.35)
	light.light_energy = 5.5
	light.omni_range = 5.0
	parent.add_child(light)
	light.global_position = pos + dir * 0.22
	parent.get_tree().create_timer(0.055).timeout.connect(light.queue_free)

static func bullet_hole(parent: Node, pos: Vector3, normal: Vector3) -> void:
	var d := Decal.new()
	d.size = Vector3(0.24, 0.55, 0.24)
	d.texture_albedo = _hole_texture()
	d.albedo_mix = 1.0
	d.upper_fade = 0.25
	d.lower_fade = 0.25
	parent.add_child(d)
	var y := normal
	var x := y.cross(Vector3.FORWARD)
	if x.length_squared() < 0.01:
		x = y.cross(Vector3.RIGHT)
	x = x.normalized()
	var z := x.cross(y).normalized()
	d.transform = Transform3D(Basis(x, y, z), pos + normal * 0.035)

static func _hole_texture() -> ImageTexture:
	if hole_tex != null:
		return hole_tex
	var size := 64
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	for yy in size:
		for xx in size:
			var d := Vector2(xx - size * 0.5, yy - size * 0.5).length() / (size * 0.5)
			var a := clampf(1.0 - d * 1.15, 0.0, 1.0)
			a = a * a
			img.set_pixel(xx, yy, Color(0.05, 0.05, 0.055, a * 0.9))
	img.generate_mipmaps()
	hole_tex = ImageTexture.create_from_image(img)
	return hole_tex
