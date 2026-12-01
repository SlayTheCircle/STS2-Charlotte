extends SceneTree

const RIG := "res://STS2-Charlotte/scenes/characters/camera_rig.tscn"

func _initialize() -> void:
	run.call_deferred()

func nonuniform(image: Image) -> int:
	image.convert(Image.FORMAT_RGBA8)
	var bytes := image.get_data()
	var count := 0
	for i in range(0, bytes.size(), 4):
		if maxi(absi(bytes[i] - bytes[0]), maxi(absi(bytes[i + 1] - bytes[1]), absi(bytes[i + 2] - bytes[2]))) > 4:
			count += 1
	return count

func run() -> void:
	if not ProjectSettings.load_resource_pack(OS.get_environment("MOD_PCK")):
		quit(1)
		return
	var view := SubViewport.new()
	view.size = Vector2i(440, 420)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var world := Node2D.new()
	world.z_index = -10
	view.add_child(world)
	var scene: PackedScene = load(RIG)
	var actor = scene.instantiate()
	world.add_child(actor)
	actor.position = Vector2(215, 208)
	actor.scale = Vector2.ONE * 0.232
	var other = scene.instantiate()
	world.add_child(other)
	other.hide()
	other.set_process(false)
	other.pose(0, 0)
	var other_body: Polygon2D = other.get_node("Skeleton/Body")
	var other_grip: Bone2D = other.get_node("Skeleton/Torso/upper/forearm/grip")
	var rest_shape := other_body.polygon.duplicate()
	var rest_grip := other_grip.global_transform
	actor.set_process(false)
	await process_frame
	await RenderingServer.frame_post_draw
	if nonuniform(view.get_texture().get_image()) < 1000:
		push_error("Candidate rig is invisible")
		quit(1)
		return
	var overlay := ColorRect.new()
	overlay.size = Vector2(440, 420)
	overlay.color = Color("#56384f")
	view.add_child(overlay)
	for clip in actor.get_node("AnimationPlayer").get_animation_list():
		actor.begin_action(clip)
		for t in [0.0, 0.20, 0.55, 1.2]:
			actor.pose(t, t)
			await process_frame
			await RenderingServer.frame_post_draw
			if nonuniform(view.get_texture().get_image()) > 0 or other_body.polygon != rest_shape or other_grip.global_transform != rest_grip or other.get_node("Grounded").visible:
				push_error("Foreground or second instance changed in " + clip)
				quit(1)
				return
	overlay.hide()
	world.modulate.a = 0
	await process_frame
	await RenderingServer.frame_post_draw
	var leaked := nonuniform(view.get_texture().get_image())
	print("PCK clips: ", actor.get_node("AnimationPlayer").get_animation_list(), " fade pixels: ", leaked)
	quit(0 if leaked == 0 else 1)
