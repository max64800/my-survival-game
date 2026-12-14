"""Find local tools, optionally refresh the code map or run the project's tests."""
import argparse
import os
from pathlib import Path
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]


def find_tool(name, folder, pattern):
    configured = os.environ.get(name)
    if configured:
        return shutil.which(configured)
    candidates = sorted(folder.glob(pattern), reverse=True) if folder else []
    return str(candidates[0]) if candidates else shutil.which(name.lower())


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--map", action="store_true", help="refresh docs/CODE-MAP.md")
    parser.add_argument("--test", nargs="*", help="run tests with optional only= or fn= filters")
    args = parser.parse_args()
    local = os.environ.get("LOCALAPPDATA")
    programs = os.environ.get("ProgramFiles")
    godot = find_tool("GODOT", Path(local) / "Microsoft/WinGet/Packages" if local else None,
                      "Godot*/**/Godot_v4.7.2-stable_win64_console.exe")
    blender = find_tool("BLENDER", Path(programs) if programs else None,
                        "Blender Foundation/Blender */blender.exe")
    print("Blender:", Path(blender).parent.name if blender else "not located")
    for note in sorted((ROOT / "docs").glob("HANDOVER*.md"), reverse=True)[:3]:
        print(note.name)
    if args.map:
        subprocess.run([sys.executable, "tools/codemap/make_codemap.py"], cwd=ROOT, check=True)
    if not godot:
        sys.exit("Set GODOT to the official 4.7.2 console executable.")
    version = subprocess.check_output([godot, "--version"], text=True).strip()
    print("Godot:", version, flush=True)
    if not version.startswith("4.7.2.stable"):
        sys.exit("Expected Godot 4.7.2 stable. Check GODOT.")
    if args.test is not None:
        import re
        if any(not re.fullmatch(r"(only|fn|full|verbose)=[a-zA-Z0-9_]+", x) for x in args.test):
            parser.error("Use only=name, fn=name, full=1 or verbose=1")
        runner = [str(ROOT / "tools/run_tests.bat")] if os.name == "nt" else ["bash", "tools/run_tests.sh"]
        return subprocess.call(runner + args.test, cwd=ROOT, env=dict(os.environ, GODOT=godot))
    return 0


if __name__ == "__main__":
    sys.exit(main())
