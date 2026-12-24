"""out/*.png karakterlerini oyunun kullandığı foods.png, heroes.png ve team.png dosyalarına dizer."""
from pathlib import Path
from PIL import Image

HERE = Path(__file__).parent
ROOT = HERE.parent.parent
CELL = 384
# Sıra, game.gd içindeki FOOD ve HERO, run.gd içindeki ART dizileriyle aynı olmalı.
FOODS = "elma ekmek muz yulaf makarna yumurta yogurt mercimek balik badem zeytinyagi avokado ceviz tereyagi chia".split()
HEROES = "amilaz pepsin lipaz su alyuvar oksi karbo mito glikoz ure akyuvar mikrop sinyal noron toz".split()

RUN = [f"kos{i}" for i in range(8)] + ["hava", "mukus", "kil", "duman",
    "dis", "tukuruk", "asit", "balon", "villus", "artik", "dalga", "parca"]
WORLDS = "burun soluk akciger agiz yemek mide ince kalin".split()

def load(name, size):
    return Image.open(HERE / "out" / f"{name}.png").convert("RGBA").resize((size, size), Image.LANCZOS)

def atlas(names, path):
    sheet = Image.new("RGBA", (CELL * 5, CELL * 3))
    for i, name in enumerate(names):
        sheet.paste(load(name, CELL - 16), (i % 5 * CELL + 8, i // 5 * CELL + 8))
    sheet.save(path, optimize=True)

atlas(FOODS, ROOT / "foods.png")
atlas(HEROES, ROOT / "heroes.png")

team = Image.new("RGBA", (1400, 640))
for x, y, size, name in [
    (30, 10, 300, "alyuvar"), (270, 0, 290, "avokado"), (520, 0, 310, "su"), (800, 0, 300, "akyuvar"), (1070, 10, 300, "noron"),
    (0, 270, 340, "elma"), (260, 260, 360, "badem"), (510, 260, 380, "oksi"), (790, 270, 350, "ekmek"), (1050, 270, 340, "amilaz"),
]:
    team.alpha_composite(load(name, size), (x, y))
team.save(ROOT / "team.png", optimize=True)

sheet = Image.new("RGBA", (320 * 4, 320 * 5))
for i, name in enumerate(RUN):
    sheet.paste(load(name, 304), (i % 4 * 320 + 8, i // 4 * 320 + 8))
sheet.save(ROOT / "run.png", optimize=True)
for name in WORLDS:
    Image.open(HERE / "out" / f"{name}.png").convert("RGB").resize((1280, 720), Image.LANCZOS).save(ROOT / f"run_{name}.webp", quality=88)

# 15 besinin 8 karelik koşusu; satır sırası FOODS. Balık sola bakar, aynalanır.
sheet = Image.new("RGBA", (256 * 8, 256 * 15))
for row, name in enumerate(FOODS):
    for i in range(8):
        im = load(f"k{i}-{name}", 256)
        sheet.paste(im.transpose(Image.FLIP_LEFT_RIGHT) if name == "balik" else im, (i * 256, row * 256))
sheet.save(ROOT / "runners.webp", quality=88)
