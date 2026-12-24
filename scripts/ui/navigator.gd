extends Node

const startScreen = Globals.Screen.HOME

# NOTE: each screen script needs to implement enter and exit
var screenNodes: Array[Node] = []
var screenTree:  Array[Globals.Screen] = [ startScreen ]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	screenNodes.clear()
	screenNodes.resize(Globals.Screen.size())
	
	screenNodes[Globals.Screen.HOME   ] = $Screen_Home
	screenNodes[Globals.Screen.BOARD  ] = $Screen_Board
	screenNodes[Globals.Screen.LEVELS ] = $Screen_Levels
	screenNodes[Globals.Screen.OPTIONS] = $Screen_Options
	screenNodes[Globals.Screen.TEST   ] = $Screen_Test
	
	for screenIndex in screenNodes.size():
		if screenIndex != startScreen:
			screenNodes[screenIndex].exit()
	
	screenNodes[startScreen].enter()

func get_current_screen_id():    return screenTree[max((screenTree.size() - 1), 0)]
func get_current_screen_node():  return screenNodes[get_current_screen_id()]

func get_previous_screen_id():   return screenTree[max((screenTree.size() - 2), 0)]
func get_previous_screen_node(): return screenNodes[get_previous_screen_id()]
func has_previous_screen():      return (screenTree.size() > 1)

func switch_to(screenId):
	if screenId != get_current_screen_id():
		if screenId != get_previous_screen_id():
			screenTree.push_back(screenId)
			screenNodes[get_previous_screen_id()].exit()
			screenNodes[get_current_screen_id() ].enter()
		else:
			back()

func back():
	if has_previous_screen():
		screenNodes[get_current_screen_id() ].exit()
		screenNodes[get_previous_screen_id()].enter()
		screenTree.pop_back()
	else:
		get_tree().quit()
