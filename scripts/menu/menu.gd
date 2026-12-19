class_name MainMenu
extends Control
## The lobby: theatre selection, match settings, profile stats, deploy.

signal deploy_requested(map_id: String)

var selected := "dust"
var cards := {}
var settings_panel: PanelContainer
var stats_label: Label
var info_name: Label
var info_desc: Label
var info_size: Label
var bots_value: Label
var diff_button: OptionButton
var reveal := 0.0

class MapPreview extends Control:
	var rects: Array = []
	var sites: Array = []
	var accent := UIStyle.ACCENT
	var t := 0.0

	func _init(p_rects: Array, p_sites: Array, p_accent: Color) -> void:
		rects = p_rects
		sites = p_sites
		accent = p_accent
		custom_minimum_size = Vector2(280, 158)

	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.065, 0.07, 0.09))
		for i in 9:
			var x := size.x * i / 8.0
			draw_line(Vector2(x, 0), Vector2(x, size.y), Color(1, 1, 1, 0.05), 1.0)
			var y := size.y * i / 8.0
			draw_line(Vector2(0, y), Vector2(size.x, y), Color(1, 1, 1, 0.05), 1.0)
		var pad := 12.0
		var span := 78.0
		var usable := size - Vector2(pad * 2, pad * 2)
		for r in rects:
			var x = pad + ((r.position.x + 39.0) / span) * usable.x
			var y = pad + ((r.position.y + 39.0) / span) * usable.y
			var w = (r.size.x / span) * usable.x
			var h = (r.size.y / span) * usable.y
			var fill := Color(accent, 0.14)
			var edge := Color(accent, 0.7)
			draw_rect(Rect2(x, y, w, h), fill)
			draw_rect(Rect2(x, y, w, h), edge, false, 1.4)
		for s in sites:
			var sx = pad + ((s.x + 39.0) / span) * usable.x
			var sy = pad + ((s.y + 39.0) / span) * usable.y
			draw_circle(Vector2(sx, sy), 5.5 + sin(t * 3.0) * 1.4, Color(0.95, 0.28, 0.22, 0.85))
		var scan := fmod(t * 30.0, size.y)
		draw_line(Vector2(0, scan), Vector2(size.x, scan), Color(accent, 0.12), 2.0)

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_build_background()
	_build_layout()
	_select(GameState.selected_map)
	var tw := create_tween()
	tw.tween_property(self, "reveal", 1.0, 0.6)

func _build_background() -> void:
	var bg := ColorRect.new()
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var sm := ShaderMaterial.new()
	var sh := Shader.new()
	sh.code = """
shader_type canvas_item;
void fragment() {
	vec2 uv = UV;
	vec3 top = vec3(0.075, 0.08, 0.10);
	vec3 bottom = vec3(0.028, 0.03, 0.04);
	vec3 col = mix(bottom, top, uv.y * 1.15);
	float stripes = step(0.5, fract((uv.x * 0.9 + uv.y * 0.55) * 26.0));
	col += stripes * 0.011;
	float vig = smoothstep(1.25, 0.2, distance(uv, vec2(0.42, 0.45)));
	COLOR = vec4(col * (0.55 + 0.45 * vig), 1.0);
}
"""
	sm.shader = sh
	bg.material = sm
	add_child(bg)

func _build_layout() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 44)
	margin.add_theme_constant_override("margin_right", 44)
	margin.add_theme_constant_override("margin_top", 34)
	margin.add_theme_constant_override("margin_bottom", 34)
	add_child(margin)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 42)
	margin.add_child(row)

	# --- left rail -------------------------------------------------
	var rail := VBoxContainer.new()
	rail.custom_minimum_size = Vector2(340, 0)
	rail.add_theme_constant_override("separation", 14)
	row.add_child(rail)

	var tag := UIStyle.label("TACTICAL OPERATIONS · v1.0", 11, UIStyle.ACCENT)
	tag.add_theme_font_override("font", UIStyle.display_font())
	rail.add_child(tag)

	var title := UIStyle.title("STRIKE\nPOINT", 76, UIStyle.TEXT)
	title.add_theme_constant_override("line_spacing", -8)
	rail.add_child(title)
	rail.add_child(UIStyle.rule(UIStyle.ACCENT, 2, 3))

	rail.add_child(UIStyle.label(
		"Round-based elimination. Buy your kit, hold your angles,\nclear the site. Eight weapons, three theatres, one winner.",
		14, UIStyle.DIM))

	var stats_panel := PanelContainer.new()
	stats_panel.add_theme_stylebox_override("panel", UIStyle.box(Color(0.08, 0.085, 0.11, 0.85), UIStyle.LINE, 1, 2))
	var sv := VBoxContainer.new()
	sv.add_theme_constant_override("separation", 6)
	sv.add_child(UIStyle.title("OPERATOR RECORD", 18, UIStyle.ACCENT))
	stats_label = UIStyle.label("", 15, UIStyle.TEXT)
	sv.add_child(stats_label)
	stats_panel.add_child(sv)
	rail.add_child(stats_panel)
	_refresh_stats()

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rail.add_child(spacer)

	var settings_btn := Button.new()
	settings_btn.text = "SETTINGS"
	UIStyle.style_button(settings_btn)
	settings_btn.pressed.connect(_toggle_settings)
	rail.add_child(settings_btn)

	var quit_btn := Button.new()
	quit_btn.text = "QUIT"
	UIStyle.style_button(quit_btn, UIStyle.DANGER)
	quit_btn.pressed.connect(func() -> void: get_tree().quit())
	rail.add_child(quit_btn)

	# --- centre: theatre selection --------------------------------
	var centre := VBoxContainer.new()
	centre.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	centre.add_theme_constant_override("separation", 18)
	row.add_child(centre)

	var head := HBoxContainer.new()
	head.add_child(UIStyle.title("SELECT THEATRE", 30, UIStyle.TEXT))
	var hs := Control.new()
	hs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(hs)
	head.add_child(UIStyle.label("PRESS [ENTER] TO DEPLOY", 12, UIStyle.DIM))
	centre.add_child(head)

	var card_row := HBoxContainer.new()
	card_row.add_theme_constant_override("separation", 18)
	card_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	centre.add_child(card_row)
	for id in MapRegistry.ids():
		card_row.add_child(_map_card(id))

	# details + options
	var details := PanelContainer.new()
	details.add_theme_stylebox_override("panel", UIStyle.box(Color(0.075, 0.08, 0.1, 0.9), UIStyle.LINE, 1, 2))
	var dv := VBoxContainer.new()
	dv.add_theme_constant_override("separation", 6)
	info_name = UIStyle.title("", 26, UIStyle.ACCENT)
	info_size = UIStyle.label("", 12, UIStyle.DIM)
	info_desc = UIStyle.label("", 14, UIStyle.TEXT)
	info_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dv.add_child(info_name)
	dv.add_child(info_size)
	dv.add_child(info_desc)
	details.add_child(dv)
	centre.add_child(details)

	var options := HBoxContainer.new()
	options.add_theme_constant_override("separation", 26)
	centre.add_child(options)

	var bots_box := VBoxContainer.new()
	bots_box.add_child(UIStyle.label("RAIDERS", 11, UIStyle.DIM))
	var bots_row := HBoxContainer.new()
	bots_row.add_theme_constant_override("separation", 12)
	var bots_slider := HSlider.new()
	bots_slider.min_value = 2
	bots_slider.max_value = 12
	bots_slider.step = 1
	bots_slider.value = GameState.bot_count
	bots_slider.custom_minimum_size = Vector2(200, 22)
	bots_value = UIStyle.title("%d" % GameState.bot_count, 22, UIStyle.TEXT)
	bots_slider.value_changed.connect(func(v: float) -> void:
		GameState.bot_count = int(v)
		bots_value.text = str(int(v)))
	bots_row.add_child(bots_slider)
	bots_row.add_child(bots_value)
	bots_box.add_child(bots_row)
	options.add_child(bots_box)

	var diff_box := VBoxContainer.new()
	diff_box.add_child(UIStyle.label("DIFFICULTY", 11, UIStyle.DIM))
	diff_button = OptionButton.new()
	for d in ["EASY", "NORMAL", "HARD"]:
		diff_button.add_item(d)
	diff_button.select(GameState.difficulty)
	UIStyle.style_button(diff_button)
	diff_button.item_selected.connect(func(i: int) -> void: GameState.difficulty = i)
	diff_box.add_child(diff_button)
	options.add_child(diff_box)

	var os := Control.new()
	os.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	options.add_child(os)

	var deploy := Button.new()
	deploy.text = "DEPLOY"
	UIStyle.style_button_accent(deploy)
	deploy.custom_minimum_size = Vector2(300, 92)
	deploy.pressed.connect(_deploy)
	options.add_child(deploy)

	# --- settings overlay -----------------------------------------
	settings_panel = PanelContainer.new()
	settings_panel.add_theme_stylebox_override("panel", UIStyle.box(Color(0.07, 0.075, 0.095, 0.97), UIStyle.ACCENT, 1, 2))
	var setv := VBoxContainer.new()
	setv.add_theme_constant_override("separation", 14)
	setv.add_child(UIStyle.title("SETTINGS", 30, UIStyle.ACCENT))
	setv.add_child(_slider_row("MOUSE SENSITIVITY", 0.05, 1.0, 0.01, GameState.mouse_sensitivity,
		func(v: float) -> void: GameState.mouse_sensitivity = v))
	setv.add_child(_slider_row("FIELD OF VIEW", 70.0, 110.0, 1.0, GameState.fov,
		func(v: float) -> void: GameState.fov = v))
	setv.add_child(_slider_row("BRIGHTNESS", 0.6, 1.6, 0.05, GameState.brightness,
		func(v: float) -> void: GameState.brightness = v))
	setv.add_child(_slider_row("MASTER VOLUME", 0.0, 1.0, 0.05, GameState.master_volume,
		func(v: float) -> void:
			GameState.master_volume = v
			GameState.notify_settings()))
	var toggles := HBoxContainer.new()
	toggles.add_theme_constant_override("separation", 16)
	toggles.add_child(_toggle_button("VIEW BOB", "view_bob"))
	toggles.add_child(_toggle_button("SHOW FPS", "show_fps"))
	setv.add_child(toggles)
	var close := Button.new()
	close.text = "CLOSE"
	UIStyle.style_button(close, UIStyle.DANGER)
	close.pressed.connect(_toggle_settings)
	setv.add_child(close)
	settings_panel.add_child(setv)
	settings_panel.visible = false
	add_child(settings_panel)
	settings_panel.set_anchors_preset(Control.PRESET_CENTER)
	settings_panel.position = Vector2(-250, -240)
	settings_panel.custom_minimum_size = Vector2(500, 480)

func _map_card(id: String) -> Control:
	var m := MapRegistry.get_map(id)
	var card := PanelContainer.new()
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", UIStyle.box(UIStyle.PANEL, UIStyle.LINE, 1, 2))

	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	card.add_child(v)

	var preview := MapPreview.new(m.preview, m.sites, m.accent)
	preview.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(preview)

	v.add_child(UIStyle.title(str(m.name), 21, UIStyle.TEXT))
	v.add_child(UIStyle.label(str(m.subtitle), 12, UIStyle.DIM))

	var tag := HBoxContainer.new()
	tag.add_child(UIStyle.label(str(m.size), 11, m.accent))
	v.add_child(tag)

	card.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed:
			_select(id)
			AudioBank.play_ui(AudioBank.ui_click))
	card.mouse_entered.connect(func() -> void: AudioBank.play_ui(AudioBank.ui_hover, -8.0))

	cards[id] = {"panel": card, "accent": m.accent}
	return card

func _select(id: String) -> void:
	selected = id
	GameState.selected_map = id
	var m := MapRegistry.get_map(id)
	info_name.text = str(m.name)
	info_size.text = "%s  ·  %s" % [str(m.subtitle), str(m.size)]
	info_desc.text = str(m.description)
	for cid in cards:
		var entry: Dictionary = cards[cid]
		var panel: PanelContainer = entry.panel
		if cid == id:
			panel.add_theme_stylebox_override("panel",
				UIStyle.box(UIStyle.PANEL_HI, entry.accent, 2, 2))
		else:
			panel.add_theme_stylebox_override("panel",
				UIStyle.box(UIStyle.PANEL, UIStyle.LINE, 1, 2))

func _slider_row(label_text: String, minv: float, maxv: float, step: float,
		value: float, setter: Callable) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	var l := UIStyle.label(label_text, 13, UIStyle.DIM)
	l.custom_minimum_size = Vector2(190, 0)
	row.add_child(l)
	var slider := HSlider.new()
	slider.min_value = minv
	slider.max_value = maxv
	slider.step = step
	slider.value = value
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.custom_minimum_size = Vector2(0, 22)
	var val_label := UIStyle.title("%.2f" % value, 18, UIStyle.TEXT)
	val_label.custom_minimum_size = Vector2(76, 0)
	val_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	slider.value_changed.connect(func(v: float) -> void:
		val_label.text = "%.2f" % v
		setter.call(v))
	row.add_child(slider)
	row.add_child(val_label)
	return row

func _toggle_button(label_text: String, key: String) -> Button:
	var b := Button.new()
	b.text = "%s: %s" % [label_text, "ON" if GameState.get(key) else "OFF"]
	UIStyle.style_button(b)
	b.pressed.connect(func() -> void:
		GameState.set(key, not GameState.get(key))
		b.text = "%s: %s" % [label_text, "ON" if GameState.get(key) else "OFF"]
		AudioBank.play_ui(AudioBank.ui_click))
	return b

func _refresh_stats() -> void:
	stats_label.text = "OPERATOR   %s\nKILLS      %d\nDEATHS     %d\nHEADSHOTS  %d\nK/D        %.2f\nWINS       %d\nMATCHES    %d" % [
		GameState.player_name, GameState.kills, GameState.deaths, GameState.headshots,
		GameState.kd(), GameState.wins, GameState.matches]

func _toggle_settings() -> void:
	settings_panel.visible = not settings_panel.visible
	AudioBank.play_ui(AudioBank.ui_click)

func _deploy() -> void:
	AudioBank.play_ui(AudioBank.round_start)
	deploy_requested.emit(selected)

func _unhandled_input(event: InputEvent) -> void:
	if settings_panel.visible:
		if event.is_action_pressed("pause"):
			_toggle_settings()
		return
	if event.is_action_pressed("confirm"):
		_deploy()
	elif event.is_action_pressed("weapon_1"):
		_select("dust")
	elif event.is_action_pressed("weapon_2"):
		_select("frost")
	elif event.is_action_pressed("weapon_3"):
		_select("killhouse")
