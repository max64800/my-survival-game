# Episode 1 long-form edit scripts

Copies of the scripts that built the Episode 1 let's play. They run inside `video/work/ep01/` (not in git: it holds the footage).

1. `transcribe_ep01.py`: words with times (`runs.json`).
2. `cut_ep01.py`: picks the kept talk, drops slips and repeats, closes gaps (`cut.json`).
3. `build_base.py`: cuts the gameplay video and voice to match (`base.mp4`, `base.wav`). `build_base.py join` only re-joins.
4. `events_ep01.py`: every pop-up, card, picture, stamp, chapter, caption, sound and zoom, pinned to the words (`props_ep01.json`).
5. Render: `cd video/editor/motion && CONC=12 node render_ep01.mjs video ../../work/ep01/props_run.json ../../out/ep01.mp4`
   (`stills <props> <outdir> t1,t2` for checking frames). The look lives in `video/editor/motion/src/ep01.tsx`.

`reorder.py` moves an event line when two phrases are out of time order.
