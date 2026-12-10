extends Control

func _init() -> void:
	hide()

func start_level():
	GameState.level = LevelList.level_9
	%Navigator.switch_to(Globals.Screen.Board)

func quit():
	get_tree().quit()
