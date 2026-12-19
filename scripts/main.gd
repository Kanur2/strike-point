extends Node
## Boots the app: lobby first, then the match.

const MainMenuScript := preload("res://scripts/menu/menu.gd")
const MatchScript := preload("res://scripts/game/game.gd")

var menu: MainMenu
var match_root: GameMatch

func _ready() -> void:
	_show_menu()

func _show_menu() -> void:
	if is_instance_valid(match_root):
		match_root.queue_free()
		match_root = null
	menu = MainMenuScript.new()
	menu.deploy_requested.connect(_start_match)
	add_child(menu)

func _start_match(map_id: String) -> void:
	GameState.selected_map = map_id
	GameState.matches += 1
	if is_instance_valid(menu):
		menu.queue_free()
		menu = null
	match_root = MatchScript.new()
	match_root.quit_to_menu.connect(_show_menu)
	add_child(match_root)
