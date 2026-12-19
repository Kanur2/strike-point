class_name HUD
extends CanvasLayer
## Combat HUD: slabs, timer, kill feed, messages, scope, vignette, summary.

var game
var root: Control
var health_label: Label
var armor_label: Label
var ammo_label: Label
var weapon_label: Label
var money_label: Label
var score_label: Label
var timer_label: Label
var phase_label: Label
var fps_label: Label
var message_label: Label
var kill_feed: VBoxContainer
var scope: ColorRect
var damage_flash: ColorRect
var pause_panel: PanelContainer
var summary_panel: PanelContainer
var crosshair: Crosshair
var damage_alpha := 0.0
var scoreboard: PanelContainer

func setup(g) -> void:
	game = g
	_build()
	game.player.health_changed.connect(_on_health)
	game.player.damaged.connect(_on_damaged)
	game.player.weapons.ammo_changed.connect(_on_ammo)
	game.player.weapons.weapon_changed.connect(func(id: String) -> void:
		weapon_label.text = WeaponData.display_name(id).to_upper())
	game.player.weapons.hit_landed.connect(func(headshot: bool) -> void:
		crosshair.flash_hitmarker(headshot))
	_on_health(game.player.health, game.player.armor)
	_on_ammo(game.player.weapons.current_id(),
		game.player.weapons.ammo[game.player.weapons.current_id()].x,
		game.player.weapons.ammo[game.player.weapons.current_id()].y)
	weapon_label.text = WeaponData.display_name(game.player.weapons.current_id()).to_upper()
	set_score(0, 0, 1)
	set_money(game.money)

func _build() -> void:
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	# damage vignette
	damage_flash = ColorRect.new()
	damage_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	damage_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	damage_flash.color = Color(0.85, 0.12, 0.08, 0.0)
	damage_flash.material = _vignette_shader()
	root.add_child(damage_flash)

	# scope overlay
	scope = ColorRect.new()
	scope.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scope.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scope.visible = false
	scope.material = _scope_shader()
	root.add_child(scope)

	crosshair = Crosshair.new()
	crosshair.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	crosshair.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(crosshair)

	# bottom-left: health / armor slab
	var hp_panel := PanelContainer.new()
	hp_panel.add_theme_stylebox_override("panel", UIStyle.box(Color(0.05, 0.055, 0.07, 0.82), UIStyle.LINE, 1, 2))
	var hp_box := HBoxContainer.new()
	hp_box.add_theme_constant_override("separation", 22)
	health_label = UIStyle.title("100", 46, UIStyle.TEXT)
	armor_label = UIStyle.title("100", 26, UIStyle.TEAM_A)
	armor_label.text = "ARMOR 100"
	var hp_tag := UIStyle.label("HEALTH", 11, UIStyle.DIM)
	hp_tag.add_theme_font_override("font", UIStyle.display_font())
	var vbox := VBoxContainer.new()
	vbox.add_child(hp_tag)
	vbox.add_child(health_label)
	hp_box.add_child(vbox)
	hp_box.add_child(armor_label)
	hp_panel.add_child(hp_box)
	root.add_child(hp_panel)
	hp_panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	hp_panel.position = Vector2(28, -118)
	hp_panel.custom_minimum_size = Vector2(300, 92)

	# bottom-right: ammo slab
	var am_panel := PanelContainer.new()
	am_panel.add_theme_stylebox_override("panel", UIStyle.box(Color(0.05, 0.055, 0.07, 0.82), UIStyle.LINE, 1, 2))
	var am_box := VBoxContainer.new()
	weapon_label = UIStyle.title("P2000", 20, UIStyle.ACCENT)
	weapon_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ammo_label = UIStyle.title("13 / 52", 42, UIStyle.TEXT)
	ammo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	am_box.add_child(weapon_label)
	am_box.add_child(ammo_label)
	am_panel.add_child(am_box)
	root.add_child(am_panel)
	am_panel.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	am_panel.position = Vector2(-328, -118)
	am_panel.custom_minimum_size = Vector2(300, 92)

	# top-left: money & fps
	var money_panel := PanelContainer.new()
	money_panel.add_theme_stylebox_override("panel", UIStyle.box(Color(0.05, 0.055, 0.07, 0.72), UIStyle.LINE, 1, 2))
	var mv := VBoxContainer.new()
	money_label = UIStyle.title("$ 800", 30, UIStyle.GOOD)
	fps_label = UIStyle.label("60 FPS", 11, UIStyle.DIM)
	mv.add_child(money_label)
	mv.add_child(fps_label)
	money_panel.add_child(mv)
	root.add_child(money_panel)
	money_panel.position = Vector2(28, 24)
	money_panel.custom_minimum_size = Vector2(190, 76)

	# top-center: score + timer
	var sc_box := VBoxContainer.new()
	sc_box.alignment = BoxContainer.ALIGNMENT_CENTER
	score_label = UIStyle.title("PHANTOM  0 — 0  RAIDERS", 22, UIStyle.TEXT)
	score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	timer_label = UIStyle.title("2:00", 40, UIStyle.ACCENT)
	timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	phase_label = UIStyle.label("BUY PHASE", 12, UIStyle.DIM)
	phase_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sc_box.add_child(score_label)
	sc_box.add_child(timer_label)
	sc_box.add_child(phase_label)
	root.add_child(sc_box)
	sc_box.set_anchors_preset(Control.PRESET_CENTER_TOP)
	sc_box.position = Vector2(-230, 18)
	sc_box.custom_minimum_size = Vector2(460, 120)

	# top-right: kill feed
	kill_feed = VBoxContainer.new()
	kill_feed.alignment = BoxContainer.ALIGNMENT_BEGIN
	kill_feed.add_theme_constant_override("separation", 4)
	root.add_child(kill_feed)
	kill_feed.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	kill_feed.position = Vector2(-420, 26)
	kill_feed.custom_minimum_size = Vector2(400, 220)

	# centre: messages
	message_label = UIStyle.title("", 34, UIStyle.ACCENT)
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.modulate.a = 0.0
	root.add_child(message_label)
	message_label.set_anchors_preset(Control.PRESET_CENTER)
	message_label.position = Vector2(-320, -220)
	message_label.custom_minimum_size = Vector2(640, 60)

	# pause
	pause_panel = PanelContainer.new()
	pause_panel.add_theme_stylebox_override("panel", UIStyle.box(Color(0.06, 0.065, 0.08, 0.94), UIStyle.ACCENT, 1, 2))
	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 12)
	pv.add_child(UIStyle.title("PAUSED", 40, UIStyle.ACCENT))
	var resume := Button.new()
	resume.text = "RESUME"
	UIStyle.style_button(resume, UIStyle.ACCENT, true)
	resume.pressed.connect(func() -> void: game.resume_from_pause())
	var quit := Button.new()
	quit.text = "ABANDON MATCH"
	UIStyle.style_button(quit, UIStyle.DANGER, true)
	quit.pressed.connect(func() -> void: game.end_match())
	pv.add_child(resume)
	pv.add_child(quit)
	pause_panel.add_child(pv)
	pause_panel.visible = false
	root.add_child(pause_panel)
	pause_panel.set_anchors_preset(Control.PRESET_CENTER)
	pause_panel.position = Vector2(-190, -140)
	pause_panel.custom_minimum_size = Vector2(380, 260)

func _vignette_shader() -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = """
shader_type canvas_item;
void fragment() {
	float d = distance(UV, vec2(0.5)) * 1.55;
	COLOR = vec4(COLOR.rgb, COLOR.a * smoothstep(0.25, 1.05, d));
}
"""
	sm.shader = sh
	return sm

func _scope_shader() -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = """
shader_type canvas_item;
void fragment() {
	vec2 p = UV - vec2(0.5);
	float d = length(p) * 2.0;
	float outer = smoothstep(0.52, 0.56, d);
	float ring = smoothstep(0.50, 0.515, d) * (1.0 - smoothstep(0.53, 0.545, d));
	float lh = step(abs(p.y), 0.0011) * (1.0 - step(0.5, d));
	float lv = step(abs(p.x), 0.0011) * (1.0 - step(0.5, d));
	vec3 col = vec3(0.0);
	float a = outer;
	col = mix(col, vec3(0.16, 0.17, 0.2), ring);
	a = max(a, ring);
	float line = max(lh, lv);
	col = mix(col, vec3(0.82, 0.86, 0.8), line);
	a = max(a, line);
	COLOR = vec4(col, a * 0.96);
}
"""
	sm.shader = sh
	return sm

# ---------------------------------------------------------------- updates

func _process(_delta: float) -> void:
	if game == null:
		return
	var p = game.player
	if p != null and p.weapons != null:
		crosshair.target_spread = p.weapons.get_spread_px()
		crosshair.visible = not p.weapons.is_scoped() and p.alive
		scope.visible = p.weapons.is_scoped() and p.alive
	fps_label.visible = GameState.show_fps
	fps_label.text = "%d FPS" % Engine.get_frames_per_second()
	damage_alpha = lerpf(damage_alpha, 0.0, 0.06)
	damage_flash.color.a = damage_alpha

func set_timer(time_left: float, phase_text: String) -> void:
	var m := int(time_left / 60)
	var s := int(time_left) % 60
	timer_label.text = "%d:%02d" % [m, s]
	timer_label.add_theme_color_override("font_color",
		UIStyle.DANGER if time_left < 11.0 else UIStyle.ACCENT)
	phase_label.text = phase_text

func set_score(a: int, b: int, round_no: int) -> void:
	score_label.text = "PHANTOM  %d — %d  RAIDERS   ·   ROUND %d" % [a, b, round_no]

func set_money(value: int) -> void:
	money_label.text = "$ %d" % value

func _on_health(hp: int, armor: int) -> void:
	health_label.text = str(hp)
	health_label.add_theme_color_override("font_color",
		UIStyle.DANGER if hp < 35 else UIStyle.TEXT)
	armor_label.text = "ARMOR %d" % armor

func _on_damaged(amount: int, _from: Vector3) -> void:
	damage_alpha = clampf(0.22 + amount * 0.011, 0.0, 0.72)

func _on_ammo(_id: String, mag: int, reserve: int) -> void:
	ammo_label.text = "∞" if mag < 0 else "%d / %d" % [mag, reserve]

func show_message(text: String, color: Color, duration := 2.0) -> void:
	message_label.text = text
	message_label.add_theme_color_override("font_color", color)
	message_label.modulate.a = 0.0
	var tw := message_label.create_tween()
	tw.tween_property(message_label, "modulate:a", 1.0, 0.18)
	tw.tween_interval(duration)
	tw.tween_property(message_label, "modulate:a", 0.0, 0.45)

func push_kill(killer: String, victim: String, headshot: bool, friendly: bool) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var k := UIStyle.label(killer.to_upper(), 15,
		UIStyle.GOOD if friendly else UIStyle.DANGER)
	k.add_theme_font_override("font", UIStyle.display_font())
	var v := UIStyle.label("▸" + (" ⓗ" if headshot else "") + "▸", 13, UIStyle.DIM)
	var u := UIStyle.label(victim.to_upper(), 15, UIStyle.DIM)
	u.add_theme_font_override("font", UIStyle.display_font())
	row.add_child(k)
	row.add_child(v)
	row.add_child(u)
	row.size_flags_horizontal = Control.SIZE_SHRINK_END
	kill_feed.add_child(row)
	var tw := row.create_tween()
	tw.tween_interval(5.0)
	tw.tween_property(row, "modulate:a", 0.0, 0.6)
	tw.tween_callback(row.queue_free)
	while kill_feed.get_child_count() > 6:
		kill_feed.get_child(0).queue_free()
		break

func show_pause(on: bool) -> void:
	pause_panel.visible = on

func show_match_summary(win: bool, a: int, b: int) -> void:
	summary_panel = PanelContainer.new()
	summary_panel.add_theme_stylebox_override("panel",
		UIStyle.box(Color(0.055, 0.06, 0.075, 0.96), UIStyle.ACCENT, 1, 2))
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	v.add_child(UIStyle.title("VICTORY" if win else "DEFEAT", 52,
		UIStyle.GOOD if win else UIStyle.DANGER))
	v.add_child(UIStyle.title("%d — %d" % [a, b], 34, UIStyle.TEXT))
	v.add_child(UIStyle.rule(UIStyle.LINE, 1, 1))
	var stats := UIStyle.label(
		"KILLS %d     DEATHS %d     HEADSHOTS %d     K/D %.2f\nWINS %d     MATCHES %d" % [
			GameState.kills, GameState.deaths, GameState.headshots, GameState.kd(),
			GameState.wins, GameState.matches], 15, UIStyle.DIM)
	stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(stats)
	var back := Button.new()
	back.text = "RETURN TO LOBBY"
	UIStyle.style_button(back, UIStyle.ACCENT, true)
	back.pressed.connect(func() -> void: game.end_match())
	v.add_child(back)
	summary_panel.add_child(v)
	root.add_child(summary_panel)
	summary_panel.set_anchors_preset(Control.PRESET_CENTER)
	summary_panel.position = Vector2(-240, -210)
	summary_panel.custom_minimum_size = Vector2(480, 420)
	var tw := summary_panel.create_tween()
	summary_panel.modulate.a = 0.0
	tw.tween_property(summary_panel, "modulate:a", 1.0, 0.5)
