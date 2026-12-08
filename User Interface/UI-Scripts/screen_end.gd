extends Control
## Tela de vitória / derrota. Fight again -> loading -> partida. Main menu -> menu.

@export var replay : Button
@export var menu_button : Button


func _ready() -> void:
	replay.pressed.connect(_on_pressed_replay)
	menu_button.pressed.connect(_on_pressed_menu)


func _on_pressed_replay() -> void:
	GameFlow.load_then_go(get_tree(), GameFlow.MATCH)


func _on_pressed_menu() -> void:
	GameFlow.change_to(get_tree(), GameFlow.MENU)
