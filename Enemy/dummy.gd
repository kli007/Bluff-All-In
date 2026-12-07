extends Enemy

func unique_hit(damageType: String, damagePos: Vector2) -> void:
	super.unique_hit(damageType, damagePos)
	conditionNode.play("HURT")
