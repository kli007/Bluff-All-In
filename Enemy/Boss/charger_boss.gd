extends Charger

enum BossState {IDLE, STUN, CHARGE, SLASH, LOOK, HURT}
@export var slash_damage: String = "enemy_small_attack_dmg"
var bossAction: BossState 
var bossNAction: BossState

func _ready() -> void:
	super._ready()
	bossIdle(BossState.CHARGE)

func set_stats() -> void:
	super.set_stats()
	max_health = 500
	charge_speed = 200.0
	charge_damage = "enemy_medium_attack_dmg"
	charge_distance = 300.0
	isAction = State.HURT # to prevent changeState
	nextAction = State.HURT
	grappleType = "PUSH"
	
func movement(_delta: float) -> void:
	match bossAction:
		BossState.CHARGE:
			animNode.play("CHARGE")
			canGrapple = false
			bossCharge()
		BossState.LOOK:
			animNode.play("IDLE")
			bossLook()
		BossState.IDLE:
			animNode.play("IDLE")
		BossState.STUN:
			effectNode.play("STUN")
			grappleType = "PULL"
		BossState.SLASH:
			animNode.play("SLASH")
			

func bossCharge() -> void:
	velocity.x = direction.x * charge_speed
	var remaining_distance: float = (targetPosition - global_position.x) * direction.x
	if is_on_wall():
		bossIdle(BossState.STUN)
	elif remaining_distance <= 0.0:
		bossIdle(BossState.LOOK)
		
func changeState() -> void:
	super.changeState()
	canGrapple = true
	grappleType = "PUSH"
	bossAction = bossNAction
	if bossAction != BossState.HURT:
		animNode.play("RESET")
		
func bossIdle(placeHolder: BossState = BossState.LOOK) -> void:
	bossNAction = BossState.IDLE
	changeState()
	stateTimer.start(1.0)
	bossNAction = placeHolder
	
func bossLook() -> void:
	direction *= -1
	if playerRay.is_colliding() and playerRay.get_collider(0).name == "Player":
		bossNAction = BossState.SLASH
		changeState()
	else:
		bossIdle(BossState.CHARGE)
		
		
func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	super._on_animation_player_animation_finished(anim_name)
	if anim_name == "SLASH":
		bossIdle(BossState.CHARGE)
	
func _on_effects_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "STUN":
		
		bossIdle(BossState.LOOK)
func unique_hit(damageType: String, damagePos: Vector2) -> void:
	CombatManager.lastHitEnemy = self
	CombatManager.recoilBody(damageType, damagePos - global_position, 0.0)
	CombatManager.enemy_hit.emit(damageType)
	var tempAction: BossState = bossNAction
	bossNAction = BossState.HURT
	changeState()
	bossNAction = tempAction
	
func _on_hit_box_body_entered(body: Node2D) -> void:
	var damageType: String
	match bossAction:
		BossState.CHARGE:
			damageType = charge_damage
		BossState.SLASH:
			damageType = slash_damage
		_:
			damageType = contact_damage
	if body.name == "Player":
		CombatManager.dealDamage(damageType, body, global_position, self)
