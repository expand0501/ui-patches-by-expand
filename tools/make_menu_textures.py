"""Pictures of Clean Main Menu (blank) and Grey MCM Bars (MCM's ui_mcm.dds with the brown taken out).

python tools/make_menu_textures.py "<MCM mod>/gamedata/textures/ui/ui_mcm.dds"
"""
import sys
from pathlib import Path
from PIL import Image

OUT = Path(__file__).resolve().parents[1] / "src" / "gamedata" / "textures"

for name in ("LogoAMCM.dds", "LogoGAMMA.dds", "ui/moty2018.dds", "ui/moty2019.dds"):
    Image.new("RGBA", (8, 8), (255, 255, 255, 0)).save(OUT / name)

src = Image.open(sys.argv[1]).convert("RGBA")
grey = src.convert("L").convert("RGBA")
grey.putalpha(src.getchannel("A"))
out = src.copy()
# the dark button (top) and the panel strip (bottom); the orange and green buttons between them stay
for top, bottom in ((0, 44), (134, src.height)):
    box = (0, top, src.width, bottom)
    out.paste(grey.crop(box), box)
out.save(OUT / "ui" / "ui_mcm.dds")
