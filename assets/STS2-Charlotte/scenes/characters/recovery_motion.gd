extends Sprite2D

enum Cel { STAND, BUCKLE, KNEEL, BRACE, SIT, PUSH, RISE, DOWN }

const FALL := [Cel.STAND, Cel.BUCKLE, Cel.KNEEL, Cel.BRACE, Cel.DOWN]
const FALL_AT := [0.0, 0.08, 0.20, 0.32, 0.46]
const RISE := [Cel.DOWN, Cel.SIT, Cel.PUSH, Cel.RISE, Cel.STAND]
const RISE_AT := [0.0, 0.17, 0.39, 0.64, 0.84]
const FALL_FADE := 0.080
const RISE_FADE := 0.110
const GHOST_ALPHA := 0.42
const ENTRY_ALPHA := 0.84

@onready var ghost: Sprite2D = $Afterimage
var entry_frame := Cel.DOWN
var entry_ghost := Cel.DOWN
var entry_ghost_alpha := 0.0
var entry_alpha := 1.0
var join := 0

func layers(current: int, previous: int, alpha: float, trail: float) -> void:
	frame = current
	self_modulate.a = alpha
	ghost.frame = previous
	ghost.self_modulate.a = trail
	ghost.visible = trail > 0.001 and current != previous

func expose(current: int, previous: int, elapsed: float, duration: float) -> void:
	var u := smoothstep(0, duration, elapsed)
	layers(current, previous, lerpf(ENTRY_ALPHA, 1, u), GHOST_ALPHA * (1-u))

func sample_track(cels: Array, times: Array, t: float, fade: float) -> void:
	var i := cels.size()-1
	while i > 0 and t < times[i]:
		i -= 1
	if i == 0:
		layers(cels[0], cels[0], 1, 0)
	else:
		expose(cels[i], cels[i-1], t-times[i], fade)

func begin_rise(fall_time: float) -> void:
	sample_track(FALL, FALL_AT, fall_time, FALL_FADE)
	entry_frame = frame
	entry_ghost = ghost.frame
	entry_ghost_alpha = ghost.self_modulate.a if ghost.visible else 0.0
	entry_alpha = self_modulate.a
	match entry_frame:
		Cel.STAND, Cel.BUCKLE: join = 4
		Cel.KNEEL: join = 2
		Cel.BRACE: join = 1
		_: join = 0

func sample_recovery(rising: bool, t: float) -> void:
	if not rising:
		sample_track(FALL, FALL_AT, t, FALL_FADE)
		return
	# A revive can arrive while the previous drawing is still fading. Finish
	# that exposure with the same two sprites before selecting a rising pose.
	if t < FALL_FADE:
		var u := smoothstep(0, FALL_FADE, t)
		layers(entry_frame, entry_ghost, lerpf(entry_alpha, 1, u), entry_ghost_alpha*(1-u))
	elif join == 0:
		sample_track(RISE, RISE_AT, t, RISE_FADE)
	elif t < FALL_FADE + RISE_FADE and entry_frame != RISE[join]:
		expose(RISE[join], entry_frame, t-FALL_FADE, RISE_FADE)
	elif join == RISE.size()-1:
		layers(Cel.STAND, Cel.STAND, 1, 0)
	else:
		sample_track(RISE, RISE_AT, RISE_AT[join]+t-FALL_FADE, RISE_FADE)
