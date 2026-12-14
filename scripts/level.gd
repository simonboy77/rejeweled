class_name Level extends Object

#TODO: highscores/attempts/rating should be held elsewhere, on the object that handles save data
# but not all levels are about score, its an integer that could represent score, moves used or seconds used

#TODO: create a tool that makes creating levels easier and pre-packs them to offload the running app
#TODO: a level could be compressed into a long number (or a byte array)

# new format, u32, 8-bit block type, 8-bit block flags, 16-bit tile flags
var dim:Vector2i = Vector2i(0, 0)
var cells:PackedInt32Array = []

# var starOneThreshold = 0 # starOne is always granted on level completion
var starTwoThreshold:float = 0.8
var starThreeThreshold:float = 0.6

var limit:int = 100 # 0 is unlimited
var limitType:Globals.Limit = Globals.Limit.MOVES

var targetScore:int  = 100 # 0 means score is not important
var targetShapes:int = 0 # for the shape-matching challenge

# NOTE: all of these are 1 by default, but can be increased for increased difficulty
var wallModifier:int  = 0
var dirtyModifier:int = 0
var volatileLimit:int = 0

func _init(columns:int, rows:int, cellArray:PackedInt32Array,
		_targetScore:int = 0, _limit:int = 0, _limitType:Globals.Limit = Globals.Limit.MOVES,
		_targetShapes:int = 0):
	dim.x = columns
	dim.y = rows
	cells = cellArray
	
	targetScore  = _targetScore
	targetShapes = _targetShapes
	
	limit = _limit
	limitType = _limitType
