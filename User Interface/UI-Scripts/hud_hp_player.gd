extends ProgressBar

@export var player_ref : Player

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	value = 100
	player_ref.apanhei.connect(update)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func update() -> void:
	player_ref.vida_atual = player_ref.vida_atual - 1
	print(player_ref.vida_atual)
	value = (player_ref.vida_atual/ player_ref.vida_maxima) * 100
	print(value)
