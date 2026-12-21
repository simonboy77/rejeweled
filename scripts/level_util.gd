# NOTE: this script is a Project Global
@tool
extends Node

# TODO: get_goal_text from level. like "get 100 points" or "get 12 4-combo's"
# TODO: function that returns a moveLimit from a given score and average points per move
# TODO: function that returns a timeLimit from a given score, average PPM and average time between moves

func get_level_coor(worldIndex:int, levelIndex:int): return Vector2i(worldIndex, levelIndex)
func get_world_index(levelCoor:Vector2i): return levelCoor.x
func get_level_index(levelCoor:Vector2i): return levelCoor.y

func set_world_index(levelCoor:Vector2i, worldIndex:int): levelCoor.x = worldIndex; return levelCoor
func set_level_index(levelCoor:Vector2i, levelIndex:int): levelCoor.y = levelIndex; return levelCoor

func get_block_type(level: Level, index: int):
	var entry = level.cells[index]
	return (entry & 0xFF)

func get_block_flags(level: Level, index: int):
	var entry = level.cells[index]
	return (entry & 0xFF00) >> 8

func get_tile_flags(level: Level, index: int):
	var entry = level.cells[index]
	return (entry & 0xFFFF0000) >> 16

func pack_entry(blockType: int, blockFlags: int, tileFlags: int) -> int:
	var entry = 0
	entry |= (blockType  & 0x000000FF)
	entry |= (blockFlags & 0x0000FF00) << 8
	entry |= (tileFlags  & 0xFFFF0000) << 16
	
	return entry

func fill(level: Level, packedCell: int, columns: int = 0, rows: int = 0):
	if((columns > 0) && (rows > 0)):
		level.dim.x = columns
		level.dim.y = rows
		level.cells.resize(columns * rows)
	
	level.cells.fill(packedCell)
