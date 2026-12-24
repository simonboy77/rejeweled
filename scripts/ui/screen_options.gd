extends Control

func _init() -> void: # NOTE: important for consistent ui behaviour between editor and build
	hide()

func enter():
	show()

func exit():
	hide()

func show_test_levels():
	GameState.set_test_mode()
	%Navigator.switch_to(Globals.Screen.LEVELS)
