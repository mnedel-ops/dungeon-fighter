extends Node2D
## Raiz da partida: decide o fim. Player morreu -> derrota. Boss morreu -> vitória.
## `Player.died` / `Boss.died` saem depois do fade de morte.

var finished := false

@onready var player: Player = $Player
@onready var boss: Boss = $Boss


func _ready() -> void:
	player.died.connect(_on_player_died)
	boss.died.connect(_on_boss_died)


func _on_player_died() -> void:
	_finish(false)


func _on_boss_died() -> void:
	_finish(true)


# Só o primeiro fim vale (os dois morrerem juntos não troca de cena duas vezes)
func _finish(player_won: bool) -> void:
	if finished:
		return
	finished = true
	GameFlow.change_to(get_tree(), GameFlow.outcome_scene(player_won))
