"""Convert the Godot review frames to browser sheets, one lazily loaded sheet per clip."""
import argparse
import hashlib
import json
import subprocess
from pathlib import Path

LABELS = {
    "idle": "待机", "shot": "单拍", "burst": "连拍", "cast": "技能", "power": "能力",
    "hurt": "受击", "low_health_loop": "低血量", "relaxed_loop": "放松",
    "die": "倒下", "revive": "复活", "merchant": "商店", "rest_site": "火堆",
}


REFERENCES = {
    "idle": "normal", "shot": "attack", "burst": "attack", "cast": "skill",
    "power": "attack", "hurt": "hit", "low_health_loop": "normal", "relaxed_loop": "normal",
    "die": "down", "revive": "down", "merchant": "merchant", "rest_site": "rest_site",
}


def build(frames, directory):
    sheets = directory / "clips"
    sheets.mkdir(parents=True, exist_ok=True)
    refs = directory / "references"
    refs.mkdir(exist_ok=True)
    art = Path(__file__).resolve().parents[2] / "assets/STS2-Charlotte/images/characters"
    for name in sorted(set(REFERENCES.values())):
        subprocess.run(["convert", art / f"charlotte_{name}.png", "-thumbnail", "700x700>",
                        "-quality", "90", refs / f"{name}.webp"], check=True)
    def write_sheet(key):
        files = sorted((frames / key).glob("*.png"))
        if not files or any(f.name != f"{i:03d}.png" for i, f in enumerate(files)):
            raise ValueError(f"Incomplete frame sequence for {key}")
        sheet = sheets / f"{key}.webp"
        subprocess.run(["montage", *files, "-tile", "8x", "-geometry", "+0+0", "-quality", "90",
                        sheet], check=True)
        return {"count": len(files), "rev": hashlib.sha256(sheet.read_bytes()).hexdigest()[:12]}

    data = {}
    for key, label in LABELS.items():
        item = write_sheet(key)
        item.update(label=label, ref=REFERENCES[key], fps=24)
        if key in ("die", "revive"):
            steps = write_sheet(key + "_steps")
            if steps["count"] != item["count"]:
                raise ValueError(f"Comparison timing differs for {key}")
            item.update(fps=60, steps=steps["rev"])
        data[key] = item
    template = Path(__file__).with_name("viewer.html").read_text()
    (directory / "Charlotte.html").write_text(template.replace("/*CLIP_DATA*/{}", json.dumps(data, ensure_ascii=False)))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("frames", type=Path)
    parser.add_argument("directory", type=Path)
    args = parser.parse_args()
    build(args.frames, args.directory)
