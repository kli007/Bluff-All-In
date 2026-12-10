extends Enemy
signal boss_defeat

enum State {IDLE, STUN, CHARGE, SLASH, LOOK}
@export var charge_speed: float = 200.0
@export var charge_damage: String = "Boss Charge"
@export var charge_distance: float = 700.0
@export var slash_damage: String = "Boss Slash"

@onready var playerCast: ShapeCast2D = $VisualManager/PlayerCast
@onready var wallCast: ShapeCast2D = $VisualManager/WallCast
@onready var stateTimer: Timer = $StateTimer

var isAction: State = State.LOOK
var nextAction: State
var targetPosition: float
var lookCounter: int = 0
var justEnter: bool = false

var charge_sfx: Resource = preload("res://Assets/Sound/Selected SFX/DSGNMisc_HIT-Speedcore_HY_PC-001.wav")
var stun_sfx: Resource = preload("res://Assets/Sound/Selected SFX/DSGNSynth_BUFF-Mecha Barrier Fail_HY_PC-004.wav")

func _ready() -> void:
	super._ready()
	animNode = $AnimationPlayer
	playerCast.add_exception(self)
	wallCast.add_exception(self)
	hover_change.connect(switchIdle)
	
func set_stats() -> void:
	super.set_stats()
	speed = 25
	acceleration = 30
	max_health = 200
	grappleType = "PUSH"
	canDrag = false
	cardDrop = 0

func movement(_delta: float) -> void:
	match isAction:
		State.CHARGE:
			animNode.play("CHARGE")
			canGrapple = false
			chargePlayer()
		State.LOOK:
			animNode.play("IDLE")
			detectPlayer()
		State.IDLE:
			animNode.play("IDLE")
		State.STUN:
			if audioNode.stream != stun_sfx and justEnter:
				audioNode.stream = stun_sfx
				audioNode.play()
			grappleType = "PULL"
			canDrag = true
		State.SLASH:
			animNode.play("SLASH")
	justEnter = false
			

func changeState() -> void:
	justEnter = true
	lookCounter = 0
	velocity.x = 0
	stateTimer.stop()
	canGrapple = true
	canDrag = false
	grappleType = "PUSH"
	isAction = nextAction
	animNode.play("RESET")
	if isAction != State.STUN:
		effectNode.play("RESET")
	if isAction == State.CHARGE:
		audioNode.stream = charge_sfx
		audioNode.play()
	
	
func detectPlayer() -> void:
	var playerFound: bool = false
	if playerCast.is_colliding():
		for x in playerCast.get_collision_count():
			if playerCast.get_collider(x).name == 'Player':
				playerFound = true
				break 
	if playerFound:
		switchIdle(State.SLASH)
	elif lookCounter >= 1:
		targetPlayer()
	else:
		if !direction:
			direction = Vector2(1.0, 0.0)
		else:
			direction *= -1
		flip_sprite()                     
		playerCast.force_shapecast_update()
		lookCounter += 1
			
func targetPlayer() -> void:
	if stateTimer.is_stopped():
		targetPosition = global_position.x + (direction.x * charge_distance)
		switchIdle(State.CHARGE)
		
func chargePlayer() -> void:
	velocity.x = direction.x * charge_speed
	var remaining_distance: float = (targetPosition - global_position.x) * direction.x
	var hasWall: bool = false
	var hasPlayer: bool = false
	if wallCast.is_colliding():
		for x in wallCast.get_collision_count():
			if wallCast.get_collider(x).name == "TileMapLayer":
				hasWall = true
				break
			elif wallCast.get_collider(0).name == "Player":
				hasPlayer = true
				
	if hasWall:
		hitsWall(true)
	elif hasPlayer:
		targetPlayer()
	elif remaining_distance <= 0.0:
		switchIdle(State.LOOK)
	
func switchIdle(placeHolder: State = State.LOOK) -> void:
	nextAction = State.IDLE
	changeState()
	stateTimer.start(1.0)
	nextAction = placeHolder
	
func hitsWall(wall: bool) -> void:
	animNode.stop(true)
	conditionNode.play("HURT")
	effectNode.play("STUN")
	if wall: startRecoil(Vector2(-direction.x, 0), 150.0)
	nextAction = State.STUN
	changeState()
		
func _on_state_timer_timeout() -> void:
	changeState()
	
func _on_hit_box_body_entered(body: Node2D) -> void:
	var damageType: String
	match isAction:
		State.CHARGE:
			damageType = charge_damage
		State.SLASH:
			damageType = slash_damage
		_:
			damageType = contact_damage
	if body.name == "Player":
		CombatManager.dealDamage(damageType, body, global_position, self)

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "SLASH":
		targetPlayer()
	
func _on_effects_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "STUN":
		switchIdle(State.LOOK)

func unique_hit(damageType: String, damagePos: Vector2) -> void:
	super.unique_hit(damageType, damagePos)
	if CombatManager.ATTACKS[damageType]['damage'] >= 45.0:
		hitsWall(false)
	if healthNode.health > 0:
		conditionNode.play("HURT")
	
	
func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	pass
	
func boss_die() -> void:
	boss_defeat.emit()
	queue_free()
	
	
