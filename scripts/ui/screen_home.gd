extends Control

func _init() -> void:
	hide()

func start_level():
	GameState.level = LevelList.level_10
	%Navigator.switch_to(Globals.Screen.BOARD)

func quit():
	get_tree().quit()
