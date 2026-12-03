"""F417 (Dec 3): the 3D models' pictures (the .jpg files baked out of every model) were kept uncompressed on the
graphics card: 12,000+ pictures, ~11 GB if all were loaded, and the game's card memory reached 6 GB of the 8 GB card.
This turns on the card's own compression (VRAM compressed, high quality = BC7; bump pictures = BC5) and mipmaps.
About 4x less card memory, looks the same. Run it again after new models are made (new pictures come in uncompressed),
then let Godot reimport (`godot --headless --path . --import`).

  python3 tools/perf/compress_textures.py            all model pictures
  python3 tools/perf/compress_textures.py --limit 60  only the first 60 (a timing test)
  python3 tools/perf/compress_textures.py --check     only count how many are still uncompressed
"""
import glob
import re
import sys

ROOTS = ["assets/models", "assets/characters", "assets/textures"]


def want(path: str) -> dict:
    p = {"compress/mode": "2", "compress/high_quality": "true", "mipmaps/generate": "true"}
    p["compress/normal_map"] = "1" if re.search(r"(nrm|normal)", path.lower()) else "0"
    return p


def fix(path: str) -> bool:
    s = open(path, encoding="utf-8").read()
    t = s
    for k, v in want(path).items():
        t = re.sub(r"^%s=.*$" % re.escape(k), "%s=%s" % (k, v), t, flags=re.M)
    if t != s:
        open(path, "w", encoding="utf-8", newline="").write(t)
    return t != s


def main() -> None:
    files = sorted(f.replace("\\", "/") for r in ROOTS for f in glob.glob(r + "/**/*.jpg.import", recursive=True))
    if "--check" in sys.argv:
        left = [f for f in files if "compress/mode=2" not in open(f, encoding="utf-8").read()]
        print("%d of %d model pictures still uncompressed" % (len(left), len(files)))
        sys.exit(1 if left else 0)
    if "--limit" in sys.argv:
        files = files[: int(sys.argv[sys.argv.index("--limit") + 1])]
    n = sum(fix(f) for f in files)
    print("%d of %d pictures switched to card compression" % (n, len(files)))


main()
