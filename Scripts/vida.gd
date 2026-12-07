extends Node
class_name Vida_Componente

const VIDA_Max : int = 16
var vida_atual : int = VIDA_Max
var morto := false

signal apanhei(origem: Vector2)   # levou dano e ainda vive
signal morri                      # vida chegou a 0


func _on_pain_box_area_entered(area: Area2D) -> void:
	# ignora hitbox do próprio dono (ex.: machado do player, beam do boss)
	if owner and owner.is_ancestor_of(area):
		return
	receber_dano(1, area.global_position)


func receber_dano(qtd: int, origem: Vector2) -> void:
	if morto or qtd <= 0:   # dano negativo/zero nunca cura
		return
	vida_atual = maxi(vida_atual - qtd, 0)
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
	morri.emit()
