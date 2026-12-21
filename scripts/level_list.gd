# NOTE: this script is a Project Global
extends Node

var red   = LevelUtil.pack_entry(Globals.BLOCK_RED,   0, 0)
var green = LevelUtil.pack_entry(Globals.BLOCK_GREEN, 0, 0)
var blue  = LevelUtil.pack_entry(Globals.BLOCK_BLUE,  0, 0)

var basic = LevelUtil.pack_entry(Globals.BLOCK_RANDOM,  0, 0)
var empty = LevelUtil.pack_entry(Globals.BLOCK_EMPTY,   0, 0)
var gap   = LevelUtil.pack_entry(Globals.BLOCK_GAP,     0, 0)

var rainb = LevelUtil.pack_entry(Globals.BLOCK_RAINBOW, 0, 0)
var saw   = LevelUtil.pack_entry(Globals.BLOCK_SAW,     0, 0)
var bomb  = LevelUtil.pack_entry(Globals.BLOCK_BOMB,    0, 0)
var star  = LevelUtil.pack_entry(Globals.BLOCK_STAR,    0, 0)

func get_world_count() -> int:
	return worlds.size()

func get_level_count(worldIndex:int) -> int:
	# TODO: test how ternary operators work. are the return values checked before the true/false check?
	# would the following cause an invalid read when worldIndex is >= get_world_count() ?
	# worlds[worldIndex].size() if (worldIndex < get_world_count()) else 0
	return 0 if (worldIndex >= get_world_count()) else worlds[worldIndex].size()

func get_level_coor(worldIndex:int, levelIndex:int): return Vector2i(worldIndex, levelIndex)
func get_world_index(levelCoor:Vector2i): return levelCoor.x
func get_level_index(levelCoor:Vector2i): return levelCoor.y

func set_world_index(levelCoor:Vector2i, worldIndex:int): levelCoor.x = worldIndex; return levelCoor
func set_level_index(levelCoor:Vector2i, levelIndex:int): levelCoor.y = levelIndex; return levelCoor

func has_level(levelCoor:Vector2) -> bool:
	var worldIndex = get_world_index(levelCoor); var levelIndex = get_level_index(levelCoor)
	if (worldIndex < get_world_count()) && (levelIndex < get_level_count(worldIndex)):
		return true
	
	return false

func get_level(levelCoor:Vector2i) -> Level:
	if has_level(levelCoor):
		var worldIndex = get_world_index(levelCoor); var levelIndex = get_level_index(levelCoor)
		return worlds[worldIndex][levelIndex]
	
	return null

func get_next_level_coor(levelCoor:Vector2i) -> Vector2i:
	if has_level(levelCoor):
		var worldIndex = get_world_index(levelCoor); var levelIndex = get_level_index(levelCoor)
		if (levelIndex + 1) < get_level_count(worldIndex):
			levelCoor = get_level_coor(worldIndex, levelIndex + 1)
		else:
			worldIndex += 1 # NOTE: find the next existing world with levels
			while (worldIndex < get_world_count()) && (get_level_count(worldIndex) == 0):
				worldIndex += 1 # run as long as worldIndex is in-bounds and has zero levels
			
			if worldIndex < get_world_count():
				levelCoor = get_level_coor(worldIndex, 0)
	
	return levelCoor

func get_prev_level_coor(levelCoor:Vector2i) -> Vector2i:
	if has_level(levelCoor):
		var worldIndex = get_world_index(levelCoor); var levelIndex = get_level_index(levelCoor)
		if levelIndex > 0:
			levelCoor = get_level_coor(worldIndex, levelIndex - 1)
		else:
			worldIndex -= 1 # NOTE: find the prev existing world with levels
			while (worldIndex > 0) && (get_level_count(worldIndex) == 0):
				worldIndex += 1 # run as long as worldIndex is in-bounds and has zero levels
			
			if worldIndex > 0:
				levelIndex = get_level_count(worldIndex) - 1
				levelCoor = get_level_coor(worldIndex, levelIndex)
	
	return levelCoor

func has_next_level(levelCoor:Vector2i) -> bool:
	var nextCoor = get_next_level_coor(levelCoor)
	return (nextCoor != levelCoor)

func has_prev_level(levelCoor:Vector2i) -> bool:
	var prevCoor = get_prev_level_coor(levelCoor)
	return (prevCoor != levelCoor)

func get_next_level(levelCoor:Vector2i) -> Level:
	var nextCoor = get_next_level_coor(levelCoor)
	return null if (nextCoor == levelCoor) else get_level(nextCoor)

func get_prev_level(levelCoor:Vector2i) -> Level:
	var prevCoor = get_prev_level_coor(levelCoor)
	return null if (prevCoor == levelCoor) else get_level(prevCoor)

# TODO: create test world, a separate 1d array of Levels
var worlds = [
	[ # World 1
		Level.new(4, 4, PackedInt32Array([
			basic, basic, basic, basic,
			basic, basic, basic, basic,
			basic, basic, basic, basic,
			basic, basic, basic, basic,
		]), 20),
		
		Level.new(4, 5, PackedInt32Array([
			basic, basic, basic, basic,
			basic, gap,   gap,   basic,
			basic, gap,   gap,   basic,
			basic, basic, basic, basic,
			basic, basic, basic, basic
		]), 20),
		
		Level.new(5, 7, PackedInt32Array([
			empty, empty, empty, empty, gap,
			empty, gap,   gap,   gap,   empty,
			empty, empty, empty, empty, empty,
			empty, gap,   gap,   gap,   empty,
			empty, gap,   empty, gap,   empty,
			empty, gap,   empty, empty, empty,
			empty, gap,   gap,   gap,   empty,
		]), 20),
		
		Level.new(6, 6, PackedInt32Array([
			basic, basic, basic, basic, basic, basic,
			basic, basic, basic, basic, basic, basic,
			basic, basic, basic, basic, basic, basic,
			basic, basic, basic, basic, basic, basic,
			basic, basic, basic, basic, basic, basic,
			basic, basic, basic, basic, basic, basic,
		]), 10, 20, Globals.Limit.MOVES),
		
		Level.new(6, 6, PackedInt32Array([
			basic, basic, basic, basic, basic, basic,
			basic, basic, basic, basic, basic, basic,
			basic, basic, basic, basic, basic, basic,
			basic, basic, basic, basic, basic, basic,
			basic, basic, basic, basic, basic, basic,
			basic, basic, basic, basic, basic, basic,
		]), 100, 2, Globals.Limit.TIME),
		
		Level.new(8, 8, PackedInt32Array([
			gap,   gap,   gap,   gap,   gap,   gap,   gap,   empty,
			empty, empty, empty, empty, empty, empty, gap,   empty,
			empty, gap,   gap,   gap,   gap,   empty, gap,   empty,
			empty, gap,   empty, empty, gap,   empty, gap,   empty,
			empty, gap,   empty, gap,   gap,   empty, gap,   empty,
			empty, gap,   empty, empty, empty, empty, gap,   empty,
			empty, gap,   gap,   gap,   gap,   gap,   gap,   empty,
			empty, empty, empty, empty, empty, empty, empty, empty
		]), 100),
		
		Level.new(8, 8, PackedInt32Array([
			empty, gap,   gap,   gap,   gap,   gap,   gap,   empty,
			empty, gap,   empty, empty, empty, empty, gap,   empty,
			empty, empty, empty, empty, empty, empty, empty, empty,
			empty, gap,   empty, empty, empty, empty, gap,   empty,
			empty, gap,   empty, empty, empty, empty, gap,   empty,
			empty, gap,   empty, gap,   gap,   empty, gap,   empty,
			empty, gap,   empty, gap,   gap,   empty, gap,   empty,
			empty, empty, empty, gap,   gap,   empty, empty, empty
		]), 100),
		
		Level.new(8, 8, PackedInt32Array([
			basic, gap,   gap,   gap,   gap,   gap,   gap,   basic,
			basic, gap,   basic, basic, basic, basic, gap,   basic,
			basic, basic, basic, basic, basic, basic, basic, basic,
			basic, gap,   basic, basic, basic, basic, gap,   basic,
			basic, gap,   basic, basic, basic, basic, gap,   basic,
			basic, gap,   basic, gap,   gap,   basic, gap,   basic,
			basic, gap,   basic, gap,   gap,   basic, gap,   basic,
			basic, basic, basic, gap,   gap,   basic, basic, basic
		]), 100),
		
		Level.new(8, 8, PackedInt32Array([
			saw,   basic, basic, basic, basic, basic, basic, saw,
			saw,   saw,   basic, basic, basic, basic, saw,   basic,
			basic, basic, saw,   basic, basic, saw,   basic, basic,
			basic, basic, basic, saw,   saw,   basic, basic, basic,
			basic, basic, basic, basic, basic, basic, basic, basic,
			basic, basic, basic, saw,   basic, saw,   basic, basic,
			basic, basic, saw,   basic, basic, basic, saw,   basic,
			saw,   basic, basic, basic, basic, basic, basic, saw,
		]), 100),
		
		Level.new(8, 8, PackedInt32Array([
			basic, basic, basic, basic, basic, basic, basic, basic,
			basic, basic, basic, basic, basic, basic, basic, basic,
			basic, basic, basic, basic, basic, basic, basic, basic,
			basic, basic, basic, basic, basic, basic, basic, basic,
			basic, basic, basic, basic, basic, basic, basic, basic,
			basic, basic, basic, basic, basic, basic, basic, basic,
			basic, basic, basic, basic, basic, basic, basic, basic,
			basic, basic, basic, basic, basic, basic, basic, basic,
		]), 100),
		
		Level.new(8, 8, PackedInt32Array([
			basic, basic, basic, basic, basic, basic, basic, basic,
			basic, basic, bomb,  rainb, basic, basic, basic, basic,
			basic, basic, bomb,  star,  saw,   saw,   basic, basic,
			basic, basic, basic, star,  basic, basic, basic, basic,
			basic, basic, basic, basic, basic, basic, bomb,  basic,
			basic, star,  basic, saw,   basic, basic, basic, basic,
			basic, bomb,  basic, basic, basic, saw,   bomb,  basic,
			basic, basic, basic, basic, basic, basic, basic, saw,
		]), 10000),
		
		Level.new(2, 3, PackedInt32Array([
			basic, basic,
			basic, basic,
			basic, basic,
		]), 100),
		
		Level.new(7, 7, PackedInt32Array([
			basic, basic, basic, basic, basic, basic, basic,
			basic, basic, basic, basic, basic, basic, basic,
			basic, basic, saw,   saw,   saw,   basic, basic,
			basic, basic, saw,   bomb,  saw,   basic, basic,
			basic, basic, saw,   saw,   saw,   basic, basic,
			basic, basic, basic, basic, basic, basic, basic,
			basic, basic, basic, basic, basic, basic, basic,
		]), 100),
		
		Level.new(1, 8, PackedInt32Array([
			empty,
			empty,
			empty,
			empty,
			empty,
			empty,
			empty,
			empty,
		]), 1),
		
		Level.new(4, 3, PackedInt32Array([
			gap, green, blue, green,
			gap, blue,  gap,  blue,
			red, red,   gap,  red,
		]), 1),
	],
]
