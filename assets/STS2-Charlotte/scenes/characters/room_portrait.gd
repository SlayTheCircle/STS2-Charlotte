extends "res://STS2-Charlotte/scenes/characters/portrait_grid.gd"

@export var at_camp := false
var elapsed := 0.0

func _ready() -> void:
	make_grid(15, 28)
	position = -texture.get_size() * 0.5

func _process(delta: float) -> void:
	elapsed += delta
	sample_room(elapsed)

func sample_room(t: float) -> void:
	var cycle := TAU * t / (5.2 if at_camp else 4.4)
	var breath := sin(cycle)
	var gesture := pow((1.0 - cos(cycle)) * 0.5, 2)
	var neck := Vector2(489, 427) if at_camp else Vector2(494, 334)
	var result := source.duplicate()
	for i in source.size():
		var p := source[i]
		var head_weight := 1.0 - smoothstep(neck.y - 80, neck.y + 50, p.y)
		var angle := (0.063 if at_camp else -0.046) * gesture
		var q := p.lerp(neck + (p - neck).rotated(angle), head_weight)
		q.y -= breath * 6.0 * (1.0 - smoothstep(450, 885, p.y))
		if at_camp:
			# Right glove turns the dial while the seated hips and boots stay planted.
			var glove := (p - Vector2(702, 596)) / Vector2(112, 110)
			q += Vector2(-10, 8) * gesture * exp(-glove.length_squared())
		else:
			# The feather settles a fraction after the chin lifts from the glove.
			q.x += (sin(cycle - 0.45) - sin(-0.45)) * 9.0 * (1.0 - smoothstep(0, 190, p.y))
		result[i] = q
	polygon = result
