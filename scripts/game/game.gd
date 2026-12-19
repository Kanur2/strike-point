class_name GameMatch
extends Node3D
## Match director: map build, spawns, rounds, economy, pause, buy phase.

signal quit_to_menu

enum Phase { PREP, LIVE, END }

var phase := Phase.PREP
var phase_timer := 0.0
var round_no := 0
var score_us := 0
var score_them := 0
var money := 800
var is_paused := false
var match_over := false

var mb: MapBuilder
var map_info := {}
var player: Player
var bots: Array = []
var hud                       # HUD (untyped: avoids class-name cycles)
var buy_menu                  # BuyMenu
var effects_root: Node3D

const BOT_NAMES := ["VIPER", "GHOST", "HAVOC", "REAPER", "SABRE",
	"NOMAD", "ECHO", "TALON", "ROOK", "FLINT"]

func _ready() -> void:
	mb = MapBuilder.new(self)
	map_info = MapRegistry.get_map(GameState.selected_map)
	map_info.builder.build(mb)

	effects_root = Node3D.new()
	effects_root.name = "FX"
	add_child(effects_root)

	player = Player.new()
	player.game = self
	player.position = mb.spawns_a[0].origin
	player.rotation.y = mb.spawns_a[0].basis.get_euler().y
	add_child(player)
	player.died.connect(_on_player_died)

	hud = load("res://scripts/game/hud.gd").new()
	add_child(hud)
	hud.setup(self)

	buy_menu = load("res://scripts/game/buy_menu.gd").new()
	add_child(buy_menu)
	buy_menu.setup(self)
	buy_menu.visible = false

	_spawn_bots()
	_start_round()
	GameState.apply_volume()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _process(delta: float) -> void:
	if match_over or is_paused:
		return
	phase_timer -= delta
	match phase:
		Phase.PREP:
			if phase_timer <= 0.0:
				_begin_live()
		Phase.LIVE:
			if _alive_bots() == 0:
				_end_round(true)
			elif not player.alive:
				_end_round(false)
			elif phase_timer <= 0.0:
				_end_round(false)
		Phase.END:
			if phase_timer <= 0.0:
				_start_round()
	if hud != null:
		hud.set_timer(maxf(phase_timer, 0.0), _phase_label())

func _phase_label() -> String:
	match phase:
		Phase.PREP: return "BUY PHASE"
		Phase.LIVE: return "ROUND LIVE"
	return "ROUND OVER"

# ---------------------------------------------------------------- rounds

func _start_round() -> void:
	round_no += 1
	phase = Phase.PREP
	phase_timer = GameState.buy_time
	player.reset_for_round(_pick_spawn(mb.spawns_a))
	for b in bots:
		b.respawn(_pick_spawn(mb.spawns_b))
	hud.show_message("ROUND %d — BUY PHASE" % round_no, UIStyle.ACCENT, 2.4)
	AudioBank.play_ui(AudioBank.round_start)
	if round_no % 3 == 1:
		money = mini(money + 1400, 16000)
		hud.set_money(money)

func _begin_live() -> void:
	phase = Phase.LIVE
	phase_timer = GameState.round_time
	if buy_menu.visible:
		_toggle_buy()
	hud.show_message("ELIMINATE THE RAIDERS", UIStyle.ACCENT_HOT, 1.8)

func _end_round(win: bool) -> void:
	if phase == Phase.END:
		return
	phase = Phase.END
	phase_timer = 5.0
	if win:
		score_us += 1
		money = mini(money + 3250, 16000)
		hud.show_message("ROUND WON", UIStyle.GOOD, 2.4)
		AudioBank.play_ui(AudioBank.round_win)
	else:
		score_them += 1
		money = mini(money + 1400, 16000)
		hud.show_message("ROUND LOST", UIStyle.DANGER, 2.4)
		AudioBank.play_ui(AudioBank.round_loss)
	hud.set_money(money)
	hud.set_score(score_us, score_them, round_no)
	if score_us >= GameState.rounds_to_win or score_them >= GameState.rounds_to_win:
		_match_over(score_us > score_them)

func _match_over(win: bool) -> void:
	match_over = true
	if win:
		GameState.wins += 1
	hud.show_match_summary(win, score_us, score_them)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func end_match() -> void:
	quit_to_menu.emit()

func _pick_spawn(arr: Array[Transform3D]) -> Transform3D:
	if arr.is_empty():
		return Transform3D()
	var t := arr[randi() % arr.size()]
	return Transform3D(t.basis, t.origin + Vector3(randf_range(-0.8, 0.8), 0, randf_range(-0.8, 0.8)))

func _alive_bots() -> int:
	var n := 0
	for b in bots:
		if is_instance_valid(b) and b.alive:
			n += 1
	return n

# ---------------------------------------------------------------- bots

func _spawn_bots() -> void:
	for i in GameState.bot_count:
		var bot: Bot = load("res://scripts/game/bot.gd").new()
		bot.game = self
		add_child(bot)
		bot.setup(self, player, GameState.difficulty, "ak47",
			_pick_spawn(mb.spawns_b), i)
		bot.died.connect(_on_bot_died)
		bots.append(bot)

func _on_bot_died(bot: Bot, attacker: Node, headshot: bool) -> void:
	if attacker == player:
		money = mini(money + 300, 16000)
		GameState.kills += 1
		if headshot:
			GameState.headshots += 1
		hud.push_kill(GameState.player_name, bot.bot_name, headshot, true)
		hud.set_money(money)
	else:
		hud.push_kill(bot.bot_name, GameState.player_name, headshot, false)
	if _alive_bots() == 0 and phase == Phase.LIVE:
		_end_round(true)

func _on_player_died() -> void:
	GameState.deaths += 1
	hud.push_kill(player.last_attacker_name, GameState.player_name, false, false)
	hud.show_message("YOU WERE ELIMINATED", UIStyle.DANGER, 2.2)
	AudioBank.play_3d(AudioBank.death, player.global_position, -2.0, 1.0, self)

# ---------------------------------------------------------------- economy

func buy_weapon(id: String) -> bool:
	var w := WeaponData.stats(id)
	var price := int(w.price)
	if money < price:
		AudioBank.play_ui(AudioBank.dry_fire)
		return false
	money -= price
	player.weapons.give(id)
	hud.set_money(money)
	AudioBank.play_ui(AudioBank.reload_end)
	return true

func buy_armor() -> bool:
	if money < 650 or player.armor >= 100:
		AudioBank.play_ui(AudioBank.dry_fire)
		return false
	money -= 650
	player.armor = 100
	player.health_changed.emit(player.health, player.armor)
	hud.set_money(money)
	AudioBank.play_ui(AudioBank.reload_end)
	return true

# ---------------------------------------------------------------- input

func _unhandled_input(event: InputEvent) -> void:
	if match_over:
		return
	if event.is_action_pressed("pause"):
		if buy_menu.visible:
			_toggle_buy()
		else:
			_toggle_pause()
	elif event.is_action_pressed("buy_menu"):
		if phase == Phase.PREP and player.alive:
			_toggle_buy()

func _toggle_pause() -> void:
	is_paused = not is_paused
	player.input_enabled = not is_paused
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if is_paused else Input.MOUSE_MODE_CAPTURED
	hud.show_pause(is_paused)

func _toggle_buy() -> void:
	buy_menu.visible = not buy_menu.visible
	player.input_enabled = not buy_menu.visible
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if buy_menu.visible else Input.MOUSE_MODE_CAPTURED
	if buy_menu.visible:
		buy_menu.refresh()
		AudioBank.play_ui(AudioBank.ui_click)

func resume_from_pause() -> void:
	if is_paused:
		_toggle_pause()
