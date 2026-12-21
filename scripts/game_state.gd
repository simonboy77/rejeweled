# NOTE: this script is a Project Global
extends Node

class LevelState:
	var beaten:bool  = false
	var stars:int    = 0
	var hiscore:int  = 0
	var attempts:int = 0

class WorldState:
	var levelStates:Array[LevelState] = []

const DEFAULT_WORLD_INDEX = 0
const DEFAULT_LEVEL_INDEX = 0

# persistent data
var worldStates:Array[WorldState]

# non-persistent data
var selectedLevelCoor:Vector2i

func _init():
	clear_non_persistent_data()
	
	load_data()

func clear_persistent_data():
	worldStates = []
	
	for worldIndex in LevelList.get_world_count():
		var worldState = WorldState.new()
		for levelIndex in LevelList.get_level_count(worldIndex):
			var levelState = LevelState.new()
			worldState.levelStates.push_back(levelState)
		
		worldStates.push_back(worldState)

func clear_non_persistent_data():
	selectedLevelCoor = LevelUtil.get_level_coor(DEFAULT_WORLD_INDEX, DEFAULT_LEVEL_INDEX)

func load_data():
	clear_persistent_data()

func save_data():
	pass

# wrappers
func select_level(levelCoor:Vector2i):
	if LevelList.has_level(levelCoor):
		selectedLevelCoor = levelCoor

func get_level_state(levelCoor:Vector2i) -> LevelState:
	if LevelList.has_level(levelCoor):
		var worldIndex = LevelUtil.get_world_index(levelCoor); var levelIndex = LevelUtil.get_level_index(levelCoor)
		return worldStates[worldIndex].levelStates[levelIndex]
	
	return null

func get_next_level_state(levelCoor:Vector2i) -> LevelState:
	if LevelList.has_next_level(levelCoor):
		var nextCoor = LevelList.get_next_level_coor(levelCoor)
		return get_level_state(nextCoor)
	
	# NOTE: take null into account when using this function
	return null

func get_prev_level_state(levelCoor:Vector2i) -> LevelState:
	if LevelList.has_prev_level(levelCoor):
		var prevCoor = LevelList.get_prev_level_coor(levelCoor)
		return get_level_state(prevCoor)
	
	# NOTE: take null into account when using this function
	return null

func is_level_beaten(levelCoor:Vector2i) -> bool:
	var levelState = get_level_state(levelCoor)
	return false if (levelState == null) else levelState.beaten

func register_level_result(levelCoor:Vector2i, beaten:bool, score:int) -> void:
	var levelState = get_level_state(levelCoor)
	if levelState != null:
		levelState.beaten   = (levelState.beaten || beaten)
		levelState.hiscore  = maxi(levelState.hiscore, score)
		levelState.attempts += 1

func is_prev_level_beaten(levelCoor:Vector2i) -> bool:
	# NOTE: returns true on null so that no exception has to be made for the first level
	var prevLevel = get_prev_level_state(levelCoor)
	return true if (prevLevel == null) else prevLevel.beaten
