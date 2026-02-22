extends CharacterBody2D

class_name Bird

const SPEED = 200.0
const JUMP_VELOCITY = -400.0
const START_POS = Vector2(150, 200)
const TILT_ANGLE: float = 0.05

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var dead: bool = false
var active: bool = false

signal died

func _ready() -> void:
	velocity.x = 0
	position = START_POS
	sprite.play("fly")

func _physics_process(delta: float) -> void:
	if active:
		if not is_on_floor():
			velocity += get_gravity() * delta

		if is_on_floor() or is_on_ceiling():
			die()
		
		if Input.is_action_just_pressed("fly") and not dead:
			velocity.y = JUMP_VELOCITY
		
		sprite.rotation_degrees = velocity.y * TILT_ANGLE
	move_and_slide()

func die() -> void:
	if dead:
		return
	dead = true
	velocity.x = 0
	velocity.y = 0
	sprite.stop()
	died.emit()

func activate() -> void:
	active = true
	velocity.y = JUMP_VELOCITY
	velocity.x = SPEED

func reset() -> void:
	position = START_POS
	active = false
	dead = false
	velocity.x = 0
	sprite.play("fly")
