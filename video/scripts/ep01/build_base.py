"""Build base.mp4 (video only, 60 fps) + base.wav (48 kHz voice) from cut.json.
v4: every hook clip is its own job (one job kept frames in source order, so hook pictures landed under the wrong words),
a hook row with v_s/v_e shows that picture range sped up, the game picture gets GRADE (the face cam stays untouched),
and the voice comes from audio_clean.wav (mic clean-up: noise reduction, EQ, de-ess, gentle compression)."""
import json, subprocess, wave, numpy as np
C = json.load(open("cut.json", encoding="utf-8")); P = C["pieces"]
SRC = "../../raw/ep01.mp4"
FX, FY, FW, FH = 1629, 636, 291, 213  # face cam (kept natural)
GRADE = "curves=all='0/0 0.12/0.08 0.5/0.56 1/1',eq=saturation=1.3"
def graded(chain): return f"{chain},split[a][b];[a]{GRADE}[g];[b]crop={FW}:{FH}:{FX}:{FY}[f];[g][f]overlay={FX}:{FY}"
from concurrent.futures import ThreadPoolExecutor
def enc(job):
    k, ps = job
    want = sum(round(p["src_e"] * 60) - round(p["src_s"] * 60) for p in ps)
    if "v_s" in ps[0]:  # picture range squeezed into the clip's length
        p = ps[0]; f0 = round(p["v_s"] * 60); vd = p["v_e"] - p["v_s"]
        chain = f"setpts=PTS*{want / 60 / vd:.6f}"
    else:
        f0 = round(ps[0]["src_s"] * 60)
        expr = "+".join(f"between(n,{round(p['src_s']*60)-f0},{round(p['src_e']*60)-1-f0})" for p in ps)
        chain = f"select='{expr}',setpts=N/60/TB"
    open(f"sel_{k:02d}.txt", "w").write(graded(chain))
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-ss", f"{f0/60:.4f}", "-i", SRC, "-filter_script:v", f"sel_{k:02d}.txt", "-an", "-r", "60",
                    "-fps_mode", "cfr", "-frames:v", str(want), "-c:v", "h264_nvenc", "-preset", "p5", "-cq", "19", "-g", "60", "-pix_fmt", "yuv420p", f"part_{k:02d}.mp4"], check=True)
    n = int(subprocess.run(["ffprobe", "-v", "error", "-count_packets", "-select_streams", "v", "-show_entries", "stream=nb_read_packets",
                            "-of", "csv=p=0", f"part_{k:02d}.mp4"], capture_output=True, text=True).stdout.strip())
    return k, n, want
jobs, k = [], 0
for kind in ("hook", "body"):
    ps = [p for p in P if p["kind"] == kind]
    step = 1 if kind == "hook" else 15
    for i in range(0, len(ps), step): jobs.append((k, ps[i:i + step])); k += 1
if __import__("sys").argv[1:] != ["join"]:
  with ThreadPoolExecutor(4) as ex:
    for k, n, want in ex.map(enc, jobs): print("part", k, n, want, "" if n == want else "MISMATCH")
open("parts.txt", "w").write("".join(f"file 'part_{k:02d}.mp4'\n" for k, _ in jobs))
subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "concat", "-safe", "0", "-i", "parts.txt", "-c", "copy", "base.mp4"], check=True)
w = wave.open("audio_clean.wav"); sr = w.getframerate(); ch = w.getnchannels()
A = np.frombuffer(w.readframes(w.getnframes()), np.int16).reshape(-1, ch).astype(np.float32)
out, F = [], int(0.006 * sr)
ramp = np.linspace(0, 1, F)[:, None]
for p in P:
    seg = A[round(p["src_s"] * 60) * sr // 60: round(p["src_e"] * 60) * sr // 60].copy()
    seg[:F] *= ramp; seg[-F:] *= ramp[::-1]; out.append(seg)
O = np.concatenate(out).clip(-32768, 32767).astype(np.int16)
o = wave.open("base.wav", "wb"); o.setnchannels(ch); o.setsampwidth(2); o.setframerate(sr); o.writeframes(O.tobytes()); o.close()
print("audio s", len(O) / sr, "expected", C["total"])
