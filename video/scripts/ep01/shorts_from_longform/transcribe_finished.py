import json,wave,numpy as np
from faster_whisper import WhisperModel
import os
S=os.environ.get("WORK","/tmp/ep01shorts/")
w=wave.open(S+"ep01.wav");A=np.frombuffer(w.readframes(w.getnframes()),np.int16).astype(np.float32)/32768
m=WhisperModel("medium.en",device="cpu",compute_type="int8",cpu_threads=8)
segs,_=m.transcribe(A,language="en",word_timestamps=True,vad_filter=True,condition_on_previous_text=False,initial_prompt="Dwarves Never Fall, Valheim, Conan Exiles, Deep Rise, Godot, Steam, Grounded, rootwood, glowcap.")
with open(S+"runs.jsonl","w") as f:
    for g in segs:
        f.write(json.dumps({"s":round(g.start,2),"e":round(g.end,2),"text":g.text.strip(),"words":[[x.word.strip(),round(x.start,2),round(x.end,2)] for x in g.words]})+"\n");f.flush()
print("DONE")
