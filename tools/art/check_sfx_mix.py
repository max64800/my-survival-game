"""Offline checks for movement timing and uneven sound levels. Requires numpy and soundfile."""
from pathlib import Path

import numpy as np
import soundfile as sf


def measure(path):
    samples, rate = sf.read(path, always_2d=True)
    if not samples.size or not np.isfinite(samples).all() or not samples.any():
        raise ValueError(f"Empty or invalid audio in {path.name}")
    amplitude = np.abs(samples).max(axis=1)
    peak = amplitude.max()
    onset_ms = 1000 * np.argmax(amplitude >= peak * 0.1) / rate
    # Loudest 80 ms, independent of leading silence or the length of the tail.
    n = min(len(samples), round(rate * .08))
    energy = np.cumsum(np.r_[0., np.mean(samples ** 2, axis=1)])
    level = 10 * np.log10(np.max(energy[n:] - energy[:-n]) / n)
    return onset_ms, 20 * np.log10(peak), level


def main():
    folder = Path(__file__).resolve().parents[2] / "assets" / "sfx"
    clips = {p.stem: measure(p) for p in folder.glob("*.ogg")}
    print(f"Decoded {len(clips)} sounds")
    errors = []
    for name in ("jump_0", "jump_1", "land_0", "block_thud_0"):
        start = clips[name][0]
        print(f"{name} onset {start:.1f} ms")
        if start > 30:
            errors.append(f"{name} starts late")
    for group, count, limit in (("chest_open", 2, 3), ("chest_close", 4, 3),
                                ("hurt", 4, 6), ("shell_clank", 3, 8), ("shell_clunk", 3, 8)):
        takes = [clips[f"{group}_{i}"] for i in range(count)]
        spread = np.ptp([take[2] for take in takes])
        print(f"{group} loudest window spread {spread:.1f} dB")
        if spread > limit:
            errors.append(f"{group} has uneven takes")
        if max(take[1] for take in takes) > -1:
            errors.append(f"{group} has less than 1 dB of headroom")
    if errors:
        raise SystemExit("\n".join(errors))


if __name__ == "__main__":
    main()
