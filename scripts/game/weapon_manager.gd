class_name WeaponManager
extends Node3D
## Slots, ammo, fire rate, spread, recoil kicks, reload, ADS/scope.

signal ammo_changed(id: String, mag: int, reserve: int)
signal weapon_changed(id: String)
signal hit_landed(headshot: bool)

var owner_player               # Player (untyped)
var camera: Camera3D
var view: WeaponView
var host: Node                 # node to parent FX/audio to

var slots := {1: "", 2: "p2000", 3: "knife"}
var current_slot := 2
var ammo := {}
var cooldown := 0.0
var reloading := false
var reload_left := 0.0
var ads := 0.0
var spread_px := 6.0
var base_fov := 90.0
var scoped_sound_done := false

func setup(p_owner, p_camera: Camera3D, p_host: Node) -> void:
	owner_player = p_owner
	camera = p_camera
	host = p_host if p_host != null else p_owner
	base_fov = GameState.fov
	view = WeaponView.new()
	camera.add_child(view)
	_give("p2000")
	_give("knife")
	equip(2)
	GameState.settings_changed.connect(_on_settings)

func _on_settings() -> void:
	base_fov = GameState.fov

# ---------------------------------------------------------------- inventory

func give(id: String) -> void:
	var w := WeaponData.stats(id)
	match w.category:
		"Melee": slots[3] = id
		"Pistols": slots[2] = id
		_: slots[1] = id
	_give(id)
	equip(_slot_of(id))

func _slot_of(id: String) -> int:
	var w := WeaponData.stats(id)
	match w.category:
		"Melee": return 3
		"Pistols": return 2
	return 1

func _give(id: String) -> void:
	var w := WeaponData.stats(id)
	if not ammo.has(id):
		ammo[id] = Vector2i(int(w.mag), int(w.reserve))

func refill() -> void:
	for id in ammo:
		var w := WeaponData.stats(id)
		ammo[id] = Vector2i(int(w.mag), int(w.reserve))
	reloading = false
	reload_left = 0.0
	_emit_ammo()

func equip(slot: int) -> void:
	var id: String = slots.get(slot, "")
	if id == "":
		return
	current_slot = slot
	reloading = false
	reload_left = 0.0
	ads = 0.0
	view.build(id)
	view.play_deploy()
	weapon_changed.emit(id)
	_emit_ammo()

func cycle(dir: int) -> void:
	var order := [1, 2, 3]
	var idx := order.find(current_slot)
	for i in 3:
		idx = wrapi(idx + dir, 0, 3)
		if slots.get(order[idx], "") != "":
			equip(order[idx])
			return

func holster() -> void:
	view.visible = false

func unholster() -> void:
	view.visible = true

# ---------------------------------------------------------------- accessors

func current_id() -> String:
	return str(slots.get(current_slot, "knife"))

func current() -> Dictionary:
	return WeaponData.stats(current_id())

func speed_mult() -> float:
	var w := current()
	return lerpf(1.0, float(w.speed), 0.75 + ads * 0.25)

func is_scoped() -> bool:
	return ads > 0.55 and float(current().zoom_fov) > 0.0

func get_spread_px() -> float:
	return spread_px

func _spread_deg() -> float:
	var w := current()
	var s := float(w.spread_ads if ads > 0.5 else w.spread)
	if owner_player != null:
		var flat := Vector2(owner_player.velocity.x, owner_player.velocity.z).length()
		s += flat * float(w.move_spread)
		if not owner_player.is_on_floor():
			s *= 2.1
		elif owner_player.crouching:
			s *= 0.62
	return s * lerpf(1.0, 0.55, ads)

# ---------------------------------------------------------------- process

func _process(delta: float) -> void:
	if owner_player == null or not owner_player.alive:
		return
	if owner_player.game != null and owner_player.game.is_paused:
		return

	cooldown = maxf(cooldown - delta, 0.0)
	if reloading:
		reload_left -= delta
		if reload_left <= 0.0:
			_finish_reload()

	var want_ads: bool = Input.is_action_pressed("aim") and not reloading
	ads = move_toward(ads, 1.0 if want_ads else 0.0, delta * 6.5)
	_update_fov(delta)
	view.set_ads(ads)

	var w := current()
	if w.category == "Melee":
		if Input.is_action_just_pressed("fire"):
			_melee()
	else:
		if w.auto:
			if Input.is_action_pressed("fire"):
				_fire()
		elif Input.is_action_just_pressed("fire"):
			_fire()

	if Input.is_action_just_pressed("reload"):
		start_reload()
	if Input.is_action_just_pressed("weapon_1"):
		equip(1)
	if Input.is_action_just_pressed("weapon_2"):
		equip(2)
	if Input.is_action_just_pressed("weapon_3"):
		equip(3)
	if Input.is_action_just_pressed("weapon_next"):
		cycle(1)
	if Input.is_action_just_pressed("weapon_prev"):
		cycle(-1)

	spread_px = lerpf(spread_px, _spread_deg() * 13.0 + 3.5, min(1.0, delta * 12.0))

func _update_fov(delta: float) -> void:
	var w := current()
	var zoom: float = w.zoom_fov
	var target := base_fov
	if zoom > 0.0:
		target = lerpf(base_fov, zoom, ads)
	else:
		target = lerpf(base_fov, base_fov * 0.86, ads)
	camera.fov = lerpf(camera.fov, target, min(1.0, delta * 11.0))

# ---------------------------------------------------------------- firing

func _fire() -> void:
	if cooldown > 0.0 or reloading:
		return
	var w := current()
	var id := current_id()
	var am: Vector2i = ammo.get(id, Vector2i(0, 0))
	if am.x <= 0:
		cooldown = 0.35
		AudioBank.play_ui(AudioBank.dry_fire)
		start_reload()
		return
	ammo[id] = Vector2i(am.x - 1, am.y)
	cooldown = 60.0 / float(w.rpm)

	owner_player.add_recoil(
		deg_to_rad(float(w.recoil_v) * randf_range(0.85, 1.15)),
		deg_to_rad(float(w.recoil_h) * randf_range(-1.0, 1.0)))

	view.play_fire()
	AudioBank.play_3d(AudioBank.get(w.sound), camera.global_position, 1.5, 1.0, host)
	FX.muzzle(host, view.muzzle_position(), -camera.global_transform.basis.z)

	var origin := camera.global_position
	var dir := -camera.global_transform.basis.z
	for i in int(w.pellets):
		var hit_dir := FX.spread(dir, _spread_deg() * (1.0 if int(w.pellets) == 1 else 1.7))
		var to := origin + hit_dir * float(w.range) * 2.0
		var q := PhysicsRayQueryParameters3D.create(origin, to, 5)   # world | bots
		var hit := camera.get_world_3d().direct_space_state.intersect_ray(q)
		if hit.is_empty():
			FX.tracer(host, origin + hit_dir * 1.3, to)
		else:
			var dist := origin.distance_to(hit.position)
			FX.tracer(host, origin + hit_dir * 1.3, hit.position)
			FX.impact(host, hit.position, hit.normal)
			var col = hit.collider
			if col != null and col.has_method("take_damage"):
				var falloff := lerpf(1.0, float(w.falloff), clampf(dist / float(w.range), 0.0, 1.0))
				var headshot: bool = hit.position.y - col.global_position.y > 1.34
				var dmg: float = float(w.damage) * falloff * (float(w.head_mult) if headshot else 1.0)
				col.take_damage(dmg, hit.position, owner_player, headshot)
				hit_landed.emit(headshot)
				AudioBank.play_ui(AudioBank.hit_marker, -8.0, 1.25 if headshot else 1.0)
	_emit_ammo()

func _melee() -> void:
	if cooldown > 0.0:
		return
	var w := current()
	cooldown = 60.0 / float(w.rpm)
	view.play_fire()
	AudioBank.play_3d(AudioBank.impact, camera.global_position, -2.0, 0.8, host)
	var origin := camera.global_position
	var to := origin + (-camera.global_transform.basis.z) * float(w.range)
	var q := PhysicsRayQueryParameters3D.create(origin, to, 5)
	var hit := camera.get_world_3d().direct_space_state.intersect_ray(q)
	if not hit.is_empty():
		var col = hit.collider
		if col != null and col.has_method("take_damage"):
			var headshot: bool = hit.position.y - col.global_position.y > 1.34
			col.take_damage(float(w.damage) * (float(w.head_mult) if headshot else 1.0),
				hit.position, owner_player, headshot)
			hit_landed.emit(headshot)

# ---------------------------------------------------------------- reload

func start_reload() -> void:
	var w := current()
	if w.category == "Melee" or reloading:
		return
	var id := current_id()
	var am: Vector2i = ammo.get(id, Vector2i(0, 0))
	if am.x >= int(w.mag) or am.y <= 0:
		return
	reloading = true
	reload_left = float(w.reload)
	view.play_reload(float(w.reload))
	AudioBank.play_ui(AudioBank.reload_click)

func _finish_reload() -> void:
	reloading = false
	var id := current_id()
	var w := current()
	var am: Vector2i = ammo.get(id, Vector2i(0, 0))
	var need := int(w.mag) - am.x
	var take := mini(need, am.y)
	ammo[id] = Vector2i(am.x + take, am.y - take)
	AudioBank.play_ui(AudioBank.reload_end)
	_emit_ammo()

func _emit_ammo() -> void:
	var id := current_id()
	var am: Vector2i = ammo.get(id, Vector2i(-1, -1))
	ammo_changed.emit(id, am.x, am.y)
