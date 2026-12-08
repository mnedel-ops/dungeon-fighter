extends Control
## Menu principal: Play -> loading -> partida (sem seletor de personagem/fase)

@export var play : Button
@export var settings : Button
@export var credits : Button
@export var exit : Button


func _ready() -> void:
	play.pressed.connect(_on_pressed_play)
	settings.pressed.connect(_on_pressed_settings)
	credits.pressed.connect(_on_pressed_credits)
	exit.pressed.connect(_on_pressed_exit)


func _on_pressed_play() -> void:
	GameFlow.load_then_go(get_tree(), GameFlow.MATCH)


func _on_pressed_settings() -> void:
	GameFlow.change_to(get_tree(), GameFlow.SETTINGS)


func _on_pressed_credits() -> void:
	GameFlow.change_to(get_tree(), GameFlow.CREDITS)


func _on_pressed_exit() -> void:
	get_tree().quit()
