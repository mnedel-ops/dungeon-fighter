extends ProgressBar
## Barra de HP ligada a um componente Vida. Serve pro player e pro boss:
## aponte `vida` pro node Vida do personagem. A barra só LÊ; quem muda a vida é o componente.

@export var vida: Vida_Componente


func _ready() -> void:
	if vida == null:
		push_warning("%s: 'vida' não definido" % name)
		return
	vida.vida_mudou.connect(_atualizar)
	_atualizar(vida.vida_atual, vida.vida_maxima)


func _atualizar(atual: int, maxima: int) -> void:
	max_value = maxima
	value = atual
