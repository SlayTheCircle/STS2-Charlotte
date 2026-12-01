extends SceneTree

# Bake the approved rig only at the two boundaries with the contact drawings.
func _initialize() -> void:
	capture.call_deferred()

func capture() -> void:
	var target := OS.get_environment("ENDPOINT_PNG")
	if target.is_empty():
		quit(1)
		return
	var viewport := SubViewport.new()
	viewport.size = Vector2i(512, 512)
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var rig = load("res://STS2-Charlotte/scenes/characters/camera_rig.tscn").instantiate()
	viewport.add_child(rig)
	rig.position = Vector2(256, 256)
	rig.scale = Vector2.ONE / 3.0
	rig.set_process(false)
	rig.pose(0, 0)
	await process_frame
	await RenderingServer.frame_post_draw
	var result := viewport.get_texture().get_image()
	if result.get_used_rect().size.y < 470:
		quit(1)
		return
	quit(0 if result.save_png(target) == OK else 1)
