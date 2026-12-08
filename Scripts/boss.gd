extends CharacterBody2D
class_name Boss

signal died   # emitido depois do fade de morte (ligar na tela de vitória)

@onready var player: Player = _find_player()
@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var hit_box: CollisionShape2D = $Node2D/HitBox/HitBox           # SMART_BEAM
@onready var attack_box: CollisionShape2D = $Node2D/AttackBox/AttackBox   # ATTACK (corpo a corpo)
@onready var pain_box: Area2D = $PainBox
@onready var pain_shape: CollisionShape2D = $PainBox/PainBox2
@onready var vida: Vida_Componente = $Vida   # node com vida.gd
@onready var label: Label = $Label

@onready var animation_player: AnimationPlayer = $AnimationPlayer

# ---------- Movimento ----------
const SPEED := 16.0
const FLEE_SPEED := SPEED * 2
const MANUP_SPEED := SPEED * 2.5              # investida: mais rápido que o player andando (32)

# ---------- Distâncias ----------
const BEAM_RANGE := 75.0                      # alcance do SMART_BEAM (shape 66.5 + offset -41.75)
const BEAM_EXIT_RANGE := BEAM_RANGE * 1.25    # histerese: evita piscar CHASE/ACT
const CLOSE_X := 32.0                         # "perto" lado a lado
const CLOSE_Y := 40.0                         # "perto" em cima (ou embaixo) do boss
const CLOSE_EXIT_MULT := 1.5                  # histerese do "perto"
const MELEE_REACH := 20.0                     # distância X em que o AttackBox já acerta o player
const FLEE_SAFE_DISTANCE := 160.0             # FLEE para de correr acima disso

# ---------- Vida ----------
const LOW_HP_RATIO := 0.34                    # vida <= 34% -> FLEE (com VIDA_Max 3 = 1 de vida)

# ---------- Tempos ----------
const CLOSE_LIMIT := 2.0          # segundos colado no boss até INTELLECT_EAT
const EAT_WINDUP := 3.0           # tempo escurecendo antes do hitkill (player pode escapar)
const ATTACK_TIME := 0.4          # hitbox do ATTACK ligada
const ATTACK_COOLDOWN := 0.6      # pausa entre ATTACKs
const MID_REST_TIME := Vector2(0.6, 1.2)
const BEAM_TIME := Vector2(1.5, 2.0)
const HURT_TIME := 0.3            # boss fica atordoado (sem knockback)
const DEATH_FADE_TIME := 1.0

# ---------- Devorar intelecto: escuridão (tudo escuro, menos os olhos do boss) ----------
const DARK_MAX_ALPHA := 0.94      # escuridão no fim do windup
const DARK_FADE_OUT := 0.3        # clareia depois do golpe / se for cancelado
const DARK_HALF_SIZE := 1500.0    # metade do lado do retângulo escuro (cobre a arena)
const EYES_SHADER := """
shader_type canvas_item;
// mostra só os pixels brancos do sprite (os olhos), o resto fica transparente
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float white = step(0.85, min(c.r, min(c.g, c.b)));
	COLOR = vec4(1.0, 1.0, 1.0, c.a * white);
}
"""

enum State { CHASE, ACT, MANUP, FLEE, HURT, DEAD }
enum Action { REST, ATTACK, INTELLECT_EAT, SMART_BEAM }

# Ações sorteadas quando player está no alcance do beam mas NÃO perto
const MID_ACTIONS := [Action.SMART_BEAM, Action.REST]

var state: State = State.CHASE
var action: Action = Action.REST
var action_timer := 0.0
var close_timer := 0.0
var hurt_timer := 0.0
var direction: int = 1  # 1 = player à esquerda (sprite original), -1 = à direita

var darkness: Polygon2D   # cobre a arena de preto (criado em _build_darkness)
var eyes: Sprite2D        # cópia do sprite do boss que só mostra os olhos, acima da escuridão
var dark_tween: Tween
var dark_on := false


# Player da partida: irmão do boss. Usa current_scene; se ainda não setado, o parent.
func _find_player() -> Player:
	var scene := get_tree().current_scene
	if scene and scene.has_node("Player"):
		return scene.get_node("Player")
	return get_parent().get_node_or_null("Player")


func _ready() -> void:
	vida.definir_maximo(vida.VIDA_Max * 3)   # boss tem 3x a vida; barra acompanha
	hit_box.set_deferred("disabled", true)
	attack_box.set_deferred("disabled", true)

	# Boss.tscn não liga PainBox -> Vida; liga aqui
	if not pain_box.area_entered.is_connected(vida._on_pain_box_area_entered):
		pain_box.area_entered.connect(vida._on_pain_box_area_entered)
	vida.apanhei.connect(_on_vida_apanhei)
	vida.morri.connect(_on_vida_morri)
	_build_darkness()


func _process(_delta: float) -> void:
	# os olhos copiam textura/frame do sprite -> as animações (Devour etc.) continuam valendo
	if dark_on or darkness.visible:
		darkness.global_position = global_position
		eyes.texture = sprite_2d.texture
		eyes.hframes = sprite_2d.hframes
		eyes.vframes = sprite_2d.vframes
		eyes.frame = sprite_2d.frame
		eyes.position = sprite_2d.position
		eyes.offset = sprite_2d.offset


func _physics_process(delta: float) -> void:
	velocity += get_gravity() * delta

	# Morto, ou player morto/sumiu: só gravidade, boss parado
	if state == State.DEAD or not is_instance_valid(player) or player.is_dead:
		velocity.x = 0.0
		if state != State.DEAD:
			_end_action()
		move_and_slide()
		return

	var dist := global_position.distance_to(player.global_position)
	_face_player()   # encara o player SEMPRE, em qualquer estado

	# vida baixa -> FLEE (não interrompe HURT; HURT decide ao terminar)
	if state not in [State.FLEE, State.HURT] and _is_low_hp():
		_enter_flee()

	match state:
		State.CHASE: _state_chase(dist)
		State.ACT:   _state_act(delta, dist)
		State.MANUP: _state_manup(delta, dist)
		State.FLEE:  _state_flee(dist)
		State.HURT:  _state_hurt(delta)

	move_and_slide()
	label.text = "%s | %s" % [State.find_key(state), Action.find_key(action)]


# ================= CHASE: anda até o player =================
func _state_chase(dist: float) -> void:
	if _is_close():
		_enter_manup()
	elif dist <= BEAM_RANGE:
		_enter_act()
	else:
		animation_player.play("BossAnim/Walk")
		velocity.x = -direction * SPEED


# ================= ACT: player no alcance do beam, sorteia ação e fica nela =================
func _enter_act() -> void:
	state = State.ACT
	velocity.x = 0.0
	var next: Action = MID_ACTIONS.pick_random()
	match next:
		Action.SMART_BEAM: _start_action(next, randf_range(BEAM_TIME.x, BEAM_TIME.y))
		_:                 _start_action(next, randf_range(MID_REST_TIME.x, MID_REST_TIME.y))


func _state_act(delta: float, dist: float) -> void:
	velocity.x = 0.0

	if _is_close():            # player encostou: interrompe e vai bater
		_end_action()
		_enter_manup()
		return

	action_timer -= delta
	if action_timer > 0.0:
		return

	_end_action()
	if dist > BEAM_EXIT_RANGE:
		state = State.CHASE
	else:
		_enter_act()           # player ainda no alcance: sorteia outra


# ================= MANUP: vai pra cima do player e bate corpo a corpo =================
# Anda até encostar (MELEE_REACH). Só bate depois de encostar. ATTACK e a telegrafia do
# INTELLECT_EAT são "comprometidos": boss fica parado até terminar. Muito tempo perto -> EAT.
func _enter_manup() -> void:
	animation_player.play("BossAnim/Manup")
	state = State.MANUP
	velocity.x = 0.0
	close_timer = 0.0
	_start_action(Action.REST, 0.0)   # sem soco no ar: primeiro anda até o player


func _state_manup(delta: float, dist: float) -> void:
	if not _is_close(true):    # player se afastou (cancela até o INTELLECT_EAT em windup)
		velocity.x = 0.0
		_end_action()
		close_timer = 0.0
		if dist <= BEAM_RANGE:
			_enter_act()
		else:
			state = State.CHASE
		return

	close_timer += delta

	# 2s colado no boss -> começa a escurecer (cooldown/andar não atrasa; ATTACK em curso termina antes)
	if action == Action.REST and close_timer >= CLOSE_LIMIT:
		velocity.x = 0.0
		_start_action(Action.INTELLECT_EAT, EAT_WINDUP)
		return

	var committed := action in [Action.ATTACK, Action.INTELLECT_EAT]
	if not committed and not _in_melee_reach():
		velocity.x = -direction * MANUP_SPEED   # vai pra cima do player (cooldown espera)
		return

	velocity.x = 0.0
	action_timer -= delta
	if action_timer > 0.0:
		return

	var finished := action
	_end_action()

	match finished:
		Action.INTELLECT_EAT:
			_resolve_intellect_eat()
			close_timer = 0.0
			_start_action(Action.REST, ATTACK_COOLDOWN)
		Action.ATTACK:
			_start_action(Action.REST, ATTACK_COOLDOWN)
		_: # REST
			if close_timer >= CLOSE_LIMIT:
				_start_action(Action.INTELLECT_EAT, EAT_WINDUP)
			else:
				_start_action(Action.ATTACK, ATTACK_TIME)


func _resolve_intellect_eat() -> void:
	# hitkill só acerta se player AINDA estiver perto no fim da telegrafia
	if not _is_close(true):
		return
	var player_vida := player.get_node_or_null("Vida")
	if player_vida:
		player_vida.matar()


# ================= FLEE: vida baixa, foge do player =================
func _enter_flee() -> void:
	_end_action()
	action = Action.REST
	state = State.FLEE
	animation_player.play("BossAnim/Flee")


func _state_flee(dist: float) -> void:
	if dist < FLEE_SAFE_DISTANCE:
		velocity.x = direction * FLEE_SPEED   # direction=1 (player à esq.) -> foge p/ direita
	else:
		velocity.x = 0.0
	# TODO: boss encurralado na parede -> voltar a MANUP / pular


# ================= HURT: levou dano, atordoa rapidinho (sem knockback) =================
func _on_vida_apanhei(_origem: Vector2) -> void:
	if state == State.DEAD:
		return
	_end_action()               # cancela beam/ataque/INTELLECT_EAT em andamento
	action = Action.REST
	close_timer = 0.0
	velocity.x = 0.0
	state = State.HURT
	hurt_timer = HURT_TIME

	# flash vermelho
	sprite_2d.modulate = Color(1.0, 0.4, 0.4)
	create_tween().tween_property(sprite_2d, "modulate", Color.WHITE, HURT_TIME)


func _state_hurt(delta: float) -> void:
	velocity.x = 0.0
	hurt_timer -= delta
	if hurt_timer > 0.0:
		return
	# acabou o atordoamento: vida baixa -> foge, senão volta a perseguir (CHASE reencaixa em ACT/MANUP)
	if _is_low_hp():
		_enter_flee()
	else:
		state = State.CHASE


# ================= DEAD =================
func _on_vida_morri() -> void:
	if state == State.DEAD:
		return
	_end_action()
	action = Action.REST
	state = State.DEAD
	velocity.x = 0.0
	pain_shape.set_deferred("disabled", true)  # não leva mais dano
	label.text = "DEAD"
	animation_player.play("BossAnim/Die")
	var tween := create_tween()
	tween.tween_property(sprite_2d, "modulate:a", 0.0, DEATH_FADE_TIME)
	await tween.finished
	died.emit()
	queue_free()


# ================= Ações =================
func _start_action(new_action: Action, duration: float) -> void:
	action = new_action
	action_timer = duration
	match new_action:
		Action.SMART_BEAM:
			hit_box.set_deferred("disabled", false)
			animation_player.play("BossAnim/SmartBeam")
		Action.ATTACK:
			attack_box.set_deferred("disabled", false)
			animation_player.play("BossAnim/Atk")
		Action.INTELLECT_EAT:
			animation_player.play("BossAnim/Devour")
			_start_darkness(duration)
		Action.REST:
			pass


func _end_action() -> void:
	hit_box.set_deferred("disabled", true)
	attack_box.set_deferred("disabled", true)
	animation_player.play("BossAnim/Idle")
	_stop_darkness()


# ================= Escuridão do INTELLECT_EAT =================
func _build_darkness() -> void:
	darkness = Polygon2D.new()
	darkness.top_level = true            # não herda o espelhamento do boss
	darkness.z_index = 100
	darkness.z_as_relative = false
	var h := DARK_HALF_SIZE
	darkness.polygon = PackedVector2Array([Vector2(-h, -h), Vector2(h, -h), Vector2(h, h), Vector2(-h, h)])
	darkness.color = Color(0.0, 0.0, 0.0, 0.0)
	darkness.visible = false
	add_child(darkness)

	eyes = Sprite2D.new()                # filho do boss: herda posição e espelhamento
	eyes.z_index = 101                   # acima da escuridão
	eyes.z_as_relative = false
	eyes.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var shader := Shader.new()
	shader.code = EYES_SHADER
	var mat := ShaderMaterial.new()
	mat.shader = shader
	eyes.material = mat
	eyes.visible = false
	add_child(eyes)


func _start_darkness(duration: float) -> void:
	if dark_tween:
		dark_tween.kill()
	dark_on = true
	darkness.visible = true
	eyes.visible = true
	darkness.color.a = 0.0
	dark_tween = create_tween()
	dark_tween.tween_property(darkness, "color:a", DARK_MAX_ALPHA, duration)   # escurece aos poucos


func _stop_darkness() -> void:
	if not dark_on:
		return
	dark_on = false
	if dark_tween:
		dark_tween.kill()
	dark_tween = create_tween()
	dark_tween.tween_property(darkness, "color:a", 0.0, DARK_FADE_OUT)
	dark_tween.tween_callback(func() -> void:
		darkness.visible = false
		eyes.visible = false)


# ================= Helpers =================
# "Perto" = lado a lado OU em cima do boss. exit=true usa margem maior (histerese).
func _is_close(exit := false) -> bool:
	var m := CLOSE_EXIT_MULT if exit else 1.0
	var d := player.global_position - global_position
	return absf(d.x) <= CLOSE_X * m and absf(d.y) <= CLOSE_Y * m


func _in_melee_reach() -> bool:
	return absf(player.global_position.x - global_position.x) <= MELEE_REACH


func _is_low_hp() -> bool:
	return float(vida.vida_atual) / vida.VIDA_Max <= LOW_HP_RATIO


func _face_player() -> void:
	direction = 1 if global_position.x > player.global_position.x else -1
	# CharacterBody2D: depois do move_and_slide() o Godot re-decompõe o transform
	# (scale.x = -1 vira rotation = PI + scale.y = -1), então ler scale.x engana
	# e o boss ficava virado para o lado errado. O eixo X do transform é confiável.
	if signf(transform.x.x) != direction:
		transform = Transform2D(Vector2(direction, 0.0), Vector2(0.0, 1.0), position)
