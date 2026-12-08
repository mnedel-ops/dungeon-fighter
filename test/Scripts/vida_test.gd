class_name VidaTest
extends GdUnitTestSuite
## Vida do player e do boss: apanhar, NÃO ganhar vida, morrer.
## Boss longe do player (x=1500) para não interferir.

const ArenaHelper := preload("res://test/Scripts/arena_helper.gd")

var arena: ArenaHelper
var player: Player
var boss: Boss
var player_vida: Node
var boss_vida: Node


func before_test() -> void:
	arena = ArenaHelper.new(get_tree())
	arena.build(0.0, true, 1500.0)
	player = arena.player
	boss = arena.boss
	player_vida = player.vida
	boss_vida = boss.vida
	await arena.wait_until(
		func() -> bool: return player.is_on_floor() and boss.is_on_floor(), 30)


func after_test() -> void:
	await arena.teardown()


# ---------- helpers ----------
## contador de emissões de um sinal (lambda não altera int capturado, por isso Array)
func _count(sig: Signal, nargs := 0) -> Array:
	var c := [0]
	if nargs == 0:
		sig.connect(func() -> void: c[0] += 1)
	else:
		sig.connect(func(_a) -> void: c[0] += 1)
	return c


func _hit_player(from_dx := -20.0) -> void:
	player_vida.receber_dano(1, player.global_position + Vector2(from_dx, 0))


func _hit_boss() -> void:
	boss_vida.receber_dano(1, boss.global_position + Vector2(-20, 0))


## hitbox falsa (layer 4) sobre um alvo, p/ testar o caminho real PainBox -> Vida
func _spawn_hitbox(at: Vector2) -> Area2D:
	var area := Area2D.new()
	area.collision_layer = 4
	area.collision_mask = 0
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(8, 8)
	shape.shape = rect
	area.add_child(shape)
	area.global_position = at
	arena.root.add_child(area)
	return area


# =====================================================================
#                              PLAYER
# =====================================================================
func test_player_starts_with_full_health() -> void:
	assert_int(player_vida.vida_atual).is_equal(player_vida.VIDA_Max)
	assert_bool(player_vida.morto).is_false()
	assert_bool(player.is_dead).is_false()


func test_player_takes_damage_and_enters_hurt() -> void:
	var hurt := _count(player_vida.apanhei, 1)
	var died := _count(player_vida.morri)
	_hit_player()
	assert_int(player_vida.vida_atual).is_equal(player_vida.VIDA_Max - 1)
	assert_int(player.state).is_equal(Player.States.HURT)
	assert_str(player.animation_player.current_animation).is_equal("Apanhar")
	assert_int(hurt[0]).is_equal(1)
	assert_int(died[0]).is_equal(0)
	assert_bool(player.is_dead).is_false()


func test_player_recovers_from_hurt_without_regaining_life() -> void:
	_hit_player()
	var recovered := await arena.wait_until(
		func() -> bool: return player.state != Player.States.HURT, 90)   # HURT_TIME ≈ 0.46s
	assert_bool(recovered).is_true()
	await arena.frames(3)
	assert_int(player.state).is_equal(Player.States.IDLE)
	assert_int(player_vida.vida_atual).is_equal(player_vida.VIDA_Max - 1)


func test_player_knockback_pushes_away_from_hit_on_the_left() -> void:
	var x0 := player.global_position.x
	_hit_player(-20.0)                                   # bateu pela esquerda
	assert_float(player.velocity.x).is_equal(player.KNOCKBACK_SPEED)   # empurrão imediato p/ direita
	await arena.frames(40)
	var moved := player.global_position.x - x0
	assert_float(moved).is_between(5.0, 40.0)            # "algumas unidades"


func test_player_knockback_pushes_away_from_hit_on_the_right() -> void:
	var x0 := player.global_position.x
	_hit_player(20.0)                                    # bateu pela direita
	assert_float(player.velocity.x).is_equal(-player.KNOCKBACK_SPEED)
	await arena.frames(40)
	var moved := player.global_position.x - x0
	assert_float(moved).is_between(-40.0, -5.0)


func test_player_knockback_has_a_small_hop() -> void:
	_hit_player()
	assert_float(player.velocity.y).is_equal(player.KNOCKBACK_HOP)


func test_player_cancels_attack_when_hurt() -> void:
	Input.action_press("attack")
	await arena.frames(2)
	Input.action_release("attack")
	assert_bool(player.is_attacking).is_true()
	_hit_player()
	await arena.frames(2)
	assert_bool(player.is_attacking).is_false()
	assert_bool(player.hit_box.disabled).is_true()
	assert_int(player.state).is_equal(Player.States.HURT)


func test_player_cancels_dash_when_hurt() -> void:
	Input.action_press("move-dash")
	await arena.frames(2)
	Input.action_release("move-dash")
	assert_bool(player.is_dashing).is_true()
	_hit_player()
	await arena.frames(2)
	assert_bool(player.is_dashing).is_false()
	assert_int(player.state).is_equal(Player.States.HURT)


func test_player_cannot_jump_while_hurt() -> void:
	_hit_player()
	Input.action_press("move-jump")
	var highest_speed := 0.0
	for i in 20:      # dentro dos 0.46s de HURT
		await arena.frames(1)
		highest_speed = minf(highest_speed, player.velocity.y)
	# só o pulinho do knockback (-80); um pulo de verdade seria -288
	assert_float(highest_speed).is_greater(-120.0)


func test_player_never_gains_health() -> void:
	_hit_player()
	var hp: int = player_vida.vida_atual
	# andar, pular, atacar, dash, esperar: vida nunca sobe
	for action in ["move-right", "move-jump", "attack", "move-dash"]:
		Input.action_press(action)
		for i in 20:
			await arena.frames(1)
			assert_int(player_vida.vida_atual).is_less_equal(hp)
		Input.action_release(action)
	await arena.frames(120)
	assert_int(player_vida.vida_atual).is_equal(hp)


func test_player_negative_or_zero_damage_does_not_heal() -> void:
	_hit_player()
	var hp: int = player_vida.vida_atual
	player_vida.receber_dano(-1, player.global_position)
	player_vida.receber_dano(-99, player.global_position)
	player_vida.receber_dano(0, player.global_position)
	assert_int(player_vida.vida_atual).is_equal(hp)


func test_player_health_only_goes_down() -> void:
	var history: Array[int] = [player_vida.vida_atual]
	for i in player_vida.VIDA_Max:
		_hit_player()
		history.append(player_vida.vida_atual)
		await arena.frames(2)
	for i in range(1, history.size()):
		assert_int(history[i]).is_less(history[i - 1])


func test_player_dies_when_health_reaches_zero() -> void:
	var died := _count(player_vida.morri)
	var finished := _count(player.died)
	for i in player_vida.VIDA_Max:
		_hit_player()
	assert_int(player_vida.vida_atual).is_equal(0)
	assert_bool(player_vida.morto).is_true()
	assert_bool(player.is_dead).is_true()
	assert_int(player.state).is_equal(Player.States.DEAD)
	assert_int(died[0]).is_equal(1)
	# sinal `died` sai depois do fade (0.8s)
	var emitted := await arena.wait_until(func() -> bool: return finished[0] == 1, 120)
	assert_bool(emitted).is_true()


func test_player_dead_cannot_be_hurt_again_nor_heal() -> void:
	for i in player_vida.VIDA_Max:
		_hit_player()
	var hurt := _count(player_vida.apanhei, 1)
	var died := _count(player_vida.morri)
	_hit_player()
	_hit_player()
	player_vida.receber_dano(-5, player.global_position)
	assert_int(player_vida.vida_atual).is_equal(0)
	assert_int(hurt[0]).is_equal(0)
	assert_int(died[0]).is_equal(0)            # morri não repete
	assert_int(player.state).is_equal(Player.States.DEAD)
	await arena.frames(2)
	assert_bool(player.pain_shape.disabled).is_true()   # PainBox desligada


func test_player_dead_ignores_input() -> void:
	player_vida.matar()
	await arena.frames(3)
	var x0 := player.global_position.x
	Input.action_press("move-right")
	Input.action_press("move-jump")
	await arena.frames(30)
	assert_int(player.state).is_equal(Player.States.DEAD)
	assert_float(absf(player.global_position.x - x0)).is_less(1.0)
	assert_bool(player.is_on_floor()).is_true()


func test_player_hitkill_skips_hurt() -> void:
	var hurt := _count(player_vida.apanhei, 1)
	var died := _count(player_vida.morri)
	player_vida.matar()
	player_vida.matar()                        # duas vezes: morre uma só
	assert_int(player_vida.vida_atual).is_equal(0)
	assert_bool(player.is_dead).is_true()
	assert_int(hurt[0]).is_equal(0)
	assert_int(died[0]).is_equal(1)


func test_player_pain_box_overlap_causes_damage() -> void:
	var area := _spawn_hitbox(player.global_position + Vector2(-4, -7))
	var hit := await arena.wait_until(
		func() -> bool: return player_vida.vida_atual < player_vida.VIDA_Max, 30)
	assert_bool(hit).is_true()
	assert_int(player_vida.vida_atual).is_equal(player_vida.VIDA_Max - 1)
	assert_int(player.state).is_equal(Player.States.HURT)
	area.queue_free()


func test_player_own_hitbox_does_not_hurt_himself() -> void:
	var own := Area2D.new()
	player.add_child(own)
	player_vida._on_pain_box_area_entered(own)
	assert_int(player_vida.vida_atual).is_equal(player_vida.VIDA_Max)
	assert_int(player.state).is_not_equal(Player.States.HURT)


# =====================================================================
#                               BOSS
# =====================================================================
func test_boss_starts_with_full_health() -> void:
	assert_int(boss_vida.vida_atual).is_equal(boss_vida.VIDA_Max*3)
	assert_bool(boss_vida.morto).is_false()
	assert_int(boss.state).is_not_equal(Boss.State.DEAD)


func test_boss_takes_damage_and_enters_hurt() -> void:
	var hurt := _count(boss_vida.apanhei, 1)
	var died := _count(boss_vida.morri)
	_hit_boss()
	assert_int(boss_vida.vida_atual).is_equal(boss_vida.VIDA_Max*3 - 1)
	assert_int(boss.state).is_equal(Boss.State.HURT)
	assert_int(hurt[0]).is_equal(1)
	assert_int(died[0]).is_equal(0)


func test_boss_has_no_knockback() -> void:
	var x0 := boss.global_position.x
	_hit_boss()
	assert_float(boss.velocity.x).is_equal(0.0)
	await arena.frames(15)                     # dentro do HURT (0.3s)
	assert_float(absf(boss.global_position.x - x0)).is_less(0.5)


func test_boss_never_gains_health() -> void:
	_hit_boss()
	var hp: int = boss_vida.vida_atual
	for i in 240:                              # passa por HURT -> CHASE
		await arena.frames(1)
		assert_int(boss_vida.vida_atual).is_less_equal(hp)
	assert_int(boss_vida.vida_atual).is_equal(hp)


func test_boss_negative_or_zero_damage_does_not_heal() -> void:
	_hit_boss()
	var hp: int = boss_vida.vida_atual
	boss_vida.receber_dano(-1, boss.global_position)
	boss_vida.receber_dano(0, boss.global_position)
	assert_int(boss_vida.vida_atual).is_equal(hp)


func test_boss_does_not_heal_when_fleeing() -> void:
	# deixa o boss 1 golpe acima do limite de FLEE (independe do VIDA_Max)
	boss_vida.vida_atual = floori(boss_vida.VIDA_Max * Boss.LOW_HP_RATIO) + 1
	_hit_boss()                                # vira "vida baixa" -> FLEE depois do HURT
	var hp: int = boss_vida.vida_atual
	var fled := await arena.wait_until(func() -> bool: return boss.state == Boss.State.FLEE, 90)
	assert_bool(fled).is_true()
	await arena.frames(120)
	assert_int(boss_vida.vida_atual).is_equal(hp)


func test_boss_dies_when_health_reaches_zero() -> void:
	var died := _count(boss_vida.morri)
	var finished := _count(boss.died)
	for i in boss_vida.VIDA_Max*3:
		_hit_boss()
	assert_int(boss_vida.vida_atual).is_equal(0)
	assert_bool(boss_vida.morto).is_true()
	assert_int(boss.state).is_equal(Boss.State.DEAD)
	assert_int(died[0]).is_equal(1)
	# fade de 1s -> `died` -> queue_free
	var done := await arena.wait_until(func() -> bool: return finished[0] == 1, 120)
	assert_bool(done).is_true()
	await arena.frames(3)
	assert_bool(is_instance_valid(boss)).is_false()


func test_boss_dead_cannot_be_hurt_again() -> void:
	for i in boss_vida.VIDA_Max*3:
		_hit_boss()
	var hurt := _count(boss_vida.apanhei, 1)
	var died := _count(boss_vida.morri)
	_hit_boss()
	boss_vida.receber_dano(-3, boss.global_position)
	assert_int(boss_vida.vida_atual).is_equal(0)
	assert_int(hurt[0]).is_equal(0)
	assert_int(died[0]).is_equal(0)
	assert_int(boss.state).is_equal(Boss.State.DEAD)
	await arena.frames(2)
	assert_bool(boss.pain_shape.disabled).is_true()


func test_boss_pain_box_overlap_causes_damage() -> void:
	var area := _spawn_hitbox(boss.global_position + Vector2(0, -14))
	var hit := await arena.wait_until(
		func() -> bool: return boss_vida.vida_atual < boss_vida.VIDA_Max*3, 30)
	assert_bool(hit).is_true()
	assert_int(boss_vida.vida_atual).is_equal(boss_vida.VIDA_Max*3 - 1)
	assert_int(boss.state).is_equal(Boss.State.HURT)
	area.queue_free()


func test_boss_own_beam_does_not_hurt_boss() -> void:
	var own := Area2D.new()
	boss.add_child(own)
	boss_vida._on_pain_box_area_entered(own)
	assert_int(boss_vida.vida_atual).is_equal(boss_vida.VIDA_Max*3)
	assert_int(boss.state).is_not_equal(Boss.State.HURT)
