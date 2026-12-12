// EP01 long-form (16:9, 60 fps): base gameplay video + phrase-timed graphics from props_ep01.json (video/work/ep01/events_ep01.py).
// Layout: cards top-left / pictures + explainers top-right / stamps centre / captions above the hotbar.
// The face cam (x 1629-1920, y 636-849) and the game hotbar (bottom centre) are kept clear.
import React from "react";
import { AbsoluteFill, Audio, Easing, Img, interpolate, OffthreadVideo, Sequence, staticFile, useCurrentFrame, useVideoConfig } from "remotion";
import { loadFont as loadAnton } from "@remotion/google-fonts/Anton";
import { loadFont as loadInter } from "@remotion/google-fonts/Inter";
import * as Icons from "lucide-react";

const { fontFamily: DISPLAY } = loadAnton();
const { fontFamily: UI } = loadInter("normal", { weights: ["700", "800", "900"], subsets: ["latin"] });
const INK = "#111111", YELLOW = "#FFD600", WHITE = "#FFFFFF";
const OUT = Easing.bezier(0.16, 1, 0.3, 1), IN = Easing.bezier(0.7, 0, 0.84, 0);
const CL = { extrapolateLeft: "clamp", extrapolateRight: "clamp" } as const;
const GAME_CX = 810; // centre of the game area left of the face cam

type Ev = { type: string; t: number; d: number; slot: string; [k: string]: any };
export type Ep01Props = { duration: number; base?: number; events: Ev[]; zooms: { t: number; s: number; d: number; k?: string; o?: string }[]; sfx: { t: number; s: string; v: number }[];
  caps: { t: number; e: number; w: string[]; k: number }[]; chapters: { t: number; n: number; title: string }[]; bed?: boolean;
  face?: { x: number; y: number; w: number; h: number } }; // ep02+: the face cam sits elsewhere

// entrance (ease-out, 0.32 s) and exit (ease-in, 0.22 s) in local seconds
const useLife = (d: number, inS = 0.32, outS = 0.22) => {
  const f = useCurrentFrame(), { fps } = useVideoConfig(), s = f / fps;
  return { s, i: interpolate(s, [0, inS], [0, 1], { ...CL, easing: OUT }), o: interpolate(s, [d - outS, d], [0, 1], { ...CL, easing: IN }) };
};
const Icon: React.FC<{ name: string; size: number; color?: string }> = ({ name, size, color = INK }) => {
  const C = (Icons as any)[name] ?? Icons.Sparkles;
  return <C size={size} color={color} strokeWidth={2.6} />;
};
const plate = (bg = WHITE): React.CSSProperties => ({ background: bg, border: `5px solid ${INK}`, borderRadius: 22, boxShadow: `0 8px 0 ${INK}` });
const stroke = (px: number): React.CSSProperties => ({ WebkitTextStroke: `${px}px ${INK}`, paintOrder: "stroke fill" });
const side = (slot: string): React.CSSProperties => (slot === "TR" ? { right: 48, top: 118 } : { left: 48, top: 118 });

// ---------- top-left / top-right info card ----------
const Card: React.FC<{ e: Ev }> = ({ e }) => {
  const { i, o } = useLife(e.d);
  const dir = e.slot === "TR" ? 1 : -1;
  return (
    <div style={{ position: "absolute", ...side(e.slot), display: "flex", flexDirection: e.slot === "TR" ? "row-reverse" : "row", alignItems: "stretch", gap: 14,
      opacity: i * (1 - o), transform: `translate(${dir * (1 - i) * 70}px, ${-o * 26}px) scale(${0.92 + 0.08 * i})`, transformOrigin: e.slot === "TR" ? "right top" : "left top" }}>
      <div style={{ ...plate(e.color), width: 108, minHeight: 108, display: "flex", alignItems: "center", justifyContent: "center",
        transform: `rotate(${(1 - interpolate(useCurrentFrame(), [4, 22], [0, 1], { ...CL, easing: OUT })) * -25}deg)` }}>
        <Icon name={e.icon} size={62} />
      </div>
      <div style={{ ...plate(), padding: "10px 26px 12px", maxWidth: 700, display: "flex", flexDirection: "column", justifyContent: "center" }}>
        <div style={{ fontFamily: DISPLAY, fontSize: 58, lineHeight: 1.08, color: INK }}>{e.title}</div>
        {e.sub && <div style={{ fontFamily: UI, fontWeight: 800, fontSize: 40, lineHeight: 1.15, color: "#3A3A3A" }}>{e.sub}</div>}
      </div>
    </div>
  );
};

// ---------- number that counts up ----------
const Count: React.FC<{ e: Ev }> = ({ e }) => {
  const { s, i, o } = useLife(e.d);
  const n = Math.round(interpolate(s, [0.15, 1.15], [e.from ?? 0, e.to], { ...CL, easing: OUT }));
  return (
    <div style={{ position: "absolute", ...side(e.slot), display: "flex", gap: 14, alignItems: "stretch", opacity: i * (1 - o),
      transform: `translate(${-(1 - i) * 70}px, ${-o * 26}px)` }}>
      <div style={{ ...plate(e.color), width: 108, display: "flex", alignItems: "center", justifyContent: "center" }}><Icon name={e.icon} size={62} /></div>
      <div style={{ ...plate(), padding: "6px 28px 12px" }}>
        <div style={{ display: "flex", alignItems: "baseline", gap: 16 }}>
          <span style={{ fontFamily: DISPLAY, fontSize: 96, lineHeight: 1.05, color: INK, fontVariantNumeric: "tabular-nums" }}>{n.toLocaleString("en-US")}{e.suf ?? ""}</span>
          <span style={{ fontFamily: DISPLAY, fontSize: 50, color: INK }}>{e.label}</span>
        </div>
        {e.sub && <div style={{ fontFamily: UI, fontWeight: 800, fontSize: 40, color: "#3A3A3A" }}>{e.sub}</div>}
      </div>
    </div>
  );
};

// ---------- food stats (rows count up, staggered) ----------
const Stats: React.FC<{ e: Ev }> = ({ e }) => {
  const { s, i, o } = useLife(e.d);
  return (
    <div style={{ position: "absolute", ...side(e.slot), width: 640, ...plate(), overflow: "hidden", opacity: i * (1 - o), transform: `translate(${-(1 - i) * 70}px, ${-o * 26}px)` }}>
      <div style={{ background: e.color, borderBottom: `5px solid ${INK}`, padding: "8px 24px", display: "flex", alignItems: "center", gap: 16 }}>
        <Icon name={e.icon} size={52} /><span style={{ fontFamily: DISPLAY, fontSize: 60, color: INK }}>{e.title}</span>
      </div>
      {e.rows.map((r: any, k: number) => {
        const a = interpolate(s, [0.35 + k * 0.6, 0.65 + k * 0.6], [0, 1], { ...CL, easing: OUT });
        const n = r.n !== undefined ? Math.round(r.n * interpolate(s, [0.35 + k * 0.6, 1.2 + k * 0.6], [0, 1], { ...CL, easing: OUT })) : 0;
        return (
          <div key={k} style={{ padding: "8px 26px", fontFamily: UI, fontWeight: 900, fontSize: 46, color: INK, opacity: a, transform: `translateX(${(1 - a) * -40}px)`,
            borderTop: k ? "3px solid #ddd" : undefined }}>
            {r.text ?? <><span style={{ color: r.pre === "+" ? "#1E9E45" : "#D62828" }}>{r.pre}{n}</span>{r.suf}</>}
          </div>
        );
      })}
    </div>
  );
};

// ---------- Steam picture card ----------
const Pic: React.FC<{ e: Ev }> = ({ e }) => {
  const { i, o } = useLife(e.d, 0.36);
  const header = e.img.includes("header");
  return (
    <div style={{ position: "absolute", right: 48, top: 118, width: 600, opacity: i * (1 - o),
      transform: `translate(${(1 - i) * 90}px, ${-o * 30}px) rotate(${-1.5 + (1 - i) * 6}deg)`, transformOrigin: "right top" }}>
      <div style={{ ...plate(INK), overflow: "hidden", height: header ? 281 : 330, position: "relative" }}>
        <Img src={staticFile(`img/${e.img}`)} style={{ width: "100%", height: "100%", objectFit: "cover" }} />
        <div style={{ position: "absolute", right: 10, top: 10, background: "rgba(0,0,0,0.72)", color: WHITE, fontFamily: UI, fontWeight: 700, fontSize: 22,
          padding: "3px 10px", borderRadius: 8 }}>Image: Steam store</div>
      </div>
      <div style={{ display: "flex", gap: 14, alignItems: "center", marginTop: -28, marginLeft: 22 }}>
        <div style={{ ...plate(YELLOW), padding: "4px 22px", fontFamily: DISPLAY, fontSize: 54, color: INK, transform: "rotate(2deg)" }}>{e.name}</div>
      </div>
      {e.sub && <div style={{ display: "inline-block", marginTop: 12, marginLeft: 22, background: INK, color: WHITE, fontFamily: UI, fontWeight: 800, fontSize: 40,
        padding: "4px 18px", borderRadius: 12 }}>{e.sub}</div>}
    </div>
  );
};

// ---------- 2x2 lineup of favourite games ----------
const Lineup: React.FC<{ e: Ev }> = ({ e }) => {
  const { s, i, o } = useLife(e.d);
  return (
    <div style={{ position: "absolute", right: 48, top: 118, width: 700, ...plate(), padding: 16, opacity: i * (1 - o), transform: `translate(${(1 - i) * 80}px, ${-o * 26}px)` }}>
      <div style={{ fontFamily: DISPLAY, fontSize: 50, color: INK, marginBottom: 10, marginLeft: 6 }}>{e.title}</div>
      <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: 16 }}>
        {e.items.map((it: any, k: number) => {
          const a = interpolate(s, [it.t, it.t + 0.28], [0, 1], { ...CL, easing: OUT });
          return (
            <div key={k} style={{ opacity: a, transform: `scale(${0.7 + 0.3 * a}) rotate(${(1 - a) * (k % 2 ? 8 : -8)}deg)` }}>
              <div style={{ border: `4px solid ${INK}`, borderRadius: 14, overflow: "hidden", height: 150 }}>
                <Img src={staticFile(`img/${it.img}`)} style={{ width: "100%", height: "100%", objectFit: "cover" }} />
              </div>
              <div style={{ fontFamily: DISPLAY, fontSize: 40, color: INK, textAlign: "center", marginTop: 4 }}>{it.name}</div>
            </div>
          );
        })}
      </div>
      <div style={{ fontFamily: UI, fontWeight: 700, fontSize: 20, color: "#555", marginTop: 6, textAlign: "right" }}>Images: Steam store</div>
    </div>
  );
};

// ---------- explainer list: rows appear as they are said ----------
const Steps: React.FC<{ e: Ev }> = ({ e }) => {
  const { s, i, o } = useLife(e.d);
  const live = e.items.filter((it: any) => s >= it.t).length - 1;
  return (
    <div style={{ position: "absolute", right: 48, top: 118, width: 680, ...plate(), overflow: "hidden", opacity: i * (1 - o), transform: `translate(${(1 - i) * 80}px, ${-o * 26}px)` }}>
      <div style={{ background: e.color, borderBottom: `5px solid ${INK}`, padding: "6px 24px", fontFamily: DISPLAY, fontSize: 54, color: INK }}>{e.title}</div>
      {e.items.map((it: any, k: number) => {
        const a = interpolate(s, [it.t, it.t + 0.3], [0, 1], { ...CL, easing: OUT });
        if (a <= 0) return null;
        const hot = k === live;
        return (
          <div key={k} style={{ display: "flex", alignItems: "center", gap: 16, height: 68, padding: "0 20px", background: hot ? "#FFF6BF" : WHITE,
            borderTop: k ? "3px solid #e2e2e2" : undefined, opacity: a, transform: `translateX(${(1 - a) * 60}px)` }}>
            <div style={{ width: 50, height: 50, borderRadius: 25, background: hot ? e.color : "#EFEFEF", border: `4px solid ${INK}`, display: "flex", alignItems: "center", justifyContent: "center", flexShrink: 0 }}>
              <Icon name={it.icon} size={28} />
            </div>
            <span style={{ fontFamily: UI, fontWeight: 900, fontSize: 42, color: hot ? INK : "#444", whiteSpace: "nowrap" }}>{it.text}</span>
          </div>
        );
      })}
    </div>
  );
};

// ---------- 2 food + 1 drink slots ----------
const Slots: React.FC<{ e: Ev }> = ({ e }) => {
  const { s, i, o } = useLife(e.d);
  const tiles = [{ c: "#FF9F1C", ic: "Drumstick", l: "Food", t: 0.2 }, { c: "#FF9F1C", ic: "Drumstick", l: "Food", t: 0.45 }, { c: "#3FA9F5", ic: "CupSoda", l: "Drink", t: e.dt ?? 1.5 }];
  return (
    <div style={{ position: "absolute", right: 48, top: 118, width: 640, ...plate(), padding: "14px 22px 18px", opacity: i * (1 - o), transform: `translate(${(1 - i) * 80}px, ${-o * 26}px)` }}>
      <div style={{ fontFamily: DISPLAY, fontSize: 54, color: INK, marginBottom: 12 }}>Your meal slots</div>
      <div style={{ display: "flex", gap: 24 }}>
        {tiles.map((x, k) => {
          const a = interpolate(s, [x.t, x.t + 0.3], [0, 1], { ...CL, easing: OUT });
          return (
            <div key={k} style={{ textAlign: "center", opacity: a, transform: `translateY(${(1 - a) * 40}px) scale(${0.7 + 0.3 * a})` }}>
              <div style={{ ...plate(x.c), width: 170, height: 150, display: "flex", alignItems: "center", justifyContent: "center" }}><Icon name={x.ic} size={84} /></div>
              <div style={{ fontFamily: DISPLAY, fontSize: 44, color: INK, marginTop: 8 }}>{x.l}</div>
            </div>
          );
        })}
      </div>
    </div>
  );
};

// ---------- dungeon skulls 1 / 2 / 3 ----------
const Skulls: React.FC<{ e: Ev }> = ({ e }) => {
  const { s, i, o } = useLife(e.d);
  const hl = interpolate(s, [e.hl ?? 4, (e.hl ?? 4) + 0.3], [0, 1], { ...CL, easing: OUT });
  return (
    <div style={{ position: "absolute", right: 48, top: 118, width: 640, ...plate(), padding: "14px 22px 18px", opacity: i * (1 - o), transform: `translate(${(1 - i) * 80}px, ${-o * 26}px)` }}>
      <div style={{ fontFamily: DISPLAY, fontSize: 54, color: INK, marginBottom: 12 }}>Dungeon levels</div>
      <div style={{ display: "flex", gap: 20 }}>
        {[1, 2, 3].map((n, k) => {
          const st = e.st?.[k] ?? k * 0.4;
          const a = interpolate(s, [st, st + 0.3], [0, 1], { ...CL, easing: OUT });
          const on = k === 0 ? hl : 0;
          return (
            <div key={n} style={{ flex: 1, ...plate(on > 0.5 ? YELLOW : ["#E8E8E8", "#FFC9C9", "#FF6B6B"][k]), padding: "12px 6px", textAlign: "center",
              opacity: a, transform: `translateY(${(1 - a) * 40}px) scale(${1 + on * 0.06})` }}>
              <div style={{ display: "flex", justifyContent: "center", gap: 2, height: 64, alignItems: "center" }}>
                {Array.from({ length: n }).map((_, j) => <Icon key={j} name="Skull" size={n === 3 ? 50 : 58} />)}
              </div>
              <div style={{ fontFamily: DISPLAY, fontSize: 42, color: INK }}>{n} skull{n > 1 ? "s" : ""}</div>
            </div>
          );
        })}
      </div>
      <div style={{ fontFamily: UI, fontWeight: 900, fontSize: 32, color: INK, marginTop: 14, opacity: hl, whiteSpace: "nowrap" }}>This one: 1 skull → copper crossbow</div>
    </div>
  );
};

// ---------- centre stamp ----------
const Stamp: React.FC<{ e: Ev }> = ({ e }) => {
  const { s, o } = useLife(e.d);
  const k = interpolate(s, [0, 0.16], [0, 1], { ...CL, easing: OUT });
  const shake = s < 0.3 ? Math.sin(s * 90) * (0.3 - s) * 30 : 0;
  return (
    <AbsoluteFill style={{ alignItems: "center", justifyContent: "flex-start", paddingTop: 380, width: GAME_CX * 2 }}>
      <div style={{ textAlign: "center", opacity: Math.min(1, k * 2) * (1 - o), transform: `translateX(${shake}px) scale(${1.9 - 0.9 * k + o * 0.15}) rotate(-4deg)` }}>
        <div style={{ fontFamily: DISPLAY, fontSize: 156, lineHeight: 1, color: e.color, ...stroke(16), whiteSpace: "nowrap" }}>{e.text}</div>
        {e.sub && <div style={{ display: "inline-block", marginTop: 14, background: INK, color: WHITE, fontFamily: UI, fontWeight: 900, fontSize: 46, padding: "6px 24px", borderRadius: 14 }}>{e.sub}</div>}
      </div>
    </AbsoluteFill>
  );
};

// ---------- chapter band + chip ----------
const Chapter: React.FC<{ e: Ev }> = ({ e }) => {
  const { i, o } = useLife(e.d, 0.4, 0.3);
  return (
    <div style={{ position: "absolute", left: 0, width: GAME_CX * 2, top: 520, display: "flex", justifyContent: "center" }}>
      <div style={{ display: "flex", alignItems: "center", gap: 26, background: "rgba(17,17,17,0.86)", borderRadius: 26, padding: "18px 40px 18px 22px",
        clipPath: `inset(0 ${(1 - i) * 100}% 0 ${o * 100}%)`, transform: `translateX(${(1 - i) * -60 + o * 60}px)` }}>
        <div style={{ width: 120, height: 120, borderRadius: 60, background: YELLOW, border: `6px solid ${WHITE}`, display: "flex", alignItems: "center", justifyContent: "center",
          fontFamily: DISPLAY, fontSize: 84, color: INK }}>{e.n}</div>
        <div>
          <div style={{ fontFamily: UI, fontWeight: 900, fontSize: 32, letterSpacing: 6, color: YELLOW }}>CHAPTER {e.n}</div>
          <div style={{ fontFamily: DISPLAY, fontSize: 104, lineHeight: 1.0, color: WHITE, whiteSpace: "nowrap" }}>{e.title}</div>
        </div>
      </div>
    </div>
  );
};
const Chip: React.FC<{ n: number; title: string; d: number }> = ({ n, title, d }) => {
  const { i, o } = useLife(d, 0.3, 0.2);
  return (
    <div style={{ position: "absolute", left: 40, top: 26, display: "flex", alignItems: "center", gap: 12, background: "rgba(17,17,17,0.8)", borderRadius: 30, padding: "6px 22px 6px 8px",
      opacity: i * (1 - o), transform: `translateY(${(1 - i) * -30}px)` }}>
      <div style={{ width: 46, height: 46, borderRadius: 23, background: YELLOW, fontFamily: DISPLAY, fontSize: 32, color: INK, display: "flex", alignItems: "center", justifyContent: "center" }}>{n}</div>
      <span style={{ fontFamily: UI, fontWeight: 800, fontSize: 32, color: WHITE }}>{title}</span>
    </div>
  );
};

// ---------- hook headline ----------
const Hook: React.FC<{ e: Ev }> = ({ e }) => {
  const { i, o } = useLife(e.d, 0.25, 0.18);
  const parts = (e.text as string).split(/(\*[^*]+\*)/).filter(Boolean);
  return (
    <AbsoluteFill style={{ alignItems: "center", paddingTop: 128, width: GAME_CX * 2 }}>
      <div style={{ fontFamily: DISPLAY, fontSize: 112, lineHeight: 1.05, textTransform: "uppercase", whiteSpace: "nowrap", color: WHITE, ...stroke(14),
        opacity: i * (1 - o), transform: `scale(${0.7 + 0.3 * i}) translateY(${-o * 30}px)` }}>
        {parts.map((p, k) => p.startsWith("*") ? <span key={k} style={{ color: YELLOW }}>{p.slice(1, -1)}</span> : <span key={k}>{p}</span>)}
      </div>
    </AbsoluteFill>
  );
};

// ---------- logo slam ----------
const Logo: React.FC<{ e: Ev }> = ({ e }) => {
  const { s, o } = useLife(e.d, 0.3, 0.3);
  const k = interpolate(s, [0, 0.22], [0, 1], { ...CL, easing: OUT });
  const tag = interpolate(s, [0.45, 0.75], [0, 1], { ...CL, easing: OUT });
  return (
    <AbsoluteFill style={{ alignItems: "center", paddingTop: 110, width: GAME_CX * 2 }}>
      <Img src={staticFile("img/library_logo_1280x720.png")} style={{ width: 980, opacity: k * (1 - o), transform: `scale(${1.5 - 0.5 * k + o * 0.2})` }} />
      <div style={{ marginTop: -60, ...plate(YELLOW), padding: "6px 30px", fontFamily: DISPLAY, fontSize: 58, color: INK, opacity: tag * (1 - o),
        transform: `translateY(${(1 - tag) * 30}px) rotate(-2deg)` }}>{e.tag ?? "My first 3D survival game"}</div>
    </AbsoluteFill>
  );
};

// ---------- end card ----------
const End: React.FC<{ e: Ev }> = ({ e }) => {
  const { s, i } = useLife(e.d, 0.45);
  const b = interpolate(s, [0.5, 0.85], [0, 1], { ...CL, easing: OUT });
  const pulse = 1 + Math.max(0, Math.sin((s - 1) * 5)) * 0.04 * (s > 1 ? 1 : 0);
  const mv = e.d > 8 ? interpolate(s, [4.2, 4.9], [0, 1], { ...CL, easing: OUT }) : 0;
  return (
    <AbsoluteFill style={{ opacity: i }}>
      <Img src={staticFile("img/library_hero_3840x1240.jpg")} style={{ position: "absolute", width: "100%", height: "100%", objectFit: "cover", transform: `scale(${1.08 - 0.08 * i + s * 0.01})` }} />
      <AbsoluteFill style={{ background: "rgba(0,0,0,0.45)" }} />
      <AbsoluteFill style={{ alignItems: "center", justifyContent: "center", gap: 10,
        transform: `translateY(${-310 * mv}px) scale(${1 - 0.42 * mv})` }}>
        <Img src={staticFile("img/library_logo_1280x720.png")} style={{ width: 860, marginBottom: -60, transform: `translateY(${(1 - i) * -40}px)` }} />
        <div style={{ fontFamily: DISPLAY, fontSize: 150, lineHeight: 1, color: YELLOW, ...stroke(16), opacity: b, transform: `scale(${(0.8 + 0.2 * b) * pulse})` }}>WISHLIST NOW</div>
        <div style={{ display: "flex", alignItems: "center", gap: 18, marginTop: 24, ...plate(WHITE), padding: "12px 34px", opacity: b, transform: `translateY(${(1 - b) * 40}px)` }}>
          <Icon name="Star" size={56} color={INK} />
          <span style={{ fontFamily: UI, fontWeight: 900, fontSize: 52, color: INK }}>Dwarves Never Fall · on Steam</span>
        </div>
      </AbsoluteFill>
      {e.d > 8 && (
        <AbsoluteFill style={{ opacity: mv }}>
          <div style={{ position: "absolute", left: 250, top: 500, width: 780, height: 439, border: `8px solid ${YELLOW}`, borderRadius: 24, background: "rgba(0,0,0,0.55)",
            boxShadow: `0 10px 0 ${INK}`, transform: `translateY(${(1 - mv) * 60}px)` }}>
            <div style={{ position: "absolute", top: -54, left: 20, ...plate(YELLOW), padding: "0 26px", fontFamily: DISPLAY, fontSize: 64, color: INK }}>WATCH NEXT ▶</div>
          </div>
          <div style={{ position: "absolute", left: 1250, top: 540, width: 340, height: 340, borderRadius: "50%", border: `8px solid ${WHITE}`, background: "rgba(0,0,0,0.55)",
            boxShadow: `0 10px 0 ${INK}`, transform: `scale(${0.6 + 0.4 * mv})` }} />
          <div style={{ position: "absolute", left: 1250, width: 340, top: 905, textAlign: "center", fontFamily: DISPLAY, fontSize: 60, color: WHITE, ...stroke(10) }}>SUBSCRIBE</div>
        </AbsoluteFill>
      )}
    </AbsoluteFill>
  );
};

const FACE = { x: 1629, y: 636, w: 291, h: 213 };
// ---------- "COMING UP" teaser: little clips from later in the video (keeps people watching) ----------
const Tease: React.FC<{ e: Ev }> = ({ e }) => {
  const { s, i, o } = useLife(e.d, 0.3, 0.25);
  const { fps } = useVideoConfig();
  const n = e.items.length, per = e.d / n, k = Math.min(n - 1, Math.floor(s / per)), it = e.items[k];
  const flash = interpolate(s - k * per, [0, 0.12], [1, 0], CL);
  return (
    <div style={{ position: "absolute", right: 22, bottom: 1080 - FACE.y + 16, width: 440, opacity: i * (1 - o),
      transform: `translateX(${(1 - i) * 80 + o * 40}px) rotate(${(1 - i) * 3}deg)`, transformOrigin: "right bottom" }}>
      <div style={{ display: "flex", justifyContent: "center", marginBottom: -20, position: "relative", zIndex: 2 }}>
        <div style={{ ...plate(YELLOW), padding: "0px 22px", fontFamily: DISPLAY, fontSize: 40, color: INK, transform: "rotate(-2deg)" }}>{e.title ?? "COMING UP"}</div>
      </div>
      <div style={{ ...plate(INK), overflow: "hidden", height: 248, position: "relative" }}>
        <Sequence key={k} from={Math.round(k * per * fps)} layout="none">
          <OffthreadVideo src={staticFile("base.mp4")} muted startFrom={Math.round(it.at * fps)} style={{ width: "100%", height: "100%", objectFit: "cover", transform: "scale(1.2)", transformOrigin: "0% 0%" }} />
        </Sequence>
        <div style={{ position: "absolute", inset: 0, background: WHITE, opacity: flash * 0.6 }} />
        <div style={{ position: "absolute", left: 0, right: 0, bottom: 10, display: "flex", justifyContent: "center" }}>
          <div style={{ fontFamily: DISPLAY, fontSize: 38, color: WHITE, ...stroke(10), textTransform: "uppercase",
            transform: `scale(${interpolate(s - k * per, [0, 0.25], [0.8, 1], { ...CL, easing: OUT })})` }}>{it.text}</div>
        </div>
      </div>
    </div>
  );
};

// ---------- v4: glowing box that points at a spot of the game (the owner's "never zoom, highlight instead") ----------
const Hl: React.FC<{ e: Ev }> = ({ e }) => {
  const { s, i, o } = useLife(e.d, 0.25, 0.3);
  const pulse = 0.5 + 0.5 * Math.sin(s * 7);
  const c = e.color ?? YELLOW, below = e.y < 300;
  return (
    <div style={{ position: "absolute", left: e.x, top: e.y, width: e.w, height: e.h, opacity: i * (1 - o) }}>
      <div style={{ position: "absolute", inset: -8 + (1 - i) * -30, border: `6px solid ${c}`, borderRadius: 16,
        boxShadow: `0 0 ${18 + 22 * pulse}px ${c}, inset 0 0 ${10 + 14 * pulse}px ${c}`, outline: `3px solid ${INK}`, outlineOffset: 2 }} />
      {e.label && (
        <div style={{ position: "absolute", left: "50%", ...(below ? { top: e.h + 26 } : { bottom: e.h + 26 }), transform: `translateX(-50%) translateY(${(below ? 1 : -1) * pulse * 6}px)`,
          display: "flex", flexDirection: below ? "column-reverse" : "column", alignItems: "center", whiteSpace: "nowrap" }}>
          <div style={{ ...plate(c), padding: "0px 18px 4px", fontFamily: DISPLAY, fontSize: 40, color: INK }}>{e.label}</div>
          <div style={{ width: 0, height: 0, borderLeft: "16px solid transparent", borderRight: "16px solid transparent",
            ...(below ? { borderBottom: `20px solid ${c}` } : { borderTop: `20px solid ${c}` }) }} />
        </div>
      )}
    </div>
  );
};

// ---------- v4: plain note to the viewer (e.g. "no game sound this episode") ----------
const Note: React.FC<{ e: Ev }> = ({ e }) => {
  const { i, o } = useLife(e.d);
  return (
    <div style={{ position: "absolute", left: 48, top: 118, display: "flex", gap: 14, opacity: i * (1 - o), transform: `translate(${-(1 - i) * 70}px, ${-o * 26}px)` }}>
      <div style={{ ...plate(e.color ?? "#3FA9F5"), width: 96, display: "flex", alignItems: "center", justifyContent: "center" }}><Icon name={e.icon ?? "VolumeX"} size={56} /></div>
      <div style={{ ...plate(), padding: "8px 24px 12px", maxWidth: 760 }}>
        <div style={{ fontFamily: DISPLAY, fontSize: 50, lineHeight: 1.08, color: INK }}>{e.title}</div>
        {e.sub && <div style={{ fontFamily: UI, fontWeight: 800, fontSize: 34, lineHeight: 1.2, color: "#3A3A3A" }}>{e.sub}</div>}
      </div>
    </div>
  );
};

// ---------- the real face cam, kept on top of the b-roll (v4: no zooms any more) ----------
const FaceCam: React.FC = () => (
  <div style={{ position: "absolute", left: FACE.x, top: FACE.y, width: FACE.w, height: FACE.h, overflow: "hidden" }}>
    <OffthreadVideo src={staticFile("base.mp4")} muted style={{ position: "absolute", left: -FACE.x, top: -FACE.y, width: 1920, height: 1080 }} />
  </div>
);

const PARTS: Record<string, React.FC<{ e: Ev }>> = { card: Card, count: Count, stats: Stats, pic: Pic, lineup: Lineup, steps: Steps, slots: Slots, skulls: Skulls,
  stamp: Stamp, chapter: Chapter, hook: Hook, logo: Logo, end: End, tease: Tease, hl: Hl, note: Note };

// ---------- captions ----------
const Captions: React.FC<{ caps: Ep01Props["caps"]; until: number }> = ({ caps, until }) => {
  const f = useCurrentFrame(), { fps } = useVideoConfig(), t = f / fps;
  if (t >= until) return null;
  let lo = 0, hi = caps.length - 1, idx = -1;
  while (lo <= hi) { const m = (lo + hi) >> 1; if (caps[m].t <= t) { idx = m; lo = m + 1; } else hi = m - 1; }
  const c = idx >= 0 ? caps[idx] : null;
  if (!c || t > c.e) return null;
  const a = interpolate(t - c.t, [0, 0.1], [0, 1], { ...CL, easing: OUT });
  return (
    <div style={{ position: "absolute", left: 0, width: GAME_CX * 2, bottom: 168, display: "flex", justifyContent: "center" }}>
      <div style={{ background: "rgba(0,0,0,0.55)", borderRadius: 18, padding: "2px 22px 8px", maxWidth: 1360, textAlign: "center", transform: `scale(${0.9 + 0.1 * a})` }}>
        {c.w.map((w, k) => (
          <span key={k} style={{ fontFamily: DISPLAY, fontSize: 74, lineHeight: 1.15, textTransform: "uppercase", color: k === c.k ? YELLOW : WHITE, ...stroke(10),
            display: "inline-block", margin: "0 10px", transform: k === c.k ? "scale(1.08)" : undefined }}>{w}</span>
        ))}
      </div>
    </div>
  );
};

export const Ep01: React.FC<Ep01Props> = (p) => {
  if (p.face) Object.assign(FACE, p.face);
  const f = useCurrentFrame(), { fps } = useVideoConfig(), t = f / fps;
  const brolls = p.events.filter((e) => e.type === "broll");
  const inBroll = brolls.some((e) => t >= e.t && t < e.t + e.d);
  const endT = p.events.find((e) => e.type === "end")?.t ?? p.duration;
  return (
    <AbsoluteFill style={{ background: "#000" }}>
      <AbsoluteFill>
        <Sequence durationInFrames={Math.round((p.base ?? p.duration) * fps)} layout="none"><AbsoluteFill><OffthreadVideo src={staticFile("base.mp4")} muted /></AbsoluteFill></Sequence>
        {brolls.map((e, k) => (
          <Sequence key={`b${k}`} from={Math.round(e.t * fps)} durationInFrames={Math.round(e.d * fps)} layout="none">
            <AbsoluteFill><OffthreadVideo src={staticFile("base.mp4")} muted startFrom={Math.round(e.from * fps)} /></AbsoluteFill>
          </Sequence>
        ))}
      </AbsoluteFill>
      {inBroll && t < (p.base ?? p.duration) - 0.05 && <FaceCam />}
      <Sequence durationInFrames={Math.round((p.base ?? p.duration) * fps)} layout="none"><Audio src={staticFile("base.wav")} /></Sequence>
      {p.bed && <Sequence durationInFrames={Math.round((endT + 2) * fps)} layout="none"><Audio src={staticFile("music/bed.wav")} /></Sequence>}
      {p.base && (
        <Sequence from={Math.round((endT + 1.5) * fps)} layout="none">
          <Audio src={staticFile("music/end.wav")} volume={(fr) => interpolate(fr, [0, 60, Math.round((p.duration - endT - 3.5) * fps), Math.round((p.duration - endT - 1.5) * fps)], [0, 0.32, 0.32, 0], CL)} />
        </Sequence>
      )}
      <Captions caps={p.caps} until={endT} />
      {p.chapters.map((c, k) => {
        const from = c.t + 2.6, to = Math.min(p.chapters[k + 1]?.t ?? endT, endT);
        return to - from > 0.5 ? (
          <Sequence key={`chip${k}`} from={Math.round(from * fps)} durationInFrames={Math.round((to - from) * fps)} layout="none"><Chip n={c.n} title={c.title} d={to - from} /></Sequence>
        ) : null;
      })}
      {p.events.map((e, k) => {
        const C = PARTS[e.type];
        return C ? <Sequence key={k} from={Math.round(e.t * fps)} durationInFrames={Math.max(1, Math.round(e.d * fps))} layout="none"><C e={e} /></Sequence> : null;
      })}
      {p.sfx.map((s, k) => (
        <Sequence key={`s${k}`} from={Math.round(s.t * fps)} durationInFrames={Math.round(1.5 * fps)} layout="none">
          <Audio src={staticFile(`sfx/${s.s}.wav`)} volume={s.v} />
        </Sequence>
      ))}
    </AbsoluteFill>
  );
};
