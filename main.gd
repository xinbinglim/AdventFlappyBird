extends Node

const pipe_scene = preload("res://scenes/pipe.tscn")

var game_running : bool
var game_over : bool
var scroll
var score = 0
const SCROLL_SPEED : int = 4
var screen_size : Vector2i
var ground_height : int
var pipes : Array
const PIPE_DELAY : int = 100
const PIPE_RANGE : int = 200


func _ready():
	$UI/MessageLabel.show()
	screen_size = get_window().size
	ground_height = $Ground.get_node("Sprite2D").texture.get_height()
	new_game()

func new_game():
	game_running = false
	game_over = false
	score = 0
	scroll = 0
	for pipe in pipes:
		pipe.queue_free()
	pipes.clear()
	generate_pipes()
	$Bird.reset()
	$UI/MessageLabel.show()
	$UI/Button.hide()
	$UI/ScoreLabel.text = str(score)
	$UI/ColorRect.hide()

func _input(event):
	if game_over == false:
		if event is InputEventMouseButton:
			if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
				if game_running == false:
					start_game()
				else:
					if $Bird.flying:
						$Bird.flap()
						check_top()

func start_game():
	$UI/MessageLabel.hide()
	game_running = true
	$Bird.flying = true
	$Bird.flap()
	$PipeTimer.start()
	$Counter.start()
						
func _process(_delta: float) -> void:
	if game_running:
		$UI/ScoreLabel.text = str(score)
		scroll += SCROLL_SPEED
		if scroll >= screen_size.x:
			scroll = 0
		$Ground.position.x = -scroll
		for pipe in pipes:
			pipe.position.x -= SCROLL_SPEED

func _on_pipe_timer_timeout() -> void:
	generate_pipes()
	
func generate_pipes():
	var pipe = pipe_scene.instantiate()
	pipe.position.x = 864 + PIPE_DELAY
	pipe.position.y = (screen_size.y - ground_height) / 2.0 + randi_range(-50, PIPE_RANGE)
	pipe.hit.connect(bird_hit)
	$Pipes.add_child(pipe)
	pipes.append(pipe)

func check_top():
	if $Bird.position.y < 0:
		$Bird.falling = true
		stop_game()

func stop_game():
	$PipeTimer.stop()
	$Bird.flying = false
	game_running = false
	game_over = true
	$Counter.stop()
	$UI/Button.show()
	$UI/ColorRect.show()
	
func bird_hit():
	$Bird.falling = true
	stop_game()


func _on_counter_timeout() -> void:
	score += 1

func _on_button_pressed() -> void:
	new_game()
