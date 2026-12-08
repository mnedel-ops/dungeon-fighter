class_name GameFlowTest
extends GdUnitTestSuite
## GameFlow: caminhos, resultado da partida, trocador de cena e main scene.
## Fluxo: Start -> Menu -> Play -> Loading -> Partida -> Vitória/Derrota (sem seletor de fase).

const FlowHelper := preload("res://test/Scripts/flow_helper.gd")

var flow: FlowHelper


func before_test() -> void:
	flow = FlowHelper.new(get_tree())


func after_test() -> void:
	flow.done()


func test_all_flow_scenes_exist() -> void:
	for path in [GameFlow.START, GameFlow.MENU, GameFlow.SETTINGS, GameFlow.CREDITS,
			GameFlow.LOADING, GameFlow.MATCH, GameFlow.VICTORY, GameFlow.DEFEAT]:
		assert_bool(ResourceLoader.exists(path)).override_failure_message("falta cena: " + path).is_true()


func test_main_scene_is_start_screen() -> void:
	var main: String = ProjectSettings.get_setting("application/run/main_scene")
	if main.begins_with("uid://"):   # o editor pode regravar como uid
		main = ResourceUID.get_id_path(ResourceUID.text_to_id(main))
	assert_str(main).is_equal(GameFlow.START)


func test_outcome_scene_victory_and_defeat() -> void:
	assert_str(GameFlow.outcome_scene(true)).is_equal(GameFlow.VICTORY)
	assert_str(GameFlow.outcome_scene(false)).is_equal(GameFlow.DEFEAT)


func test_change_to_uses_scene_changer() -> void:
	GameFlow.change_to(get_tree(), GameFlow.MENU)
	assert_array(flow.changes).is_equal([GameFlow.MENU])


func test_load_then_go_passes_through_loading_screen() -> void:
	GameFlow.load_then_go(get_tree(), GameFlow.MATCH)
	assert_array(flow.changes).is_equal([GameFlow.LOADING])
	assert_str(GameFlow.next_scene_path).is_equal(GameFlow.MATCH)


func test_load_then_go_defaults_to_match() -> void:
	GameFlow.load_then_go(get_tree())
	assert_str(GameFlow.next_scene_path).is_equal(GameFlow.MATCH)


func test_reset_restores_defaults() -> void:
	GameFlow.next_scene_path = "res://outra.tscn"
	GameFlow.reset()
	assert_str(GameFlow.next_scene_path).is_equal(GameFlow.MATCH)


## seletor de personagem/fase fora do caminho: nenhuma cena do fluxo depende deles
func test_selectors_are_out_of_the_flow() -> void:
	for path in [GameFlow.START, GameFlow.MENU, GameFlow.LOADING, GameFlow.MATCH,
			GameFlow.VICTORY, GameFlow.DEFEAT]:
		for dep in ResourceLoader.get_dependencies(path):
			assert_bool(dep.contains("ui_character")).override_failure_message("%s -> %s" % [path, dep]).is_false()
			assert_bool(dep.contains("ui_arena")).override_failure_message("%s -> %s" % [path, dep]).is_false()
			assert_bool(dep.contains("ui_versus")).override_failure_message("%s -> %s" % [path, dep]).is_false()
