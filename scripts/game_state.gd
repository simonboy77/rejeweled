# NOTE: this script is a Project Global
extends Node

var LevelList  = preload("res://scripts/level_list.gd" ).new()

class LevelState:
	var beaten:bool  = false
	var stars:int    = 0
	var hiscore:int  = 0
	var attempts:int = 0

class WorldState:
	# TODO: star requirements?
	var levelStates:Array[LevelState] = []

const DEFAULT_GAME_MODE   = Globals.GameMode.NONE
const DEFAULT_WORLD_INDEX = 0
const DEFAULT_LEVEL_INDEX = 0

# persistent data
var worldStates:Array[WorldState]

# non-persistent data
var gameMode:Globals.GameMode
var curLevelCoor:Vector2i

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
	gameMode = DEFAULT_GAME_MODE
	curLevelCoor = LevelUtil.level_coor(DEFAULT_WORLD_INDEX, DEFAULT_LEVEL_INDEX)

func load_data():
	clear_persistent_data()

func save_data():
	pass

# wrappers
func get_game_mode() -> Globals.GameMode:  return gameMode

func in_adventure() -> bool: return (gameMode == Globals.GameMode.ADVENTURE)
func in_roguelike() -> bool: return (gameMode == Globals.GameMode.ROGUELIKE)
func in_test()      -> bool: return (gameMode == Globals.GameMode.TEST)

func set_game_mode(mode:Globals.GameMode):
	match mode:
		Globals.GameMode.ADVENTURE:
			set_world_to_highest_unlocked()
		
		Globals.GameMode.TEST:
			set_level_coor(LevelUtil.level_coor(LevelList.TEST_WORLD_INDEX, 0))
	
	gameMode = mode

func reset_game_mode():    set_game_mode(DEFAULT_GAME_MODE)
func set_adventure_mode(): set_game_mode(Globals.GameMode.ADVENTURE)
func set_roguelike_mode(): set_game_mode(Globals.GameMode.ROGUELIKE)
func set_test_mode():      set_game_mode(Globals.GameMode.TEST)

func set_level_coor(levelCoor:Vector2i): curLevelCoor = levelCoor

func get_level_coor()  -> Vector2i: return curLevelCoor
func get_world_index() -> int:      return LevelUtil.get_world_index(get_level_coor())
func get_level_index() -> int:      return LevelUtil.get_level_index(get_level_coor())

# wrappers for LevelList
func get_world_count() -> int:   return LevelList.get_world_count()
func get_level_count() -> int:   return LevelList.get_level_count(get_world_index())
func get_level()       -> Level: return LevelList.get_level(get_level_coor())

func get_world_name() -> String:
	return ("World %d" % [ get_world_index() + 1 ])

func get_level_name() -> String:
	return ("Level %d-%d" % [ get_world_index() + 1, get_level_index() + 1 ])

# wrappers for LevelState
func has_level_state(levelCoor:Vector2i) -> bool:
	# NOTE: this function serves to protect from discrepancies between GameState, LevelList and save data
	var worldIndex = LevelUtil.get_world_index(levelCoor); var levelIndex = LevelUtil.get_level_index(levelCoor)
	if (worldIndex >= 0) && (worldIndex < worldStates.size()):
		if (levelIndex >= 0) && (levelIndex < worldStates[worldIndex].levelStates.size()):
			return true
	
	return false

func get_level_state(levelCoor:Vector2i) -> LevelState:
	if LevelList.has_level(levelCoor) && has_level_state(levelCoor):
		var worldIndex = LevelUtil.get_world_index(levelCoor); var levelIndex = LevelUtil.get_level_index(levelCoor)
		return worldStates[worldIndex].levelStates[levelIndex]
	
	return null # NOTE: take null into account when calling this function

func get_next_level_state(levelCoor:Vector2i) -> LevelState:
	if LevelList.has_next_level(levelCoor):
		var nextCoor = LevelList.get_next_level_coor(levelCoor)
		return get_level_state(nextCoor)
	
	return null # NOTE: take null into account when calling this function

func get_prev_level_state(levelCoor:Vector2i) -> LevelState:
	if LevelList.has_prev_level(levelCoor):
		var prevCoor = LevelList.get_prev_level_coor(levelCoor)
		return get_level_state(prevCoor)
	
	return null # NOTE: take null into account when calling this function

func is_level_beaten(levelCoor:Vector2i) -> bool:
	var levelState = get_level_state(levelCoor)
	return false if (levelState == null) else levelState.beaten

func is_prev_level_beaten(levelCoor:Vector2i) -> bool:
	# NOTE: returns true on null so that no exception has to be made for the first level
	var prevLevel = get_prev_level_state(levelCoor)
	return true if (prevLevel == null) else prevLevel.beaten

func is_level_unlocked(levelCoor:Vector2i) -> bool:
	return is_prev_level_beaten(levelCoor)

func is_world_unlocked(worldIndex:int) -> bool:
	var firstLevelCoor = LevelUtil.level_coor(worldIndex, 0)
	return is_level_unlocked(firstLevelCoor)

func register_level_result(beaten:bool, score:int) -> void:
	var levelState = get_level_state(get_level_coor())
	if levelState != null:
		levelState.beaten   = (levelState.beaten || beaten)
		levelState.hiscore  = maxi(levelState.hiscore, score)
		levelState.attempts += 1

# wrappers for curLevelCoor handling
func set_world_to_highest_unlocked() -> void:
	for worldIndex in get_world_count():
		if is_world_unlocked(worldIndex):
			select_world(worldIndex)
		else:
			break

func select_level(levelCoor:Vector2i) -> bool:
	if LevelList.has_level(levelCoor): set_level_coor(levelCoor)
	return (levelCoor == get_level_coor())

func select_world(worldIndex:int) -> bool:
	var levelCoor = LevelUtil.level_coor(worldIndex, 0)
	return select_level(levelCoor)

func has_next_level() -> bool:
	return LevelList.has_next_level(get_level_coor())

func select_next_level() -> bool:
	if has_next_level():
		return select_level(LevelList.get_next_level_coor(get_level_coor()))
	
	return false
