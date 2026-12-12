"""EP02: transcribe a slice of the let's play with word timings (faster-whisper medium.en, VAD).
usage: python transcribe_ep01.py <start_s> <end_s> <tag>  -> runs_<tag>.jsonl (one segment per line, written as it goes)"""
import json, sys, wave
import numpy as np
from faster_whisper import WhisperModel
s0, s1, tag = float(sys.argv[1]), float(sys.argv[2]), sys.argv[3]
w = wave.open("voice_16k.wav"); A = np.frombuffer(w.readframes(w.getnframes()), np.int16).astype(np.float32) / 32768
A = A[int(s0 * 16000): int(s1 * 16000)]
m = WhisperModel("medium.en", device="cpu", compute_type="int8", cpu_threads=9)
PROMPT = ("Dwarves Never Fall, dwarf, Godot, Steam, wishlist, Valheim, Conan Exiles, 7 Days to Die, Grounded, "
          "Deep Rise, Minecraft, co-op, workbench, pickaxe, rootwood, glowcap, thumper, crossbow, bolts, Stonehold, Hearthbrick, Delver, blueprint, skeleton, crusher, ore, copper, tin, ruins, dungeon, cave.")
segs, _ = m.transcribe(A, language="en", word_timestamps=True, vad_filter=True, vad_parameters={"min_silence_duration_ms": 400},
                       initial_prompt=PROMPT, condition_on_previous_text=False, beam_size=5)
with open(f"runs_{tag}.jsonl", "w", encoding="utf-8") as f:
    for g in segs:
        words = [{"w": x.word.strip(), "s": round(s0 + x.start, 2), "e": round(s0 + x.end, 2)} for x in g.words]
        f.write(json.dumps({"s": round(s0 + g.start, 2), "e": round(s0 + g.end, 2), "text": g.text.strip(), "words": words}) + "\n"); f.flush()
print("DONE", tag)
