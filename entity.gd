class_name Entity
extends CharacterBody2D

@onready var conditionNode: AnimationPlayer = $ConditionPlayer
@onready var effectNode: AnimationPlayer = $EffectsPlayer
@onready var animNode: AnimationPlayer
@onready var healthNode: Node = $HealthManager
@onready var statusTimer: Timer = $StatusTimer
@onready var visNode: Node2D = $VisualManager
@onready var groundRay: RayCast2D = $GroundRay
@onready var collision: CollisionShape2D = $Collision
@onready var audioNode: AudioStreamPlayer2D = $AudioPlayer
@onready var checkPoint: Vector2 = global_position
@onready var anchor: Marker2D = $VisualManager/BodyAnchor
@onready var dmgCollision: CollisionShape2D = $VisualManager/HitBox/DamageCollision

@export var speed: float
@export var acceleration: float
@export var jump_velocity: float
@export var max_health: float
@export var max_hit_threshold: int
@export var invincibility_time: float
@export var hover_mult: float = 0.05
@export var max_hover_fall: float = 15.0
@export var spike_mult: float = 2
@export var normal_g: float = 1.0
@export var canGrapple: bool = true
@export var canDrag: bool = true
@export var priorityGrapple: bool = false
@export var can_move = true

var isStatus: STATUS = STATUS.NOTHING

enum STATUS {KNOCKBACK, HOVER, DRAG, GRAPPLE, RECOIL, NOTHING}

var statusVelocity: Vector2
var gScalar: float = normal_g
var grappleSpeed: float
var grappleLocation: Vector2
var direction: Vector2
var lastDirection: Vector2 = Vector2.RIGHT
var grappleType: String = "PULL"
var dragBody: CharacterBody2D 

signal hover_change
signal grapple_signal

func _ready() -> void:
	set_stats()
	healthNode.health_empty.connect(death)
	healthNode.setAllValues(max_health, max_hit_threshold, invincibility_time)
	unique_ready()
	
	
func _physics_process(delta: float) -> void:
	physics(delta)
	checkStatus(delta)
	moveHelper()
	
func physics(delta: float) -> void:
	var friction: float
	if not is_on_floor():
		velocity += get_gravity() * delta * gScalar
		friction = Global.default_air_friction
	else:
		friction = getGroundFriction()
		checkPlatform()
	if not direction:
		velocity.x = move_toward(velocity.x, 0, friction)
	
func checkStatus(delta: float) -> void:
	match isStatus:
		STATUS.KNOCKBACK, STATUS.RECOIL:
			velocity = statusVelocity
		STATUS.DRAG:
			velocity.y = dragBody.velocity.y
			if dragBody.isActioning != dragBody.State.ATTACK:
				on_status_timer_timeout()
		STATUS.HOVER:
			gScalar = hover_mult
			velocity.y = minf(velocity.y, max_hover_fall)
			hoverMovement(delta)
		STATUS.GRAPPLE:
			if grappleType == "PULL":
				var distance: Vector2 = grappleLocation - global_position
				if distance.length() <= grappleSpeed * delta:
					finishGrapple()
				else:
					velocity = distance.normalized() * grappleSpeed
			else:
				velocity = Vector2.ZERO
		
		STATUS.NOTHING:
			if can_move:
				movement(delta)
	
func moveHelper() -> void:
	flip_sprite()
	move_and_slide()
	condition_control()
	
func condition_control() -> void:
	if conditionNode.is_playing():
		return
	if healthNode.isInvincible:
		conditionNode.play("Invincible")
	elif conditionNode.assigned_animation != "RESET":
		conditionNode.play("RESET")
	
func flip_sprite() -> void:
	if direction.x < 0:
		visNode.scale.x = -1
	if direction.x > 0:
		visNode.scale.x = 1
	collision.global_position = anchor.global_position
		
func takeDamage(damage: float, damageType: String, damagePos: Vector2, origin: CharacterBody2D) -> void:
	var knockback: Vector2 = CombatManager.ATTACKS[damageType]['knockback']
	if healthNode.takeHit(-damage, damageType) and (healthNode.health > 0 or self is Enemy):
		takeKnockback(knockback, damagePos, origin)
		unique_hit(damageType, damagePos)
		
func takeKnockback(knockForce: Vector2, damagePos: Vector2, origin: CharacterBody2D) -> void:
	if knockForce.x != 0.0:
		var offset: Vector2 = global_position - damagePos
		if is_on_floor():
			offset.y = 0.0
		if offset == Vector2.ZERO:
			offset.x = 1.0
		statusVelocity = offset.normalized() * knockForce.x
		statusTimer.start(0.2)
		isStatus = STATUS.KNOCKBACK
	elif knockForce.y != 0.0 and canDrag:
		clearStatus()
		dragBody = origin
		isStatus = STATUS.DRAG
		add_collision_exception_with(dragBody)
		dragBody.add_collision_exception_with(self)
		
func getGrapple(source: CharacterBody2D, distance: float, gSpeed: float):
	if grappleType == "PULL":
		var dir: Vector2 = source.lastDirection
		var edge := Vector2.ZERO
		if self is Enemy: 
			edge = edgeOffset(-dir)
		elif source is Enemy: 
			edge = source.edgeOffset(dir)
		grappleLocation = source.global_position + dir * (Vector2(distance,distance) + edge)
		grappleSpeed = gSpeed
		statusTimer.start(global_position.distance_to(grappleLocation) / gSpeed + 0.1)
	elif grappleType == "PUSH":
		statusTimer.stop()
		lastDirection = -source.lastDirection
		source.getGrapple(self, distance, gSpeed)
		source.grapple_signal.connect(finishGrapple, CONNECT_ONE_SHOT)
	velocity = Vector2.ZERO
	isStatus = STATUS.GRAPPLE
	
func edgeOffset(side: Vector2) -> Vector2:
	var rect: Rect2 = dmgCollision.global_transform * dmgCollision.shape.get_rect()
	return Vector2(
		rect.end.x - global_position.x if side.x > 0 else global_position.x - rect.position.x,
		rect.end.y - global_position.y if side.y > 0 else global_position.y - rect.position.y)
	
func finishGrapple() -> void:
	isStatus = STATUS.NOTHING
	velocity = Vector2.ZERO
	startHovering()
	grapple_signal.emit()
	
func startRecoil(damagePos: Vector2, magnitude: float) -> void:
	statusVelocity = damagePos.normalized() * magnitude
	if is_on_floor():
		statusVelocity = Vector2(statusVelocity.x, 0)
	statusTimer.start(0.1)
	isStatus = STATUS.RECOIL

func on_status_timer_timeout(_player: CharacterBody2D = null) -> void:
	if isStatus == STATUS.GRAPPLE:
		finishGrapple()
		return
	var prevStatus: STATUS = isStatus
	clearStatus()
	if not prevStatus in [STATUS.HOVER, STATUS.RECOIL]:
		startHovering()
		
func clearStatus() -> void:
	isStatus = STATUS.NOTHING
	statusTimer.stop()
	velocity = Vector2.ZERO
	gScalar = normal_g
	if dragBody != null:
		remove_collision_exception_with(dragBody)
		dragBody.remove_collision_exception_with(self)
		if dragBody.isActioning == dragBody.State.ATTACK:
			dragBody.startHovering()
		dragBody = null

func startHovering() -> void:
	statusTimer.stop()
	if not is_on_ceiling() and not is_on_floor():
		velocity.y = 0.0
		gScalar = hover_mult
		statusTimer.start(0.5)
		isStatus = STATUS.HOVER
		hover_change.emit()
	else:
		isStatus = STATUS.NOTHING
	
func respawn(new_location: Vector2) -> void:
	global_position = new_location
	#healthNode.resetAllValues()
	
func getGroundFriction() -> float:
	var result: float = Global.default_ground_friction 
	if not groundRay.is_colliding():
		return result
	var collider: Object = groundRay.get_collider()
	if collider is TileMapLayer:
		var point: Vector2 = groundRay.get_collision_point() - groundRay.get_collision_normal()
		var coords: Vector2i = collider.local_to_map(collider.to_local(point))
		var data: TileData = collider.get_cell_tile_data(coords)
		if data:
			result = data.get_custom_data("Friction")
	elif "Friction" in collider:
		result = collider.Friction
	return result
	
func checkPlatform() -> void:
	'var platform: Object = groundRay.get_collider()
	if ("moving" in platform and platform.moving):
		velocity.x += platform.velocityX'
	
func death() -> void:
	pass
	
func unique_ready() -> void:
	pass
	
func set_stats() -> void:
	pass
	
func unique_hit(damageType: String, damagePos: Vector2) -> void:
	pass
	
func _on_hit_box_body_entered(body: Node2D) -> void:
	pass # Replace with function body.
	
func movement(delta: float) -> void:
	pass
	
func hoverMovement(delta: float) -> void:
	pass

func _on_effects_player_animation_finished(anim_name: StringName) -> void:
	pass # Replace with function body.

func _on_condition_player_animation_finished(anim_name: StringName) -> void:
	pass # Replace with function body.
