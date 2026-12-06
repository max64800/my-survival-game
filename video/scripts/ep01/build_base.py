"""Build base.mp4 (video only, 60 fps) + base.wav (48 kHz, -14 LUFS voice) from cut.json."""
import json, subprocess, wave, numpy as np
C = json.load(open("cut.json", encoding="utf-8")); P = C["pieces"]
SRC = "../../raw/ep01.mp4"
from concurrent.futures import ThreadPoolExecutor
def enc(job):
    k, ps = job; f0 = round(ps[0]["src_s"] * 60)
    expr = "+".join(f"between(n,{round(p['src_s']*60)-f0},{round(p['src_e']*60)-1-f0})" for p in ps)
    open(f"sel_{k:02d}.txt", "w").write(f"select='{expr}',setpts=N/60/TB")
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-ss", f"{f0/60:.4f}", "-i", SRC, "-filter_script:v", f"sel_{k:02d}.txt", "-an", "-r", "60",
                    "-fps_mode", "cfr", "-c:v", "h264_nvenc", "-preset", "p5", "-cq", "19", "-g", "60", "-pix_fmt", "yuv420p", f"part_{k:02d}.mp4"], check=True)
    n = int(subprocess.run(["ffprobe", "-v", "error", "-count_packets", "-select_streams", "v", "-show_entries", "stream=nb_read_packets",
                            "-of", "csv=p=0", f"part_{k:02d}.mp4"], capture_output=True, text=True).stdout.strip())
    want = sum(round(p["src_e"] * 60) - round(p["src_s"] * 60) for p in ps)
    return k, n, want
jobs, k = [], 0
for kind in ("hook", "body"):
    ps = [p for p in P if p["kind"] == kind]
    for i in range(0, len(ps), 15): jobs.append((k, ps[i:i + 15])); k += 1
if __import__("sys").argv[1:] != ["join"]:
  with ThreadPoolExecutor(4) as ex:
    for k, n, want in ex.map(enc, jobs): print("part", k, n, want, "" if n == want else "MISMATCH")
open("parts.txt", "w").write("".join(f"file 'part_{k:02d}.mp4'\n" for k, _ in jobs))
subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "concat", "-safe", "0", "-i", "parts.txt", "-c", "copy", "base.mp4"], check=True)
w = wave.open("audio_norm.wav"); sr = w.getframerate(); ch = w.getnchannels()
A = np.frombuffer(w.readframes(w.getnframes()), np.int16).reshape(-1, ch).astype(np.float32)
out, F = [], int(0.006 * sr)
ramp = np.linspace(0, 1, F)[:, None]
for p in P:
    seg = A[round(p["src_s"] * 60) * sr // 60: round(p["src_e"] * 60) * sr // 60].copy()
    seg[:F] *= ramp; seg[-F:] *= ramp[::-1]; out.append(seg)
O = np.concatenate(out).clip(-32768, 32767).astype(np.int16)
o = wave.open("base.wav", "wb"); o.setnchannels(ch); o.setsampwidth(2); o.setframerate(sr); o.writeframes(O.tobytes()); o.close()
print("audio s", len(O) / sr, "expected", C["total"])
