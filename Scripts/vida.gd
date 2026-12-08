extends Node
class_name Vida_Componente

const VIDA_Max : int = 16
var vida_atual : int = VIDA_Max
var vida_maxima : int = VIDA_Max   # barra de HP usa esse valor (boss multiplica em definir_maximo)
var morto := false

signal apanhei(origem: Vector2)   # levou dano e ainda vive
signal morri                      # vida chegou a 0
signal vida_mudou(atual: int, maxima: int)   # qualquer mudança de vida -> HUD


func _on_pain_box_area_entered(area: Area2D) -> void:
	# ignora hitbox do próprio dono (ex.: machado do player, beam do boss)
	if owner and owner.is_ancestor_of(area):
		return
	receber_dano(1, area.global_position)


func receber_dano(qtd: int, origem: Vector2) -> void:
	if morto or qtd <= 0:   # dano negativo/zero nunca cura
		return
	vida_atual = maxi(vida_atual - qtd, 0)
	vida_mudou.emit(vida_atual, vida_maxima)
	if vida_atual <= 0:
		morto = true
		morri.emit()
	else:
		apanhei.emit(origem)


# hitkill (INTELLECT_EAT): ignora vida atual, sem estado de "apanhar"
func matar() -> void:
	if morto:
		return
	vida_atual = 0
	morto = true
	vida_mudou.emit(vida_atual, vida_maxima)
	morri.emit()


# Troca o máximo e enche a vida (boss usa em _ready)
func definir_maximo(novo_max: int) -> void:
	vida_maxima = novo_max
	vida_atual = novo_max
	vida_mudou.emit(vida_atual, vida_maxima)
