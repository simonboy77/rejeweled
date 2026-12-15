extends Control

func _init() -> void: # NOTE: important for consistent ui behaviour between editor and build
	hide()

func enter():
	show()

func exit():
	hide()

func start_adventure():
	%Navigator.switch_to(Globals.Screen.LEVELS)

func quit():
	get_tree().quit()
