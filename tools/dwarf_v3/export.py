from pathlib import Path
import ctypes
import os
import subprocess
import sys

sys.path.insert(0, 'tools')
from codex_start import find_tool

Path("tools/dwarf_v3/build").mkdir(exist_ok=True)
godot = find_tool("GODOT", Path(os.environ['LOCALAPPDATA']) / "Microsoft/WinGet/Packages",
                  "Godot*/**/Godot_v4.7.2-stable_win64_console.exe")
for face in ("happy", "topknot", "oldsly", "blond"):
    memory = (ctypes.c_ulong * 16)(64)
    if not ctypes.windll.kernel32.GlobalMemoryStatusEx(memory) or memory[1] >= 85:
        sys.exit("Low memory")
    subprocess.run([sys.executable, "tools/quiet_run.py", godot, "--headless", "--audio-driver", "Dummy",
                    "--log-file", str(Path("tools/dwarf_v3/build/export.log").absolute()), "--fixed-fps", "30", "--path", ".", "--script", "res://tools/asset_forge/dwarf_anim_export.gd",
                    "--", f"res://tools/dwarf_v3/build/{face}.glb", f"face={face}",
                    "clips=Standing,Walk,Run,Sprint", "claude=dwarf-v3"], check=True)

