extends RefCounted
class_name GameFlow
## Fluxo do jogo (sem seletor de fase/personagem):
##   Start -> Menu principal -> [Play] -> Loading -> Partida -> Vitória | Derrota
##
## Toda troca de cena passa por GameFlow.change_to(). Nos testes dá pra trocar o
## "trocador" (set_scene_changer) e checar para onde o jogo iria, sem trocar de cena de verdade.

const START := "res://User Interface/ui_playmenu.tscn"
const MENU := "res://User Interface/ui_menu.tscn"
const SETTINGS := "res://User Interface/ui_settings.tscn"
const CREDITS := "res://User Interface/ui_credits.tscn"
const LOADING := "res://User Interface/ui_loading.tscn"
const MATCH := "res://match_scene.tscn"
const VICTORY := "res://User Interface/screen_victory.tscn"
const DEFEAT := "res://User Interface/screen_defeat.tscn"

## Cena que a tela de loading carrega em seguida
static var next_scene_path: String = MATCH

static var _scene_changer: Callable = Callable()


## Troca de cena (ou chama o trocador de teste, se houver)
static func change_to(tree: SceneTree, path: String) -> void:
	if _scene_changer.is_valid():
		_scene_changer.call(path)
		return
	tree.change_scene_to_file(path)


## Passa pela tela de loading antes de ir para `path` (padrão: partida)
static func load_then_go(tree: SceneTree, path: String = MATCH) -> void:
	next_scene_path = path
	change_to(tree, LOADING)


## Tela final conforme o resultado da partida
static func outcome_scene(player_won: bool) -> String:
	return VICTORY if player_won else DEFEAT


static func set_scene_changer(changer: Callable) -> void:
	_scene_changer = changer


static func reset() -> void:
	_scene_changer = Callable()
	next_scene_path = MATCH
