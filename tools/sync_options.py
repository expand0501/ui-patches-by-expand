#!/usr/bin/env python3
"""Copies the standalone patches into the installer's option folders. Run before a build."""
import shutil
from pathlib import Path

MODS = Path(__file__).resolve().parents[2]
SRC = MODS / "ui-rework-wearable-slots" / "src"
COPIES = {
    "ui-rework-grenade-names-patch/src/gamedata/scripts/zzz_xp_no_grenade_names.script": "01 No Grenade Names",
    "ui-rework-camo-icon-patch/src/gamedata/scripts/zzz_xp_camo_icon_pos.script": "03 Camo Icon Position",
}

for source, option in COPIES.items():
    target = SRC / option / "gamedata" / "scripts" / Path(source).name
    target.parent.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(MODS / source, target)
    print("copied", target.relative_to(SRC))
