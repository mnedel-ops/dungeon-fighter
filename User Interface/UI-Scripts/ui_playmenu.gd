extends Control
## Tela START -> menu principal

@export var botao : Button


func _ready() -> void:
	botao.pressed.connect(_on_pressed)


func _on_pressed() -> void:
	GameFlow.change_to(get_tree(), GameFlow.MENU)
