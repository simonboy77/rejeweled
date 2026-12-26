@tool
extends Node

var Grid = null; var thread: Thread
var gStopThread = false; var gShouldRefresh = false

func _init():
	thread = Thread.new()
	gStopThread = false
	gShouldRefresh = false

func assign_grid_instance(gridInstance):
	Grid = gridInstance

func should_refresh():
	return (gShouldRefresh && !thread.is_alive())

func refresh_executed():
	gShouldRefresh = false

func get_blocks_overview(blocks:Array[Node]) -> Array[int]:
	var blocksOverview:Array[int] = []
	for block in blocks:
		if block.is_settled():
			blocksOverview.append(block.get_type())
		else:
			blocksOverview.append(Globals.BLOCK_EMPTY)

	return blocksOverview

# NOTE: this is the internal version, use get_combo_at_overview_index instead
func _get_combo_at_overview_index(blocksOverview:Array[int], blockIndex:int, blocksChecked:Array[bool], comboBlocks:Array[int]):
	var partOfCombo = false
	if !blocksChecked[blockIndex]:
		blocksChecked[blockIndex] = true
		var matchType = blocksOverview[blockIndex]
		
		# these are leading if any hasX is false, the type and index vars associated with that position are garbage
		var hasLeft  = Grid.has_left_index( blockIndex); var hasAbove = Grid.has_above_index(blockIndex)
		var hasRight = Grid.has_right_index(blockIndex); var hasBelow = Grid.has_below_index(blockIndex)
		var hasLeftAbove = (hasLeft && hasAbove); var hasRightAbove = (hasRight && hasAbove)
		var hasLeftBelow = (hasLeft && hasBelow); var hasRightBelow = (hasRight && hasBelow)
		
		# indexes could be garbage, always check hasX bools first!
		var leftIndex      = Grid.get_left_index( blockIndex); var aboveIndex      = Grid.get_above_index(blockIndex)
		var rightIndex     = Grid.get_right_index(blockIndex); var belowIndex      = Grid.get_below_index(blockIndex)
		var leftAboveIndex = Grid.get_left_index( aboveIndex); var rightAboveIndex = Grid.get_right_index(aboveIndex)
		var leftBelowIndex = Grid.get_left_index( belowIndex); var rightBelowIndex = Grid.get_right_index(belowIndex)
		
		# types could be garbage, always check hasX bools first! has_index is only used so we stay in array bounds
		var leftType  = blocksOverview[ leftIndex] if Grid.has_index( leftIndex) else Globals.BLOCK_EMPTY
		var aboveType = blocksOverview[aboveIndex] if Grid.has_index(aboveIndex) else Globals.BLOCK_EMPTY
		var rightType = blocksOverview[rightIndex] if Grid.has_index(rightIndex) else Globals.BLOCK_EMPTY
		var belowType = blocksOverview[belowIndex] if Grid.has_index(belowIndex) else Globals.BLOCK_EMPTY
		
		var leftAboveType  = blocksOverview[ leftAboveIndex] if Grid.has_index( leftAboveIndex) else Globals.BLOCK_EMPTY
		var leftBelowType  = blocksOverview[ leftBelowIndex] if Grid.has_index( leftBelowIndex) else Globals.BLOCK_EMPTY
		var rightAboveType = blocksOverview[rightAboveIndex] if Grid.has_index(rightAboveIndex) else Globals.BLOCK_EMPTY
		var rightBelowType = blocksOverview[rightBelowIndex] if Grid.has_index(rightBelowIndex) else Globals.BLOCK_EMPTY
		
		# check left row
		if hasLeft && Grid.has_left_index(leftIndex):
			var farLeftIndex = Grid.get_left_index(leftIndex)
			if Globals.blocks_match_3(matchType, leftType, blocksOverview[farLeftIndex]):
				_get_combo_at_overview_index(blocksOverview,    leftIndex, blocksChecked, comboBlocks)
				_get_combo_at_overview_index(blocksOverview, farLeftIndex, blocksChecked, comboBlocks)
				partOfCombo = true
		
		# check above column
		if hasAbove && Grid.has_above_index(aboveIndex):
			var farAboveIndex = Grid.get_above_index(aboveIndex)
			if Globals.blocks_match_3(matchType, aboveType, blocksOverview[farAboveIndex]):
				_get_combo_at_overview_index(blocksOverview,    aboveIndex, blocksChecked, comboBlocks)
				_get_combo_at_overview_index(blocksOverview, farAboveIndex, blocksChecked, comboBlocks)
				partOfCombo = true
		
		# check right row
		if hasRight && Grid.has_right_index(rightIndex):
			var farRightIndex = Grid.get_right_index(rightIndex)
			if Globals.blocks_match_3(matchType, rightType, blocksOverview[farRightIndex]):
				_get_combo_at_overview_index(blocksOverview,    rightIndex, blocksChecked, comboBlocks)
				_get_combo_at_overview_index(blocksOverview, farRightIndex, blocksChecked, comboBlocks)
				partOfCombo = true
		
		# check below column
		if hasBelow && Grid.has_below_index(belowIndex):
			var farBelowIndex = Grid.get_below_index(belowIndex)
			if Globals.blocks_match_3(matchType, belowType, blocksOverview[farBelowIndex]):
				_get_combo_at_overview_index(blocksOverview,    belowIndex, blocksChecked, comboBlocks)
				_get_combo_at_overview_index(blocksOverview, farBelowIndex, blocksChecked, comboBlocks)
				partOfCombo = true
		
		# check plus rows from middle
		if hasLeft && hasRight && Globals.blocks_match_3(matchType, leftType, rightType):
			_get_combo_at_overview_index(blocksOverview,  leftIndex, blocksChecked, comboBlocks)
			_get_combo_at_overview_index(blocksOverview, rightIndex, blocksChecked, comboBlocks)
			partOfCombo = true
		
		if hasAbove && hasBelow && Globals.blocks_match_3(matchType, aboveType, belowType):
			_get_combo_at_overview_index(blocksOverview, aboveIndex, blocksChecked, comboBlocks)
			_get_combo_at_overview_index(blocksOverview, belowIndex, blocksChecked, comboBlocks)
			partOfCombo = true
		
		# check 2x2 areas
		if hasLeftAbove && Globals.blocks_match_4(matchType,  leftType, aboveType,  leftAboveType):
			_get_combo_at_overview_index(blocksOverview,      leftIndex, blocksChecked, comboBlocks)
			_get_combo_at_overview_index(blocksOverview,     aboveIndex, blocksChecked, comboBlocks)
			_get_combo_at_overview_index(blocksOverview, leftAboveIndex, blocksChecked, comboBlocks)
			partOfCombo = true
		
		if hasLeftBelow && Globals.blocks_match_4(matchType,  leftType, belowType,  leftBelowType):
			_get_combo_at_overview_index(blocksOverview,      leftIndex, blocksChecked, comboBlocks)
			_get_combo_at_overview_index(blocksOverview,     belowIndex, blocksChecked, comboBlocks)
			_get_combo_at_overview_index(blocksOverview, leftBelowIndex, blocksChecked, comboBlocks)
			partOfCombo = true
		
		if hasRightAbove && Globals.blocks_match_4(matchType, rightType, aboveType, rightAboveType):
			_get_combo_at_overview_index(blocksOverview,      rightIndex, blocksChecked, comboBlocks)
			_get_combo_at_overview_index(blocksOverview,      aboveIndex, blocksChecked, comboBlocks)
			_get_combo_at_overview_index(blocksOverview, rightAboveIndex, blocksChecked, comboBlocks)
			partOfCombo = true
		
		if hasRightBelow && Globals.blocks_match_4(matchType, rightType, belowType, rightBelowType):
			_get_combo_at_overview_index(blocksOverview,      rightIndex, blocksChecked, comboBlocks)
			_get_combo_at_overview_index(blocksOverview,      belowIndex, blocksChecked, comboBlocks)
			_get_combo_at_overview_index(blocksOverview, rightBelowIndex, blocksChecked, comboBlocks)
			partOfCombo = true

		# mark block
		if partOfCombo: comboBlocks.append(blockIndex)
	
	return partOfCombo

func get_combo_at_overview_index(blocksOverview:Array[int], blockIndex:int, comboBlocks:Array[int]) -> bool:
	var blocksChecked:Array[bool] = []; blocksChecked.resize(blocksOverview.size()); blocksChecked.fill(false)
	return _get_combo_at_overview_index(blocksOverview, blockIndex, blocksChecked, comboBlocks)

func get_combo_at_index(blocks:Array[Node], blockIndex:int, comboBlocks:Array[int]) -> bool:
	var blocksOverview = get_blocks_overview(blocks)
	return get_combo_at_overview_index(blocksOverview, blockIndex, comboBlocks)

func has_combo_at_overview_index(blocksOverview:Array[int], blockIndex:int, comboBlocks:Array[int] = []) -> bool:
	# NOTE: if also interested in the combo itself, pass comboBlocks
	return get_combo_at_overview_index(blocksOverview, blockIndex, comboBlocks)

func has_combo_at_index(blocks:Array[Node], blockIndex:int, comboBlocks:Array[int] = []) -> bool:
	# NOTE: if also interested in the combo itself, pass comboBlocks
	return get_combo_at_index(blocks, blockIndex, comboBlocks)

func get_all_overview_combos(blocksOverview:Array[int]) -> Array[Array]:
	# NOTE: this return an Array[Array[int]], a 2d array containing every combo found
	var comboList:Array[Array] = []; var blockAlreadyInCombo:Array[bool] = []
	blockAlreadyInCombo.resize(blocksOverview.size()); blockAlreadyInCombo.fill(false)
	
	for blockIndex in blocksOverview.size():
		if !blockAlreadyInCombo[blockIndex] && Globals.block_can_swap(blocksOverview[blockIndex]):
			var comboBlocks:Array[int] = [] # stores indexes of all blocks in combo
			if get_combo_at_overview_index(blocksOverview, blockIndex, comboBlocks):
				comboList.append(comboBlocks)
				for comboBlockIndex in comboBlocks:
					blockAlreadyInCombo[comboBlockIndex] = true
	
	return comboList

func get_all_combos(blocks:Array[Node]) -> Array[Array]:
	var blocksOverview = get_blocks_overview(blocks)
	return get_all_overview_combos(blocksOverview)

func swap_overview_blocks(blocksOverview, sourceIndex, targetIndex):
	var sourceType = blocksOverview[sourceIndex]
	blocksOverview[sourceIndex] = blocksOverview[targetIndex]
	blocksOverview[targetIndex] = sourceType

func has_combo_after_overview_swap(blocksOverview:Array[int], sourceIndex:int, targetIndex:int) -> bool:
	var hasCombo = false
	if Globals.block_can_swap(blocksOverview[sourceIndex]) && Globals.block_can_swap(blocksOverview[targetIndex]):
		swap_overview_blocks(blocksOverview, sourceIndex, targetIndex)
		hasCombo = (hasCombo || has_combo_at_overview_index(blocksOverview, sourceIndex))
		hasCombo = (hasCombo || has_combo_at_overview_index(blocksOverview, targetIndex))
		swap_overview_blocks(blocksOverview, sourceIndex, targetIndex)
	
	return hasCombo

func has_combo_after_swap(blocks:Array[Node], sourceIndex:int, targetIndex:int) -> bool:
	var blocksOverview = get_blocks_overview(blocks)
	return has_combo_after_overview_swap(blocksOverview, sourceIndex, targetIndex)

func check_overview_for_swap_combos(blocksOverview:Array[int]):
	# NOTE: if there's a special block, then there's always an option (FOR NOW)
	for blockType in blocksOverview:
		if Globals.block_is_special(blockType):
			return
	
	var coor = Vector2(0, 0); var swapComboFound = false
	var checkDirs = [ Globals.DIR_RIGHT, Globals.DIR_BELOW ]
	
	while !gStopThread && !swapComboFound && Grid.has_coor(coor):
		var blockIndex = Grid.index_from_coor(coor)
		if Globals.block_can_swap(blocksOverview[blockIndex]):
			for dir in checkDirs:
				if Grid.has_next_index(blockIndex, dir):
					var nextIndex = Grid.get_next_index(blockIndex, dir)
					if has_combo_after_overview_swap(blocksOverview, blockIndex, nextIndex):
						swapComboFound = true; break
		
		coor = Grid.get_next_coor(coor)
	
	gShouldRefresh = !swapComboFound

func stop_swap_combo_check_thread():
	if thread.is_alive() || thread.is_started():
		gStopThread = true; thread.wait_to_finish()

func restart_swap_combo_check_thread(blocks:Array[Node]):
	stop_swap_combo_check_thread()
	gStopThread = false; gShouldRefresh = false
	
	var blocksOverview = get_blocks_overview(blocks)
	thread.start(check_overview_for_swap_combos.bind(blocksOverview))

func start_swap_combo_check_thread(blocks:Array[Node]):
	restart_swap_combo_check_thread(blocks)

func calc_block_paths(blocks:Array[Node], paths:Array[Array]) -> void:
	# TODO: this has be optimizable
	paths.clear()
	paths.resize(Grid.get_count())
	
	for col in Grid.get_cols():
		var blockIndex = Grid.index_from_coor(Vector2(col, 0))
		if !blocks[blockIndex].is_gap():
			paths[blockIndex].push_front(Globals.DIR_ABOVE)
	
	var allPathed = false
	var pathDepth = 1
	
	while(!allPathed):
		allPathed = true
		
		for pathIndex in paths.size():
			var path = paths[pathIndex]
			if path.size() == pathDepth:
				for dir in Globals.dirRange:
					if Grid.has_next_index(pathIndex, dir):
						var nextIndex = Grid.get_next_index(pathIndex, dir)
						if paths[nextIndex].size() == 0 && !blocks[nextIndex].is_gap():
							allPathed = false
							paths[nextIndex] = path.duplicate()
							paths[nextIndex].push_front(Globals.opposite_direction(dir))
		
		pathDepth += 1

func calc_sorted_path_lengths(paths:Array[Array], pathsByLength:Array[int]):
	pathsByLength.clear()
	
	var pathLengths = []
	for pathIndex in paths.size():
		pathLengths.push_back(paths[pathIndex].size())
	
	var stillPaths = true
	while(stillPaths):
		var longestPath = 0
		var longestPathIndex = 0
		for pathIndex in pathLengths.size():
			if pathLengths[pathIndex] > longestPath:
				longestPath = pathLengths[pathIndex]
				longestPathIndex = pathIndex
		
		if longestPath > 0:
			pathsByLength.push_back(longestPathIndex)
			pathLengths[longestPathIndex] = 0
		else:
			stillPaths = false
