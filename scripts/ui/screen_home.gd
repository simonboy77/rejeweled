extends CanvasLayer

func start_level():
	GameState.level = LevelList.level_7
	%Navigator.switch_to(Globals.Screen.Board)

func quit():
	get_tree().quit()
