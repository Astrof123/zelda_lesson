extends CharacterBody2D

enum State {IDLE, WALK}

@onready var animation_player: AnimationPlayer = $AnimationPlayer

var current_state: State = State.IDLE
var speed: float = 150.0

func handle_idle(delta):
	animation_player.play("RESET")
	
	
	var direction = Input.get_vector("left", "right", "up", "down")
	if direction != Vector2.ZERO:
		current_state = State.WALK
		print("WALK")
	
func handle_walk(delta):
	var direction = Input.get_vector("left", "right", "up", "down")
	
	
	if direction == Vector2.ZERO:
		current_state = State.IDLE
	
	direction = direction.normalized()
	
	if direction == Vector2.DOWN:
		animation_player.play("down")
	
	if direction == Vector2.LEFT:
		animation_player.play("left")
		
	if direction == Vector2.RIGHT:
		animation_player.play("right")
		
	if direction == Vector2.UP:
		animation_player.play("up")
	
	velocity = direction * speed
	
	
func _physics_process(delta: float) -> void:
	match current_state:
		State.IDLE:
			handle_idle(delta)
		State.WALK:
			handle_walk(delta)
	
	move_and_slide()
