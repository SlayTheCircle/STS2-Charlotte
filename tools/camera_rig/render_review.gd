extends SceneTree

const ROOT := "res://STS2-Charlotte/scenes/characters/"
const FPS := 24.0
const CLIPS := {
	"idle": 68, "shot": 30, "burst": 46, "cast": 30, "power": 32,
	"hurt": 25, "low_health_loop": 58, "relaxed_loop": 87,
	"die": 38, "die_steps": 38, "revive": 47, "revive_steps": 47, "merchant": 106, "rest_site": 125,
}

func _initialize() -> void:
	render.call_deferred()

func render() -> void:
	var output := OS.get_environment("CAMERA_FRAMES")
	if output.is_empty():
		quit(1)
		return
	root.size = Vector2i(440, 420)
	var rig = load(ROOT + "camera_rig.tscn").instantiate()
	root.add_child(rig)
	rig.position = Vector2(217, 208)
	rig.scale = Vector2.ONE * 0.232
	rig.set_process(false)
	var player: AnimationPlayer = rig.get_node("AnimationPlayer")
	player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	var grip: Bone2D = rig.get_node("Skeleton/Torso/upper/forearm/grip")
	var sleeve: Bone2D = rig.get_node("Skeleton/Torso/far_upper/far_forearm")
	for review_name: String in CLIPS:
		var clip := review_name.trim_suffix("_steps")
		var fps := 60.0 if clip in ["die", "revive"] else FPS
		var room = null
		if clip in ["merchant", "rest_site"]:
			room = load(ROOT + clip + "_portrait.tscn").instantiate()
			var anchor := Node2D.new()
			root.add_child(anchor)
			anchor.position = rig.position
			anchor.scale = Vector2.ONE * (0.263 if clip == "merchant" else 0.316)
			# The complete seated portrait extends past the combat-height review window.
			if clip == "rest_site":
				anchor.scale = Vector2.ONE * 0.26
			anchor.add_child(room)
			room.set_process(false)
		rig.visible = room == null
		var folder := output.path_join(review_name)
		DirAccess.make_dir_recursive_absolute(folder)
		player.stop()
		rig.height = 0
		rig.collapse = 1.0 if clip == "revive" else 0.0
		rig.fall_time = 1.18
		for i in roundi(CLIPS[clip] * fps / FPS):
			var t := i / fps
			if room:
				room.sample_room(t)
			else:
				if i == 0 or (clip == "burst" and i in [6, 15, 22]):
					player.stop()
					player.play("shot" if clip == "burst" else clip)
					player.advance(0)
				rig.pose(rig.clip_time, t)
				var error_px := grip.to_global(Vector2(95, 33)).distance_to(sleeve.to_global(Vector2(20, -112)))
				if error_px > 0.25:
					push_error("Wrist gap %s frame %d: %.3f px" % [clip, i, error_px])
					quit(1)
					return
				if review_name.ends_with("_steps"):
					var cel: Sprite2D = rig.get_node("Grounded")
					cel.self_modulate.a = 1.0
					cel.get_node("Afterimage").hide()
				player.advance(1.0 / fps)
			await process_frame
			await RenderingServer.frame_post_draw
			if root.get_texture().get_image().save_png(folder.path_join("%03d.png" % i)) != OK:
				quit(1)
				return
		if room:
			room.get_parent().queue_free()
		print("Rendered ", clip)
	quit()
