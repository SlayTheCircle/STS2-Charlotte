"""Register the contact drawings and the two endpoint portraits to one floor line."""
from pathlib import Path
from subprocess import check_output, run
from tempfile import TemporaryDirectory

# Trim boxes in the private sheet and offsets in each 512px animation cell.
# Baseline at y=500. The trailing boot releases only after the leading foot plants.
CUTS = (
    ("buckle", "500x507+0+0", 14, -2),
    ("kneel", "502x507+512+0", -15, -2),
    ("brace", "510x507+1024+0", -18, 0),
    ("sit", "503x512+0+512", 10, 18),
    ("push", "505x512+512+512", -44, 21),
    ("rise", "510x519+1024+505", 18, 12),
)


def build(art, destination):
    sheet = art / "角色骨骼/起落/承重原画.png"
    with TemporaryDirectory() as folder:
        cells = []

        def cell(name, layers, x, y):
            path = Path(folder) / f"{name}.png"
            run(["convert", "-size", "512x512", "xc:none", "(", *layers, "+repage", ")",
                 "-geometry", f"{x:+}{y:+}", "-composite", "-strip", path], check=True)
            # Use a constant integer registration per drawing. Its pixels stay
            # fixed for the entire exposure, including the point touching ground.
            alpha = check_output(["convert", path, "-alpha", "extract", "-depth", "8", "gray:-"])
            floor = next(y for y in reversed(range(512)) if max(alpha[y*512:(y+1)*512]) >= 160)
            if cells:
                aligned = Path(folder) / f"{name}_aligned.png"
                run(["convert", "-size", "512x512", "xc:none", path, "-geometry",
                     f"+0{baseline-floor:+d}", "-composite", "-strip", aligned], check=True)
                path = aligned
            cells.append(path)
            return floor

        baseline = cell("standing", [art / "角色骨骼/起落/拍照待机基准.png"], 0, 0)
        for name, crop, x, y in CUTS:
            cell(name, [sheet, "-crop", crop], x, y)
        cell("down", [art / "立绘/立绘-倒下.png", "-resize", "485x243!"], 14, 265)
        run(["convert", "(", *cells[:4], "+append", ")", "(", *cells[4:], "+append", ")",
             "-background", "none", "-append", "-strip", destination], check=True)
