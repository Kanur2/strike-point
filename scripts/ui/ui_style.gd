class_name UIStyle
extends RefCounted
## Shared design language: colors, fonts, style boxes.

const ACCENT := Color("#e8b33a")
const ACCENT_HOT := Color("#ffd166")
const BG := Color("#14151b")
const PANEL := Color("#1c1e26")
const PANEL_HI := Color("#262a35")
const LINE := Color("#343947")
const TEXT := Color("#ece7db")
const DIM := Color("#8d8a7d")
const DANGER := Color("#d9553f")
const GOOD := Color("#6fc26f")
const TEAM_A := Color("#5fa8d3")
const TEAM_B := Color("#d9553f")

static func _load_font(path: String, names: Array) -> Font:
	if ResourceLoader.exists(path):
		var f := load(path)
		if f is Font:
			return f
	var sf := SystemFont.new()
	sf.font_names = PackedStringArray(names)
	return sf

static func display_font() -> Font:
	return _load_font("res://fonts/display.ttf",
		["Bebas Neue", "Oswald", "Rajdhani", "Bahnschrift", "Impact", "DejaVu Sans Condensed"])

static func body_font() -> Font:
	return _load_font("res://fonts/body.ttf",
		["Rajdhani", "Bahnschrift", "Chakra Petch", "DejaVu Sans", "Arial"])

static func box(bg := PANEL, border := Color.TRANSPARENT, w := 0, r := 2) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(w)
	sb.set_corner_radius_all(r)
	return sb

static func style_button(b: Button, hot := ACCENT, big := false) -> void:
	b.add_theme_font_override("font", display_font())
	b.add_theme_font_size_override("font_size", 24 if big else 16)
	b.add_theme_stylebox_override("normal", box(PANEL, LINE, 1, 2))
	b.add_theme_stylebox_override("hover", box(PANEL_HI, hot, 1, 2))
	b.add_theme_stylebox_override("pressed", box(Color("#2c303c"), hot, 2, 2))
	b.add_theme_stylebox_override("focus", box(Color(0, 0, 0, 0), hot, 1, 2))
	b.add_theme_color_override("font_color", TEXT)
	b.add_theme_color_override("font_hover_color", hot)
	b.add_theme_color_override("font_pressed_color", hot)
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.focus_mode = Control.FOCUS_NONE

static func style_button_accent(b: Button) -> void:
	b.add_theme_font_override("font", display_font())
	b.add_theme_font_size_override("font_size", 30)
	b.add_theme_stylebox_override("normal", box(ACCENT, Color("#00000000"), 0, 2))
	b.add_theme_stylebox_override("hover", box(ACCENT_HOT, Color("#00000000"), 0, 2))
	b.add_theme_stylebox_override("pressed", box(Color("#c9962c"), Color("#00000000"), 0, 2))
	b.add_theme_stylebox_override("focus", box(ACCENT, Color("#00000000"), 0, 2))
	b.add_theme_color_override("font_color", Color("#14110a"))
	b.add_theme_color_override("font_hover_color", Color("#14110a"))
	b.add_theme_color_override("font_pressed_color", Color("#14110a"))
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.focus_mode = Control.FOCUS_NONE

static func label(text := "", size := 16, color := TEXT, font: Font = null,
		align := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font if font != null else body_font())
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = align
	return l

static func title(text: String, size := 34, color := TEXT) -> Label:
	return label(text, size, color, display_font())

static func rule(color = LINE, _thickness = 2, height = 2) -> ColorRect:
	var c = ColorRect.new()
	c.color = color
	c.custom_minimum_size = Vector2(0, height)
	return c
