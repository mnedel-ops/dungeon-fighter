class_name BossManupTest
extends GdUnitTestSuite
## MANUP: boss vai pra cima do player (investida) e bate corpo a corpo com o AttackBox.
## Geometria (boss em x=200, player à esquerda): MELEE_REACH=20, CLOSE_X=32 (saída 48).

const ArenaHelper := preload("res://test/Scripts/arena_helper.gd")
const BOSS_X := 200.0

var arena: ArenaHelper
var boss: Boss
var player: Player


## immortal=false: PainBox do player ligada (p/ medir dano real do ATTACK)
func _build(immortal := true) -> void:
	arena = ArenaHelper.new(get_tree())
	arena.build(0.0, true, BOSS_X, immortal)
	boss = arena.boss
	player = arena.player
	await arena.wait_until(
		func() -> bool: return player.is_on_floor() and boss.is_on_floor(), 30)


func after_test() -> void:
	if arena:
		await arena.teardown()
		arena = null


func _place(dist: float, side := -1) -> void:
	boss.global_position.x = BOSS_X
	player.global_position.x = BOSS_X + side * dist
	player.velocity = Vector2.ZERO
	boss.velocity.x = 0.0


func _dx() -> float:
	return absf(player.global_position.x - boss.global_position.x)


func _wait_action(a: Boss.Action, max_frames := 120) -> bool:
	return await arena.wait_until(func() -> bool: return boss.action == a, max_frames)


func _in_reach() -> bool:
	return _dx() <= Boss.MELEE_REACH


# ---------- cena (regressão: antes o AttackBox não existia e o ATTACK não acertava nada) ----------
func test_attack_box_exists_as_a_boss_hitbox() -> void:
	await _build()
	var area := boss.attack_box.get_parent() as Area2D
	assert_object(area).is_not_null()
	assert_int(area.collision_layer).is_equal(4)   # layer HitBox
	assert_int(area.collision_mask).is_equal(2)    # acerta PainBox
	assert_bool(area.monitoring).is_false()
	assert_bool(area.is_in_group("Boss_HitBox")).is_true()
	assert_bool(boss.attack_box.disabled).is_true()


# ---------- investida ----------
func test_charges_toward_player_on_either_side() -> void:
	await _build()
	for side in [-1, 1]:
		_place(30, side)
		await arena.frames(3)
		assert_int(boss.state).is_equal(Boss.State.MANUP)
		var reached := await arena.wait_until(_in_reach, 90)
		assert_bool(reached).is_true()
		assert_int(boss.state).is_equal(Boss.State.MANUP)
		assert_float(signf(boss.global_position.x - BOSS_X)).is_equal(float(side))   # andou p/ o player


func test_charge_is_faster_than_chase_speed() -> void:
	await _build()
	_place(30)
	await arena.frames(3)
	assert_int(boss.state).is_equal(Boss.State.MANUP)
	assert_float(absf(boss.velocity.x)).is_equal(Boss.MANUP_SPEED)
	assert_float(Boss.MANUP_SPEED).is_greater(Boss.SPEED)


func test_stops_once_in_reach() -> void:
	await _build()
	_place(30)
	assert_bool(await arena.wait_until(_in_reach, 120)).is_true()
	assert_int(boss.state).is_equal(Boss.State.MANUP)
	await arena.frames(5)
	var x0 := boss.global_position.x
	await arena.frames(30)
	assert_float(absf(boss.global_position.x - x0)).is_less(0.5)
	assert_float(boss.velocity.x).is_equal(0.0)


func test_no_swing_while_still_walking_up() -> void:
	await _build()
	_place(30)
	await arena.frames(2)
	for i in 90:
		if _in_reach():
			break
		assert_int(boss.action).is_not_equal(Boss.Action.ATTACK)
		assert_bool(boss.attack_box.disabled).is_true()
		await arena.frames(1)
	assert_bool(_in_reach()).is_true()


func test_swings_after_reaching_the_player() -> void:
	await _build()
	_place(30)
	await arena.wait_until(_in_reach, 90)
	var swung := await _wait_action(Boss.Action.ATTACK, 60)
	assert_bool(swung).is_true()


func test_attack_box_follows_action() -> void:
	await _build()
	_place(20)
	var prev := -1
	var mismatches := 0
	var saw_attack := false
	for i in 150:
		await arena.frames(1)
		if boss.action == prev:   # só quando estável (a hitbox usa set_deferred)
			var on := boss.action == Boss.Action.ATTACK
			saw_attack = saw_attack or on
			if boss.attack_box.disabled == on:
				mismatches += 1
		prev = boss.action
	assert_bool(saw_attack).is_true()
	assert_int(mismatches).is_equal(0)


func test_attack_on_player_standing_on_top() -> void:
	await _build()
	boss.global_position.x = BOSS_X
	player.global_position = Vector2(BOSS_X, boss.global_position.y - 45.0)   # em cima da cabeça do boss
	player.velocity = Vector2.ZERO
	var x0 := boss.global_position.x
	assert_bool(await _wait_action(Boss.Action.ATTACK, 90)).is_true()
	assert_int(boss.state).is_equal(Boss.State.MANUP)
	assert_float(_dx()).is_less(5.0)
	assert_float(absf(boss.global_position.x - x0)).is_less(1.0)   # já estava em cima: não anda


# ---------- dano real ----------
func test_melee_attack_hurts_player() -> void:
	await _build(false)
	_place(20)
	var hit := await arena.wait_until(
		func() -> bool: return player.vida.vida_atual < player.vida.VIDA_Max, 90)
	assert_bool(hit).is_true()
	assert_int(player.state).is_equal(Player.States.HURT)


func test_charge_then_hit_from_far_in_manup_range() -> void:
	# fluxo completo: player a 30px ("perto", fora do alcance) -> boss anda, bate, machuca.
	# Confere que o dano veio do ATTACK em MANUP (e não do beam).
	await _build(false)
	_place(30)
	assert_bool(_in_reach()).is_false()
	var hit := await arena.wait_until(
		func() -> bool: return player.vida.vida_atual < player.vida.VIDA_Max, 150)
	assert_bool(hit).is_true()
	assert_int(boss.state).is_equal(Boss.State.MANUP)
	assert_int(boss.action).is_equal(Boss.Action.ATTACK)


func test_one_swing_deals_one_damage() -> void:
	await _build(false)
	_place(20)
	await arena.wait_until(
		func() -> bool: return player.vida.vida_atual < player.vida.VIDA_Max, 90)
	await _wait_action(Boss.Action.REST, 60)   # swing acabou
	assert_int(player.vida.vida_atual).is_equal(player.vida.VIDA_Max - 1)


# ---------- compromisso: parado durante soco e telegrafia ----------
func test_follows_player_who_backs_off_within_exit_range() -> void:
	await _build()
	_place(20)
	await arena.frames(3)
	player.global_position.x = BOSS_X - 40    # 32 < 40 < 48: ainda MANUP
	var closed := await arena.wait_until(_in_reach, 150)   # espera o soco atual acabar
	assert_bool(closed).is_true()
	assert_int(boss.state).is_equal(Boss.State.MANUP)


func test_swing_in_progress_does_not_move() -> void:
	await _build()
	_place(20)
	assert_bool(await _wait_action(Boss.Action.ATTACK, 30)).is_true()
	var x0 := boss.global_position.x
	player.global_position.x = BOSS_X - 40
	for i in 20:
		await arena.frames(1)
		if boss.action != Boss.Action.ATTACK:
			break
		assert_float(boss.velocity.x).is_equal(0.0)
		assert_float(absf(boss.global_position.x - x0)).is_less(0.5)


func test_eat_windup_does_not_move() -> void:
	await _build()
	_place(20)
	assert_bool(await _wait_action(Boss.Action.INTELLECT_EAT, 330)).is_true()
	var x0 := boss.global_position.x
	player.global_position.x = BOSS_X - 40
	for i in 30:
		await arena.frames(1)
		assert_float(boss.velocity.x).is_equal(0.0)
		assert_float(absf(boss.global_position.x - x0)).is_less(0.5)


# ---------- saída do MANUP ----------
func test_stops_charging_when_player_leaves() -> void:
	await _build()
	_place(30)
	await arena.frames(3)
	assert_int(boss.state).is_equal(Boss.State.MANUP)
	player.global_position.x = BOSS_X - 150      # fugiu
	await arena.frames(3)
	assert_int(boss.state).is_equal(Boss.State.CHASE)
	assert_bool(boss.attack_box.disabled).is_true()
