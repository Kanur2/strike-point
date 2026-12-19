extends Node
## Session-wide settings and profile stats.

signal settings_changed

var selected_map := "dust"

# --- match setup ---
var bot_count := 7
var difficulty := 1          # 0 easy · 1 normal · 2 hard
var round_time := 120.0
var buy_time := 12.0
var rounds_to_win := 9

# --- controls & graphics ---
var mouse_sensitivity := 0.28
var fov := 92.0
var brightness := 1.0
var master_volume := 0.85
var view_bob := true
var show_fps := true

# --- profile ---
var player_name := "RECRUIT"
var kills := 0
var deaths := 0
var headshots := 0
var wins := 0
var matches := 0

func kd() -> float:
	if deaths == 0:
		return float(kills)
	return float(kills) / float(deaths)

func difficulty_label() -> String:
	match difficulty:
		0: return "EASY"
		2: return "HARD"
	return "NORMAL"

func apply_volume() -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(master_volume, 0.001)))

func notify_settings() -> void:
	apply_volume()
	settings_changed.emit()
