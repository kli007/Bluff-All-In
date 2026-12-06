extends Enemy

enum State {IDLE, STUN, CHARGE, SLASH, LOOK, HURT}
@export var slash_damage: String = "enemy_small_attack_dmg"


func set_stats() -> void:
	super.set_stats()
	max_health = 500
	grappleType = "PUSH"
	
func movement(_delta: float) -> void:
	match bossAction:
		State.CHARGE:
			animNode.play("CHARGE")
			canGrapple = false
			bossCharge()
		State.LOOK:
			animNode.play("IDLE")
			bossLook()
		State.IDLE:
			animNode.play("IDLE")
		State.STUN:
			effectNode.play("STUN")
			grappleType = "PULL"
		State.SLASH:
			animNode.play("SLASH")
			

func bossCharge() -> void:
	velocity.x = direction.x * charge_speed
	var remaining_distance: float = (targetPosition - global_position.x) * direction.x
	if is_on_wall():
		bossIdle(State.STUN)
	elif remaining_distance <= 0.0:
		bossIdle(State.LOOK)
		
func changeState() -> void:
	super.changeState()
	canGrapple = true
	grappleType = "PUSH"
	bossAction = bossNAction
	if bossAction != State.HURT:
		animNode.play("RESET")
		
func bossIdle(placeHolder: State = State.LOOK) -> void:
	bossNAction = State.IDLE
	changeState()
	stateTimer.start(1.0)
	bossNAction = placeHolder
	
func bossLook() -> void:
	direction *= -1
	if playerRay.is_colliding() and playerRay.get_collider(0).name == "Player":
		bossNAction = State.SLASH
		changeState()
	else:
		bossIdle(State.CHARGE)
		
		
func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	super._on_animation_player_animation_finished(anim_name)
	if anim_name == "SLASH":
		bossIdle(State.CHARGE)
	
func _on_effects_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "STUN":
		
		bossIdle(State.LOOK)
func unique_hit(damageType: String, damagePos: Vector2) -> void:
	CombatManager.lastHitEnemy = self
	CombatManager.recoilBody(damageType, damagePos - global_position, 0.0)
	CombatManager.enemy_hit.emit(damageType)
	var tempAction: State = bossNAction
	bossNAction = State.HURT
	changeState()
	bossNAction = tempAction
	
func _on_hit_box_body_entered(body: Node2D) -> void:
	var damageType: String
	match bossAction:
		State.CHARGE:
			damageType = charge_damage
		State.SLASH:
			damageType = slash_damage
		_:
			damageType = contact_damage
	if body.name == "Player":
		CombatManager.dealDamage(damageType, body, global_position, self)
