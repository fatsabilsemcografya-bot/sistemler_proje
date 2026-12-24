"""out/*.png karakterlerini oyunun kullandığı foods.png, heroes.png ve team.png dosyalarına dizer."""
from pathlib import Path
from PIL import Image

HERE = Path(__file__).parent
ROOT = HERE.parent.parent
CELL = 384
# Sıra, game.gd içindeki FOOD ve HERO dizileriyle aynı olmalı.
FOODS = "elma ekmek muz yulaf makarna yumurta yogurt mercimek balik badem zeytinyagi avokado ceviz tereyagi chia".split()
HEROES = "amilaz pepsin lipaz su alyuvar oksi karbo mito glikoz ure akyuvar mikrop sinyal noron toz".split()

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
