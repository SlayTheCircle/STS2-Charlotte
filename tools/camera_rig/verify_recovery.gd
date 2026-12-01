extends SceneTree

func _initialize() -> void:
	check.call_deferred()

func check() -> void:
	if not ProjectSettings.load_resource_pack(OS.get_environment("MOD_PCK")):
		quit(1)
		return
	var rig = load("res://STS2-Charlotte/scenes/characters/camera_rig.tscn").instantiate()
	root.add_child(rig)
	rig.set_process(false)
	var cel: Sprite2D = rig.get_node("Grounded")
	var ghost: Sprite2D = cel.get_node("Afterimage")
	var registration := cel.transform
	for action in ["die", "revive"]:
		rig.begin_action(action)
		var seen := []
		var trails := []
		var prior_alpha := 1.0
		for i in 121:
			rig.pose(i / 100.0, 0)
			if seen.is_empty() or seen.back() != cel.frame:
				seen.append(cel.frame)
				prior_alpha = 1
			if ghost.visible:
				if seen.size() < 2 or ghost.frame != seen[-2] or ghost.self_modulate.a > prior_alpha:
					push_error("Wrong or intensifying afterimage")
					quit(1)
					return
				if not trails.has(cel.frame): trails.append(cel.frame)
			prior_alpha = ghost.self_modulate.a
			if cel.transform != registration or ghost.transform != Transform2D.IDENTITY:
				push_error("Drawing moved")
				quit(1)
				return
		var expected := [0,1,2,3,7] if action == "die" else [7,4,5,6,0]
		if seen != expected or trails.size() != 4 or ghost.visible or cel.self_modulate.a != 1:
			push_error("Incomplete sequence or lingering ghost")
			quit(1)
			return
	for i in 73:
		rig.begin_action("die")
		rig.pose(i / 100.0, 0)
		var before := [cel.frame, cel.self_modulate.a, ghost.frame, ghost.self_modulate.a, ghost.visible]
		rig.begin_action("revive")
		rig.pose(0, 0)
		var after := [cel.frame, cel.self_modulate.a, ghost.frame, ghost.self_modulate.a, ghost.visible]
		if before != after:
			push_error("Interrupted layers jumped at %s" % i)
			quit(1)
			return
		rig.pose(1.02, 0)
		if cel.frame != 0 or ghost.visible or cel.self_modulate.a != 1:
			quit(1)
			return
	print("Five stationary poses, four decaying trails, clear endpoints and 73 interruption samples passed.")
	quit()
