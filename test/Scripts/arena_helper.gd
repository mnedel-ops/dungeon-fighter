extends RefCounted
## Arena mínima para os testes: chão + Player (+ Boss).
## Boss faz get_tree().current_scene.get_node("Player"), então a arena vira current_scene
## ANTES de Player/Boss entrarem na árvore.
## (Não termina em _test.gd nem começa com test_, então o GdUnit não trata como suíte.)

const PLAYER_SCENE := preload("res://ENTITIES/Characters/player.tscn")
const BOSS_SCENE := preload("res://ENTITIES/Characters/Boss.tscn")
const ACTIONS := ["move-left", "move-right", "move-jump", "move-dash", "attack", "move-crouch"]

var tree: SceneTree
var root: Node2D
var player: Player
var boss: Boss


func _init(p_tree: SceneTree) -> void:
	tree = p_tree


## immortal_player: desliga a PainBox do player (beam do boss não atrapalha testes de estado do boss).
## matar() continua funcionando, pois não passa pela PainBox.
func build(player_x := 0.0, with_boss := false, boss_x := 200.0, immortal_player := false) -> void:
	root = Node2D.new()
	root.name = "TestArena"
	tree.root.add_child(root)
	tree.current_scene = root

	# chão: topo em y = 0
	var floor_body := StaticBody2D.new()
	var floor_shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(4000, 20)
	floor_shape.shape = rect
	floor_shape.position = Vector2(0, 10)
	floor_body.add_child(floor_shape)
	root.add_child(floor_body)

	player = PLAYER_SCENE.instantiate() as Player
	player.name = "Player"
	player.position = Vector2(player_x, -1)
	root.add_child(player)
	if immortal_player:
		player.pain_shape.set_deferred("disabled", true)

	if with_boss:
		boss = BOSS_SCENE.instantiate() as Boss
		boss.name = "Boss"
		boss.position = Vector2(boss_x, -1)
		root.add_child(boss)


## espera n frames de física
func frames(n: int) -> void:
	for i in n:
		await tree.physics_frame


## espera a condição ficar true (máx. max_frames). Retorna se ficou true.
func wait_until(cond: Callable, max_frames := 300) -> bool:
	for i in max_frames:
		if cond.call():
			return true
		await tree.physics_frame
	return cond.call()


func release_all() -> void:
	for a in ACTIONS:
		Input.action_release(a)


## espera fades de morte terminarem (evita corrotina órfã), solta inputs, libera a arena
func teardown() -> void:
	release_all()
	if is_instance_valid(player) and player.is_dead:
		await frames(55)   # fade do player = 0.8s
	if is_instance_valid(boss) and boss.state == Boss.State.DEAD:
		await frames(70)   # fade do boss = 1.0s
	if is_instance_valid(root):
		root.queue_free()
		await tree.process_frame
