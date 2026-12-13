class_name Level extends Object

#TODO: highscores/attempts/rating should be held elsewhere, on the object that handles save data
# but not all levels are about score, its an integer that could represent score, moves used or seconds used

#TODO: create a tool that makes creating levels easier and pre-packs them to offload the running app
#TODO: a level could be compressed into a long number (or a byte array)

# new format, u32, 8-bit block type, 8-bit block flags, 16-bit tile flags
var dim:Vector2
var cells:PackedInt32Array = []

# var starOneThreshold = 0 # starOne is always granted on level completion
var starTwoThreshold = 0.8
var starThreeThreshold = 0.6

var limit = 100 # 0 is unlimited
var limitType = Globals.Limit.MOVES

var targetScore = 100 # 0 means score is not important
var targetShapes = 0 # for the shape-matching challenge

var wallModifier = 0 # walls have 1 by default, but it can be increased
var dirtyModifier = 0
var volatileLimit = 0

func _init(columns:int, rows:int, cellArray:PackedInt32Array, nTargetScore:int = 0):
	dim.x = columns
	dim.y = rows
	cells = cellArray
	
	targetScore = nTargetScore
