extends CanvasLayer

func start_level():
	GameState.level = LevelList.level_10
	%Navigator.switch_to(Globals.Screen.Board)

func quit():
	get_tree().quit()
