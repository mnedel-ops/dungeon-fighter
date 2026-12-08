class_name UiFlowTest
extends GdUnitTestSuite
## Telas do fluxo: Start, Menu (Play), Loading, Vitória, Derrota.

const FlowHelper := preload("res://test/Scripts/flow_helper.gd")

var flow: FlowHelper


func before_test() -> void:
	flow = FlowHelper.new(get_tree())


func after_test() -> void:
	flow.done()


func _open(path: String) -> Node:
	var node: Node = auto_free(load(path).instantiate())
	add_child(node)
	return node


# ---------------- Start ----------------
func test_start_goes_to_main_menu() -> void:
	var start := _open(GameFlow.START)
	start.botao.pressed.emit()
	assert_array(flow.changes).is_equal([GameFlow.MENU])


# ---------------- Menu principal ----------------
func test_menu_play_goes_to_loading_then_match() -> void:
	var menu := _open(GameFlow.MENU)
	menu.play.pressed.emit()
	assert_array(flow.changes).is_equal([GameFlow.LOADING])
	assert_str(GameFlow.next_scene_path).is_equal(GameFlow.MATCH)


func test_menu_play_button_says_play() -> void:
	var menu := _open(GameFlow.MENU)
	assert_str(menu.play.text).is_equal("Play")


func test_menu_has_no_versus_button() -> void:
	var menu := _open(GameFlow.MENU)
	assert_object(menu.find_child("versus", true, false)).is_null()


func test_menu_settings_and_credits_still_work() -> void:
	var menu := _open(GameFlow.MENU)
	menu.settings.pressed.emit()
	menu.credits.pressed.emit()
	assert_array(flow.changes).is_equal([GameFlow.SETTINGS, GameFlow.CREDITS])


# ---------------- Loading ----------------
func test_loading_enters_match_when_loaded() -> void:
	GameFlow.next_scene_path = GameFlow.MATCH
	var loading := _open(GameFlow.LOADING)
	var ok: bool = await flow.wait_changes(1)
	assert_bool(ok).is_true()
	assert_array(flow.changes).is_equal([GameFlow.MATCH])
	assert_float(loading.progress_bar.value).is_equal(100.0)


func test_loading_stays_on_screen_for_min_time() -> void:
	var loading := _open(GameFlow.LOADING)
	await flow.wait_ms(int(loading.MIN_TIME * 1000.0 * 0.4))
	assert_array(flow.changes).is_empty()
	await flow.wait_changes(1)
	assert_float(loading.elapsed).is_greater_equal(loading.MIN_TIME)


func test_loading_enters_only_once() -> void:
	_open(GameFlow.LOADING)
	await flow.wait_changes(1)
	await flow.wait_ms(300)
	assert_array(flow.changes).is_equal([GameFlow.MATCH])


func test_loading_empty_path_falls_back_to_match() -> void:
	GameFlow.next_scene_path = ""
	var loading := _open(GameFlow.LOADING)
	assert_str(loading.target_path).is_equal(GameFlow.MATCH)
	await flow.wait_changes(1)
	assert_array(flow.changes).is_equal([GameFlow.MATCH])


func test_loading_invalid_scene_returns_to_menu() -> void:
	GameFlow.next_scene_path = "res://nao_existe.tscn"
	_open(GameFlow.LOADING)
	var ok: bool = await flow.wait_changes(1)
	assert_bool(ok).is_true()
	assert_array(flow.changes).is_equal([GameFlow.MENU])


# ---------------- Tela de vitória ----------------
func test_victory_screen_shows_glory() -> void:
	var screen := _open(GameFlow.VICTORY)
	assert_str(screen.get_node("victory").text).is_equal("Glory!")


func test_victory_replay_goes_through_loading() -> void:
	var screen := _open(GameFlow.VICTORY)
	screen.replay.pressed.emit()
	assert_array(flow.changes).is_equal([GameFlow.LOADING])
	assert_str(GameFlow.next_scene_path).is_equal(GameFlow.MATCH)


func test_victory_menu_button_goes_to_menu() -> void:
	var screen := _open(GameFlow.VICTORY)
	screen.menu_button.pressed.emit()
	assert_array(flow.changes).is_equal([GameFlow.MENU])


# ---------------- Tela de derrota ----------------
func test_defeat_screen_shows_shame() -> void:
	var screen := _open(GameFlow.DEFEAT)
	assert_str(screen.get_node("defeat").text).is_equal("Shame!")


func test_defeat_replay_goes_through_loading() -> void:
	var screen := _open(GameFlow.DEFEAT)
	screen.replay.pressed.emit()
	assert_array(flow.changes).is_equal([GameFlow.LOADING])
	assert_str(GameFlow.next_scene_path).is_equal(GameFlow.MATCH)


func test_defeat_menu_button_goes_to_menu() -> void:
	var screen := _open(GameFlow.DEFEAT)
	screen.menu_button.pressed.emit()
	assert_array(flow.changes).is_equal([GameFlow.MENU])


func test_end_screens_have_no_pick_henchman_button() -> void:
	for path in [GameFlow.VICTORY, GameFlow.DEFEAT]:
		var screen := _open(path)
		assert_str(screen.menu_button.text).is_equal("Main menu")
