extends AnimatableBody2D
@export var moving: bool = false
@export var speed: float = 80.0
@export var range: float = 200.0
@export var direction: float = 1.0
@export var velocityX: float
var rangeLimits: Array

func _ready() -> void:
	rangeLimits.append(position.x - range)
	rangeLimits.append(position.x + range)

func _physics_process(delta: float) -> void:
	if moving:
		movingPlatform(delta)
		position.x += velocityX
		
func movingPlatform(delta: float) -> void:
	velocityX = speed * direction * delta
	var nextPosition: float = position.x + velocityX
	if nextPosition <= rangeLimits.front() or nextPosition >= rangeLimits.back():
		direction *= -1
