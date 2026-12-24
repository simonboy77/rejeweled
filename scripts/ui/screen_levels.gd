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
	
	var baseButton = ReButton.new()
	# NOTE: setting custom minimum size feels hacky but I've asked on the forums
	# https://forum.godotengine.org/t/does-gridcontainer-separation-not-work-with-expanded-children-that-have-a-custom-maximum-size/148559
	baseButton.set_custom_minimum_size(btnSize)
	baseButton.set_custom_maximum_size(btnSize)
	
	baseButton.set_h_size_flags(SIZE_EXPAND_FILL)
	baseButton.set_v_size_flags(SIZE_EXPAND_FILL)
	
	$Lbl_World.set_text(GameState.get_world_name())
	for levelIndex in GameState.get_level_count():
		var levelCoor = LevelUtil.level_coor(GameState.get_world_index(), levelIndex)
		var levelEnabled = GameState.is_level_unlocked(levelCoor)
		
		var levelButton = baseButton.duplicate()
		levelButton.set_text("%d" % (levelIndex + 1))
		levelButton.set_disabled(!levelEnabled)
		levelButton.pressed.connect(start_level.bind(levelCoor))
		
		btnGrid.add_child(levelButton)
	
	# NOTE: we don't need this anymore, RIP
	baseButton.queue_free()

func start_level(levelCoor:Vector2i):
	GameState.select_level(levelCoor)
	%Navigator.switch_to(Globals.Screen.BOARD)
