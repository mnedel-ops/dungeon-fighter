extends RefCounted
## Ajuda dos testes de fluxo: grava as trocas de cena em vez de trocar de verdade.
## (Não termina em _test.gd, então o GdUnit não trata como suíte.)

var tree: SceneTree
var changes: Array[String] = []


func _init(p_tree: SceneTree) -> void:
	tree = p_tree
	GameFlow.reset()
	GameFlow.set_scene_changer(func(path: String) -> void: changes.append(path))


func clear() -> void:
	changes.clear()


func last() -> String:
	return "" if changes.is_empty() else changes[-1]


## espera (tempo real) até haver `n` trocas de cena. Retorna se chegou.
func wait_changes(n := 1, timeout_ms := 6000) -> bool:
	var t0 := Time.get_ticks_msec()
	while changes.size() < n and Time.get_ticks_msec() - t0 < timeout_ms:
		await tree.process_frame
	return changes.size() >= n


## espera um tempo real (para checar que NADA mais acontece)
func wait_ms(ms: int) -> void:
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < ms:
		await tree.process_frame


func done() -> void:
	GameFlow.reset()
