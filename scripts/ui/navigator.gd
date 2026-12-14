extends Node

const startScreen = Globals.Screen.HOME

var screenNodes: Array[Node] = []
var screenTree:  Array[Globals.Screen] = [ startScreen ]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	screenNodes.clear()
	screenNodes.resize(Globals.Screen.size())
	
	screenNodes[Globals.Screen.HOME   ] = $Screen_Home
	screenNodes[Globals.Screen.BOARD  ] = $Screen_Board
	screenNodes[Globals.Screen.LEVELS ] = $Screen_Levels
	screenNodes[Globals.Screen.TEST   ] = $Screen_Test
	
	for screenIndex in screenNodes.size():
		if screenIndex == startScreen:
			screenNodes[screenIndex].show()
		else:
			screenNodes[screenIndex].hide()

func get_current_screen_id():    return screenTree[max((screenTree.size() - 1), 0)]
func get_current_screen_node():  return screenNodes[get_current_screen_id()]

func get_previous_screen_id():   return screenTree[max((screenTree.size() - 2), 0)]
func get_previous_screen_node(): return screenNodes[get_previous_screen_id()]
func has_previous_screen():      return (screenTree.size() > 1)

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
		Globals.Screen.HOME:
			screenNodes[Globals.Screen.HOME].show()
		Globals.Screen.BOARD:
			screenNodes[Globals.Screen.BOARD].show()
			
			await get_tree().process_frame # NOTE: let container layout build-up first
			screenNodes[Globals.Screen.BOARD].Board.load_level()
		Globals.Screen.LEVELS:
			screenNodes[Globals.Screen.LEVELS].show()
			
			await get_tree().process_frame # NOTE: let container layout build-up first
			screenNodes[Globals.Screen.LEVELS].load_level_select()

func exit_screen(screenId):
	match screenId:
		Globals.Screen.HOME:
			screenNodes[Globals.Screen.HOME].hide()
		Globals.Screen.BOARD:
			screenNodes[Globals.Screen.BOARD].Board.reset()
			screenNodes[Globals.Screen.BOARD].hide();
		Globals.Screen.LEVELS:
			screenNodes[Globals.Screen.LEVELS].hide()
