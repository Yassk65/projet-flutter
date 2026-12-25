"""Convertit les SVG de ce dossier en images pour l'app (Chrome et Pillow requis).

    node generer.mjs && python convertir.py [chemin de chrome]
"""
import json
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from PIL import Image, ImageDraw

HERE = Path(__file__).resolve().parent
APP = HERE.parents[2] / "app"
CHROME = sys.argv[1] if len(sys.argv) > 1 else r"C:\Program Files\Google\Chrome\Application\chrome.exe"
SCENES = "famille mamie soignante medicaments rappel securite centre repos logo".split()


def render(name: str, tmp: Path) -> Image.Image:
    svg = HERE / f"{name}.svg"
    head = svg.read_text(encoding="utf-8")[:300]
    w, h = (int(head.split(f'{k}="')[1].split('"')[0]) for k in (" width", " height"))
    page, out = tmp / f"{name}.html", tmp / f"{name}.png"
    page.write_text(f'<body style="margin:0"><img src="{svg.as_uri()}" style="display:block">', encoding="utf-8")
    scale = 1 if w >= 1024 else 2
    subprocess.run(
        [CHROME, "--headless=new", "--disable-gpu", "--hide-scrollbars", f"--user-data-dir={tmp / name}",
         "--default-background-color=00000000", f"--force-device-scale-factor={scale}",
         f"--window-size={w},{h}", f"--screenshot={out}", page.as_uri()],
        check=True, capture_output=True, timeout=60)
    with Image.open(out) as img:
        return img.convert("RGBA")


def masked(icon: Image.Image, size: int, radius: float) -> Image.Image:
    mask = Image.new("L", icon.size)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, *icon.size), icon.width * radius, fill=255)
    out = icon.copy()
    out.putalpha(mask)
    return out.resize((size, size), Image.LANCZOS)


# Les profils temporaires de Chrome restent parfois ouverts un instant.
with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as d, ThreadPoolExecutor(4) as pool:
    images = dict(zip([*SCENES, "icone"], pool.map(lambda n: render(n, Path(d)), [*SCENES, "icone"])))

target = APP / "assets" / "scenes"
target.mkdir(parents=True, exist_ok=True)
for name in SCENES:
    img = images[name]
    img.thumbnail((960, 960), Image.LANCZOS)
    img.save(target / f"{name}.webp", quality=88, method=6)

icon, logo = images["icone"], images["logo"]
res = APP / "android/app/src/main/res"
for folder, k in {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}.items():
    masked(icon, round(48 * k), 0.23).save(res / f"mipmap-{folder}/ic_launcher.png")
    # Icône adaptative et écran de lancement : dessin dans les 66 dp du centre sur 108.
    side, art = round(108 * k), logo.resize((round(66 * k),) * 2, Image.LANCZOS)
    layer = Image.new("RGBA", (side, side))
    layer.paste(art, ((side - art.width) // 2,) * 2)
    layer.save(res / f"mipmap-{folder}/ic_launcher_foreground.png")

ios = APP / "ios/Runner/Assets.xcassets/AppIcon.appiconset"
for entry in json.loads((ios / "Contents.json").read_text())["images"]:
    size = round(float(entry["size"].split("x")[0]) * int(entry["scale"][0]))
    icon.convert("RGB").resize((size, size), Image.LANCZOS).save(ios / entry["filename"])
