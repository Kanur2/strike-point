class_name Bot
extends CharacterBody3D
## Raider AI: vision cone, patrol / hunt / engage, ray steering, bursts.

signal died(bot: Bot, attacker: Node, headshot: bool)

enum State { PATROL, HUNT, ENGAGE }

const NAMES := ["VIPER", "GHOST", "HAVOC", "REAPER", "SABRE",
	"NOMAD", "ECHO", "TALON", "ROOK", "FLINT"]

var game
var target: Player
var bot_name := "RAIDER"
var health := 100
var armor := 50
var alive := true
var weapon_id := "ak47"

var reaction := 0.35
var accuracy := 0.72
var dmg_mult := 1.0
var fire_interval := 0.13

var state := State.PATROL
var waypoint := Vector3.ZERO
var see_timer := 0.0
var fire_timer := 0.0
var lost_time := 0.0
var strafe_dir := 1.0
var strafe_timer := 0.0
var stuck_time := 0.0
var last_pos := Vector3.ZERO
var detour := Vector3.ZERO
var detour_time := 0.0

var visual: Node3D
var eye: Node3D

func _init() -> void:
	collision_layer = 4
	collision_mask = 1 | 2
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.42
	capsule.height = 1.85
	var col := CollisionShape3D.new()
	col.shape = capsule
	col.position = Vector3(0, 0.92, 0)
	add_child(col)

	visual = Node3D.new()
	add_child(visual)
	eye = Node3D.new()
	eye.position = Vector3(0, 1.55, 0)
	add_child(eye)
	_build_body()

func _build_body() -> void:
	var vest := Color(0.16, 0.17, 0.20)
	var cloth := Color(0.12, 0.11, 0.10)
	var skin := Color(0.62, 0.50, 0.42)
	var gunmetal := Color(0.09, 0.095, 0.11)
	_box(visual, Vector3(0.62, 0.72, 0.36), Vector3(0, 1.18, 0), vest, 0.25, 0.62)
	_box(visual, Vector3(0.66, 0.16, 0.40), Vector3(0, 1.44, 0), Color(0.22, 0.16, 0.13), 0.3, 0.55)
	_box(visual, Vector3(0.26, 0.28, 0.26), Vector3(0, 1.68, 0), skin, 0.0, 0.85)
	_box(visual, Vector3(0.32, 0.18, 0.32), Vector3(0, 1.80, 0), vest, 0.35, 0.5)
	_box(visual, Vector3(0.22, 0.88, 0.24), Vector3(-0.16, 0.44, 0), cloth, 0.05, 0.8)
	_box(visual, Vector3(0.22, 0.88, 0.24), Vector3(0.16, 0.44, 0), cloth, 0.05, 0.8)
	_box(visual, Vector3(0.16, 0.62, 0.18), Vector3(-0.41, 1.18, -0.02), cloth, 0.05, 0.8)
	_box(visual, Vector3(0.16, 0.62, 0.18), Vector3(0.41, 1.18, -0.02), cloth, 0.05, 0.8)
	_box(visual, Vector3(0.09, 0.12, 0.72), Vector3(0.30, 1.26, -0.36), gunmetal, 0.72, 0.35)
	_box(visual, Vector3(0.10, 0.16, 0.12), Vector3(0.30, 1.12, -0.18), gunmetal, 0.5, 0.45)

func _box(parent: Node3D, size: Vector3, pos: Vector3, color: Color,
		metallic := 0.1, rough := 0.7) -> void:
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metallic
	m.roughness = rough
	mesh.material = m
	mi.mesh = mesh
	mi.position = pos
	parent.add_child(mi)

# ---------------------------------------------------------------- lifecycle

func setup(g, tgt: Player, difficulty: int, wid: String, spawn: Transform3D, index: int) -> void:
	game = g
	target = tgt
	weapon_id = wid
	bot_name = NAMES[index % NAMES.size()]
	match difficulty:
		0:
			reaction = 0.58; accuracy = 0.52; dmg_mult = 0.7; fire_interval = 0.17
		2:
			reaction = 0.18; accuracy = 0.9; dmg_mult = 1.2; fire_interval = 0.10
		_:
			reaction = 0.36; accuracy = 0.72; dmg_mult = 1.0; fire_interval = 0.13
	respawn(spawn)

func respawn(spawn: Transform3D) -> void:
	global_position = spawn.origin
	rotation.y = spawn.basis.get_euler().y
	health = 100
	armor = 50
	alive = true
	state = State.PATROL
	see_timer = 0.0
	lost_time = 0.0
	visual.rotation = Vector3.ZERO
	visual.position = Vector3.ZERO
	visible = true
	collision_layer = 4
	waypoint = Vector3.ZERO

func take_damage(amount: float, hit_pos: Vector3, attacker: Node = null, headshot := false) -> void:
	if not alive:
		return
	var dmg := amount
	if armor > 0:
		var absorbed := minf(float(armor), dmg * 0.5)
		armor = int(maxf(float(armor) - absorbed, 0.0))
		dmg -= absorbed
	health -= int(ceil(dmg))
	if game != null:
		FX.blood(game.effects_root, hit_pos, Vector3.UP)
		AudioBank.play_3d(AudioBank.impact, hit_pos, -7.0, randf_range(0.9, 1.1), game)
	if health <= 0:
		_die(attacker, headshot)

func _die(attacker: Node, headshot: bool) -> void:
	alive = false
	velocity = Vector3.ZERO
	collision_layer = 0
	AudioBank.play_3d(AudioBank.death, global_position + Vector3.UP * 1.2, -5.0, 1.0, game)
	died.emit(self, attacker, headshot)
	var tw := create_tween()
	tw.tween_property(visual, "rotation:x", -PI * 0.5, 0.42).set_trans(Tween.TRANS_CUBIC)
	tw.parallel().tween_property(visual, "position:y", 0.32, 0.42)
	get_tree().create_timer(9.0).timeout.connect(queue_free)

# ---------------------------------------------------------------- thinking

func _process(delta: float) -> void:
	if game != null and game.is_paused:
		return
	if not alive or target == null:
		return
	fire_timer -= delta
	strafe_timer -= delta
	if strafe_timer <= 0.0:
		strafe_dir = 1.0 if randf() > 0.5 else -1.0
		strafe_timer = randf_range(0.7, 1.9)

	var sees := can_see_target()
	if sees:
		state = State.ENGAGE
		lost_time = 0.0
		see_timer += delta
		if see_timer >= reaction and fire_timer <= 0.0:
			_try_shoot()
	else:
		see_timer = maxf(see_timer - delta * 0.6, 0.0)
		lost_time += delta
		if lost_time > 5.0:
			state = State.PATROL
		elif state == State.ENGAGE:
			state = State.HUNT

func can_see_target() -> bool:
	if target == null or not target.alive:
		return false
	var from := eye.global_position
	var to: Vector3 = target.cam.global_position
	var dist := from.distance_to(to)
	if dist > 52.0:
		return false
	var dir := (to - from).normalized()
	if dist > 7.0 and dir.dot(-global_transform.basis.z) < 0.30:
		return false
	var ex: Array[RID] = [get_rid()]
	var q := PhysicsRayQueryParameters3D.create(from, to, 3, ex)   # world | player
	q.exclude = ex
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		return true
	return hit.collider == target

# ---------------------------------------------------------------- movement

func _physics_process(delta: float) -> void:
	if game != null and game.is_paused:
		return
	if not alive:
		velocity.x = move_toward(velocity.x, 0.0, 14.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 14.0 * delta)
		if not is_on_floor():
			velocity.y -= 16.5 * delta
		move_and_slide()
		return

	match state:
		State.PATROL:
			if waypoint == Vector3.ZERO or global_position.distance_to(waypoint) < 2.2:
				waypoint = _random_waypoint()
			_move_toward_point(waypoint, 3.4, delta)
		State.HUNT:
			_move_toward_point(target.global_position, 4.4, delta)
		State.ENGAGE:
			var to_t := target.global_position - global_position
			to_t.y = 0.0
			var d := to_t.length()
			var point := target.global_position
			if d < 8.0:
				point = global_position - to_t.normalized() * 6.0
			elif d <= 22.0:
				var side := to_t.normalized().cross(Vector3.UP) * strafe_dir * 8.0
				point = global_position + side + to_t.normalized() * 2.5
			_move_toward_point(point, 4.8, delta)

func _random_waypoint() -> Vector3:
	if game != null and game.mb != null and not game.mb.waypoints.is_empty():
		return game.mb.waypoints[randi() % game.mb.waypoints.size()]
	return global_position + Vector3(randf_range(-10, 10), 0, randf_range(-10, 10))

func _move_toward_point(point: Vector3, speed: float, delta: float) -> void:
	var to := point - global_position
	to.y = 0.0
	var dist := to.length()
	if dist < 0.9:
		velocity.x = move_toward(velocity.x, 0.0, 16.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 16.0 * delta)
	else:
		var dir := to / dist
		if detour_time > 0.0:
			detour_time -= delta
			dir = (dir + detour).normalized()
		var probe := _steer(dir)
		velocity.x = move_toward(velocity.x, probe.x * speed, 20.0 * delta)
		velocity.z = move_toward(velocity.z, probe.z * speed, 20.0 * delta)
	if not is_on_floor():
		velocity.y -= 16.5 * delta
	move_and_slide()

	stuck_time += delta
	if global_position.distance_to(last_pos) > 0.12:
		last_pos = global_position
		stuck_time = 0.0
	elif stuck_time > 1.5 and detour_time <= 0.0:
		detour = Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized() * 1.3
		detour_time = 1.3
		stuck_time = 0.0

func _steer(dir: Vector3) -> Vector3:
	for a in [0.0, 0.45, -0.45, 0.95, -0.95, 1.5, -1.5]:
		var d := dir.rotated(Vector3.UP, a)
		var from := global_position + Vector3.UP * 0.95
		var q := PhysicsRayQueryParameters3D.create(from, from + d * 2.3, 1)
		if get_world_3d().direct_space_state.intersect_ray(q).is_empty():
			return d
	return -dir

# ---------------------------------------------------------------- shooting

func _try_shoot() -> void:
	fire_timer = fire_interval * randf_range(0.9, 1.35)
	var from := eye.global_position
	var to: Vector3 = target.cam.global_position
	var dist := from.distance_to(to)
	var hit_chance := accuracy * clampf(1.25 - dist / 55.0, 0.35, 1.0)
	var miss := randf() > hit_chance
	var aim_point := to
	if miss:
		aim_point += Vector3(randf_range(-1, 1), randf_range(-0.7, 1.0), randf_range(-1, 1)) \
			* (0.7 + dist * 0.05)
	var fx_host: Node = game.effects_root if game != null else get_tree().current_scene
	FX.tracer(fx_host, from + Vector3(0, -0.08, -0.3), aim_point, Color(1, 0.68, 0.38))
	AudioBank.play_3d(AudioBank.rifle_shot, from, -4.0, randf_range(0.92, 1.06), game)
	if not miss:
		var headshot := randf() < 0.13 * accuracy
		var dmg := randf_range(15.0, 23.0) * dmg_mult * (2.1 if headshot else 1.0)
		target.take_damage(dmg, global_position, self, headshot)
	# ------------ Comment
