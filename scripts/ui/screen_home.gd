extends Control

func _init() -> void: # NOTE: important for consistent ui behaviour between editor and build
	hide()

func enter():
	show()

func exit():
	hide()

func open_adventure():
	GameState.set_adventure_mode()
	%Navigator.switch_to(Globals.Screen.LEVELS)

func open_options():
	%Navigator.switch_to(Globals.Screen.OPTIONS)

func quit():
	get_tree().quit()
