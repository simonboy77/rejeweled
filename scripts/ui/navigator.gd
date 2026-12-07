extends Node

const startScreen = Globals.Screen.Home

var screenNodes: Array[Node] = []
var screenTree:  Array[Globals.Screen] = [ startScreen ]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	screenNodes.clear()
	screenNodes.resize(Globals.Screen.size())
	
	screenNodes[Globals.Screen.Home   ] = $Screen_Home
	screenNodes[Globals.Screen.Board  ] = $Screen_Board
	screenNodes[Globals.Screen.Test   ] = $Screen_Test

	for screenNode in screenNodes:
		screenNode.hide() # NOTE: start with all screens hidden
	
	screenNodes[startScreen].show()

func get_current_screen_id():    return screenTree[max((screenTree.size() - 1), 0)]
func get_current_screen_node():  return screenNodes[get_current_screen_id()]

func get_previous_screen_id():   return screenTree[max((screenTree.size() - 2), 0)]
func get_previous_screen_node(): return screenNodes[get_previous_screen_id()]
func has_previous_screen():      return (screenTree.size() > 1)

# TODO: a way pass variables to a screen thats being opened, like:
# func enter_board(level)

func switch_to(screenId):
	if screenId != get_current_screen_id():
		if screenId != get_previous_screen_id():
			screenTree.push_back(screenId)
			exit_screen(get_previous_screen_id())
			enter_screen(get_current_screen_id())
		else:
			back()

func back():
	if has_previous_screen():
		exit_screen(get_current_screen_id())
		enter_screen(get_previous_screen_id())
		screenTree.pop_back()
	else:
		get_tree().quit()

# NOTE: below are internal functions, only the above functions should be called from outside this script

func enter_screen(screenId):
	match screenId:
		Globals.Screen.Home:
			screenNodes[Globals.Screen.Home].show()
		Globals.Screen.Board:
			$Screen_Board/Board.load_level()
			screenNodes[Globals.Screen.Board].show()

func exit_screen(screenId):
	match screenId:
		Globals.Screen.Home:
			screenNodes[Globals.Screen.Home].hide()
		Globals.Screen.Board:
			$Screen_Board/Board.reset()
			screenNodes[Globals.Screen.Board].hide();
