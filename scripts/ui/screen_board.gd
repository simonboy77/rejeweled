extends Control

# TODO: make a separate scene for the level result overlay

var refreshAnim = false;
var refreshAnimTime = 0.0

var Board = null
var LevelLabel = null; var RefreshLabel = null

var ScoreBar = null; var ScoreLabelVal = null; var ScoreLabelDesc = null
var LimitBar = null; var LimitLabelVal = null; var LimitLabelDesc = null

var overlayScene = preload("res://scenes/overlay_result.tscn")
var Overlay = null
var ResultLabel = null
var BackButton = null; var RedoButton = null; var NextButton = null

# add the star thresholds to the limitbar (and maybe make it go from green to red with less limit)
# the scoreBar could also have colour
# the bars could also say in text what they represent, like "moves remaining" or "score"
# the board could also start turning red when we are close to the limit?

func _init() -> void: # NOTE: important for consistent ui behaviour between editor and build
	hide()

func _ready() -> void:
	Board = $BoardRect/Board
	LevelLabel = $Lbl_Level; RefreshLabel = $BoardRect/Lbl_Refresh
	
	ScoreBar = $Bar_Score; ScoreLabelVal = $Bar_Score/Lbl_Val; ScoreLabelDesc = $Bar_Score/Lbl_Desc
	LimitBar = $Bar_Limit; LimitLabelVal = $Bar_Limit/Lbl_Val; LimitLabelDesc = $Bar_Limit/Lbl_Desc
	
	Overlay = overlayScene.instantiate(); Overlay.hide(); add_child(Overlay)
	ResultLabel = Overlay.get_node("Box/Lbl_Result")
	BackButton  = Overlay.get_node("Box/Btn_Back")
	RedoButton  = Overlay.get_node("Box/Btn_Redo")
	NextButton  = Overlay.get_node("Box/Btn_Next")
	
	RefreshLabel.hide()
	Overlay.hide()
	
	ScoreBar.set_min(0.0); ScoreBar.set_max(1.0); ScoreBar.set_value(0.0); ScoreBar.set_step(1.0)
	LimitBar.set_min(0.0); LimitBar.set_max(1.0); LimitBar.set_value(1.0); LimitBar.set_step(1.0)
	
	Board.level_loaded.connect(_on_level_loaded)
	Board.refreshing_board.connect(_on_refreshing_board)
	
	Board.score_changed.connect(_on_score_changed)
	Board.limit_changed.connect(_on_limit_changed)
	
	Board.victory.connect(_on_victory)
	Board.defeat.connect(_on_defeat)
	
	BackButton.pressed.connect(%Navigator.back)
	RedoButton.pressed.connect(load_current_level)
	NextButton.pressed.connect(load_next_level)

func enter():
	show()
	
	# NOTE: let container layout build-up first so the board get's loaded with the correct rect
	await get_tree().process_frame
	load_current_level()

func exit():
	Overlay.hide()
	Board.reset()
	hide()

func load_current_level():
	Overlay.hide()
	Board.load_level_object(GameState.get_level())

func load_next_level():
	if GameState.select_next_level():
		load_current_level()

func _on_level_loaded():
	LevelLabel.set_text(GameState.get_level_name())
	
	ScoreBar.set_max(Board.get_target_score()); ScoreBar.set_value(Board.get_score())
	ScoreLabelVal.set_text("%d" % ScoreBar.get_value())
	
	var limit = Board.get_limit()
	LimitBar.set_max(limit); LimitBar.set_value(limit)
	
	var limitType = Board.get_limit_type()
	if limitType == Globals.Limit.NONE:
		LimitLabelDesc.set_text("")
		LimitLabelVal.set_text("Unlimited")
	elif limitType == Globals.Limit.MOVES:
		LimitBar.set_step(1.0)
		LimitLabelDesc.set_text(" Moves Left ")
		LimitLabelVal.set_text("%d" % Board.get_moves_remaining())
	elif limitType == Globals.Limit.TIME:
		LimitBar.set_step(0.001)
		LimitLabelDesc.set_text("")
		LimitLabelVal.set_text("%.1f" % Board.get_time_remaining())

func _on_score_changed(score):
	ScoreBar.set_value(score)
	ScoreLabelVal.set_text("%d" % score)

func _on_limit_changed():
	var limitType = Board.get_limit_type()
	if limitType == Globals.Limit.MOVES:
		var movesRemaining = Board.get_moves_remaining()
		LimitBar.set_value(movesRemaining)
		LimitLabelVal.set_text("%d" % movesRemaining)
	elif limitType == Globals.Limit.TIME:
		var timeRemaining = Board.get_time_remaining()
		LimitBar.set_value(timeRemaining)
		LimitLabelVal.set_text("%.1f" % timeRemaining)

func _on_refreshing_board():
	start_refresh_anim()

func _on_victory():
	GameState.register_level_result(true, Board.get_score())
	
	ResultLabel.set_text("Victory!")
	NextButton.set_disabled(!GameState.has_next_level())
	Overlay.show()

func _on_defeat():
	GameState.register_level_result(false, Board.get_score())
	
	ResultLabel.set_text("Defeat...")
	NextButton.set_disabled(true)
	Overlay.show()

func _process(delta) -> void:
	progress_refresh_anim(delta)

func start_refresh_anim():
	RefreshLabel.set_scale(Vector2(0.0, 0.0))
	RefreshLabel.set_rotation(0); RefreshLabel.set_visible(true)
	refreshAnim = true; refreshAnimTime = 0.0

func progress_refresh_anim(delta):
	if refreshAnim:
		refreshAnimTime = clamp(refreshAnimTime + delta, 0.0, Globals.REFRESH_ANIM_TIME)
		RefreshLabel.set_rotation(sin(refreshAnimTime * 30.0) / 6.0)
		
		var halfwayTime = Globals.REFRESH_ANIM_TIME / 2.0
		if refreshAnimTime < halfwayTime:
			var t = refreshAnimTime / halfwayTime
			RefreshLabel.set_scale(Vector2(0, 0).lerp(Vector2(1, 1), t))
		elif refreshAnimTime < Globals.REFRESH_ANIM_TIME:
			var t = (refreshAnimTime - halfwayTime) / halfwayTime
			RefreshLabel.set_scale(Vector2(1, 1).lerp(Vector2(0, 0), t))
		else:
			RefreshLabel.set_visible(false)
			refreshAnim = false
