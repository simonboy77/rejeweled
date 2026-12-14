extends Control

# TODO: the level buttons should probably be a scene

func _init() -> void: # NOTE: important for consistent ui behaviour between editor and build
	hide()

func load_level_select():
	var btnGrid = $scroll/grid
	for child in btnGrid.get_children(): # NOTE: remove all grid children (peacefully)
		btnGrid.remove_child(child)
		child.queue_free()
	
	var gridWidth = btnGrid.get_rect().size.x
	var gridSpacing = btnGrid.get_theme_constant("h_separation") * (btnGrid.get_columns() - 1)
	var btnWidth = (gridWidth - gridSpacing) / btnGrid.get_columns()
	var btnSize = Vector2(btnWidth, btnWidth) # buttons are square, based on width
	
	for levelIndex in LevelList.levels.size():
		var levelButton = ReButton.new()
		levelButton.set_text("%d" % (levelIndex + 1))
		
		# TODO: this feels hacky, maybe the forum post will have get some good answers
		levelButton.set_custom_minimum_size(btnSize)
		levelButton.set_custom_maximum_size(btnSize)
		
		levelButton.set_h_size_flags(SIZE_EXPAND_FILL)
		levelButton.set_v_size_flags(SIZE_EXPAND_FILL)
		
		levelButton.pressed.connect(start_level.bind(levelIndex))
		btnGrid.add_child(levelButton)

func start_level(levelIndex):
	GameState.level = LevelList.levels[levelIndex]
	%Navigator.switch_to(Globals.Screen.BOARD)
