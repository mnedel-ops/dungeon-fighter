extends Control
## Tela de loading: carrega GameFlow.next_scene_path em thread e entra na cena.
## Fica no mínimo MIN_TIME na tela (senão pisca); se a cena não carrega, volta ao menu.

const MIN_TIME := 0.6

@export var progress_bar : ProgressBar

var target_path: String = ""
var elapsed := 0.0
var finished := false


func _ready() -> void:
	target_path = GameFlow.next_scene_path
	if target_path.is_empty():
		target_path = GameFlow.MATCH
	progress_bar.value = 0.0
	var err := ResourceLoader.load_threaded_request(target_path)
	if err != OK:
		push_warning("Loading: não consegui pedir %s (erro %d)" % [target_path, err])
		_fail()


func _process(delta: float) -> void:
	if finished:
		return
	elapsed += delta
	var progress: Array = []
	var status := ResourceLoader.load_threaded_get_status(target_path, progress)
	match status:
		ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			if not progress.is_empty():
				progress_bar.value = maxf(progress_bar.value, progress[0] * 100.0)
		ResourceLoader.THREAD_LOAD_LOADED:
			progress_bar.value = 100.0
			if elapsed >= MIN_TIME:
				_enter()
		_:  # FAILED / INVALID_RESOURCE
			_fail()


func _enter() -> void:
	finished = true
	GameFlow.change_to(get_tree(), target_path)


func _fail() -> void:
	finished = true
	push_warning("Loading: falhou ao carregar %s" % target_path)
	GameFlow.change_to(get_tree(), GameFlow.MENU)
