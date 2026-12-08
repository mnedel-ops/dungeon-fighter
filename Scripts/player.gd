extends CharacterBody2D
class_name Player

signal died   # emitido depois da animação de morte (ligar na tela de derrota)
signal apanhei

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var hit_box: CollisionShape2D = $Node2D/Axe/Hitbox/HitBox
@onready var sprite_2d: Sprite2D = $Player
@onready var axe: Node2D = $Node2D
@onready var vida:Vida_Componente= $Vida

var vida_maxima :int= vida.VIDA_Max
var vida_atual :int = vida_maxima

@onready var pain_shape: CollisionShape2D = $PainBox/PainBox

const JUMP_VELOCITY = -256 - 64
const SPEED = 32.0

const DASH_DISTANCE := 48.0
const DASH_DURATION := 0.18
const DASH_SPEED := DASH_DISTANCE / DASH_DURATION

# Apanhar / knockback
const HURT_TIME := 0.4583          # = duração da animação "Apanhar"
const KNOCKBACK_SPEED := 96.0      # empurrão horizontal (px/s)
const KNOCKBACK_HOP := -80.0       # pulinho vertical
const KNOCKBACK_FRICTION := 256.0  # quanto rápido o empurrão perde força
const DEATH_FADE_TIME := 0.8

var dash_timer := 0.0
var hurt_timer := 0.0

enum States {IDLE, WALK, JUMP, FALL, DASH, ATTACK, HURT, DEAD}

var state: States = States.IDLE
var is_attacking: bool = false
var is_dashing: bool = false
var is_dead: bool = false

var sentido := 1


func _ready() -> void:
	print(vida_atual)
	hit_box.set_deferred("disabled", true)
	vida.apanhei.connect(_on_vida_apanhei)
	# vida.morri -> _on_vida_morri e PainBox -> Vida já estão ligados no player.tscn


func _physics_process(delta: float) -> void:
	# Morto / apanhando: sem input, só física
	if is_dead:
		_physics_knockback(delta)
		return
	if state == States.HURT:
		_physics_knockback(delta)
		hurt_timer -= delta
		if hurt_timer <= 0.0:
			state = States.IDLE   # estado real é recalculado no próximo frame
		return

	# Física
	var direction := Input.get_axis("move-left", "move-right")

	if direction:
		sprite_2d.scale.x = direction
		axe.scale.x = direction
		sentido = int(sign(direction))

	velocity.x = direction * SPEED
	velocity += get_gravity() * delta

	# Atualização dos estados de movimentação
	if not is_attacking and not is_dashing:

		if Input.is_action_just_pressed("move-jump") and is_on_floor():
			velocity.y = JUMP_VELOCITY
			state = States.JUMP

		elif not is_on_floor():
			if velocity.y < 0:
				state = States.JUMP
			else:
				state = States.FALL

		elif velocity.x != 0:
			state = States.WALK

		else:
			state = States.IDLE

		# Ataque
		if Input.is_action_just_pressed("attack"):
			attack()
		if Input.is_action_just_pressed("move-dash"):
			dash()

	# Animação
	if not is_attacking and not is_dashing:
		animation()
	if is_dashing:
		velocity.x = DASH_SPEED * sentido
		velocity.y = 0

		dash_timer -= delta

		if dash_timer <= 0:
			is_dashing = false
			velocity.x = 0
	else:
		velocity.x = direction * SPEED
	# Movimento
	move_and_slide()


# Física sem input: gravidade + empurrão que vai perdendo força
func _physics_knockback(delta: float) -> void:
	velocity += get_gravity() * delta
	velocity.x = move_toward(velocity.x, 0.0, KNOCKBACK_FRICTION * delta)
	move_and_slide()


func animation() -> void:
	match state:
		States.IDLE:
			animation_player.play("Idle")

		States.WALK:
			animation_player.play("walk")

		States.JUMP:
			animation_player.play("Jump")

		States.FALL:
			animation_player.play("Fall")


func attack() -> void:
	if is_attacking:
		return

	is_attacking = true
	state = States.ATTACK

	hit_box.set_deferred("disabled", false)
	animation_player.play("Ataque")


func dash() -> void:
	if is_dashing:
		return

	is_dashing = true
	state = States.DASH
	animation_player.play("Dash")
	dash_timer = DASH_DURATION


# Cancela ataque/dash em andamento (apanhar ou morrer no meio da ação)
func _cancel_actions() -> void:
	is_attacking = false
	is_dashing = false
	dash_timer = 0.0
	hit_box.set_deferred("disabled", true)


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "Dash":
		is_dashing = false

	if anim_name == "Ataque":
		is_attacking = false
		hit_box.set_deferred("disabled", true)
		# Recupera o estado de movimentação
		if not is_on_floor():
			if velocity.y < 0:
				state = States.JUMP
			else:
				state = States.FALL

		elif velocity.x != 0:
			state = States.WALK

		else:
			state = States.IDLE


# ---------- APANHAR (só o player sofre knockback) ----------
func _on_vida_apanhei(origem: Vector2) -> void:
	apanhei.emit()
	if is_dead:
		return
	_cancel_actions()
	state = States.HURT
	hurt_timer = HURT_TIME

	# empurra para o lado oposto de quem bateu
	var dir := signf(global_position.x - origem.x)
	if dir == 0.0:
		dir = -sentido
	velocity = Vector2(dir * KNOCKBACK_SPEED, KNOCKBACK_HOP)

	animation_player.play("Apanhar")

# ---------- MORRER ----------
func _on_vida_morri() -> void:
	if is_dead:
		return
	is_dead = true
	state = States.DEAD
	_cancel_actions()
	pain_shape.set_deferred("disabled", true)  # não leva mais dano

	animation_player.play("Player_Morre")  # obs.: "Morrer" está vazia no player.tscn; fade abaixo cobre
	var tween := create_tween().set_parallel(true)
	tween.tween_property(sprite_2d, "modulate:a", 0.0, DEATH_FADE_TIME)
	tween.tween_property(axe, "modulate:a", 0.0, DEATH_FADE_TIME)
	await tween.finished
	died.emit()
