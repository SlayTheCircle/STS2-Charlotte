extends "res://STS2-Charlotte/scenes/characters/portrait_grid.gd"

const HIP := Vector2(530, 744)
const NECK := Vector2(520, 354)

var last_pose := Vector2(INF, INF)
var last_chest := Transform2D.IDENTITY

func _ready() -> void:
	make_grid(12, 40)

func joint(pivot: Vector2, angle: float, parent: Transform2D) -> Transform2D:
	return parent * Transform2D(angle, pivot - pivot.rotated(angle))

# The same upper-body transform carries the armature.
func apply_posture(bend: float, nod: float) -> Transform2D:
	var pose := Vector2(bend, nod)
	if pose == last_pose:
		return last_chest
	last_pose = pose
	var chest := joint(HIP, bend, Transform2D.IDENTITY)
	var head := joint(NECK, nod, chest)
	var result := source.duplicate()
	for i in source.size():
		var p := source[i]
		var upper := (chest * p).lerp(head * p, 1.0 - smoothstep(248, 347, p.y))
		result[i] = p.lerp(upper, 1.0 - smoothstep(HIP.y - 60, HIP.y + 60, p.y))
	polygon = result
	last_chest = chest
	return chest
