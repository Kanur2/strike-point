class_name WeaponView
extends Node3D
## Procedural viewmodel: geometry, sway, bob, kick, reload & deploy anims.

var holder: Node3D
var muzzle: Node3D
var flash_light: OmniLight3D
var flash_mesh: MeshInstance3D

var ads_amount := 0.0
var kick := 0.0
var kick_z := 0.0
var sway := Vector2.ZERO
var last_yaw := 0.0
var last_pitch := 0.0
var motion := 0.0
var bob_t := 0.0
var deploy_y := 0.0

const HIP_POS := Vector3(0.235, -0.215, -0.52)
const ADS_POS := Vector3(0.0, -0.128, -0.36)

func _init() -> void:
	holder = Node3D.new()
	add_child(holder)
	muzzle = Node3D.new()
	add_child(muzzle)
	flash_light = OmniLight3D.new()
	flash_light.light_color = Color(1.0, 0.72, 0.34)
	flash_light.light_energy = 5.0
	flash_light.omni_range = 4.5
	flash_light.visible = false
	add_child(flash_light)
	flash_mesh = MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(0.22, 0.22)
	var fm := StandardMaterial3D.new()
	fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	fm.albedo_color = Color(1.0, 0.82, 0.5, 0.9)
	fm.emission_enabled = true
	fm.emission = Color(1.0, 0.75, 0.4)
	fm.emission_energy_multiplier = 3.0
	fm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	q.material = fm
	flash_mesh.mesh = q
	flash_mesh.visible = false
	add_child(flash_mesh)

func build(id: String) -> void:
	for c in holder.get_children():
		c.queue_free()
	holder.position = HIP_POS + Vector3(0, -0.25, 0.1)
	deploy_y = 1.0
	var cat := str(WeaponData.stats(id).category)
	match cat:
		"Pistols": _build_pistol(id)
		"Rifles": _build_rifle(id)
		"Shotguns": _build_shotgun(id)
		"Snipers": _build_sniper(id, str(WeaponData.stats(id).name))
		_: _build_knife()
	muzzle.position = Vector3(0, 0.02, -0.72)

# ---------------------------------------------------------------- geometry

func _part(mesh: Mesh, pos: Vector3, rot := Vector3.ZERO,
		color := Color(0.10, 0.105, 0.12), metallic := 0.72, rough := 0.42) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metallic
	m.roughness = rough
	mesh.material = m
	mi.mesh = mesh
	mi.position = pos
	mi.rotation = rot
	holder.add_child(mi)
	return mi

func _box(size: Vector3, pos: Vector3, rot := Vector3.ZERO,
		color := Color(0.10, 0.105, 0.12), metallic := 0.72, rough := 0.42) -> MeshInstance3D:
	var b := BoxMesh.new()
	b.size = size
	return _part(b, pos, rot, color, metallic, rough)

func _tube(radius: float, length: float, pos: Vector3, rot := Vector3.ZERO,
		color := Color(0.09, 0.095, 0.11)) -> MeshInstance3D:
	var c := CylinderMesh.new()
	c.top_radius = radius
	c.bottom_radius = radius
	c.height = length
	return _part(c, pos, rot + Vector3(PI * 0.5, 0, 0), color, 0.85, 0.3)

func _build_pistol(id: String) -> void:
	var slide_col := Color(0.13, 0.135, 0.15) if id == "p2000" else Color(0.16, 0.14, 0.11)
	_box(Vector3(0.055, 0.075, 0.26), Vector3(0, 0.02, -0.12), Vector3.ZERO, slide_col)
	_box(Vector3(0.05, 0.06, 0.07), Vector3(0, -0.035, -0.28), Vector3.ZERO, slide_col)
	_box(Vector3(0.05, 0.155, 0.075), Vector3(0, -0.115, -0.02), Vector3(-0.28, 0, 0),
		Color(0.09, 0.09, 0.10), 0.25, 0.62)
	_tube(0.017, 0.06, Vector3(0, 0.03, -0.29))
	_box(Vector3(0.045, 0.035, 0.06), Vector3(0, 0.068, -0.03), Vector3.ZERO,
		Color(0.11, 0.11, 0.12), 0.4, 0.5)
	muzzle.position = Vector3(0, 0.03, -0.33)

func _build_rifle(id: String) -> void:
	var body_col := Color(0.10, 0.105, 0.12) if id == "m4a1" else Color(0.12, 0.10, 0.09)
	_box(Vector3(0.07, 0.10, 0.52), Vector3(0, 0, -0.18), Vector3.ZERO, body_col)
	_box(Vector3(0.055, 0.075, 0.30), Vector3(0, 0.012, -0.56), Vector3.ZERO,
		Color(0.085, 0.088, 0.095), 0.8, 0.36)
	_tube(0.016, 0.16, Vector3(0, 0.012, -0.80))
	_box(Vector3(0.055, 0.028, 0.10), Vector3(0, 0.055, -0.80), Vector3.ZERO,
		Color(0.07, 0.07, 0.08), 0.85, 0.3)
	_box(Vector3(0.06, 0.16, 0.10), Vector3(0, -0.125, -0.14), Vector3(-0.32, 0, 0),
		Color(0.09, 0.09, 0.10), 0.35, 0.55)
	_box(Vector3(0.055, 0.13, 0.085), Vector3(0, -0.10, -0.32), Vector3(-0.22, 0, 0),
		Color(0.10, 0.10, 0.11), 0.2, 0.65)
	_box(Vector3(0.06, 0.055, 0.16), Vector3(0, 0.015, 0.11), Vector3.ZERO,
		Color(0.09, 0.09, 0.10), 0.3, 0.6)
	_box(Vector3(0.05, 0.045, 0.10), Vector3(0, 0.062, -0.30), Vector3.ZERO,
		Color(0.07, 0.07, 0.08), 0.85, 0.28)
	muzzle.position = Vector3(0, 0.012, -0.90)

func _build_shotgun(_id: String) -> void:
	_box(Vector3(0.08, 0.10, 0.46), Vector3(0, 0, -0.16), Vector3.ZERO, Color(0.11, 0.10, 0.10))
	_tube(0.022, 0.52, Vector3(0, 0.028, -0.58))
	_tube(0.017, 0.46, Vector3(0, -0.012, -0.55), Vector3.ZERO, Color(0.14, 0.13, 0.12))
	_box(Vector3(0.075, 0.09, 0.16), Vector3(0, -0.012, -0.42), Vector3.ZERO,
		Color(0.30, 0.19, 0.11), 0.15, 0.7)
	_box(Vector3(0.065, 0.155, 0.115), Vector3(0, -0.115, -0.02), Vector3(-0.25, 0, 0),
		Color(0.28, 0.18, 0.10), 0.12, 0.72)
	_box(Vector3(0.07, 0.09, 0.18), Vector3(0, 0.0, 0.10), Vector3.ZERO,
		Color(0.28, 0.18, 0.10), 0.12, 0.72)
	muzzle.position = Vector3(0, 0.028, -0.86)

func _build_sniper(_id: String, _weapon_name: String) -> void:
	var long := _id == "awm"
	var body_col := Color(0.10, 0.115, 0.11) if long else Color(0.12, 0.115, 0.10)
	_box(Vector3(0.075, 0.11, 0.62), Vector3(0, 0, -0.16), Vector3.ZERO, body_col)
	_tube(0.019, 0.66 if long else 0.52, Vector3(0, 0.015, -0.72 if long else -0.65))
	_box(Vector3(0.06, 0.035, 0.13), Vector3(0, 0.062, -0.86 if long else -0.78), Vector3.ZERO,
		Color(0.07, 0.07, 0.08), 0.85, 0.3)
	# scope
	_tube(0.032, 0.30, Vector3(0, 0.105, -0.32), Vector3.ZERO, Color(0.07, 0.07, 0.085))
	_tube(0.041, 0.075, Vector3(0, 0.105, -0.50), Vector3.ZERO, Color(0.06, 0.06, 0.07))
	_box(Vector3(0.022, 0.055, 0.045), Vector3(0, 0.068, -0.36), Vector3.ZERO,
		Color(0.08, 0.08, 0.09), 0.8, 0.35)
	_box(Vector3(0.022, 0.055, 0.045), Vector3(0, 0.068, -0.20), Vector3.ZERO,
		Color(0.08, 0.08, 0.09), 0.8, 0.35)
	# stock & grip
	_box(Vector3(0.07, 0.13, 0.26), Vector3(0, -0.02, 0.20), Vector3.ZERO, body_col, 0.3, 0.6)
	_box(Vector3(0.06, 0.16, 0.10), Vector3(0, -0.125, -0.06), Vector3(-0.25, 0, 0),
		Color(0.09, 0.09, 0.10), 0.25, 0.62)
	_box(Vector3(0.055, 0.13, 0.09), Vector3(0, -0.10, -0.30), Vector3(-0.2, 0, 0),
		Color(0.09, 0.09, 0.10), 0.2, 0.65)
	muzzle.position = Vector3(0, 0.015, -1.06 if long else -0.92)

func _build_knife() -> void:
	_box(Vector3(0.028, 0.012, 0.30), Vector3(0, 0, -0.22), Vector3.ZERO,
		Color(0.72, 0.74, 0.78), 0.95, 0.16)
	_box(Vector3(0.036, 0.026, 0.14), Vector3(0, -0.012, 0.02), Vector3.ZERO,
		Color(0.10, 0.10, 0.11), 0.3, 0.6)
	_box(Vector3(0.052, 0.016, 0.032), Vector3(0, 0.006, -0.06), Vector3.ZERO,
		Color(0.14, 0.14, 0.15), 0.8, 0.3)
	muzzle.position = Vector3(0, 0, -0.36)

# ---------------------------------------------------------------- animation

func set_ads(amount: float) -> void:
	ads_amount = amount

func set_motion(speed: float, grounded: bool) -> void:
	motion = clampf(speed / 5.6, 0.0, 1.2) if grounded else 0.2

func play_fire() -> void:
	kick = minf(kick + 1.0, 2.4)
	kick_z += 0.038
	flash_light.visible = true
	flash_mesh.visible = true
	flash_mesh.position = muzzle.position - Vector3(0, 0, 0.02)
	flash_light.position = muzzle.position
	var tw := create_tween()
	tw.tween_interval(0.045)
	tw.tween_callback(func() -> void:
		flash_light.visible = false
		flash_mesh.visible = false)

func play_reload(dur: float) -> void:
	var tw := create_tween()
	tw.tween_property(holder, "rotation", Vector3(-0.85, 0.25, 0.35), dur * 0.35)
	tw.tween_property(holder, "position", HIP_POS + Vector3(0, -0.16, 0.12), dur * 0.2)
	tw.tween_property(holder, "position", HIP_POS, dur * 0.25)
	tw.parallel().tween_property(holder, "rotation", Vector3.ZERO, dur * 0.3)

func play_deploy() -> void:
	deploy_y = 1.0
	var tw := create_tween()
	tw.tween_property(self, "deploy_y", 0.0, 0.32).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func muzzle_position() -> Vector3:
	return muzzle.global_position

func _process(delta: float) -> void:
	kick = lerpf(kick, 0.0, min(1.0, delta * 9.0))
	kick_z = lerpf(kick_z, 0.0, min(1.0, delta * 11.0))

	# look sway from camera rotation delta
	var yaw_now := rotation.y
	var pitch_now := rotation.x
	sway.x = lerpf(sway.x, clampf((yaw_now - last_yaw) * 26.0, -0.055, 0.055), min(1.0, delta * 9.0))
	sway.y = lerpf(sway.y, clampf((pitch_now - last_pitch) * 26.0, -0.055, 0.055), min(1.0, delta * 9.0))
	last_yaw = yaw_now
	last_pitch = pitch_now

	bob_t += delta * (1.0 + motion * 2.4)
	var bob := sin(bob_t * 1.9) * 0.0065 * motion
	var bob_x := cos(bob_t * 0.95) * 0.006 * motion

	var target := HIP_POS.lerp(ADS_POS, ads_amount)
	holder.position = holder.position.lerp(
		target + Vector3(bob_x, bob - deploy_y * 0.28, kick_z),
		min(1.0, delta * 14.0))
	holder.rotation = Vector3(
		-kick * 0.075 - sway.y * 1.2,
		sway.x * 1.4,
		kick * 0.03 + sway.x * 0.7)
