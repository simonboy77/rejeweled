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
	if worldIndex < get_world_count():
		return worlds[worldIndex].size()
	
	return 0

func get_level_coor(worldIndex:int, levelIndex:int): return Vector2i(worldIndex, levelIndex)
func get_world_index(levelCoor:Vector2i): return levelCoor.x
func get_level_index(levelCoor:Vector2i): return levelCoor.y

func set_world_index(levelCoor:Vector2i, worldIndex:int): levelCoor.x = worldIndex; return levelCoor
func set_level_index(levelCoor:Vector2i, levelIndex:int): levelCoor.y = levelIndex; return levelCoor

func get_level(levelCoor:Vector2i) -> Level:
	var worldIndex = get_world_index(levelCoor); var levelIndex = get_level_index(levelCoor)
	if worldIndex < get_world_count():
		if levelIndex < get_level_count(worldIndex):
			return worlds[worldIndex][levelIndex]
	
	return null

func has_next_level(levelCoor:Vector2i) -> bool:
	var worldIndex = get_world_index(levelCoor); var levelIndex = get_level_index(levelCoor)
	if (levelIndex + 1) >= get_level_count(worldIndex):
		if (worldIndex + 1) >= get_world_count():
			return false
	
	return true

func get_next_level_coor(levelCoor:Vector2i) -> Vector2i:
	if has_next_level(levelCoor):
		levelCoor = set_level_index(levelCoor, (get_level_index(levelCoor) + 1) )
		if get_level_index(levelCoor) >= get_level_count(get_world_index(levelCoor)):
			levelCoor = set_level_index(levelCoor, 0)
			levelCoor = set_world_index(levelCoor, (get_world_index(levelCoor) + 1) )
	
	return levelCoor

var worlds = [
	[ # World 1
		Level.new(4, 4, PackedInt32Array([
			basic, basic, basic, basic,
			basic, basic, basic, basic,
			basic, basic, basic, basic,
			basic, basic, basic, basic,
		]), 100),
		
		Level.new(4, 5, PackedInt32Array([
			basic, basic, basic, basic,
			basic, gap,   gap,   basic,
			basic, gap,   gap,   basic,
			basic, basic, basic, basic,
			basic, basic, basic, basic
		]), 100),
		
		Level.new(5, 7, PackedInt32Array([
			empty, empty, empty, empty, gap,
			empty, gap,   gap,   gap,   empty,
			empty, empty, empty, empty, empty,
			empty, gap,   gap,   gap,   empty,
			empty, gap,   empty, gap,   empty,
			empty, gap,   empty, empty, empty,
			empty, gap,   gap,   gap,   empty,
		]), 100),
		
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
			basic, basic, basic, basic, basic, basic, basic, basic,
			basic, star,  basic, basic, basic, basic, basic, basic,
			basic, bomb,  basic, basic, basic, saw,   bomb,  basic,
			basic, basic, basic, basic, basic, basic, basic, saw,
		]), 100),
		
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
		]), 100),
		
		Level.new(4, 3, PackedInt32Array([
			gap, green, blue, green,
			gap, blue,  gap,  blue,
			red, red,   gap,  red,
		]), 100),
	],
]
