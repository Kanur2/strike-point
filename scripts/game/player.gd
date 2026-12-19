class_name Player
extends CharacterBody3D
## First-person controller: movement, crouch, bob, recoil spring, damage.

signal died
signal damaged(amount: int, from: Vector3)
signal health_changed(hp: int, armor: int)

const RUN_SPEED := 5.6
const WALK_SPEED := 2.7
const CROUCH_SPEED := 1.9
const ACCEL := 13.0
const GRAVITY := 16.5
const JUMP_VEL := 5.3
const HEAD_HEIGHT := 1.62
const CROUCH_HEIGHT := 1.02

var game                       # GameMatch (untyped to avoid cycles)
var input_enabled := true
var alive := true
var health := 100
var armor := 0
var last_attacker_name := "THE WORLD"

var yaw := 0.0
var pitch := 0.0
var crouching := false
var bob_time := 0.0
var step_accum := 0.0
var recoil := Vector2.ZERO

var head: Node3D
var cam: Camera3D
var capsule: CapsuleShape3D
var col: CollisionShape3D
var weapons: WeaponManager

func _init() -> void:
	collision_layer = 2
	collision_mask = 1
	capsule = CapsuleShape3D.new()
	capsule.radius = 0.42
	capsule.height = 1.85
	col = CollisionShape3D.new()
	col.shape = capsule
	col.position = Vector3(0, 0.92, 0)
	add_child(col)

	head = Node3D.new()
	head.position = Vector3(0, HEAD_HEIGHT, 0)
	add_child(head)

	cam = Camera3D.new()
	cam.fov = GameState.fov
	cam.near = 0.05
	cam.far = 320.0
	head.add_child(cam)

	weapons = WeaponManager.new()
	cam.add_child(weapons)

func _ready() -> void:
	cam.current = true
	weapons.setup(self, cam, game if game != null else get_tree().current_scene)

func _physics_process(delta: float) -> void:
	if game != null and game.is_paused:
		return
	if not alive:
		velocity.x = move_toward(velocity.x, 0.0, 12.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 12.0 * delta)
		if not is_on_floor():
			velocity.y -= GRAVITY * delta
		move_and_slide()
		return

	var wish := Vector2.ZERO
	if input_enabled:
		wish = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
		crouching = Input.is_action_pressed("crouch")
	var speed := RUN_SPEED
	if crouching:
		speed = CROUCH_SPEED
	elif Input.is_action_pressed("walk"):
		speed = WALK_SPEED
	speed *= weapons.speed_mult()

	var dir := (global_transform.basis * Vector3(wish.x, 0.0, wish.y)).normalized()
	var accel := ACCEL if is_on_floor() else ACCEL * 0.42
	velocity.x = move_toward(velocity.x, dir.x * speed, accel * delta * speed * 0.22)
	velocity.z = move_toward(velocity.z, dir.z * speed, accel * delta * speed * 0.22)

	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	elif input_enabled and Input.is_action_just_pressed("jump") and not crouching:
		velocity.y = JUMP_VEL
		AudioBank.play_3d(AudioBank.footstep, global_position + Vector3.UP * 0.2, -12.0, 1.4, game)

	move_and_slide()

	# crouch morph
	var target_head := CROUCH_HEIGHT if crouching else HEAD_HEIGHT
	head.position.y = lerpf(head.position.y, target_head, min(1.0, delta * 11.0))
	capsule.height = lerpf(capsule.height, 1.15 if crouching else 1.85, min(1.0, delta * 11.0))
	col.position.y = capsule.height * 0.5

func _process(delta: float) -> void:
	if game != null and game.is_paused:
		return
	# recoil spring
	recoil = recoil.lerp(Vector2.ZERO, min(1.0, delta * 6.5))
	rotation.y = yaw + recoil.y
	head.rotation.x = pitch + recoil.x

	# head bob & footsteps
	var flat := Vector2(velocity.x, velocity.z).length()
	if GameState.view_bob and alive and is_on_floor() and flat > 0.6:
		bob_time += delta * flat * 1.15
		var amp := clampf(flat / RUN_SPEED, 0.0, 1.15) * 0.024
		var bob := sin(bob_time * 2.0) * amp
		var sway := cos(bob_time) * amp * 0.55
		cam.position = cam.position.lerp(Vector3(sway, bob, 0.0), min(1.0, delta * 9.0))
		step_accum += flat * delta
		if step_accum > 2.5:
			step_accum = 0.0
			AudioBank.play_3d(AudioBank.footstep, global_position + Vector3.UP * 0.15,
				-11.0, randf_range(0.95, 1.08), game)
	else:
		cam.position = cam.position.lerp(Vector3.ZERO, min(1.0, delta * 7.0))

func _unhandled_input(event: InputEvent) -> void:
	if not alive or not input_enabled:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var sens := GameState.mouse_sensitivity * 0.01
		yaw -= event.relative.x * sens
		pitch = clampf(pitch - event.relative.y * sens, -1.52, 1.52)

func add_recoil(pitch_rad: float, yaw_rad: float) -> void:
	recoil += Vector2(pitch_rad, yaw_rad)

func take_damage(amount: float, from: Vector3, attacker: Node = null, headshot := false) -> void:
	if not alive:
		return
	var dmg := amount
	if headshot:
		dmg *= 1.6
	if armor > 0:
		var absorbed := minf(float(armor), dmg * 0.5)
		armor = int(maxf(float(armor) - absorbed, 0.0))
		dmg -= absorbed
	var dealt := int(ceil(dmg))
	health = maxi(health - dealt, 0)
	last_attacker_name = attacker.bot_name if attacker != null and "bot_name" in attacker else "RAIDER"
	damaged.emit(dealt, from)
	health_changed.emit(health, armor)
	AudioBank.play_3d(AudioBank.hurt, global_position + Vector3.UP * 1.4, -4.0, 1.0, game)
	if health <= 0:
		_die()

func _die() -> void:
	alive = false
	velocity = Vector3.ZERO
	weapons.holster()
	died.emit()

func reset_for_round(spawn: Transform3D) -> void:
	health = 100
	alive = true
	crouching = false
	global_position = spawn.origin
	yaw = spawn.basis.get_euler().y
	pitch = 0.0
	rotation.y = yaw
	velocity = Vector3.ZERO
	recoil = Vector2.ZERO
	weapons.refill()
	weapons.equip(2)
	weapons.unholster()
	health_changed.emit(health, armor)
