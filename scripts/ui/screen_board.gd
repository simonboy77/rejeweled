extends Control

var refreshAnim = false;
var refreshAnimTime = 0.0

var Board = null
var LevelLabel = null; var RefreshLabel = null

var ScoreBar = null; var ScoreLabelVal = null; var ScoreLabelDesc = null
var LimitBar = null; var LimitLabelVal = null; var LimitLabelDesc = null

var Overlay = null; var ResultLabel = null
var NextButton = null; var BackButton = null; var RedoButton = null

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
	
	Overlay = $OverlayCanvas; ResultLabel = $OverlayCanvas/Box/Lbl_Result
	NextButton = $OverlayCanvas/Box/Btn_Next
	BackButton = $OverlayCanvas/Box/Btn_Back
	RedoButton = $OverlayCanvas/Box/Btn_Redo
	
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

func enter():
	show()
	
	# NOTE: let container layout build-up first so the board get's loaded with the correct rect
	await get_tree().process_frame
	load_level()

func exit():
	Overlay.hide()
	Board.reset()
	hide()

func load_level():
	Overlay.hide()
	Board.load_level_from_state()

func load_next_level():
	if LevelList.has_next_level(Board.get_level_coor()):
		GameState.select_level(LevelList.get_next_level_coor(Board.get_level_coor()))
		load_level()

func _on_level_loaded():
	LevelLabel.set_text("Level %d-%d" % [ Board.get_world_index() + 1, Board.get_level_index() + 1 ])
	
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
	GameState.register_level_result(Board.get_level_coor(), true, Board.get_score())
	
	ResultLabel.set_text("Victory!")
	NextButton.set_disabled(!LevelList.has_next_level(Board.get_level_coor()))
	Overlay.show()

func _on_defeat():
	GameState.register_level_result(Board.get_level_coor(), false, Board.get_score())
	
	ResultLabel.set_text("Defeat...")
	NextButton.set_disabled(true)
	Overlay.show()

func _on_btn_clear_pressed():
	Board.soft_clear()

func _on_btn_shuffle_pressed():
	Board.shuffle()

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
