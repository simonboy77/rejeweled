class_name Level extends Object

var dim:Vector2
var blocks:PackedByteArray = []

#TODO: get_goal_text from level. like "get 100 points" or "get 12 4-combo's"

var highScore = 0
var attempts = 0
var starRating = 0
var starOneScoreThreshold = 0
var starTwoScoreThreshold = 0
var starThreeScoreThreshold = 0

func _init(columns:int = 0, rows:int = 0, blockList:PackedByteArray = []):
	dim.x = columns
	dim.y = rows
	blocks = blockList

func generate(columns: int, rows:int, blockType:int):
	dim.x = columns
	dim.y = rows
	blocks.resize(columns * rows)
	blocks.fill(blockType)
