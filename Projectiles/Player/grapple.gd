extends Line2D

const EXTEND_TIME: float = 0.08

var target: Node2D
var pulledSide: Node2D 
var progress: float = 0.0

func attach(newTarget: Node2D) -> void:
	target = newTarget
	pulledSide = target if target.grappleType == "PULL" else get_parent()
	progress = 0.0
	
func detach() -> void:
	target = null
	pulledSide = null
	clear_points()
	

func _process(delta: float) -> void:
	if not is_instance_valid(target) or pulledSide.isStatus != Entity.STATUS.GRAPPLE:
		target = null
		clear_points()
		return
	progress = minf(progress + delta / EXTEND_TIME, 1.0)
	var end: Vector2 = to_local(target.global_position)
	points = PackedVector2Array([Vector2.ZERO, Vector2.ZERO.lerp(end, progress)])
