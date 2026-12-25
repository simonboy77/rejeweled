@tool
extends Node2D

var sprite = null; var Grid   = null

signal moved()

var gActive:bool; var gMoving:bool; var gClearing:bool
var gMoveTarget:Vector2; var gMoveSpeed:float; var gClearTime:float
var radians:float = 0.0

func _ready():
	sprite = $Sprite
	sprite.set_texture(Globals.block_texture_from_type(Globals.BLOCK_STAR))
	
	gActive = false; gMoving = false; gClearing = false
	gMoveTarget = Vector2(0.0, 0.0); gMoveSpeed  = 0.0
	gClearTime = 0.0

func assign_grid_instance(gridInstance):
	Grid = gridInstance

func activate():
	gActive = true

func start_move(target:Vector2, speed:float):
	gMoving     = true
	gMoveTarget = target
	gMoveSpeed  = speed

func clear_smooth():
	gClearing = true; gClearTime = 0.0
	sprite.set_scale(Vector2(1.2, 1.2))

func _process(delta):
	if gActive:
		sprite.rotate(delta * Globals.ROTATION_SPEED)
	
	if gMoving:
		set_position(get_position().move_toward(gMoveTarget, gMoveSpeed * delta))
		if get_position() == gMoveTarget:
			gMoving = false; moved.emit()
	
	if gClearing:
		gClearTime = clamp(gClearTime + delta, 0.0, Globals.BLOCK_CLEAR_TIME)
		sprite.set_scale(Vector2(1.2, 1.2).lerp(Vector2(0.0, 0.0), gClearTime / Globals.BLOCK_CLEAR_TIME))
		if gClearTime >= Globals.BLOCK_CLEAR_TIME:
			gClearing = false; queue_free()
