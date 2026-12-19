class_name BuyMenu
extends Control
## CS-style buy menu: categories, stat bars, economy-aware purchases.

var game
var money_label: Label
var list_box: VBoxContainer
var tabs: HBoxContainer
var category := "Rifles"
var tab_buttons := {}

class StatBar extends Control:
	var label_text := ""
	var value := 0.5
	var bar_color := UIStyle.ACCENT

	func _init(p_label := "", p_value := 0.5, p_color := UIStyle.ACCENT) -> void:
		label_text = p_label
		value = p_value
		bar_color = p_color
		custom_minimum_size = Vector2(210, 15)

	func _draw() -> void:
		draw_string(UIStyle.body_font(), Vector2(0, 11), label_text,
			HORIZONTAL_ALIGNMENT_LEFT, 74, 10, UIStyle.DIM)
		var track := Rect2(78, 3, size.x - 78, 8)
		draw_rect(track, UIStyle.PANEL_HI)
		draw_rect(Rect2(track.position, Vector2(track.size.x * clampf(value, 0.0, 1.0), track.size.y)),
			bar_color)

func setup(g) -> void:
	game = g
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.03, 0.035, 0.05, 0.82)
	add_child(shade)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UIStyle.box(Color(0.075, 0.08, 0.1, 0.97), UIStyle.ACCENT, 1, 2))
	add_child(panel)
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-430, -300)
	panel.custom_minimum_size = Vector2(860, 600)

	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 16)
	panel.add_child(outer)

	var head := HBoxContainer.new()
	head.add_child(UIStyle.title("REQUISITION", 34, UIStyle.ACCENT))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(spacer)
	money_label = UIStyle.title("$ 800", 30, UIStyle.GOOD)
	money_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	head.add_child(money_label)
	outer.add_child(head)

	tabs = HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	outer.add_child(tabs)
	for cat in WeaponData.CATEGORIES:
		var b := Button.new()
		b.text = cat.to_upper()
		UIStyle.style_button(b)
		b.pressed.connect(func() -> void:
			category = cat
			refresh()
			AudioBank.play_ui(AudioBank.ui_click))
		tabs.add_child(b)
		tab_buttons[cat] = b
	var armor_btn := Button.new()
	armor_btn.text = "ARMOR $650"
	UIStyle.style_button(armor_btn, UIStyle.TEAM_A)
	armor_btn.pressed.connect(func() -> void:
		game.buy_armor()
		refresh())
	tabs.add_child(armor_btn)

	outer.add_child(UIStyle.rule(UIStyle.LINE, 1, 1))

	list_box = VBoxContainer.new()
	list_box.add_theme_constant_override("separation", 10)
	list_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer.add_child(list_box)

	var close := Button.new()
	close.text = "CLOSE  [B]"
	UIStyle.style_button(close, UIStyle.DANGER, true)
	close.pressed.connect(func() -> void: game._toggle_buy())
	outer.add_child(close)

	refresh()

func refresh() -> void:
	money_label.text = "$ %d" % game.money
	for c in list_box.get_children():
		c.queue_free()
	for cat in tab_buttons:
		var b: Button = tab_buttons[cat]
		b.add_theme_stylebox_override("normal",
			UIStyle.box(UIStyle.PANEL_HI, UIStyle.ACCENT, 1, 2) if cat == category
			else UIStyle.box(UIStyle.PANEL, UIStyle.LINE, 1, 2))

	for id in WeaponData.by_category(category):
		list_box.add_child(_item_card(id))

func _item_card(id: String) -> Control:
	var w := WeaponData.stats(id)
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", UIStyle.box(UIStyle.PANEL, UIStyle.LINE, 1, 2))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 24)
	card.add_child(row)

	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_child(UIStyle.title(str(w.name), 24, UIStyle.TEXT))
	info.add_child(UIStyle.label(str(w.desc), 13, UIStyle.DIM))
	row.add_child(info)

	var bars := VBoxContainer.new()
	bars.add_theme_constant_override("separation", 2)
	var dmg_norm := clampf(float(w.damage) * float(w.pellets) / 150.0, 0.05, 1.0)
	var acc_norm := clampf(1.0 - float(w.spread) / 5.5, 0.05, 1.0)
	var rate_norm := clampf(float(w.rpm) / 700.0, 0.05, 1.0)
	bars.add_child(StatBar.new("DAMAGE", dmg_norm, UIStyle.DANGER))
	bars.add_child(StatBar.new("ACCURACY", acc_norm, UIStyle.TEAM_A))
	bars.add_child(StatBar.new("FIRE RATE", rate_norm, UIStyle.ACCENT))
	row.add_child(bars)

	var right := VBoxContainer.new()
	right.alignment = BoxContainer.ALIGNMENT_CENTER
	right.add_child(UIStyle.title("$ %d" % int(w.price), 24,
		UIStyle.GOOD if game.money >= int(w.price) else UIStyle.DANGER))
	var buy := Button.new()
	buy.text = "BUY"
	UIStyle.style_button(buy)
	buy.pressed.connect(func() -> void:
		if game.buy_weapon(id):
			refresh())
	right.add_child(buy)
	row.add_child(right)
	return card
