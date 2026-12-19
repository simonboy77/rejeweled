extends Control

# TODO: the level buttons should probably be a scene

func _init() -> void: # NOTE: important for consistent ui behaviour between editor and build
	hide()

func enter():
	show()
	
	# NOTE: let container layout build-up first so grid has correct rect
	await get_tree().process_frame
	load_level_select()

func exit():
	hide()

func load_level_select():
	var btnGrid = $ScrollContainer/GridContainer
	for child in btnGrid.get_children(): # NOTE: remove all grid children (peacefully)
		btnGrid.remove_child(child)
		child.queue_free()
	
	var gridWidth = btnGrid.get_rect().size.x
	var gridSpacing = btnGrid.get_theme_constant("h_separation") * (btnGrid.get_columns() - 1)
	var btnWidth = (gridWidth - gridSpacing) / btnGrid.get_columns()
	var btnSize = Vector2(btnWidth, btnWidth) # buttons are square, based on width
	
	for worldIndex in LevelList.get_world_count():
		for levelIndex in LevelList.get_level_count(worldIndex):
			var levelButton = ReButton.new()
			levelButton.set_text("%d" % (levelIndex + 1))
			
			# TODO: this feels hacky, maybe the forum post will have get some good answers
			levelButton.set_custom_minimum_size(btnSize)
			levelButton.set_custom_maximum_size(btnSize)
			
			levelButton.set_h_size_flags(SIZE_EXPAND_FILL)
			levelButton.set_v_size_flags(SIZE_EXPAND_FILL)
			
			levelButton.pressed.connect(start_level.bind(worldIndex, levelIndex))
			btnGrid.add_child(levelButton)

func start_level(worldIndex, levelIndex):
	GameState.worldIndex = worldIndex
	GameState.levelIndex = levelIndex
	
	%Navigator.switch_to(Globals.Screen.BOARD)
