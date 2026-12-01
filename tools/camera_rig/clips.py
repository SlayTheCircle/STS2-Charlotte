"""AnimationPlayer clip lengths in seconds and their native playback modes."""
CLIPS = {
    "idle": (2.8, True), "shot": (0.64, False), "cast": (0.78, False),
    "power": (0.92, False), "hurt": (0.46, False), "low_health_loop": (2.4, True),
    "relaxed_loop": (3.6, True), "die": (0.72, False), "revive": (1.02, False),
}


def animations():
    lines = []
    for name, (duration, loop) in CLIPS.items():
        lines.extend([f'[sub_resource type="Animation" id="{name}"]', f'resource_name = "{name}"',
                      f'length = {duration}', f'loop_mode = {int(loop)}',
                      'tracks/0/type = "value"', 'tracks/0/path = NodePath(".:clip_time")',
                      f'tracks/0/keys = {{"times": PackedFloat32Array(0, {duration}), "transitions": PackedFloat32Array(1, 1), "update": 0, "values": [0.0, {duration}]}}'])
    lines += ['[sub_resource type="AnimationLibrary" id="clips"]',
              '_data = {' + ', '.join(f'&"{name}": SubResource("{name}")' for name in CLIPS) + '}']
    return lines
