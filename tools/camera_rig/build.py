"""Build Charlotte's registered rigid cutouts and native Godot rig scene."""
from clips import CLIPS, animations
from recovery_art import build as build_recovery_art
import argparse
import subprocess
from pathlib import Path
from tempfile import TemporaryDirectory

MOD = "STS2-Charlotte"
ASSETS = Path(__file__).resolve().parents[2] / "assets" / MOD
STEM = ASSETS / "images/characters/camera"
SCENE = ASSETS / "scenes/characters/camera_rig.tscn"
# Landmarks and contours in the attack drawing, relative to (337, 179).
# Each cuff ends at its wrist. Both gloves keep their painted contact with the camera.
ARM_ORIGIN = (337, 179)
PARTS = {
    "far_upper": ((294, 227), "300,234 316,242 345,252 384,282 423,304 441,312 425,341 404,364 390,367 364,361 332,347 299,326"),
    "far_forearm": ((391, 322), "391,201 400,214 420,215 434,200 447,207 457,224 469,230 477,253 478,277 465,298 451,315 433,331 408,345 387,349 369,337 352,321 344,303 348,272 355,250 367,223 375,208"),
    "upper": ((108, 218), "70,216 94,208 120,206 146,208 163,221 180,236 185,251 195,268 211,303 204,325 186,334 166,328 140,308 114,281 92,253"),
    "forearm": ((176, 295), "148,286 156,264 169,249 186,243 207,226 222,208 243,193 261,183 280,168 293,164 300,177 310,189 331,201 339,202 339,218 331,243 327,271 321,293 311,299 277,291 259,309 228,332 202,343 189,344 171,337 154,323 143,309"),
    "grip": ((316, 177), "297,162 304,149 314,141 320,107 321,97 329,83 342,63 352,57 363,56 363,50 380,45 406,42 405,32 408,19 419,3 427,-5 443,13 450,33 448,45 477,47 480,54 492,58 493,70 489,73 490,86 500,98 500,124 494,136 494,150 487,162 472,176 462,180 449,188 441,193 439,202 431,207 425,213 414,217 403,216 390,211 384,203 386,192 392,183 398,177 396,169 397,162 406,159 357,159 349,169 346,177 345,183 336,188 331,194 321,192 309,182 299,177 294,170"),
}
CHAINS = (("far_upper", "far_forearm"), ("upper", "forearm", "grip"))


def build(art):
    original = art / "立绘/立绘-站立.png"
    clean = art / "角色骨骼/抓拍/躯干补画.png"
    STEM.mkdir(parents=True, exist_ok=True)
    with TemporaryDirectory() as directory:
        mask = Path(directory) / "mask.png"
        attack = art / "立绘/立绘-攻击.png"
        bounds = {}
        for name, (_, contour) in PARTS.items():
            points = [tuple(map(int, pair.split(","))) for pair in contour.split()]
            xs, ys = zip(*points)
            left, top = min(xs) - 2, min(ys) - 2
            w, h = max(xs) - left + 3, max(ys) - top + 3
            bounds[name] = left, top
            polygon = " ".join(f"{x-left},{y-top}" for x, y in points)
            subprocess.run(["convert", "-size", f"{w}x{h}", "xc:none", "-fill", "white",
                            "-draw", "polygon " + polygon, str(mask)], check=True)
            x, y = left + ARM_ORIGIN[0], top + ARM_ORIGIN[1]
            subprocess.run(["convert", attack, "-crop", f"{w}x{h}+{x}+{y}", "+repage",
                            mask, "-compose", "DstIn", "-composite", "-strip",
                            STEM / f"{name}.png"], check=True)
        # The original cape crosses the shoulder seam, behind the raised forearm.
        subprocess.run(["convert", "-size", "231x175", "xc:none", "-fill", "white", "-draw",
                        "polygon 45,115 67,88 88,67 101,40 110,27 129,23 146,26 163,34 177,46 189,62 201,85 212,108 223,133 219,140 215,129 190,118 164,107 134,96 110,90 93,89 73,96 52,110",
                        str(mask)], check=True)
        subprocess.run(["convert", original, "-crop", "231x175+294+337", "+repage", mask,
                        "-compose", "DstIn", "-composite", "-strip", STEM / "cape.png"], check=True)
        # Keep the original face, legs and costume outside the occluded midsection.
        subprocess.run(["convert", original, "(", clean, "-crop", "470x310+315+336", "+repage",
                        ")", "-geometry", "+315+336", "-compose", "Src", "-define",
                        "compose:outside-overlay=false", "-composite", "-strip", STEM / "body.png"], check=True)
    build_recovery_art(art, STEM / "recovery.png")
    textures = ["body", "cape", *PARTS]
    lines = [f'[gd_scene load_steps={len(textures) + len(CLIPS) + 6} format=3]']
    for name in textures:
        lines.append(f'[ext_resource type="Texture2D" path="res://{MOD}/images/characters/camera/{name}.png" id="{name}"]')
    lines.append(f'[ext_resource type="Texture2D" path="res://{MOD}/images/characters/camera/recovery.png" id="recovery"]')
    lines.append(f'[ext_resource type="Script" path="res://{MOD}/scenes/characters/recovery_motion.gd" id="recovery_motion"]')
    lines.extend([f'[ext_resource type="Script" path="res://{MOD}/scenes/characters/camera_motion.gd" id="motion"]',
                  f'[ext_resource type="Script" path="res://{MOD}/scenes/characters/body_posture.gd" id="posture"]',
                  *animations(),
                  '[node name="CameraRig" type="Node2D"]', 'script = ExtResource("motion")',
                  '[node name="Skeleton" type="Skeleton2D" parent="."]', 'position = Vector2(-512, -768)',
                  '[node name="Body" type="Polygon2D" parent="Skeleton"]', 'script = ExtResource("posture")', 'texture = ExtResource("body")',
                  '[node name="Torso" type="Node2D" parent="Skeleton"]'])
    for chain in CHAINS:
        parent = "Skeleton/Torso"
        px, py = -ARM_ORIGIN[0], -ARM_ORIGIN[1]
        for name in chain:
            (x, y), _ = PARTS[name]
            left, top = bounds[name]
            lines.extend([f'[node name="{name}" type="Bone2D" parent="{parent}"]',
                          f'position = Vector2({x-px}, {y-py})', f'rest = Transform2D(1, 0, 0, 1, {x-px}, {y-py})',
                          'auto_calculate_length_and_angle = false', 'length = 100.0'])
            parent += "/" + name
            lines.extend([f'[node name="Art" type="Sprite2D" parent="{parent}"]',
                          f'position = Vector2({left-x}, {top-y})', 'centered = false', f'texture = ExtResource("{name}")'])
            if name == "upper":
                lines.extend([f'[node name="Cape" type="Sprite2D" parent="{parent}"]',
                              'centered = false', 'offset = Vector2(-151, -60)', 'texture = ExtResource("cape")'])
            px, py = x, y
    lines.extend(['[node name="Grounded" type="Sprite2D" parent="."]',
                  'texture = ExtResource("recovery")', 'position = Vector2(-768, -768)',
                  'scale = Vector2(3, 3)', 'visible = false', 'script = ExtResource("recovery_motion")',
                  'centered = false', 'hframes = 4', 'vframes = 2',
                  '[node name="Afterimage" type="Sprite2D" parent="Grounded"]',
                  'texture = ExtResource("recovery")', 'centered = false', 'hframes = 4',
                  'vframes = 2', 'show_behind_parent = true', 'visible = false',
                  '[node name="AnimationPlayer" type="AnimationPlayer" parent="."]',
                  'libraries = {&"": SubResource("clips")}'])
    SCENE.write_text("\n".join(lines) + "\n")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("art", type=Path)
    build(parser.parse_args().art)
