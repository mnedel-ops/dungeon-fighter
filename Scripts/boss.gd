extends CharacterBody2D
class_name Boss

@onready var player: Player = get_tree().current_scene.get_node("Player")
@onready var hit_box: CollisionShape2D = $Node2D/HitBox/HitBox           # SMART_BEAM
@onready var attack_box: CollisionShape2D = get_node_or_null("Node2D/AttackBox/AttackBox") # ATTACK (corpo a corpo) - criar na cena
@onready var vida: Node = $Node   # node com vida.gd (dica: renomeie para "Vida" na cena)
@onready var label: Label = $Label

# ---------- Movimento ----------
const SPEED := 16.0
const FLEE_SPEED := SPEED * 2

# ---------- Distâncias ----------
const BEAM_RANGE := 75.0                      # alcance do SMART_BEAM (shape 66.5 + offset -41.75)
const BEAM_EXIT_RANGE := BEAM_RANGE * 1.25    # histerese: evita piscar CHASE/ACT
const CLOSE_X := 32.0                         # "perto" lado a lado
const CLOSE_Y := 40.0                         # "perto" em cima (ou embaixo) do boss
const CLOSE_EXIT_MULT := 1.5                  # histerese do "perto"
const FLEE_SAFE_DISTANCE := 160.0             # FLEE para de correr acima disso

# ---------- Vida ----------
const LOW_HP_RATIO := 0.34                    # vida <= 34% -> FLEE (com VIDA_Max 3 = 1 de vida)

# ---------- Tempos ----------
const CLOSE_LIMIT := 3.0          # segundos perto até INTELLECT_EAT
const EAT_WINDUP := 1.0           # telegrafia do hitkill (player pode escapar)
const ATTACK_TIME := 0.4          # hitbox do ATTACK ligada
const ATTACK_COOLDOWN := 0.6      # pausa entre ATTACKs
const MID_REST_TIME := Vector2(0.6, 1.2)
const BEAM_TIME := Vector2(1.5, 2.0)

enum State { CHASE, ACT, MANUP, FLEE }
enum Action { REST, ATTACK, INTELLECT_EAT, SMART_BEAM }

# Ações sorteadas quando player está no alcance do beam mas NÃO perto
const MID_ACTIONS := [Action.SMART_BEAM, Action.REST]

var state: State = State.CHASE
var action: Action = Action.REST
var action_timer := 0.0
var close_timer := 0.0
var direction: int = 1  # 1 = player à esquerda (sprite original), -1 = à direita


func _ready() -> void:
	hit_box.set_deferred("disabled", true)
	if attack_box:
		attack_box.set_deferred("disabled", true)
	else:
		push_warning("Boss: falta Node2D/AttackBox/AttackBox (hitbox do ATTACK)")


func _physics_process(delta: float) -> void:
	if not is_instance_valid(player):  # player morreu (queue_free)
		return

	if not is_on_floor():
		velocity += get_gravity() * delta

	var dist := global_position.distance_to(player.global_position)

	# vida baixa -> FLEE, de qualquer estado (não volta)
	if state != State.FLEE and _is_low_hp():
		_enter_flee()

	match state:
		State.CHASE: _state_chase(dist)
		State.ACT:   _state_act(delta, dist)
		State.MANUP: _state_manup(delta, dist)
		State.FLEE:  _state_flee(dist)

	move_and_slide()
	label.text = "%s | %s" % [State.find_key(state), Action.find_key(action)]


# ================= CHASE: anda até o player =================
func _state_chase(dist: float) -> void:
	_face_player()
	if _is_close():
		_enter_manup()
	elif dist <= BEAM_RANGE:
		_enter_act()
	else:
		velocity.x = -direction * SPEED


# ================= ACT: player no alcance do beam, sorteia ação e fica nela =================
func _enter_act() -> void:
	state = State.ACT
	velocity.x = 0.0
	_face_player()  # trava o lado durante a ação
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


# ================= MANUP: parado, bate com ATTACK; muito tempo perto -> INTELLECT_EAT =================
func _enter_manup() -> void:
	state = State.MANUP
	velocity.x = 0.0
	close_timer = 0.0
	_face_player()
	_start_action(Action.ATTACK, ATTACK_TIME)


func _state_manup(delta: float, dist: float) -> void:
	velocity.x = 0.0

	if not _is_close(true):    # player se afastou (cancela até o INTELLECT_EAT em windup)
		_end_action()
		close_timer = 0.0
		if dist <= BEAM_RANGE:
			_enter_act()
		else:
			state = State.CHASE
		return

	close_timer += delta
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
		player_vida.vida_atual = 0
		player_vida.morri.emit()


# ================= FLEE: vida baixa, foge do player =================
func _enter_flee() -> void:
	_end_action()
	action = Action.REST
	state = State.FLEE


func _state_flee(dist: float) -> void:
	_face_player()
	if dist < FLEE_SAFE_DISTANCE:
		velocity.x = direction * FLEE_SPEED   # direction=1 (player à esq.) -> foge p/ direita
	else:
		velocity.x = 0.0
	# TODO: boss encurralado na parede -> voltar a MANUP / pular


# ================= Ações =================
func _start_action(new_action: Action, duration: float) -> void:
	action = new_action
	action_timer = duration
	match new_action:
		Action.SMART_BEAM:
			hit_box.set_deferred("disabled", false)
		Action.ATTACK:
			if attack_box:
				attack_box.set_deferred("disabled", false)
		Action.INTELLECT_EAT:
			pass  # TODO: animação/som de telegrafia
		Action.REST:
			pass


func _end_action() -> void:
	hit_box.set_deferred("disabled", true)
	if attack_box:
		attack_box.set_deferred("disabled", true)


# ================= Helpers =================
# "Perto" = lado a lado OU em cima do boss. exit=true usa margem maior (histerese).
func _is_close(exit := false) -> bool:
	var m := CLOSE_EXIT_MULT if exit else 1.0
	var d := player.global_position - global_position
	return absf(d.x) <= CLOSE_X * m and absf(d.y) <= CLOSE_Y * m


func _is_low_hp() -> bool:
	return float(vida.vida_atual) / vida.VIDA_Max <= LOW_HP_RATIO


func _face_player() -> void:
	direction = 1 if global_position.x > player.global_position.x else -1
	if scale.x != direction:
		scale.x = direction
