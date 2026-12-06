"""EP01 v3: find menu screens in base.mp4 and where the action is in each.
First: ffmpeg -i base.mp4 -vf "fps=2,scale=192:108,format=gray" -f rawvideo base_g2.raw
Writes menu_runs.json: [start, end, origin_x%, origin_y%] for every menu stretch of 3 s+ (used by events_ep01.py)."""
import numpy as np, json
W, H = 192, 108
a = np.fromfile("base_g2.raw", np.uint8).reshape(-1, H, W).astype(np.int16)
# a menu = many long straight horizontal lines in the middle (panel frames + slot grid)
gy = np.abs(np.diff(a[:, 10:95, 15:170], axis=1))
score = ((gy > 18).mean(axis=2) > 0.35).sum(axis=1)
m = score >= 4
idx = np.where(m)[0]
for i, j in zip(idx, idx[1:]):          # close holes up to 1.5 s
    if 1 < j - i <= 4: m[i:j] = True
runs, i = [], 0
while i < len(m):
    if m[i]:
        j = i
        while j < len(m) and m[j]: j += 1
        if j - i >= 6: runs.append((i, j))   # 3 s or longer
        i = j
    else: i += 1
res = []
for i, j in runs:
    d = (np.abs(np.diff(a[i:j], axis=0)) > 12).sum(axis=0).astype(float)
    d[80:, 145:] = 0; d[:12, :] = 0; d[92:, :] = 0     # ignore face cam, top bar, hotbar
    k = np.cumsum(np.cumsum(np.pad(d, ((1, 0), (1, 0))), 0), 1)
    bh, bw = 30, 48                                     # busiest box, not the average (the average always lands in the middle)
    S = k[bh:, bw:] - k[:-bh, bw:] - k[bh:, :-bw] + k[:-bh, :-bw]
    y, x = np.unravel_index(S.argmax(), S.shape)
    res.append([i / 2, j / 2, round(min(max((x + bw / 2) / W, 0.2), 0.8) * 100), round(min(max((y + bh / 2) / H, 0.25), 0.7) * 100)])
json.dump(res, open("menu_runs.json", "w"))
print(len(res), "menu stretches,", sum(b - a_ for a_, b, _, _ in res), "s")
