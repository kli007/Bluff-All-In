extends Entity

@onready var deckNode: Node = $DeckManager
@onready var projNode: Node = $ProjectileManager
@onready var comboTime: Timer = $ComboTimer
@onready var trickTime: Timer = $TrickTimer
@onready var grapBox: Area2D = $VisualManager/Grapplebox
@onready var grappleLine: Line2D = $GrappleLine
@onready var baseCollisonLayer = collision_layer
@onready var baseCollisonMask = collision_mask


var land_sfx: Resource= preload("res://Assets/Sound/Selected SFX/FEETMisc_STEP-Boots on Grass_HY_PC-005.wav") 

@export var currentAttack: String
@export var airAction: Dictionary = {"Attack": true, "Dash": true, "Grapple": true, "Trick": true, "Jump": false}

signal needMultiplier

var burnActive: bool = false
var attackSpeed: float = 75.0
var isActioning: State = State.IDLE
var launchVelocity: float = -500.0
var spikeVelocity: float = 500.0
var pendingAirReset: bool = false

var helperCond: bool
var gravityCond: bool

var debugMode: bool = false

const MAX_PLAYED_CARDS: int = 5
const MAX_PEND_CARDS: int = 7
const HEAL_BURN_MINIMUM: int = 2
const MAX_JUMP_AVAILABLE: int = 3
const WALL_JUMP_VELOCITY: float = -400.0
const WALL_JUMP_PUSHBACK: float = 200.0
const WALL_SLIDE_MULT: float = 0.1
const DASH_SPEED: float = 600.0

enum State {ATTACK, DASH, GRAPPLE, JUMP, FALL, SLIDE, SHOWDOWN, TRICK, IDLE, HURT, DEATH}

func _ready() -> void:
	super._ready()
	animNode = $AnimationPlayer
	CombatManager.playerRecoil.connect(startRecoil)
	setPendCard()
	
func set_stats() -> void:
	speed = 200.0
	acceleration = 20
	jump_velocity = -450.0
	max_health = 100
	max_hit_threshold = 5
	invincibility_time = .5

func _physics_process(delta: float) -> void:
	helperCond = true
	gravityCond = true
	physics(delta)
	checkStatus(delta)
	checkAction()
	if helperCond:
		moveHelper()
		if is_on_wall_only() and isActioning in [State.IDLE, State.FALL]:
			switchState(State.SLIDE)
		elif not is_on_wall() and isActioning == State.SLIDE:
			switchState(State.IDLE)
		if is_on_floor():
			for key in airAction:
				airAction[key] = true
			if animNode.current_animation in ["Down_Attack", "Down_Attack_2", "SLIDE"]:
				switchState(State.IDLE)
			if gravityCond:
				pass
				#activeJumps = MAX_JUMP_AVAILABLE
			
func checkAction() -> void:
	match isActioning:
		State.DASH:
			direction.x = lastDirection.x
			velocity.x = signf(direction.x) * DASH_SPEED
			gravityCond = false
		State.JUMP:
			if velocity.y < 0:
				animNode.play("JUMPING")
			else:
				switchState(State.IDLE)
		State.FALL:
			if velocity.y > 0:
				animNode.play("FALLING")
			else:
				switchState(State.IDLE)
		State.SHOWDOWN:
			velocity = Vector2.ZERO
			helperCond = false
		State.GRAPPLE:
			#helperCond = isStatus != STATUS.GRAPPLE
			pass
		State.SLIDE:
			if velocity.y > 0.0:
				gScalar = WALL_SLIDE_MULT
			for key in airAction:
				airAction[key] = true
		State.ATTACK:
			gravityCond = false
		State.IDLE:
			if velocity.y < 0:
				animNode.play('JUMP')
			elif velocity.y > 0:
				animNode.play('FALL')
			elif velocity.x != 0:
				animNode.play('MOVE')
			else:
				animNode.play('IDLE')
		State.DEATH:
			velocity = Vector2.ZERO

func setPendCard() -> void:
	while CardData.checkSpace(Global.pendNodes) and not deckNode.checkDeck():
		CardData.setCards(deckNode.moveCard(), Global.pendNodes)
		
func setPlayedCard() -> void:
	CardData.setCards(deckNode.playCard(Global.pendNodes), Global.playedNodes)
	moveUpPendCards()

func moveUpPendCards() -> void:
	CardData.moveUpCards(Global.pendNodes)
	setPendCard()
	
func showdownPlayedCards() -> void:
	needMultiplier.emit()
	CardData.removeCards(Global.playedNodes)
	
func slash_combo() -> String:
	var returnAttack: String = ""
	if not is_on_floor():
		if airAction["Attack"]:
			airAction["Attack"] = false
			if currentAttack == "A_Attack_1":
				returnAttack = "A_Attack_2"
			else:
				returnAttack = "A_Attack_1"
	else:
		if currentAttack == "G_Attack_2":
			returnAttack = "G_Attack_3"
		elif currentAttack == "G_Attack_1":
			returnAttack = "G_Attack_2"
		else:
			returnAttack = "G_Attack_1"
	if returnAttack != "":
		comboTime.start()
	return returnAttack
	
func drag(attack: String) -> void:
	match attack:
		"Launcher":
			velocity.y = launchVelocity
			airAction["Attack"] = false
		"Spike":
			clearStatus()
			velocity.y = spikeVelocity
			
func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "SHOWDOWN":
		CombatManager.resetComboMult()
	if anim_name == "BURN_DASH":
		collision_layer = baseCollisonLayer
		collision_mask = baseCollisonMask
		velocity.x = 0
	if anim_name == "JUMP":
		switchState(State.JUMP)
		return
	if anim_name == "FALL":
		switchState(State.FALL)
		return
	if anim_name == "Down_Attack":
		animNode.play("Down_Attack_2")
		return
	switchState(State.IDLE)
		
func _on_combo_timer_timeout() -> void:
	currentAttack = ""
	
func _on_trick_timer_timeout() -> void:
	switchState(State.IDLE)

func _on_hit_box_body_entered(body: Node2D) -> void:
	if body.name == 'Player' or body is not CharacterBody2D:
		return
	var damage: String = ''
	match isActioning:
		State.ATTACK:
			if animNode.current_animation == "Down_Attack_2":
				damage = "Down_Attack"
			else:
				damage = animNode.current_animation
		State.SHOWDOWN:
			damage = deckNode.lastPlayedHand
		State.DASH:
			if animNode.current_animation == "BURN_DASH":
				damage = "Burn_Dash"
	if damage == '':
		return
	CombatManager.dealDamage(damage, body, global_position, self)

func movement(deltaTime: float) -> void:
	if debugMode:
		DEBUGMovement()
		return

	if isActioning != State.DASH:
		direction.x = Input.get_axis("Move_Left", "Move_Right")
		lastDirection.y = signf(Input.get_axis("Look_Up", "Look_Down"))
	if direction.x:
		lastDirection.x = signf(direction.x)
		if isActioning == State.ATTACK:
			velocity.x = move_toward(velocity.x, direction.x * attackSpeed, acceleration)
		elif isActioning != State.DASH:
			velocity.x = move_toward(velocity.x, direction.x * speed, acceleration)
	
	if (Input.is_action_just_pressed("Move_Jump") and
	isActioning in [State.IDLE, State.DASH, State.JUMP, State.FALL, State.SLIDE] and
	animNode.current_animation != "BURN_DASH"):
		switchState(State.IDLE)
		if is_on_wall_only():
			var wall_normal: Vector2 = get_wall_normal()
			velocity.y = WALL_JUMP_VELOCITY
			velocity.x = WALL_JUMP_PUSHBACK * wall_normal.x
		elif is_on_floor() or is_on_wall():
			velocity.y = jump_velocity
		'elif activeJumps > 0:
			activeJumps -= 1
			#airAction["Attack"] = true'
		
	if Input.is_action_just_pressed("Delete"):
		deckNode.deleteDeck()
		
	if (Input.is_action_just_pressed("Attack") and airAction and 
	isActioning in [State.IDLE, State.DASH, State.JUMP, State.FALL] and
	animNode.current_animation != "BURN_DASH"):
		if CardData.checkSpace(Global.playedNodes) and CardData.checkSpace(Global.pendNodes) < MAX_PEND_CARDS:
			var nextAttack: String
			if isActioning == State.DASH:
				nextAttack = "G_Attack_1"
			if lastDirection.y < 0.0 and airAction["Attack"]:
				nextAttack = "Up_Attack"
			elif lastDirection.y > 0.0 and not is_on_floor():
				nextAttack = "Down_Attack"
			else:
				nextAttack = slash_combo()
			if nextAttack != "":
				animNode.play(nextAttack)
				switchState(State.ATTACK)
					
	
	if Input.is_action_just_pressed("Trick") and isActioning in [State.IDLE, State.JUMP, State.FALL]:
		if burnActive and (CardData.checkSpace(Global.playedNodes) < MAX_PLAYED_CARDS):
			if is_on_floor() or airAction["Grapple"]:
				airAction["Grapple"] = false
				clearStatus()
				BurnManager.mainManager("grap", self)
				burnActive = false
				animNode.play("GRAPPLE")
				switchState(State.GRAPPLE)
				if isStatus != STATUS.GRAPPLE:
					startHovering()
		elif ((CardData.checkSpace(Global.pendNodes) < MAX_PEND_CARDS and 
		CardData.checkSpace(Global.playedNodes) > 0) or projNode.projectileLanded < projNode.MAX_PROJ_LAND):
			if is_on_floor() or airAction["Trick"]:
				airAction["Trick"] = false
				projNode.create_projectile(self, lastDirection, global_position)
				animNode.play("SHOOT")
				switchState(State.TRICK)

	if Input.is_action_pressed('Burn'):
		burnActive = true
	elif Input.is_action_just_released('Burn'):
		burnActive = false
	
	if Input.is_action_just_pressed("Dash") and isActioning in [State.IDLE, State.JUMP, State.FALL]:
		if is_on_floor() or airAction["Dash"]:
			airAction["Dash"] = false
			if burnActive and CardData.checkSpace(Global.playedNodes) < MAX_PLAYED_CARDS:
				BurnManager.mainManager('dash', self)
				burnActive = false
				animNode.play("BURN_DASH")
			else:
				animNode.play("DASH")
			switchState(State.DASH)
	
	if Input.is_action_just_pressed("Showdown") and isActioning in [State.IDLE, State.JUMP, State.FALL]:
		if burnActive:
			if CardData.checkSpace(Global.playedNodes) <= HEAL_BURN_MINIMUM:
				healthNode.changeHealth(30.0)
				BurnManager.mainManager('heal', self)
				burnActive = false
		elif CardData.checkSpace(Global.playedNodes) < MAX_PLAYED_CARDS:
			animNode.play("SHOWDOWN")
			effectNode.play("EXPLOSION")
			deckNode.checkHand()
			showdownPlayedCards()
			switchState(State.SHOWDOWN)
			
	if Input.is_action_pressed("DeleteHealthDebug"):
		healthNode.changeHealth(-1.0)
		
	if Input.is_action_just_pressed("Copy Game"):
		Global.copyGame(self)
	
	if Input.is_action_just_pressed("Load Game"):
		Global.pasteGame(self)
		
	if Input.is_action_just_pressed("Pause Game"):
		Global.mainNode.pause()
		
	if Input.is_action_just_pressed("DEBUG"):
		toggleDEBUG()

func DEBUGMovement() -> void:
	if animNode.current_animation == "Death": 
		return
	direction.x = Input.get_axis("Move_Left", "Move_Right")
	direction.y = Input.get_axis("Look_Up", "Look_Down")
	if direction:
		lastDirection = direction
		velocity.x = move_toward(velocity.x, direction.x * speed, 30)
		velocity.y = move_toward(velocity.y, direction.y * speed, 30)
	else:
		velocity = Vector2.ZERO
		
	if Input.is_action_just_pressed("DEBUG"):
		toggleDEBUG()

func toggleDEBUG() -> void:
	debugMode = !debugMode
	if !debugMode:
		gScalar = 1.0
		collision.disabled = false
	else:
		gScalar = 0.0
		collision.disabled = true
	
func hoverMovement(delta: float) -> void:
	if isActioning == State.HURT:
		on_status_timer_timeout()
	movement(delta)
	
func switchState(newState: State) -> void:
	var oldState: State = isActioning
	isActioning = newState
	match oldState:
		State.ATTACK, State.TRICK:
			if pendingAirReset:
				pendingAirReset = false
				CombatManager.playerAirReset(self)
		State.SLIDE:
			gScalar = 1.0
		State.GRAPPLE:
			grapple_signal.emit()
		State.FALL:
			if is_on_floor():
				audioNode.stream = land_sfx
				audioNode.play()
		State.DASH:
			if velocity.y >= 0:
				velocity.x = 0
			set_deferred("collision_layer", baseCollisonLayer)
			set_deferred("collision_mask", baseCollisonMask)
			
func unique_hit(damageType: String, damagePos: Vector2) -> void:
	super.unique_hit(damageType, damagePos)
	animNode.play("HURT")
	switchState(State.HURT)
	
func death() -> void:
	switchState(State.DEATH)
	animNode.play("Death")

func switchGO() -> void:
	Global.mainNode.switchToMenu(Global.mainNode.gameover_screen)
