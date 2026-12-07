@tool
extends Control

#TODO: do we need gBlockSettled? couldnt we just use the block.is_settled function?
#TODO: calc_block_settled seems sketchy anyway. why do we start looking from the longest path again?
#TODO: if a column of blocks are falling, some space appears during the fall. can we prevent this pls?

var Grid = preload("res://scripts/board/board_grid.gd").new()
var Logic = preload("res://scripts/board/board_logic.gd").new()

signal score_changed(oldScore, newScore)
signal move_count_changed(oldMoveCount, newMoveCount)
signal refreshing_board()

const Z_BLOCK     = 1
const Z_SAW       = 10
const Z_EXPLOSION = 20

var blockScene     = preload("res://scenes/block.tscn")
var sawScene       = preload("res://scenes/saw.tscn")
var explosionScene = preload("res://scenes/explosion.tscn")

# TODO: add fillableBlocks array that contains the indexes of every block that isnt a gap
var gBlocks:Array[Node]        = [];
var gBlocksSettled:Array[bool] = [] # bool for each block that says whether it can still move on its own

var gSelectedBlock:int = -1;
var gSawCount:  int   = 0; var gStarCount:int   = 0
var gBlockSpeed:float = 0; var gSawSpeed: float = 0

var gScore:int = 0; var gMoveCount:int  = 0
var gTouchPos:Vector2 = Vector2(0, 0); var gCheckBoard:bool = false

# pre-calc beauties
var gBlockPaths:Array[Array]       = [] # contains the shortest path to the top of the board for each block
var gBlocksByPathLength:Array[int] = [] # contains blockIndexes sorted from longest path to shortest path

var gTestLevel = Level.new()

func reset():
	set_score(0)
	set_move_count(0)
	
	gBlocks.clear()
	gSawCount = 0
	
	for n in get_children():
		remove_child(n)
		n.queue_free()

func _ready():
	Logic.assign_grid_instance(Grid)
	reset()
	
	if Engine.is_editor_hint(): # NOTE: generate test level
		gTestLevel.generate(6, 6, Globals.BLOCK_EMPTY)

func _draw():
	if Engine.is_editor_hint(): # NOTE: draw test level
		load_level_object(gTestLevel)

func load_level():
	load_level_object(GameState.level)

func load_level_object(level):
	reset()
	Grid.arrange(level.dim, get_global_rect())
	
	gBlockSpeed = Grid.get_cell_dim().x * Globals.BLOCK_TILES_PER_SECOND
	gSawSpeed = Grid.get_cell_dim().x * Globals.SAW_TILES_PER_SECOND
	
	for gridIndex in Grid.get_count():
		var blockType = level.blocks[gridIndex]
		if !Globals.block_is_gap(blockType):
			var tile = Sprite2D.new();
			add_child(tile);
			
			var gridPos = Grid.center_screen_pos_from_index(gridIndex)
			tile.set_global_position(gridPos); tile.set_centered(true)
			tile.set_texture(Globals.backTileTexture)
			
			var block = blockScene.instantiate()
			block.set_visible(false);
			
			gBlocks.append(block); add_child(block)
			block.set_global_position(gridPos)
			
			block.cleared.connect(_on_block_cleared)
			block.moved.connect(_on_block_moved)
			block.spawned.connect(_on_block_spawned)
			
			if Globals.block_is_random(blockType):
				fill_block_smart(gridIndex)
			else:
				block.set_type(blockType)
			
			block.set_z_index(Z_BLOCK)
			block.set_visible(true)
		else:
			var block = blockScene.instantiate()
			add_child(block)
			block.set_type(blockType)
			gBlocks.append(block)
	
	gBlocksSettled.clear()
	for block in gBlocks:
		gBlocksSettled.push_back(block.is_settled())
	
	calc_block_paths()
	calc_sorted_path_lengths()
	gCheckBoard = true

func set_score(newScore):
	var oldScore = gScore
	gScore = newScore
	
	if oldScore != newScore:
		score_changed.emit(oldScore, newScore)

func increase_score(increase):
	set_score(gScore + increase)

func set_move_count(newMoveCount):
	var oldMoveCount = gMoveCount
	gMoveCount = newMoveCount
	move_count_changed.emit(oldMoveCount, newMoveCount)

func increase_move_count(increase):
	set_move_count(gMoveCount + increase)

func get_blocks_overview():
	var blocksOverview = []
	for blockIndex in gBlocks.size():
		if gBlocksSettled[blockIndex]:
			blocksOverview.append(gBlocks[blockIndex].get_type())
		else:
			blocksOverview.append(Globals.BLOCK_EMPTY)

	return blocksOverview

func are_blocks_moving():
	for block in gBlocks:
		if block.is_moving():
			return true
	
	return false

func are_blocks_busy():
	for block in gBlocks:
		if block.is_busy():
			return true
	
	return false

func is_full():
	for block in gBlocks:
		if block.is_empty():
			return false
	
	return true

func are_blocks_settled():
	for settled in gBlocksSettled:
		if !settled: return false
	
	return true

func clear():
	set_score(0)
	set_move_count(0)
	
	for gridIndex in Grid.get_count():
		gBlocks[gridIndex].clear()

func soft_clear():
	for gridIndex in Grid.get_count():
		gBlocks[gridIndex].start_clear()

func shuffle():
	for block in gBlocks:
		if block.is_basic():
			var newType = Globals.get_random_block([ block.get_type() ], 0.0)
			block.start_clear(newType)

func fill_block_smart(blockIndex):
	# This makes sure a new block is different from its left and above block
	# maybe try alternating? odd blocks check above and even blocks check left?
	var blackList = []

	if Grid.has_left_index(blockIndex):
		var leftBlock = gBlocks[Grid.get_left_index(blockIndex)]
		blackList.push_back(leftBlock.get_type())
	
	if Grid.has_above_index(blockIndex):
		var aboveBlock = gBlocks[Grid.get_above_index(blockIndex)]
		blackList.push_back(aboveBlock.get_type())
	
	gBlocks[blockIndex].random_type(blackList, 0.0)

func fill_smart():
	clear()
	for blockIndex in gBlocks.size():
		fill_block_smart(blockIndex)
	
	gCheckBoard = true

func spawn_block(blockIndex):
	var abovePos = Grid.center_screen_pos_from_index(Grid.get_above_index(blockIndex))
	var goalPos  = Grid.center_screen_pos_from_index(blockIndex)
	
	var block = gBlocks[blockIndex]
	block.set_global_position(abovePos)
	block.random_type()
	block.start_move(goalPos, block.get_z_index(), gBlockSpeed)

func path_block(blockIndex):
	var pathLength = gBlockPaths[blockIndex].size()
	var block = gBlocks[blockIndex]
	if block.can_swap() && !block.is_busy():
		# below has priority
		if Grid.has_below_index(blockIndex):
			var belowIndex = Grid.get_below_index(blockIndex)
			var belowPathLength = gBlockPaths[belowIndex].size()
			if gBlocks[belowIndex].is_empty() && (belowPathLength >= pathLength):
				swap_blocks(blockIndex, belowIndex)
				return
				
		var hasLeft  = Grid.has_left_index(blockIndex)
		var hasRight = Grid.has_right_index(blockIndex)
		
		if hasLeft && hasRight:
			var leftIndex = Grid.get_left_index(blockIndex)
			var leftEmpty = gBlocks[leftIndex].is_empty()
			var leftPathLength = gBlockPaths[leftIndex].size()
			
			var rightIndex = Grid.get_right_index(blockIndex)
			var rightEmpty = gBlocks[rightIndex].is_empty()
			var rightPathLength = gBlockPaths[rightIndex].size()
			
			var dir = Globals.DIR_LEFT if (leftPathLength >= rightPathLength) else Globals.DIR_RIGHT
			
			if leftEmpty && rightEmpty:
				if leftPathLength == rightPathLength:
					dir = randi_range(Globals.DIR_LEFT, Globals.DIR_RIGHT)
				
				if dir == Globals.DIR_LEFT && (leftPathLength >= pathLength):
					swap_blocks(blockIndex, leftIndex)
				elif dir == Globals.DIR_RIGHT && (rightPathLength >= pathLength):
					swap_blocks(blockIndex, rightIndex)
			elif leftEmpty && (leftPathLength >= pathLength):
				swap_blocks(blockIndex, leftIndex)
			elif rightEmpty && (rightPathLength >= pathLength):
				swap_blocks(blockIndex, rightIndex)
		elif hasLeft:
			var leftIndex = Grid.get_left_index(blockIndex)
			var leftPathLength = gBlockPaths[leftIndex].size()
			if gBlocks[leftIndex].is_empty() && (leftPathLength >= pathLength):
				swap_blocks(blockIndex, leftIndex)
		elif hasRight:
			var rightIndex = Grid.get_right_index(blockIndex)
			var rightPathLength = gBlockPaths[rightIndex].size()
			if gBlocks[rightIndex].is_empty() && (rightPathLength >= pathLength):
				swap_blocks(blockIndex, rightIndex)
		
		if Grid.has_above_index(blockIndex):
			var aboveIndex = Grid.get_above_index(blockIndex)
			var abovePathLength = gBlockPaths[aboveIndex].size()
			if gBlocks[aboveIndex].is_empty() && (abovePathLength >= pathLength):
				swap_blocks(blockIndex, aboveIndex)

func fill_empty_slots():
	for blockIndex in gBlocksByPathLength:
		var block = gBlocks[blockIndex]
		
		if block.is_empty():
			var direction = gBlockPaths[blockIndex][0]
			if (direction == Globals.DIR_ABOVE) && !Grid.has_above_index(blockIndex):
				spawn_block(blockIndex)
			else:
				path_block(Grid.get_next_index(blockIndex, direction))

func calc_blocks_settled():
	# sets the global blocksSettled array to the correct values
	var blocksChecked = []
	blocksChecked.resize(gBlocks.size()); blocksChecked.fill(false)
	
	for blockIndex in gBlocksByPathLength:
		if !blocksChecked[blockIndex]:
			var settled = gBlocks[blockIndex].is_settled()
			gBlocksSettled[blockIndex] = settled
			blocksChecked[blockIndex] = true
			
			var path = gBlockPaths[blockIndex]; var nextIndex = blockIndex
			for stepIndex in (path.size() - 1): # last step is to the top
				nextIndex = Grid.get_next_index(nextIndex, path[stepIndex])
				
				if !blocksChecked[nextIndex]:
					settled = (settled && gBlocks[nextIndex].is_settled())
					gBlocksSettled[nextIndex] = settled
					blocksChecked[nextIndex] = true
				else:
					break

func calc_block_paths():
	# TODO: this has be optimizable
	gBlockPaths.clear()
	gBlockPaths.resize(Grid.get_count())
	
	for col in Grid.get_cols():
		var blockIndex = Grid.index_from_coor(Vector2(col, 0))
		if !gBlocks[blockIndex].is_gap():
			gBlockPaths[blockIndex].push_front(Globals.DIR_ABOVE)
	
	var allPathed = false
	var pathDepth = 1
	
	while(!allPathed):
		allPathed = true
		
		for pathIndex in gBlockPaths.size():
			var path = gBlockPaths[pathIndex]
			if path.size() == pathDepth:
				for dir in Globals.dirRange:
					if Grid.has_next_index(pathIndex, dir):
						var nextIndex = Grid.get_next_index(pathIndex, dir)
						if gBlockPaths[nextIndex].size() == 0 && !gBlocks[nextIndex].is_gap():
							allPathed = false
							gBlockPaths[nextIndex] = path.duplicate()
							gBlockPaths[nextIndex].push_front(Globals.opposite_direction(dir))
		
		pathDepth += 1

func calc_sorted_path_lengths():
	gBlocksByPathLength.clear()
	
	var pathLengths = []
	for pathIndex in gBlockPaths.size():
		pathLengths.push_back(gBlockPaths[pathIndex].size())
	
	var stillPaths = true
	while(stillPaths):
		var longestPath = 0
		var longestPathIndex = 0
		for pathIndex in pathLengths.size():
			if pathLengths[pathIndex] > longestPath:
				longestPath = pathLengths[pathIndex]
				longestPathIndex = pathIndex
		
		if longestPath > 0:
			gBlocksByPathLength.push_back(longestPathIndex)
			pathLengths[longestPathIndex] = 0
		else:
			stillPaths = false

func get_all_combos():
	var comboList = []; var blockInCombo = []
	blockInCombo.resize(gBlocks.size()); blockInCombo.fill(false)
	
	for row in Grid.get_rows():
		for col in Grid.get_cols():
			var blockIndex = Grid.index_from_coor(Vector2(col, row))
			if !blockInCombo[blockIndex] && gBlocks[blockIndex].can_swap():
				var comboBlocks = [] # stores indexes of all blocks in combo
				if find_combo_at_index(blockIndex, comboBlocks):
					comboList.append(comboBlocks)
					for comboBlockIndex in comboBlocks:
						blockInCombo[comboBlockIndex] = true
	
	return comboList

func process_combo(comboBlocks):
	increase_score(comboBlocks.size())
	print("increase score by %d" % comboBlocks.size())
	
	if comboBlocks.size() == 4:
		gBlocks[comboBlocks.pop_at(0)].start_clear(Globals.BLOCK_SAW)
	elif comboBlocks.size() == 5:
		gBlocks[comboBlocks.pop_at(0)].start_clear(Globals.BLOCK_BOMB)
	elif comboBlocks.size() > 5:
		gBlocks[comboBlocks.pop_at(0)].start_clear(Globals.BLOCK_STAR)
	
	for comboIndex in comboBlocks.size():
		gBlocks[comboBlocks[comboIndex]].start_clear()

func process_board():
	calc_blocks_settled()
	
	# Clear all combo's
	var comboList = get_all_combos()
	for comboBlocks in comboList:
		process_combo(comboBlocks)
	
	if !is_full():
		fill_empty_slots()
	elif are_blocks_settled() && (comboList.size() == 0):
		restart_check_for_combos()

func find_combo_at_index(blockIndex, comboBlocks := []):
	var blocksOverview = get_blocks_overview()
	return Logic.find_combo_at_index_in_overview(blockIndex, blocksOverview, comboBlocks)

func swap_overview_blocks(blocksOverview, blockIndex, swapIndex):
	var blockType = blocksOverview[blockIndex]
	blocksOverview[blockIndex] = blocksOverview[swapIndex]
	blocksOverview[swapIndex]  = blockType

func stop_check_for_combos():
	Logic.stop_check_for_combos()

func restart_check_for_combos():
	var blocksOverview = get_blocks_overview()
	Logic.restart_check_for_combos(blocksOverview)

func start_check_for_combos():
	restart_check_for_combos()

func move_block(blockIndex, direction):
	if Grid.has_next_index(blockIndex, direction):
		var nextIndex = Grid.get_next_index(blockIndex, direction)
		var nextBlock = gBlocks[nextIndex]
		if !nextBlock.is_gap():
			var block = gBlocks[blockIndex]
			block.start_move(nextBlock.get_global_position(), block.get_z_index(), gBlockSpeed)

func move_bomb(blockIndex, direction):
	var targetIndex = Grid.get_next_index(blockIndex, direction)
	gBlocks[blockIndex].moved.connect(_on_bomb_moved.bind(blockIndex, targetIndex))
	gBlocks[blockIndex].moved.disconnect(_on_block_moved)
	
	move_block(blockIndex, direction)

func swap_blocks(aIndex, bIndex):
	var aPos = Grid.center_screen_pos_from_index(aIndex)
	var aZ   = gBlocks[aIndex].get_z_index()
	
	var bPos = Grid.center_screen_pos_from_index(bIndex)
	var bZ   = gBlocks[bIndex].get_z_index()

	if !gBlocks[aIndex].is_empty():
		gBlocks[aIndex].start_move(bPos, bZ, gBlockSpeed)
		gBlocks[aIndex].set_z_index(aZ + 2)
	else:
		gBlocks[aIndex].set_global_position(bPos)
		gBlocks[aIndex].set_z_index(bZ)
	
	if !gBlocks[bIndex].is_empty():
		gBlocks[bIndex].start_move(aPos, aZ,gBlockSpeed)
		gBlocks[bIndex].set_z_index(bZ + 1)
	else:
		gBlocks[bIndex].set_global_position(aPos)
		gBlocks[bIndex].set_z_index(aZ)
	
	var aBlock = gBlocks[aIndex]
	gBlocks[aIndex] = gBlocks[bIndex]
	gBlocks[bIndex] = aBlock

func spawn_saw(gridIndex, direction):
	if direction != Globals.DIR_NONE:
		var saw = sawScene.instantiate()
		saw.assign_grid_instance(Grid)
		add_child(saw); gSawCount += 1
		
		saw.hit_block.connect(_on_saw_hit_block)
		saw.stopped.connect(_on_saw_stopped)
		
		saw.set_global_position(Grid.center_screen_pos_from_index(gridIndex))
		saw.set_z_index(Z_SAW)
		saw.launch(direction, gSawSpeed)
		
		return true
	return false

func destroy_area(gridCoor, width, height):
	var startCoor = gridCoor - Vector2(floor(width / 2.0), floor(height / 2.0))
	
	for row in height:
		for col in width:
			var blockCoor = startCoor + Vector2(col, row)
			if Grid.has_coor(blockCoor):
				var blockIndex = Grid.index_from_coor(blockCoor)
				var block = gBlocks[blockIndex]
				
				if block.can_swap() && !block.is_clearing():
					if block.is_special():
						use_special_block(blockIndex, Grid.dir_to_coor(gridCoor, blockCoor))
					else:
						increase_score(block.get_score())
						block.start_clear()

func explode_bomb(gridIndex, width := 3, height := 3):
	var bomb = gBlocks[gridIndex]; bomb.clear()
	
	if  bomb.moved.is_connected(_on_bomb_moved):  bomb.moved.disconnect(_on_bomb_moved)
	if !bomb.moved.is_connected(_on_block_moved): bomb.moved.connect(_on_block_moved)
	
	var explosionCoor = Grid.coor_from_screen_pos(bomb.get_global_position())
	destroy_area(explosionCoor, width, height)
	
	var explosionCenter = Grid.center_screen_pos_from_coor(explosionCoor)
	var explosionAnim = explosionScene.instantiate()
	
	add_child(explosionAnim)
	
	explosionAnim.scale = Vector2(width / 3.0, height / 3.0)
	explosionAnim.set_z_index(Z_EXPLOSION); explosionAnim.set_global_position(explosionCenter)
	explosionAnim.play()

func add_star_target(starTargets, blockIndex, sec):
	starTargets.push_back(blockIndex)
	gBlocks[blockIndex].start_spin()
	await Globals.async_wait(sec)

func activate_star(gridIndex, targetType, starTargets := []):
	gStarCount += 1
	var star = gBlocks[gridIndex]; star.start_spin()
	var clearType = Globals.BLOCK_EMPTY
	
	var selectTime = Globals.STAR_SELECT_TIME
	var selectSpeedup = Globals.STAR_SELECT_SPEEDUP
	
	if Globals.block_is_basic(targetType):
		for blockIndex in gBlocks.size():
			if gBlocks[blockIndex].get_type() == targetType:
				await add_star_target(starTargets, blockIndex, selectTime)
				selectTime /= selectSpeedup
	elif targetType == Globals.BLOCK_STAR:
		for blockIndex in gBlocks.size():
			if gBlocks[blockIndex].can_combo():
				await add_star_target(starTargets, blockIndex, selectTime)
				selectTime /= selectSpeedup
	elif Globals.block_is_special(targetType) || Globals.block_is_rainbow(targetType):
		var targets = []
		for blockIndex in gBlocks.size():
			if gBlocks[blockIndex].can_combo():
				targets.push_back(blockIndex)
		
		var targetCount = ceil(targets.size() * Globals.STAR_TRANSFORM_RATE)
		targets.shuffle(); targets.resize(targetCount)
		
		for blockIndex in targets:
			await add_star_target(starTargets, blockIndex, selectTime)
			selectTime /= selectSpeedup
		
		clearType = targetType
	else:
		print("missing star interaction!")
	
	await Globals.async_wait(Globals.STAR_POST_SELECT_TIME)
	
	for blockIndex in starTargets:
		increase_score(gBlocks[blockIndex].get_score())
		gBlocks[blockIndex].start_clear(clearType)
	
	star.start_clear(clearType); gStarCount -= 1

func activate_star_from_index(gridIndex, targetIndex):
	var targetType = gBlocks[targetIndex].get_type()
	var starTargets = []; add_star_target(starTargets, targetIndex, Globals.STAR_SELECT_TIME)
	activate_star(gridIndex, targetType, starTargets)

func use_special_block(blockIndex, direction):
	match gBlocks[blockIndex].get_type():
		Globals.BLOCK_SAW:
			if spawn_saw(blockIndex, direction):
				var block = gBlocks[blockIndex]
				if block.can_swap():
					block.clear()
					increase_move_count(1)
			else:
				gBlocks[blockIndex].start_shake()
		Globals.BLOCK_BOMB:
			if !Grid.has_next_index(blockIndex, direction) || direction == Globals.DIR_NONE:
				explode_bomb(blockIndex)
			else:
				move_bomb(blockIndex, direction)
		Globals.BLOCK_STAR:
			if Grid.has_next_index(blockIndex, direction) && direction != Globals.DIR_NONE:
				activate_star_from_index(blockIndex, Grid.get_next_index(blockIndex, direction))
			else:
				gBlocks[blockIndex].start_shake()

func can_manually_swap(aIndex, bIndex):
	var aBlock = gBlocks[aIndex]; var bBlock = gBlocks[bIndex]
	var aValidType = Globals.block_can_swap(aBlock.get_type())
	var bValidType = Globals.block_can_swap(bBlock.get_type())
	
	var settled = (gBlocksSettled[aIndex] && gBlocksSettled[bIndex])
	return (aValidType && bValidType && settled)

func try_block_move(blockIndex, direction):
	if gBlocks[blockIndex].is_special():
		use_special_block(blockIndex, direction)
		return
	
	var swapIndex = blockIndex
	if Grid.has_next_index(blockIndex, direction): swapIndex = Grid.get_next_index(blockIndex, direction)

	if (swapIndex != blockIndex) && can_manually_swap(blockIndex, swapIndex):
		var blocksOverview = get_blocks_overview()
		swap_overview_blocks(blocksOverview, blockIndex, swapIndex)
		
		var comboAfterSwap = Logic.find_combo_at_index_in_overview(blockIndex, blocksOverview)
		if !comboAfterSwap:
			comboAfterSwap = Logic.find_combo_at_index_in_overview(swapIndex, blocksOverview)
		
		if comboAfterSwap:
			swap_blocks(blockIndex, swapIndex)
			increase_move_count(1)
		else: # fake move attempt
			var block = gBlocks[blockIndex]; var blockPos = block.get_global_position()
			var swapBlock = gBlocks[swapIndex]; var swapBlockPos = swapBlock.get_global_position()
			
			block.start_moves([swapBlockPos, blockPos], block.get_z_index(), gBlockSpeed)
			swapBlock.start_moves([blockPos, swapBlockPos], swapBlock.get_z_index(), gBlockSpeed)
		
		gBlocksSettled[blockIndex] = false; gBlocksSettled[swapIndex] = false

func select_block(blockIndex):
	gSelectedBlock = blockIndex

func deselect_block():
	gSelectedBlock = -1

func is_block_selected():
	return ((gSelectedBlock > -1) && (gSelectedBlock < gBlocks.size()))

func _input(event):
	if event is InputEventMouseButton:
		if event.is_pressed():
			if Grid.contains_pos(event.position):
				var gridIndex = Grid.index_from_screen_pos(event.position)
				if !gBlocks[gridIndex].is_empty():
					select_block(gridIndex)
		elif is_block_selected():
			if gBlocks[gSelectedBlock].is_special():
				use_special_block(gSelectedBlock, Globals.DIR_NONE)
				increase_move_count(1)
			elif gBlocks[gSelectedBlock].can_swap():
				gBlocks[gSelectedBlock].start_shake()
			
			deselect_block()

	if is_block_selected():
		gTouchPos = event.position

func board_paused():
	return (gSawCount > 0) || (gStarCount > 0) || Engine.is_editor_hint()

func _process(_delta):
	if !board_paused():
		if is_block_selected():
			var centerPos = Grid.center_screen_pos_from_index(gSelectedBlock)
			var posDiff = gTouchPos - centerPos
			
			if posDiff.x < (-Grid.get_cell_dim().x * 0.75):
				try_block_move(gSelectedBlock, Globals.DIR_LEFT); deselect_block()
			elif posDiff.x > (Grid.get_cell_dim().x * 0.75):
				try_block_move(gSelectedBlock, Globals.DIR_RIGHT); deselect_block()
			elif posDiff.y < (-Grid.get_cell_dim().y * 0.75):
				try_block_move(gSelectedBlock, Globals.DIR_ABOVE); deselect_block()
			elif posDiff.y > (Grid.get_cell_dim().y * 0.75):
				try_block_move(gSelectedBlock, Globals.DIR_BELOW); deselect_block()
		
		if gCheckBoard:
			process_board()
			gCheckBoard = false
		elif Logic.should_refresh() && are_blocks_settled():
			refreshing_board.emit(); shuffle()
			Logic.refresh_executed()

func _on_block_cleared(): gCheckBoard = true
func _on_block_moved():   gCheckBoard = true
func _on_block_spawned(): gCheckBoard = true

func _on_saw_hit_block(coor, dir):
	var blockIndex = Grid.index_from_coor(coor)
	var block = gBlocks[blockIndex]
	
	if block.can_swap():
		if block.get_type() == Globals.BLOCK_SAW:
			if ((dir == Globals.DIR_LEFT) || (dir == Globals.DIR_RIGHT)):
				spawn_saw(blockIndex, Globals.DIR_ABOVE)
				spawn_saw(blockIndex, Globals.DIR_BELOW)
			elif ((dir == Globals.DIR_ABOVE) || (dir == Globals.DIR_BELOW)):
				spawn_saw(blockIndex, Globals.DIR_LEFT)
				spawn_saw(blockIndex, Globals.DIR_RIGHT)
			
			block.clear()
		elif block.get_type() == Globals.BLOCK_BOMB:
			explode_bomb(blockIndex)
		elif block.get_type() == Globals.BLOCK_STAR:
			activate_star(blockIndex, Globals.BLOCK_SAW)
		else:
			increase_score(gBlocks[blockIndex].get_score())
			gBlocks[blockIndex].start_clear()

func _on_saw_stopped():
	gSawCount -= 1
	gCheckBoard = gCheckBoard || (gSawCount == 0)

func _on_bomb_moved(bombIndex, targetIndex):
	if gBlocks[targetIndex].get_type() == Globals.BLOCK_SAW:
		gBlocks[targetIndex].clear()
		explode_bomb(bombIndex)
		
		for dir in Globals.dirRange:
			spawn_saw(targetIndex, dir)
	elif gBlocks[targetIndex].get_type() == Globals.BLOCK_BOMB:
		gBlocks[targetIndex].clear()
		explode_bomb(bombIndex, 5, 5)
	elif gBlocks[targetIndex].get_type() == Globals.BLOCK_STAR:
		gBlocks[targetIndex].clear()
		explode_bomb(bombIndex)
		activate_star(targetIndex, Globals.BLOCK_BOMB)
	else:
		explode_bomb(bombIndex)
