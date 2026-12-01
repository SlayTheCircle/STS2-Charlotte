extends Node2D

# Wrist landmarks in the attack art. The support hand stays under the lens.
const WRIST := Vector2(653, 356)
const SUPPORT_WRIST := Vector2(748, 389)
const REST_OFFSET := Vector2(-50, 133)
const AIM_OFFSET := Vector2(-23, -5)
var clip_time := 0.0
var action: StringName = &"idle"
var start_height := 0.0
var height := 0.0
var collapse := 0.0
var revive_from := 1.0
var fall_time := 0.72
var clock := 0.0

func _ready() -> void:
	$AnimationPlayer.animation_started.connect(begin_action)

func begin_action(next: StringName) -> void:
	start_height = height
	if next == &"die":
		fall_time = 0.0
	if next == &"revive":
		revive_from = collapse
		$Grounded.begin_rise(fall_time)
	action = next

func _process(delta: float) -> void:
	clock += delta
	pose(clip_time, clock)

func envelope(t: float, attack: float, hold: float, finish: float) -> float:
	return smoothstep(0.0, attack, t) * (1.0 - smoothstep(hold, finish, t))

func pose(t: float, breathing_time: float) -> void:
	var breath := sin(breathing_time * 2.0)
	var bend := 0.0
	var nod := 0.0
	var shift := Vector2.ZERO
	var roll := 0.0
	height = 0.0
	collapse = 0.0
	match action:
		&"shot":
			height = lerpf(start_height, 1.0, smoothstep(0.0, 0.15, t)) * (1.0 - smoothstep(0.28, 0.64, t))
			var recoil := envelope(t - 0.15, 0.03, 0.035, 0.10)
			shift = Vector2(-3, -5) * recoil
			roll = -0.015 * recoil
		&"cast":
			var focus := envelope(t, 0.24, 0.43, 0.78)
			shift = Vector2(5, -26) * focus
			roll = -0.24 * focus
			nod = 0.115 * focus
			bend = 0.032 * focus
		&"power":
			var lift := envelope(t, 0.34, 0.52, 0.92)
			height = 0.65 * lift
			shift = Vector2(49, -12) * lift
			roll = -0.13 * lift
			nod = -0.095 * lift
			bend = -0.045 * lift
		&"hurt":
			var recoil := envelope(t, 0.07, 0.11, 0.46)
			shift = Vector2(-40, -52) * recoil
			bend = -0.21 * recoil
			nod = 0.16 * recoil
			roll = 0.12 * recoil
		&"low_health_loop":
			breath = sin(TAU * t / 2.4)
			bend = 0.113 + 0.012 * breath
			nod = 0.09
			shift = Vector2(-13, 16 + 4 * breath)
		&"relaxed_loop":
			breath = sin(TAU * t / 3.6)
			shift = Vector2(-17, 24)
			nod = -0.04 + 0.019 * breath
			roll = 0.11
		&"die":
			fall_time = t
			collapse = smoothstep(0.0, 0.46, t)
		&"revive":
			collapse = revive_from * (1.0 - smoothstep(0.17, 0.84, t))
	var recovery := action == &"die" or action == &"revive"
	$Grounded.visible = recovery
	$Skeleton.visible = not recovery
	if recovery:
		$Grounded.sample_recovery(action == &"revive", t)
		return
	var lean := 0.009 * height + 0.0015 * breath
	$Skeleton.rotation = lean
	$Skeleton.position = Vector2(0, 730) - Vector2(512, 1498).rotated(lean)
	$Skeleton/Torso.transform = $Skeleton/Body.apply_posture(bend, nod)
	var offset := REST_OFFSET.lerp(AIM_OFFSET, height) + shift + Vector2(0, 2) * breath
	var grip_angle := lerpf(0.045, -0.01, height) + roll
	var wrist := WRIST + offset
	var supporting := wrist + (SUPPORT_WRIST - WRIST).rotated(grip_angle)
	var near_rotation := solve_arm($Skeleton/Torso/upper, $Skeleton/Torso/upper/forearm, WRIST, wrist)
	$Skeleton/Torso/upper/Cape.rotation = -$Skeleton/Torso/upper.rotation
	solve_arm($Skeleton/Torso/far_upper, $Skeleton/Torso/far_upper/far_forearm, SUPPORT_WRIST, supporting)
	$Skeleton/Torso/upper/forearm/grip.rotation = grip_angle - near_rotation

# Solve in the common skeleton space. Bone translations and sleeve lengths are fixed.
func solve_arm(upper: Bone2D, forearm: Bone2D, rest_wrist: Vector2, target: Vector2) -> float:
	var shoulder := upper.position
	var upper_link := forearm.position
	var lower_link := rest_wrist - shoulder - upper_link
	var span := target - shoulder
	var cosine := (upper_link.length_squared() + span.length_squared() - lower_link.length_squared()) / (2.0 * upper_link.length() * span.length())
	var upper_angle := span.angle() + acos(clampf(cosine, -1.0, 1.0))
	var elbow := shoulder + upper_link.rotated(upper_angle - upper_link.angle())
	var forearm_rotation := (target - elbow).angle() - lower_link.angle()
	upper.rotation = upper_angle - upper_link.angle()
	forearm.rotation = forearm_rotation - upper.rotation
	return forearm_rotation
