class_name BossStateTest
extends GdUnitTestSuite
## Estados do boss: transições, perseguição e "encarar o player sempre".
## Geometria (boss em x=200, player à esquerda):
##   CLOSE_X=32 (saída 48) | BEAM_RANGE=75 (saída ~94) | FLEE_SAFE_DISTANCE=160

const ArenaHelper := preload("res://test/Scripts/arena_helper.gd")
const BOSS_X := 200.0

var arena: ArenaHelper
var boss: Boss
var player: Player


func before_test() -> void:
	arena = ArenaHelper.new(get_tree())
	# player imortal: o beam do boss não tira o player do lugar durante os testes
	arena.build(0.0, true, BOSS_X, true)
	boss = arena.boss
	player = arena.player
	await arena.wait_until(
		func() -> bool: return player.is_on_floor() and boss.is_on_floor(), 30)


func after_test() -> void:
	await arena.teardown()


# ---------- helpers ----------
## Põe boss em BOSS_X e o player a `dist` px do boss (lado: -1 = esquerda, 1 = direita)
func _place(dist: float, side := -1) -> void:
	boss.global_position.x = BOSS_X
	player.global_position.x = BOSS_X + side * dist
	player.velocity = Vector2.ZERO
	boss.velocity.x = 0.0


func _expected_facing(side: int) -> float:
	# sprite original olha p/ a esquerda: player à esquerda (side -1) -> eixo X = +1 (sem espelhar)
	return 1.0 if side == -1 else -1.0


## Lado para onde o boss está virado. Não use boss.scale.x: depois do move_and_slide()
## o Godot converte o espelhamento em rotation=PI + scale.y=-1, então scale.x engana.
func _facing() -> float:
	return signf(boss.transform.x.x)


func _wait_state(s: Boss.State, max_frames := 300) -> bool:
	return await arena.wait_until(func() -> bool: return boss.state == s, max_frames)


# ================= CHASE =================
func test_starts_in_chase() -> void:
	_place(200)
	await arena.frames(2)
	assert_int(boss.state).is_equal(Boss.State.CHASE)


func test_chase_moves_toward_player_on_left() -> void:
	_place(200, -1)
	var d0 := boss.global_position.distance_to(player.global_position)
	var x0 := boss.global_position.x
	await arena.frames(60)
	assert_float(boss.global_position.x).is_less(x0 - 8.0)                     # SPEED = 16 px/s
	assert_float(boss.global_position.distance_to(player.global_position)).is_less(d0)


func test_chase_moves_toward_player_on_right() -> void:
	_place(200, 1)
	var x0 := boss.global_position.x
	await arena.frames(60)
	assert_float(boss.global_position.x).is_greater(x0 + 8.0)


func test_chase_follows_player_when_he_changes_side() -> void:
	_place(200, -1)
	await arena.frames(30)
	player.global_position.x = BOSS_X + 200       # player vai pro outro lado
	var x1 := boss.global_position.x
	await arena.frames(60)
	assert_float(boss.global_position.x).is_greater(x1 + 8.0)                  # agora vai para a direita


func test_chase_does_not_move_vertically() -> void:
	_place(200)
	var y0 := boss.global_position.y
	await arena.frames(60)
	assert_float(absf(boss.global_position.y - y0)).is_less(1.5)


# ================= Encarar o player SEMPRE =================
func test_faces_player_on_left() -> void:
	_place(200, -1)
	await arena.frames(3)
	assert_float(_facing()).is_equal(_expected_facing(-1))


func test_faces_player_on_right() -> void:
	_place(200, 1)
	await arena.frames(3)
	assert_float(_facing()).is_equal(_expected_facing(1))


func test_faces_player_when_sides_swap_in_chase() -> void:
	_place(200, -1)
	await arena.frames(3)
	player.global_position.x = BOSS_X + 200
	await arena.frames(3)
	assert_float(_facing()).is_equal(_expected_facing(1))


func test_faces_player_when_sides_swap_in_act() -> void:
	_place(60, -1)
	await arena.frames(3)
	assert_int(boss.state).is_equal(Boss.State.ACT)
	player.global_position.x = BOSS_X + 60
	await arena.frames(3)
	assert_int(boss.state).is_equal(Boss.State.ACT)
	assert_float(_facing()).is_equal(_expected_facing(1))


func test_faces_player_when_sides_swap_in_manup() -> void:
	_place(20, -1)
	await arena.frames(3)
	assert_int(boss.state).is_equal(Boss.State.MANUP)
	player.global_position.x = BOSS_X + 20
	await arena.frames(3)
	assert_int(boss.state).is_equal(Boss.State.MANUP)
	assert_float(_facing()).is_equal(_expected_facing(1))


func test_faces_player_when_sides_swap_in_flee() -> void:
	boss.vida.vida_atual = 1
	_place(100, -1)
	await arena.frames(3)
	assert_int(boss.state).is_equal(Boss.State.FLEE)
	player.global_position.x = boss.global_position.x + 100
	await arena.frames(3)
	assert_float(_facing()).is_equal(_expected_facing(1))


func test_faces_player_while_hurt() -> void:
	_place(200, -1)
	await arena.frames(3)
	boss.vida.receber_dano(1, player.global_position)
	assert_int(boss.state).is_equal(Boss.State.HURT)
	player.global_position.x = BOSS_X + 200
	await arena.frames(3)
	assert_float(_facing()).is_equal(_expected_facing(1))


# ================= CHASE -> ACT =================
func test_chase_to_act_when_player_in_beam_range() -> void:
	_place(70)
	await arena.frames(3)
	assert_int(boss.state).is_equal(Boss.State.ACT)
	assert_array([Boss.Action.SMART_BEAM, Boss.Action.REST]).contains([boss.action])
	assert_float(boss.velocity.x).is_equal(0.0)   # parado enquanto age


func test_act_hitbox_follows_action() -> void:
	_place(70)
	await arena.frames(3)
	var prev_action: int = -1
	var mismatches := 0
	for i in 240:
		await arena.frames(1)
		if boss.state != Boss.State.ACT:
			continue
		# só confere quando a ação já está estável (a hitbox é ligada com set_deferred)
		if boss.action == prev_action:
			var beam_on := boss.action == Boss.Action.SMART_BEAM
			if boss.hit_box.disabled == beam_on:
				mismatches += 1
		prev_action = boss.action
	assert_int(mismatches).is_equal(0)


func test_act_stays_in_the_drawn_action_for_a_while() -> void:
	_place(70)
	await arena.frames(3)
	var drawn := boss.action
	await arena.frames(24)           # 0.4s < menor duração (0.6s)
	assert_int(boss.state).is_equal(Boss.State.ACT)
	assert_int(boss.action).is_equal(drawn)


func test_act_draws_a_new_action_while_player_stays_in_range() -> void:
	_place(70)
	await arena.frames(3)
	var redraws := 0
	var last_timer := boss.action_timer
	for i in 300:   # 5s; ação dura no máx. 2s
		await arena.frames(1)
		assert_int(boss.state).is_equal(Boss.State.ACT)
		if boss.action_timer > last_timer:
			redraws += 1
		last_timer = boss.action_timer
	assert_int(redraws).is_greater_equal(1)


func test_act_to_chase_when_player_leaves() -> void:
	_place(70)
	await arena.frames(3)
	player.global_position.x = BOSS_X - 250
	var back := await _wait_state(Boss.State.CHASE, 200)   # espera a ação acabar (<= 2s)
	assert_bool(back).is_true()
	await arena.frames(2)
	assert_bool(boss.hit_box.disabled).is_true()


func test_act_hysteresis_keeps_act_between_range_and_exit() -> void:
	_place(70)
	await arena.frames(3)
	player.global_position.x = BOSS_X - 85     # 75 < 85 < ~94
	await arena.frames(200)
	assert_int(boss.state).is_equal(Boss.State.ACT)


# ================= -> MANUP =================
func test_chase_to_manup_when_player_is_beside() -> void:
	_place(20)
	await arena.frames(3)
	assert_int(boss.state).is_equal(Boss.State.MANUP)


func test_manup_when_player_is_on_top() -> void:
	boss.global_position.x = BOSS_X
	player.global_position = Vector2(BOSS_X, boss.global_position.y - 40.0)   # em cima do boss
	player.velocity = Vector2.ZERO
	var ok := await _wait_state(Boss.State.MANUP, 30)
	assert_bool(ok).is_true()


func test_act_to_manup_when_player_gets_close() -> void:
	_place(70)
	await arena.frames(3)
	assert_int(boss.state).is_equal(Boss.State.ACT)
	player.global_position.x = BOSS_X - 20
	await arena.frames(3)
	assert_int(boss.state).is_equal(Boss.State.MANUP)
	await arena.frames(2)
	assert_bool(boss.hit_box.disabled).is_true()    # beam desligou ao interromper


func test_manup_boss_stays_still() -> void:
	_place(20)
	await arena.frames(3)
	var x0 := boss.global_position.x
	await arena.frames(60)
	assert_int(boss.state).is_equal(Boss.State.MANUP)
	assert_float(boss.velocity.x).is_equal(0.0)
	assert_float(absf(boss.global_position.x - x0)).is_less(0.5)


func test_manup_alternates_attack_and_rest_before_eat() -> void:
	_place(20)
	await arena.frames(3)
	var seen := {}
	for i in 100:   # 1.67s (< CLOSE_LIMIT 2s)
		await arena.frames(1)
		seen[boss.action] = true
	assert_bool(seen.has(Boss.Action.ATTACK)).is_true()
	assert_bool(seen.has(Boss.Action.REST)).is_true()
	assert_bool(seen.has(Boss.Action.INTELLECT_EAT)).is_false()
	assert_bool(seen.has(Boss.Action.SMART_BEAM)).is_false()


func test_manup_hysteresis_keeps_manup_slightly_away() -> void:
	_place(20)
	await arena.frames(3)
	player.global_position.x = BOSS_X - 40      # 32 < 40 < 48
	await arena.frames(30)
	assert_int(boss.state).is_equal(Boss.State.MANUP)


func test_manup_to_act_when_player_steps_back() -> void:
	_place(20)
	await arena.frames(3)
	player.global_position.x = BOSS_X - 60
	await arena.frames(3)
	assert_int(boss.state).is_equal(Boss.State.ACT)


func test_manup_to_chase_when_player_runs_away() -> void:
	_place(20)
	await arena.frames(3)
	player.global_position.x = BOSS_X - 150
	await arena.frames(3)
	assert_int(boss.state).is_equal(Boss.State.CHASE)


# ================= INTELLECT_EAT (hitkill) =================
func test_intellect_eat_comes_only_after_long_time_close_and_kills() -> void:
	_place(20)
	await arena.frames(3)
	var t0 := Engine.get_physics_frames()
	var started := await arena.wait_until(
		func() -> bool: return boss.action == Boss.Action.INTELLECT_EAT, 330)
	assert_bool(started).is_true()
	var elapsed := Engine.get_physics_frames() - t0
	assert_int(elapsed).is_greater_equal(110)          # ~2s colado antes de comer

	assert_bool(player.is_dead).is_false()             # ainda em telegrafia
	var killed := await arena.wait_until(func() -> bool: return player.is_dead, 220)   # windup 3s
	assert_bool(killed).is_true()
	assert_int(player.state).is_equal(Player.States.DEAD)


func test_intellect_eat_can_be_dodged_by_leaving() -> void:
	_place(20)
	await arena.frames(3)
	var started := await arena.wait_until(
		func() -> bool: return boss.action == Boss.Action.INTELLECT_EAT, 330)
	assert_bool(started).is_true()
	player.global_position.x = BOSS_X - 60             # foge durante a telegrafia
	await arena.frames(120)
	assert_bool(player.is_dead).is_false()
	assert_int(boss.state).is_not_equal(Boss.State.MANUP)


# ================= FLEE =================
func test_flee_when_low_hp_from_chase() -> void:
	boss.vida.vida_atual = 1
	_place(100)
	await arena.frames(3)
	assert_int(boss.state).is_equal(Boss.State.FLEE)


func test_flee_interrupts_manup() -> void:
	_place(20)
	await arena.frames(3)
	assert_int(boss.state).is_equal(Boss.State.MANUP)
	boss.vida.vida_atual = 1
	await arena.frames(3)
	assert_int(boss.state).is_equal(Boss.State.FLEE)
	await arena.frames(2)
	assert_bool(boss.hit_box.disabled).is_true()


func test_flee_runs_away_from_player() -> void:
	boss.vida.vida_atual = 1
	_place(100, -1)
	await arena.frames(3)
	var d0 := boss.global_position.distance_to(player.global_position)
	await arena.frames(60)
	assert_float(boss.global_position.distance_to(player.global_position)).is_greater(d0 + 15.0)
	assert_float(boss.global_position.x).is_greater(BOSS_X)   # player à esquerda -> foge p/ direita


func test_flee_stops_when_far_enough() -> void:
	boss.vida.vida_atual = 1
	_place(200, -1)                                   # > FLEE_SAFE_DISTANCE
	await arena.frames(3)
	var x0 := boss.global_position.x
	await arena.frames(30)
	assert_int(boss.state).is_equal(Boss.State.FLEE)
	assert_float(boss.velocity.x).is_equal(0.0)
	assert_float(absf(boss.global_position.x - x0)).is_less(0.5)


func test_flee_is_permanent_and_never_attacks() -> void:
	boss.vida.vida_atual = 1
	_place(100, -1)
	await arena.frames(3)
	player.global_position.x = boss.global_position.x - 20   # player cola no boss
	for i in 90:
		await arena.frames(1)
		assert_int(boss.state).is_equal(Boss.State.FLEE)
		assert_int(boss.action).is_equal(Boss.Action.REST)
	assert_bool(boss.hit_box.disabled).is_true()


# ================= HURT =================
func test_hurt_transition_back_to_chase() -> void:
	_place(200)
	await arena.frames(3)
	boss.vida.receber_dano(1, player.global_position)
	assert_int(boss.state).is_equal(Boss.State.HURT)
	assert_float(boss.velocity.x).is_equal(0.0)
	var back := await _wait_state(Boss.State.CHASE, 60)   # HURT_TIME = 0.3s
	assert_bool(back).is_true()


func test_hurt_has_no_knockback() -> void:
	_place(200)
	await arena.frames(3)
	var x0 := boss.global_position.x
	boss.vida.receber_dano(1, player.global_position)
	for i in 15:
		await arena.frames(1)
		assert_int(boss.state).is_equal(Boss.State.HURT)
		assert_float(absf(boss.global_position.x - x0)).is_less(0.5)


func test_hurt_cancels_running_action() -> void:
	_place(70)
	await arena.frames(3)
	assert_int(boss.state).is_equal(Boss.State.ACT)
	boss._start_action(Boss.Action.SMART_BEAM, 2.0)      # força o beam ligado
	await arena.frames(2)
	assert_bool(boss.hit_box.disabled).is_false()

	boss.vida.receber_dano(1, player.global_position)
	await arena.frames(2)
	assert_int(boss.state).is_equal(Boss.State.HURT)
	assert_int(boss.action).is_equal(Boss.Action.REST)
	assert_bool(boss.hit_box.disabled).is_true()


func test_hurt_goes_to_flee_when_hp_is_low() -> void:
	_place(200)
	await arena.frames(3)
	var low := floori(boss.vida.VIDA_Max * Boss.LOW_HP_RATIO)   # maior vida que já é "baixa"
	boss.vida.vida_atual = low + 2                       # 1 golpe -> low+1 (ainda não é baixa)
	boss.vida.receber_dano(1, player.global_position)
	await _wait_state(Boss.State.CHASE, 60)
	boss.vida.receber_dano(1, player.global_position)    # -> low: baixa
	assert_int(boss.state).is_equal(Boss.State.HURT)
	var fled := await _wait_state(Boss.State.FLEE, 60)
	assert_bool(fled).is_true()


# ================= Player morto / boss morto =================
func test_boss_stops_when_player_dies() -> void:
	_place(100)
	await arena.frames(3)
	player.vida.matar()
	await arena.frames(3)
	var x0 := boss.global_position.x
	await arena.frames(30)
	assert_float(boss.velocity.x).is_equal(0.0)
	assert_float(absf(boss.global_position.x - x0)).is_less(0.5)
	assert_bool(boss.hit_box.disabled).is_true()


func test_dead_boss_stays_dead_and_still() -> void:
	_place(100)
	await arena.frames(3)
	boss.vida.matar()
	assert_int(boss.state).is_equal(Boss.State.DEAD)
	var x0 := boss.global_position.x
	for i in 20:
		await arena.frames(1)
		assert_int(boss.state).is_equal(Boss.State.DEAD)
		assert_float(boss.velocity.x).is_equal(0.0)
	assert_float(absf(boss.global_position.x - x0)).is_less(0.5)
