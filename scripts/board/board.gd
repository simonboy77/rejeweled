@tool
extends Control

# TODO: it would be cool if a combo produced an outline for a second or so. should this be above or below
# the blocks?

# TODO: alternative way of handling star (would require setting up the tiles):
# - instead of spinning selected blocks, it lights up selected tiles
# - blocks can keep falling and processing while the tiles are highlighted, but no moves can be made
# - once the board is filled and settled, the blocks on the selected tiles pop

# TODO: see if more code can be moved to BoardLogic
# TODO: better handling of when Board is allowed to do what. like input_allowed and specials and stuff

var Grid  = preload("res://scripts/board/board_grid.gd" ).new()
var Logic = preload("res://scripts/board/board_logic.gd").new()

enum BoardState { UNLOADED, PLAYING, VICTORY, DEFEAT }
enum StarState  { IDLE, WAITING, TARGETING, CLEARING }

signal level_loaded()
signal refreshing_board()

signal score_changed(score)
signal limit_changed()

signal victory()
signal defeat()

const Z_BLOCK             = 1
const Z_BLOCK_SWAP_TARGET = 2
const Z_BLOCK_SWAP_SOURCE = 3
const Z_SAW               = 6
const Z_EXPLOSION         = 7
const Z_STAR              = 8
const Z_NUMBERS           = 9

var blockScene     = preload("res://scenes/block.tscn")
var sawScene       = preload("res://scenes/saw.tscn")
var starScene      = preload("res://scenes/star.tscn")
var explosionScene = preload("res://scenes/explosion.tscn")
var popupTextScene = preload("res://scenes/popup_text.tscn")

var gDummyLevel:Level = Level.new(0, 0, [])

var gCheckBoard:bool; var gBoardState:BoardState
var gSelectedBlock:int;

var gBlocks:Array[Node]
var gBlockPaths:Array[Array]       # shortest path to the top of the board for each block
var gBlocksByPathLength:Array[int] # blockIndexes sorted from longest path to shortest path

var gSawCount:int;     var gStarState:StarState; var gStopStar:bool
var gBlockSpeed:float; var gSawSpeed:float;      var gStarSpeed:float

var gScore:int;     var gScoreTarget:int; var gScoreBonus:int
var gMoveCount:int; var gPlayTime:float
var gLimit:int;     var gLimitType:Globals.Limit

func reset():
	# NOTE: before we reset the board, if a star is active we tell it to stop and then wait
	if gStarState != StarState.IDLE:
		gStopStar = true
		while gStarState != StarState.IDLE: await Globals.async_wait(0.1)
	
	gStopStar = false
	
	gCheckBoard = false; gBoardState = BoardState.UNLOADED
	gSelectedBlock = -1
	
	gBlocks.clear()
	gBlockPaths.clear(); gBlocksByPathLength.clear()
	
	gSawCount   = 0;
	gBlockSpeed = 0.0; gSawSpeed  = 0.0; gStarSpeed = 0.0
	
	gScore     = 0; gScoreTarget = 0; gScoreBonus = 0
	gMoveCount = 0; gPlayTime    = 0.0;
	gLimit     = 0; gLimitType   = Globals.Limit.NONE
	
	for child in get_children():
		remove_child(child)
		child.queue_free()

func _ready():
	Logic.assign_grid_instance(Grid)
	await reset()
	
	if Engine.is_editor_hint(): # NOTE: generate test level
		var packedCell = LevelUtil.pack_entry(Globals.BLOCK_EMPTY, 0, 0)
		LevelUtil.fill(gDummyLevel, packedCell, 6, 6)

func _draw():
	if Engine.is_editor_hint(): # NOTE: draw test level for UI design purposes
		load_level_object(gDummyLevel)

func load_level_object(level:Level):
	await reset()
	
	Grid.arrange(level.dim, get_rect())
	gBlockSpeed = Grid.get_cell_dim().x * Globals.BLOCK_TILES_PER_SECOND
	gSawSpeed   = Grid.get_cell_dim().x * Globals.SAW_TILES_PER_SECOND
	gStarSpeed  = Grid.get_cell_dim().x * Globals.STAR_TILES_PER_SECOND
	
	gScoreTarget = level.targetScore
	gLimit       = level.limit
	gLimitType   = level.limitType
	
	for gridIndex in Grid.get_count():
		var blockType  = LevelUtil.get_block_type( level, gridIndex)
		var blockFlags = LevelUtil.get_block_flags(level, gridIndex)
		var tileFlags  = LevelUtil.get_tile_flags( level, gridIndex)
		
		if !Globals.block_is_gap(blockType):
			var tile = Sprite2D.new();
			add_child(tile);
			
			var gridPos = Grid.center_pos_from_index(gridIndex)
			tile.set_position(gridPos); tile.set_centered(true)
			tile.set_texture(Globals.backTileTexture)
			
			var block = blockScene.instantiate()
			block.set_visible(false);
			
			gBlocks.append(block); add_child(block)
			block.set_position(gridPos)
			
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
	
	calc_block_paths()
	calc_sorted_path_lengths()
	gCheckBoard = true
	gBoardState = BoardState.PLAYING
	
	level_loaded.emit()

func get_score()        -> int:           return gScore
func get_target_score() -> int:           return gScoreTarget
func get_limit()        -> int:           return gLimit
func get_limit_type()   -> Globals.Limit: return gLimitType

func get_moves_remaining() -> int:
	return max(0,   gLimit - gMoveCount) if (gLimitType == Globals.Limit.MOVES) else 0

func get_time_remaining() -> float:
	return max(0.0, gLimit - gPlayTime ) if (gLimitType == Globals.Limit.TIME ) else 0.0

func clear_score_bonus(): gScoreBonus = 0

func set_score(score):
	gScore = score
	score_changed.emit(gScore)

func set_move_count(moveCount):
	gMoveCount = moveCount
	if gLimitType == Globals.Limit.MOVES: limit_changed.emit()

func increase_move_count(increase):
	if increase > 0:
		set_move_count(gMoveCount + increase)
		clear_score_bonus()

func increase_score(increase, boardPos:Vector2):
	if increase > 0:
		increase += gScoreBonus; gScoreBonus += 1
		set_score(gScore + increase)
		
		var popupText = popupTextScene.instantiate(); add_child(popupText)
		popupText.set_z_index(Z_NUMBERS)
		popupText.start(boardPos, Grid.cellDim, "+%d" % increase)

func get_blocks_overview():
	var blocksOverview = []
	for block in gBlocks:
		if block.is_settled():
			blocksOverview.append(block.get_type())
		else:
			blocksOverview.append(Globals.BLOCK_EMPTY)

	return blocksOverview

func is_full():
	for block in gBlocks:
		if block.is_empty():
			return false
	
	return true

func are_blocks_settled():
	for block in gBlocks:
		if !block.is_settled(): return false
	
	return true

func shuffle():
	for block in gBlocks:
		if block.is_basic():
			var newType = Globals.get_random_block([ block.get_type() ], 0.0)
			block.clear_smooth(newType)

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
	for gridIndex in Grid.get_count():
		gBlocks[gridIndex].clear_instant()

	for blockIndex in gBlocks.size():
		fill_block_smart(blockIndex)
	
	gCheckBoard = true

func spawn_block(blockIndex):
	var abovePos = Grid.center_pos_from_index(Grid.get_above_index(blockIndex))
	var goalPos  = Grid.center_pos_from_index(blockIndex)
	
	var block = gBlocks[blockIndex]
	block.set_position(abovePos)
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
	var score = comboBlocks.size() + (comboBlocks.size() - 3)
	increase_score(score, Grid.get_center_from_combo(comboBlocks))
	
	if   comboBlocks.size() == 4:
		gBlocks[comboBlocks.pop_at(0)].clear_smooth(Globals.BLOCK_RAINBOW)
	elif comboBlocks.size() == 5:
		gBlocks[comboBlocks.pop_at(0)].clear_smooth(Globals.BLOCK_SAW)
	elif comboBlocks.size() == 6:
		gBlocks[comboBlocks.pop_at(0)].clear_smooth(Globals.BLOCK_BOMB)
	elif comboBlocks.size() >  6:
		gBlocks[comboBlocks.pop_at(0)].clear_smooth(Globals.BLOCK_STAR)
	
	for comboIndex in comboBlocks.size():
		gBlocks[comboBlocks[comboIndex]].clear_smooth()

func process_board():
	if !is_full():
		fill_empty_slots()
	else:
		var comboList = get_all_combos()
		for comboBlocks in comboList: # clear all combo's
			process_combo(comboBlocks)
		
		if are_blocks_settled() && (comboList.size() == 0):
			restart_check_for_swap_combos()

func find_combo_at_index(blockIndex, comboBlocks := []):
	var blocksOverview = get_blocks_overview()
	return Logic.find_combo_at_index_in_overview(blockIndex, blocksOverview, comboBlocks)

func swap_overview_blocks(blocksOverview, blockIndex, swapIndex):
	var blockType = blocksOverview[blockIndex]
	blocksOverview[blockIndex] = blocksOverview[swapIndex]
	blocksOverview[swapIndex]  = blockType

func stop_check_for_combos():
	Logic.stop_check_for_combos()

func restart_check_for_swap_combos():
	var blocksOverview = get_blocks_overview()
	Logic.restart_check_for_swap_combos(blocksOverview)

func move_block_index(blockIndex, targetIndex):
	if Grid.has_index(blockIndex) && Grid.has_index(targetIndex):
		var block = gBlocks[blockIndex]; var target = gBlocks[targetIndex]
		if !block.is_gap() && !target.is_gap():
			block.set_z_index(Z_BLOCK_SWAP_SOURCE)
			block.start_move(target.get_position(), Z_BLOCK, gBlockSpeed)

func move_block_dir(blockIndex, direction):
	if Grid.has_next_index(blockIndex, direction):
		move_block_index(blockIndex, Grid.get_next_index(blockIndex, direction))

func move_bomb(blockIndex, direction):
	# TODO: this can cause errors when signal are already connected or not connected yet
	var targetIndex = Grid.get_next_index(blockIndex, direction)
	gBlocks[blockIndex].moved.connect(_on_bomb_moved.bind(blockIndex, targetIndex))
	gBlocks[blockIndex].moved.disconnect(_on_block_moved)
	
	move_block_dir(blockIndex, direction)

func swap_blocks(sourceIndex, targetIndex, fakeSwap = false):
	var sourceBlock = gBlocks[sourceIndex]
	var targetBlock = gBlocks[targetIndex]
	
	var sourcePos:Vector2 = Grid.center_pos_from_index(sourceIndex)
	var targetPos:Vector2 = Grid.center_pos_from_index(targetIndex)
	
	var sourceMoves:Array[Vector2] = [ targetPos ]; var targetMoves:Array[Vector2] = [ sourcePos ]
	if fakeSwap: sourceMoves.push_back(sourcePos); targetMoves.push_back(targetPos)
	
	if !sourceBlock.is_empty():
		sourceBlock.set_z_index(Z_BLOCK_SWAP_SOURCE)
		sourceBlock.start_moves(sourceMoves, Z_BLOCK, gBlockSpeed)
	else:
		sourceBlock.set_position(sourceMoves.back())
	
	if !targetBlock.is_empty():
		targetBlock.set_z_index(Z_BLOCK_SWAP_TARGET)
		targetBlock.start_moves(targetMoves, Z_BLOCK, gBlockSpeed)
		
	else:
		targetBlock.set_position(targetMoves.back())
	
	if !fakeSwap:
		gBlocks[sourceIndex] = targetBlock
		gBlocks[targetIndex] = sourceBlock

func spawn_saw(gridIndex, direction):
	if direction != Globals.DIR_NONE:
		var saw = sawScene.instantiate()
		saw.assign_grid_instance(Grid)
		add_child(saw); gSawCount += 1
		
		saw.hit_block.connect(_on_saw_hit_block)
		saw.stopped.connect(_on_saw_stopped)
		
		saw.set_position(Grid.center_pos_from_index(gridIndex))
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
					if block.get_type() == Globals.BLOCK_STAR:
						activate_star_from_special(blockIndex, Globals.BLOCK_BOMB)
					elif block.is_special():
						use_special_block(blockIndex, Grid.dir_to_coor(gridCoor, blockCoor), 0)
					else:
						increase_score(block.get_score(), Grid.center_pos_from_coor(blockCoor))
						block.clear_smooth()

func explode_bomb(gridIndex, width := 3, height := 3):
	var bomb = gBlocks[gridIndex]; bomb.clear_instant()
	
	if  bomb.moved.is_connected(_on_bomb_moved):  bomb.moved.disconnect(_on_bomb_moved)
	if !bomb.moved.is_connected(_on_block_moved): bomb.moved.connect(_on_block_moved)
	
	var explosionCoor = Grid.coor_from_pos(bomb.get_position())
	destroy_area(explosionCoor, width, height)
	
	var explosionCenter = Grid.center_pos_from_coor(explosionCoor)
	var explosionAnim = explosionScene.instantiate()
	
	add_child(explosionAnim)
	
	explosionAnim.scale = Vector2(width / 3.0, height / 3.0)
	explosionAnim.set_z_index(Z_EXPLOSION); explosionAnim.set_position(explosionCenter)
	explosionAnim.play()

func get_star_transform_count() -> int:
	var nonGaps = 0
	for block in gBlocks:
		if !block.is_gap(): nonGaps += 1
	
	return mini(ceili(nonGaps * Globals.STAR_TRANSFORM_RATE), nonGaps)

func activate_star(starIndex, targetIndex, targetType = Globals.BLOCK_EMPTY):
	if gStarState != StarState.IDLE:
		print("!! only one star allowed to be active at a time !!"); return
	
	if (starIndex == targetIndex) && !Globals.block_can_swap(targetType):
		print("!! invalid parameters, cannot determine clearType !!"); return
	
	# NOTE: since this is quite an elaborate process, im gonna put a lot of comments
	gStarState = StarState.WAITING
	
	# move star onto target if needed
	if starIndex != targetIndex:
		move_block_index(starIndex, targetIndex)
		await gBlocks[starIndex].moved
	
	# set transformType
	targetType = gBlocks[targetIndex].get_type() if (targetType == Globals.BLOCK_EMPTY) else targetType
	var transformType = Globals.BLOCK_EMPTY
	
	# create star instance
	var star = starScene.instantiate()
	star.set_position(gBlocks[starIndex].get_position()); star.set_z_index(Z_STAR)
	add_child(star)
	
	# clear the star/target blocks
	gBlocks[starIndex].clear_instant(); gBlocks[targetIndex].clear_instant()
	star.activate()
	
	# wait for the board to be fully processed
	while !is_full || !are_blocks_settled():
		await Globals.async_wait(Globals.STAR_IDLE_TIME)
	
	# collect target to be cleared
	gStarState = StarState.TARGETING
	
	var targets = []
	if Globals.block_is_basic(targetType):
		# NOTE: if transform is basic, we target all of that type
		for blockIndex in gBlocks.size():
			if gBlocks[blockIndex].get_type() == targetType:
				targets.push_back(blockIndex)
	elif targetType == Globals.BLOCK_STAR:
		# NOTE: if transform is star, we target ALL combo blocks
		for blockIndex in gBlocks.size():
			if gBlocks[blockIndex].can_combo():
				targets.push_back(blockIndex)
	elif Globals.block_is_special(targetType) || Globals.block_is_rainbow(targetType):
		# NOTE: if transform is special or rainbow, we transform part of the blocks based on transform rate
		transformType = targetType
		var potentialTargets = []
		for blockIndex in gBlocks.size():
			if gBlocks[blockIndex].is_settled() && gBlocks[blockIndex].can_combo():
				potentialTargets.push_back(blockIndex)
		
		var count = potentialTargets.size()
		var maxCount = get_star_transform_count()
		
		potentialTargets.shuffle()
		potentialTargets.resize(min(count, maxCount))
		targets.append_array(potentialTargets)
	else:
		print("missing star interaction!")
	
	# activate all targets randomly
	var starSpeed = gStarSpeed
	var activeTargets = []
	targets.shuffle()
	
	while !gStopStar && targets.size():
		star.start_move(gBlocks[targets.front()].get_position(), starSpeed)
		starSpeed *= Globals.STAR_SPEEDUP
		await star.moved
		
		gBlocks[targets.front()].suspend_for_star()
		activeTargets.push_back(targets.pop_front())
	
	# move star to center of board
	if !gStopStar:
		star.start_move(Grid.rect.get_center(), gStarSpeed)
		await star.moved
	
	# linger in center of board
	var lingerTime = 0.0
	while !gStopStar && (lingerTime < Globals.STAR_LINGER):
		await Globals.async_wait(Globals.STAR_IDLE_TIME)
		lingerTime += Globals.STAR_IDLE_TIME
	
	# clear and score all targets
	gStarState = StarState.CLEARING
	var clearSpeed = Globals.STAR_CLEAR_SPEED
	
	while !gStopStar && activeTargets.size():
		await Globals.async_wait(clearSpeed)
		clearSpeed /= Globals.STAR_SPEEDUP
		
		var blockIndex = activeTargets.pop_front()
		increase_score(gBlocks[blockIndex].get_score(), Grid.center_pos_from_index(blockIndex))
		gBlocks[blockIndex].clear_smooth(transformType)
	
	star.clear_smooth()
	gStarState = StarState.IDLE

func activate_star_from_special(gridIndex, blockType):
	activate_star(gridIndex, gridIndex, blockType)

func use_special_block(blockIndex, direction, moveCost = 1):
	match gBlocks[blockIndex].get_type():
		Globals.BLOCK_SAW:
			if spawn_saw(blockIndex, direction):
				var block = gBlocks[blockIndex]
				if block.can_swap():
					increase_move_count(moveCost)
					block.clear_instant()
			else:
				gBlocks[blockIndex].start_shake()
		Globals.BLOCK_BOMB:
			if !Grid.has_next_index(blockIndex, direction) || direction == Globals.DIR_NONE:
				increase_move_count(moveCost)
				explode_bomb(blockIndex)
			else:
				increase_move_count(moveCost)
				move_bomb(blockIndex, direction)
		Globals.BLOCK_STAR:
			if Grid.has_next_index(blockIndex, direction) && direction != Globals.DIR_NONE:
				increase_move_count(moveCost)
				activate_star(blockIndex, Grid.get_next_index(blockIndex, direction))
			else:
				gBlocks[blockIndex].start_shake()

func can_manually_swap(sourceIndex, targetIndex):
	var sourceBlock = gBlocks[sourceIndex]; var targetBlock = gBlocks[targetIndex]
	var sourceValid = Globals.block_can_swap(sourceBlock.get_type())
	var targetValid = Globals.block_can_swap(targetBlock.get_type())
	
	var settled = (gBlocks[sourceIndex].is_settled() && gBlocks[targetIndex].is_settled())
	return (sourceValid && targetValid && settled)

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
		
		increase_move_count(1) # NOTE: increase move count even without combo
		swap_blocks(blockIndex, swapIndex, !comboAfterSwap)

func select_block(blockIndex):
	gSelectedBlock = blockIndex

func deselect_block():
	gSelectedBlock = -1

func is_block_selected():
	return ((gSelectedBlock > -1) && (gSelectedBlock < gBlocks.size()))

func are_specials_running():
	return ((gSawCount > 0) || (gStarState != StarState.IDLE))

func board_paused():
	return ((gBoardState == BoardState.UNLOADED) || Engine.is_editor_hint())

func input_allowed():
	var allowed = (!board_paused() && !are_specials_running() && (gBoardState == BoardState.PLAYING))
	if (gLimitType == Globals.Limit.MOVES): allowed = allowed && (get_moves_remaining() > 0)
	if (gLimitType == Globals.Limit.TIME ): allowed = allowed && (get_time_remaining()  > 0.0)
	
	return allowed

func _input(event):
	if input_allowed():
		event = make_input_local(event)
		if event is InputEventMouseButton:
			if event.is_pressed():
				if Grid.contains_pos(event.position):
					var gridIndex = Grid.index_from_pos(event.position)
					if !gBlocks[gridIndex].is_empty():
						select_block(gridIndex)
			elif is_block_selected():
				if gBlocks[gSelectedBlock].is_special():
					use_special_block(gSelectedBlock, Globals.DIR_NONE)
				elif gBlocks[gSelectedBlock].can_swap():
					gBlocks[gSelectedBlock].start_shake()
				
				deselect_block()

		if is_block_selected():
			var centerPos = Grid.center_pos_from_index(gSelectedBlock)
			var posDiff = event.position - centerPos
			
			if   posDiff.x < (-Grid.get_cell_dim().x * 0.75):
				try_block_move(gSelectedBlock, Globals.DIR_LEFT); deselect_block()
			elif posDiff.x > ( Grid.get_cell_dim().x * 0.75):
				try_block_move(gSelectedBlock, Globals.DIR_RIGHT); deselect_block()
			elif posDiff.y < (-Grid.get_cell_dim().y * 0.75):
				try_block_move(gSelectedBlock, Globals.DIR_ABOVE); deselect_block()
			elif posDiff.y > ( Grid.get_cell_dim().y * 0.75):
				try_block_move(gSelectedBlock, Globals.DIR_BELOW); deselect_block()

func board_progress_allowed():
	return (!are_specials_running() || (gStarState == StarState.WAITING))

func _process(delta: float) -> void:
	if !board_paused():
		# NOTE: process time (defeat is only processed after board is settled)
		gPlayTime += delta
		if (gLimitType == Globals.Limit.TIME): limit_changed.emit()
		
		# NOTE: progress blocks (moving, clearing, spinning, etc)
		var simpleDelta = snappedf(delta, 0.001) # NOTE: prevents floating point errors from desyncing blocks
		for block in gBlocks:
			block.progress(simpleDelta)
		
		if board_progress_allowed():
			if gCheckBoard:
				process_board()
				gCheckBoard = false
			elif are_blocks_settled() && !are_specials_running():
				if Logic.should_refresh(): # NOTE: check if board needs to be shuffled
					clear_score_bonus()
					refreshing_board.emit(); shuffle()
					Logic.refresh_executed()
				elif gBoardState == BoardState.PLAYING: # NOTE: check win/loss condition
					# TODO: if starting a star on the last move, it does not seem to get played out. FIX
					var unlimited        = (gLimitType == Globals.Limit.NONE)
					var moveLimitReached = (gLimitType == Globals.Limit.MOVES) && (get_moves_remaining() <= 0)
					var timeLimitReached = (gLimitType == Globals.Limit.TIME ) && (get_time_remaining()  <= 0.0)
					var limitReached     = (moveLimitReached || timeLimitReached)
					var scoreReached     = (gScore >= gScoreTarget)
					
					if scoreReached && (limitReached || unlimited):
						gBoardState = BoardState.VICTORY
						victory.emit()
					elif !scoreReached && limitReached:
						gBoardState = BoardState.DEFEAT
						defeat.emit()

func _on_block_cleared(): gCheckBoard = true
func _on_block_moved():   gCheckBoard = true
func _on_block_spawned(): gCheckBoard = true

func _on_saw_hit_block(coor, dir) -> void:
	var blockIndex = Grid.index_from_coor(coor)
	var block = gBlocks[blockIndex]
	
	if block.can_swap() && !block.is_busy():
		if block.get_type() == Globals.BLOCK_SAW:
			if ((dir == Globals.DIR_LEFT) || (dir == Globals.DIR_RIGHT)):
				spawn_saw(blockIndex, Globals.DIR_ABOVE)
				spawn_saw(blockIndex, Globals.DIR_BELOW)
			elif ((dir == Globals.DIR_ABOVE) || (dir == Globals.DIR_BELOW)):
				spawn_saw(blockIndex, Globals.DIR_LEFT)
				spawn_saw(blockIndex, Globals.DIR_RIGHT)
			
			block.clear_instant()
		elif block.get_type() == Globals.BLOCK_BOMB:
			explode_bomb(blockIndex)
		elif block.get_type() == Globals.BLOCK_STAR:
			activate_star_from_special(blockIndex, Globals.BLOCK_SAW)
		else:
			increase_score(gBlocks[blockIndex].get_score(), Grid.center_pos_from_index(blockIndex))
			gBlocks[blockIndex].clear_smooth()

func _on_saw_stopped() -> void:
	gSawCount -= 1
	gCheckBoard = gCheckBoard || (gSawCount == 0)

func _on_bomb_moved(bombIndex, targetIndex) -> void:
	if gBlocks[targetIndex].get_type() == Globals.BLOCK_SAW:
		gBlocks[targetIndex].clear_instant()
		explode_bomb(bombIndex)
		
		for dir in Globals.dirRange:
			spawn_saw(targetIndex, dir)
	elif gBlocks[targetIndex].get_type() == Globals.BLOCK_BOMB:
		gBlocks[targetIndex].clear_instant()
		explode_bomb(bombIndex, 5, 5)
	elif gBlocks[targetIndex].get_type() == Globals.BLOCK_STAR:
		gBlocks[targetIndex].clear_instant()
		explode_bomb(bombIndex)
		activate_star_from_special(targetIndex, Globals.BLOCK_BOMB)
	else:
		explode_bomb(bombIndex)
