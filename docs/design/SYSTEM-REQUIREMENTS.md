# System requirements (F308, measured Dec 7, 2026)

## What was measured
The exported Windows game (`builds/windows/DwarvesNeverFall.exe`, no Godot needed), solo, seed 42, standing in the
first big cavern, window 1920x1080, no frame cap. Robot: `DwarvesNeverFall.exe -- seed=42 perfcheck presets`
(`src/debug/perfcheck.gd: _preset_sweep`). Test PC: Intel i7-14700K, NVIDIA RTX 3060 Ti 8 GB, 32 GB RAM, Vulkan.

| Preset | FPS | 1% low | Graphics card time per frame | Video memory |
|---|---|---|---|---|
| Potato | 213 | 140 | 1.9 ms | 2.8 GB |
| Low | 220 | 150 | 2.5 ms | 2.9 GB |
| Medium | 206 | 146 | 3.8 ms | 2.9 GB |
| High | 151 | 105 | 6.0 ms | 3.0 GB |
| Ultra | 126 | 103 | 7.4 ms | 3.1 GB |

- Memory (RAM) the game used at most: **3.0 to 3.4 GB**.
- Loading: **40 s** to "ready to play" with a warm shader cache; **102 s** on the second start; about **3.5 min**
  on the very first start of a fresh build (the graphics card builds its "looks" once).
- Download size: **4.5 GB** (`.pck`) + 0.1 GB program.

## What it means
- On this PC the graphics card is nearly idle on Potato to Medium; the main processor sets the speed there.
- A GTX 1060 6 GB is roughly 2.5 times slower than an RTX 3060 Ti (published benchmarks, not tested here), so High
  would be about 15 ms (~65 FPS) and Ultra about 18 ms (~55 FPS) on it. Medium and below stay well over 60.
- **Video memory is the tight spot:** even Potato uses 2.8 GB, so 2 GB cards will struggle; 4 GB is the floor.
- Not measured yet: a weaker processor, co-op with 4 players, a big fight, inside a dungeon full of lights.
  Older 6-core processors will load slower (the cave is planned on helper threads).

## Steam page: estimate vs measured
| | Steam page estimate (Nov 18) | Suggested now |
|---|---|---|
| **Minimum** OS | – | Windows 10/11 64-bit |
| Processor | Intel i5-8400 | Intel i5-8400 / AMD Ryzen 5 2600 (keep) |
| Graphics | GTX 1060 6 GB | GTX 1060 6 GB / AMD RX 580 (keep; needs Vulkan, 4 GB+ video memory) |
| Memory | 8 GB | 8 GB (keep: the game uses ~3.4 GB) |
| Storage | – | **8 GB available space** (4.6 GB game + worlds + room to grow) |
| **Recommended** Processor | Intel i7-9700 | Intel i7-9700 / AMD Ryzen 7 3700X (keep) |
| Graphics | RTX 2060 | RTX 2060 / AMD RX 5700 (keep) |
| Memory | 16 GB | 16 GB (keep) |

**Verdict:** the estimate holds. Keep it, add the OS, Vulkan, AMD equivalents and the disk space. Before launch, test
on a real weaker PC (a GTX 1060-class card) so the minimum is measured, not worked out.
