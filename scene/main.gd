extends Node

const PIPES = preload("res://scene/pipes.tscn")

@onready var bird: CharacterBody2D = $Bird
@onready var pipe_container: Node = $PipeContainer
@onready var camera: Camera2D = $Bird/Camera2D
@onready var pipe_timer: Timer = $PipeTimer
@onready var restart_timer: Timer = $RestartTimer
@onready var start_label: Label = $CanvasLayer/StartLabel
@onready var game_over_label: Label = $CanvasLayer/GameOverLabel
@onready var restart_button: Button = $CanvasLayer/RestartButton
@onready var highscore_label: Label = $CanvasLayer/HighscoreLabel
@onready var score_label: Label = $CanvasLayer/ScoreLabel

var running : bool = false
var score: int = 0
var high_score: int = 0
var config = ConfigFile.new()


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	game_over_label.hide()
	restart_button.hide()
	if load_config():
		high_score = config.get_value("Main", "highscore")
		highscore_label.text = "Highscore: " + str(high_score) 

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if running:
		delete_pipes()
	elif Input.is_action_just_pressed("fly"):
		start_game()

func start_game() -> void:
	running = true
	pipe_timer.start()
	bird.activate()
	start_label.hide()

func reset_game() -> void:
	running = false
	delete_all_pipes()
	bird.reset()
	score = 0
	score_label.text = "0"
	restart_button.hide()
	game_over_label.hide()
	start_label.show()

func spawn_pipes() -> void:
	var pipe = PIPES.instantiate()
	var y_pos = randf_range(-200, 100)
	pipe.position = Vector2(camera.get_screen_center_position().x+800, y_pos)
	pipe.score_point.connect(score_point)
	pipe_container.add_child(pipe)

func score_point() -> void:
	score += 1
	score_label.text = str(score)

func update_highscore() -> void:
	if score > high_score:
		high_score = score
	config.set_value("Main", "highscore", high_score)
	save_config()
	highscore_label.text = "Highscore: " + str(high_score) 

func delete_pipes() -> void:
	if pipe_container.get_child_count() > 0:
		var first_pipes = pipe_container.get_child(0)
		if first_pipes.position.x < camera.get_screen_center_position().x - 500:
			first_pipes.queue_free()

func delete_all_pipes() -> void:
	for pipes in pipe_container.get_children():
		pipes.queue_free()

func _on_pipe_timer_timeout() -> void:
	spawn_pipes()

func _on_bird_died() -> void:
	update_highscore()
	pipe_timer.stop()
	game_over_label.show()
	game_over_label.text = "You died!\nYour score: " + str(score) 
	restart_timer.start()

func _on_restart_button_pressed() -> void:
	reset_game()

func _on_restart_timer_timeout() -> void:
	restart_timer.stop()
	restart_button.show()

func load_config() -> bool:
	var err = config.load("user://scores.cfg")
	return err == OK

func save_config() -> void:
	var err = config.save("user://scores.cfg")
	if err != OK:
		push_error("Failed to save config file")
