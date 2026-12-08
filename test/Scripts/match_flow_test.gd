class_name MatchFlowTest
extends GdUnitTestSuite
## Fim da partida: player morre -> derrota; boss morre -> vitória; só o primeiro fim vale.
## Fluxo completo Start -> ... -> tela final.

const FlowHelper := preload("res://test/Scripts/flow_helper.gd")

var flow: FlowHelper
var match_root: Node
var killed := false


func before_test() -> void:
	flow = FlowHelper.new(get_tree())
	killed = false
	match_root = null


func after_test() -> void:
	if killed:
		await flow.wait_ms(1300)   # deixa os fades de morte (0.8s / 1.0s) acabarem
	if is_instance_valid(match_root):
		match_root.queue_free()
		await get_tree().process_frame
	flow.done()


## Boss faz get_tree().current_scene.get_node("Player"): a partida precisa ser current_scene
func _start_match() -> void:
	match_root = load(GameFlow.MATCH).instantiate()
	get_tree().root.add_child(match_root)
	get_tree().current_scene = match_root
	await get_tree().physics_frame


func _kill_player() -> void:
	killed = true
	match_root.get_node("Player").vida.matar()


func _kill_boss() -> void:
	killed = true
	match_root.get_node("Boss").vida.matar()


func test_match_scene_has_controller() -> void:
	await _start_match()
	assert_bool(match_root is Node2D).is_true()
	assert_str(match_root.get_script().resource_path).is_equal("res://Scripts/match_controller.gd")
	assert_bool(match_root.finished).is_false()


func test_nothing_happens_while_both_alive() -> void:
	await _start_match()
	await flow.wait_ms(500)
	assert_array(flow.changes).is_empty()


func test_player_dies_goes_to_defeat_screen() -> void:
	await _start_match()
	_kill_player()
	assert_array(flow.changes).is_empty()            # só depois do fade de morte
	var ok: bool = await flow.wait_changes(1)
	assert_bool(ok).is_true()
	assert_array(flow.changes).is_equal([GameFlow.DEFEAT])


func test_boss_dies_goes_to_victory_screen() -> void:
	await _start_match()
	_kill_boss()
	assert_array(flow.changes).is_empty()
	var ok: bool = await flow.wait_changes(1)
	assert_bool(ok).is_true()
	assert_array(flow.changes).is_equal([GameFlow.VICTORY])


func test_only_first_ending_counts() -> void:
	await _start_match()
	_kill_boss()
	_kill_player()                                   # fade do player (0.8s) acaba antes do boss (1.0s)
	await flow.wait_changes(1)
	await flow.wait_ms(1500)                         # boss também termina de morrer
	assert_array(flow.changes).is_equal([GameFlow.DEFEAT])
	assert_bool(match_root.finished).is_true()


# ---------------- fluxo completo ----------------
func _enter(path: String) -> Node:
	var node: Node = auto_free(load(path).instantiate())
	add_child(node)
	return node


func test_full_flow_victory() -> void:
	# Start
	var start := _enter(GameFlow.START)
	start.botao.pressed.emit()
	assert_str(flow.last()).is_equal(GameFlow.MENU)
	# Menu -> Play
	var menu := _enter(flow.last())
	menu.play.pressed.emit()
	assert_str(flow.last()).is_equal(GameFlow.LOADING)
	# Loading -> Partida
	var loading := _enter(flow.last())
	await flow.wait_changes(3)
	assert_str(flow.last()).is_equal(GameFlow.MATCH)
	loading.queue_free()
	# Partida -> boss morre -> Vitória
	await _start_match()
	_kill_boss()
	await flow.wait_changes(4)
	assert_array(flow.changes).is_equal(
		[GameFlow.MENU, GameFlow.LOADING, GameFlow.MATCH, GameFlow.VICTORY])


func test_full_flow_defeat_then_replay() -> void:
	GameFlow.load_then_go(get_tree())                # Menu -> Play
	await _start_match()
	_kill_player()                                   # Partida -> Derrota
	await flow.wait_changes(2)
	assert_str(flow.last()).is_equal(GameFlow.DEFEAT)
	var screen := _enter(flow.last())
	screen.replay.pressed.emit()                     # Fight again! -> Loading -> Partida
	assert_str(flow.last()).is_equal(GameFlow.LOADING)
	assert_str(GameFlow.next_scene_path).is_equal(GameFlow.MATCH)
