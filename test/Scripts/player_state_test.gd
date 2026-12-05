class_name PlayerStateTest
extends GdUnitTestSuite
## Estados do jogador: transições, double jump (deve ser FALSO) e "ficar girando".

const ArenaHelper := preload("res://test/Scripts/arena_helper.gd")

var arena: ArenaHelper
var player: Player


func before_test() -> void:
	arena = ArenaHelper.new(get_tree())
	arena.build()          # só o player, sem boss
	player = arena.player
	# assenta no chão (nasce 1px acima do chão)
	await arena.wait_until(func() -> bool: return player.is_on_floor(), 30)
	await arena.frames(2)


func after_test() -> void:
	await arena.teardown()


# ---------- helpers ----------
# toque curto: o Input só é visto pelo player ~1 frame depois, então espera 2 frames
func _tap(action: String) -> void:
	Input.action_press(action)
	await arena.frames(1)
	Input.action_release(action)
	await arena.frames(1)


# ================= Transições básicas =================
func test_starts_idle_on_floor() -> void:
	assert_int(player.state).is_equal(Player.States.IDLE)
	assert_bool(player.is_on_floor()).is_true()


func test_idle_to_walk_and_back_to_idle() -> void:
	Input.action_press("move-right")
	await arena.frames(3)
	assert_int(player.state).is_equal(Player.States.WALK)

	Input.action_release("move-right")
	await arena.frames(3)
	assert_int(player.state).is_equal(Player.States.IDLE)


func test_walk_moves_and_faces_each_side() -> void:
	var x0 := player.global_position.x
	Input.action_press("move-right")
	await arena.frames(30)
	assert_float(player.global_position.x).is_greater(x0 + 5.0)
	assert_float(player.sprite_2d.scale.x).is_equal(1.0)
	assert_int(player.sentido).is_equal(1)
	Input.action_release("move-right")

	Input.action_press("move-left")
	await arena.frames(3)
	assert_float(player.sprite_2d.scale.x).is_equal(-1.0)
	assert_float(player.axe.scale.x).is_equal(-1.0)
	assert_int(player.sentido).is_equal(-1)


func test_idle_to_jump() -> void:
	Input.action_press("move-jump")
	await arena.frames(2)
	Input.action_release("move-jump")
	assert_int(player.state).is_equal(Player.States.JUMP)
	assert_float(player.velocity.y).is_less(0.0)


func test_jump_to_fall() -> void:
	await _tap("move-jump")
	var fell := await arena.wait_until(func() -> bool: return player.state == Player.States.FALL, 60)
	assert_bool(fell).is_true()
	assert_float(player.velocity.y).is_greater(0.0)


func test_fall_to_idle_on_landing() -> void:
	await _tap("move-jump")
	var landed := await arena.wait_until(
		func() -> bool: return player.is_on_floor() and player.state == Player.States.IDLE, 120)
	assert_bool(landed).is_true()


func test_attack_transition() -> void:
	await _tap("attack")
	assert_int(player.state).is_equal(Player.States.ATTACK)
	assert_bool(player.is_attacking).is_true()
	assert_bool(player.hit_box.disabled).is_false()   # machado ligado

	var done := await arena.wait_until(func() -> bool: return not player.is_attacking, 90)
	assert_bool(done).is_true()
	await arena.frames(2)
	assert_int(player.state).is_equal(Player.States.IDLE)
	assert_bool(player.hit_box.disabled).is_true()    # machado desligado


func test_dash_transition() -> void:
	var x0 := player.global_position.x
	await _tap("move-dash")
	assert_int(player.state).is_equal(Player.States.DASH)
	assert_bool(player.is_dashing).is_true()

	var done := await arena.wait_until(func() -> bool: return not player.is_dashing, 60)
	assert_bool(done).is_true()
	await arena.frames(2)
	assert_int(player.state).is_equal(Player.States.IDLE)
	# DASH_DISTANCE = 48
	assert_float(player.global_position.x - x0).is_between(30.0, 60.0)


# ================= Double jump (deve ser FALSO) =================
func test_double_jump_is_false() -> void:
	await _tap("move-jump")
	var falling := await arena.wait_until(func() -> bool: return player.state == Player.States.FALL, 60)
	assert_bool(falling).is_true()
	var vy_before := player.velocity.y

	# segundo pulo, já no ar
	await _tap("move-jump")
	var double_jumped := player.velocity.y < 0.0   # houve impulso para cima?

	assert_bool(double_jumped).is_false()
	assert_int(player.state).is_equal(Player.States.FALL)
	assert_float(player.velocity.y).is_greater_equal(vy_before)   # segue só caindo


func test_jump_spam_never_exceeds_single_jump_height() -> void:
	# altura de um pulo = v² / 2g = 288² / 1960 ≈ 42px. Double jump passaria de ~80px.
	var start_y := player.global_position.y
	var highest := start_y
	for i in 150:
		if i % 2 == 0:
			Input.action_press("move-jump")
		else:
			Input.action_release("move-jump")
		await arena.frames(1)
		highest = minf(highest, player.global_position.y)
	assert_float(start_y - highest).is_between(30.0, 52.0)


# ================= "Ficar girando" (trocar de lado sem parar) =================
func test_spinning_on_ground_stays_put_and_valid() -> void:
	var x0 := player.global_position.x
	var bad_state := false
	for i in 120:
		var a := "move-left" if i % 2 == 0 else "move-right"
		var b := "move-right" if i % 2 == 0 else "move-left"
		Input.action_release(b)
		Input.action_press(a)
		await arena.frames(1)
		if player.state != Player.States.WALK:
			bad_state = true
		# sprite e machado sempre com escala válida (-1 ou 1), nunca 0 nem acumulando
		assert_float(absf(player.sprite_2d.scale.x)).is_equal(1.0)
		assert_float(absf(player.axe.scale.x)).is_equal(1.0)

	assert_bool(bad_state).is_false()                                   # sempre WALK
	assert_float(absf(player.global_position.x - x0)).is_less(2.0)     # sai quase do lugar
	assert_bool(player.is_on_floor()).is_true()

	arena.release_all()
	await arena.frames(3)
	assert_int(player.state).is_equal(Player.States.IDLE)


func test_spinning_in_air_keeps_single_jump_arc() -> void:
	var start_y := player.global_position.y
	var highest := start_y
	var bad_state := false
	Input.action_press("move-jump")
	for i in 70:
		if i == 1:
			Input.action_release("move-jump")
		var a := "move-left" if i % 2 == 0 else "move-right"
		var b := "move-right" if i % 2 == 0 else "move-left"
		Input.action_release(b)
		Input.action_press(a)
		await arena.frames(1)
		highest = minf(highest, player.global_position.y)
		if player.state in [Player.States.ATTACK, Player.States.DASH, Player.States.HURT, Player.States.DEAD]:
			bad_state = true

	assert_bool(bad_state).is_false()
	assert_float(start_y - highest).is_between(30.0, 52.0)   # um pulo só
	arena.release_all()
	var landed := await arena.wait_until(
		func() -> bool: return player.is_on_floor() and player.state == Player.States.IDLE, 60)
	assert_bool(landed).is_true()


func test_spinning_while_spamming_attack_recovers() -> void:
	for i in 120:
		var a := "move-left" if i % 2 == 0 else "move-right"
		var b := "move-right" if i % 2 == 0 else "move-left"
		Input.action_release(b)
		Input.action_press(a)
		if i % 6 == 0:
			Input.action_press("attack")
		else:
			Input.action_release("attack")
		await arena.frames(1)
		assert_float(absf(player.sprite_2d.scale.x)).is_equal(1.0)

	arena.release_all()
	var recovered := await arena.wait_until(
		func() -> bool: return not player.is_attacking and player.state == Player.States.IDLE, 90)
	assert_bool(recovered).is_true()
	assert_bool(player.hit_box.disabled).is_true()
