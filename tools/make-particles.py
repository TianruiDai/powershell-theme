# Particle background GIF generator for the DSU terminal theme.
# Preset parameters are the single source of truth for the slash commands
# (/calm /wind /vortex /gravity /rain /burst).
#
# Physics per particle (semi-implicit Euler, dt = 1/fps):
#   force = gravity + wind + turbulence(noise) + vortex fields
#   vel  += (force - drag * vel) * dt
#   pos  += vel * dt ; pos wraps around the canvas
#
# Seamless loop: the last SEAM frames are smoothly blended back to the frame-0
# position, so the loop closes without a visible jump.
#
# Usage:
#   python make-particles.py --theme night --preset vortex
#   python make-particles.py --theme day --preset calm   # disordered drift

import argparse
import math
import os
import random

from PIL import Image, ImageDraw

W, H = 1200, 750
FPS = 12
FRAMES = 108          # 9 seconds
SEAM = 12             # frames blended back to the start

PRESETS = {
    "calm":    {"turbulence": 22, "drag": 0.45},
    "wind":    {"wind": 35, "turbulence": 40, "drag": 0.7},
    "vortex":  {"vortex": 2, "vortex_strength": 2500, "turbulence": 10, "drag": 0.8},
    "gravity": {"gravity": 30, "turbulence": 6, "drag": 0.6},
    "rain":    {"gravity": 130, "turbulence": 4, "drag": 0.05, "count": 150, "opacity": 0.35},
    "burst":   {"vortex": 3, "vortex_strength": 3200, "turbulence": 14, "drag": 0.9},
}

THEMES = {
    "day": {
        "bg": (229, 227, 223),
        "palette": [((255, 117, 0), 0.70), ((10, 10, 10), 0.12),
                    ((255, 59, 48), 0.09), ((41, 113, 184), 0.09)],
    },
    "night": {
        "bg": (11, 11, 12),
        "palette": [((255, 117, 0), 0.70), ((242, 241, 238), 0.12),
                    ((255, 59, 48), 0.09), ((41, 113, 184), 0.09)],
    },
}


def parse_args():
    p = argparse.ArgumentParser(description="Physics-driven DSU particle background")
    p.add_argument("--theme", choices=["day", "night"], default="night")
    p.add_argument("--preset", choices=sorted(PRESETS), default="calm")
    p.add_argument("--out", default="", help="output path; default assets/particles/particles-<theme>-<preset>.gif")
    p.add_argument("--verify", action="store_true",
                   help="render to memory and byte-compare against the existing file without overwriting")
    return p.parse_args()


def pick_color(palette):
    r = random.random()
    acc = 0.0
    for color, weight in palette:
        acc += weight
        if r <= acc:
            return color
    return palette[-1][0]


def blend(c, bg, a):
    return tuple(int(c[i] * a + bg[i] * (1 - a)) for i in range(3))


def init_particles(args):
    random.seed(20261216 + args.count + args.size)
    parts = []
    for _ in range(args.count):
        color = pick_color(THEMES[args.theme]["palette"])
        parts.append({
            "color": color,
            "base_alpha": random.uniform(args.opacity - 0.12, args.opacity + 0.12),
            "flicker": random.uniform(0.04, 0.18),
            "phase": random.uniform(0, 2 * math.pi),
            "pos": [random.uniform(0, W), random.uniform(0, H)],
            "vel": [random.uniform(-4, 4), random.uniform(-4, 4)],
        })
    return parts


def turbulence_force(t, phase):
    # cheap multi-frequency pseudo-noise
    f = (math.sin(0.9 * t + phase)
         + 0.6 * math.sin(2.3 * t + phase * 1.7)
         + 0.3 * math.sin(5.1 * t + phase * 2.9))
    return f


def simulate(args, parts):
    dt = 1.0 / FPS
    vortexes = []
    for _ in range(args.vortex):
        vortexes.append({
            "c": [random.uniform(W * 0.2, W * 0.8), random.uniform(H * 0.2, H * 0.8)],
            "sign": random.choice([-1, 1]),
        })
    traj = []
    for t in range(FRAMES):
        frame = []
        for i, p in enumerate(parts):
            x, y = p["pos"]
            fx = args.wind + args.turbulence * turbulence_force(t, p["phase"])
            fy = args.gravity + args.turbulence * turbulence_force(t * 0.8, p["phase"] * 1.3)
            for v in vortexes:
                dx = x - v["c"][0]
                dy = y - v["c"][1]
                r2 = dx * dx + dy * dy + 900.0
                pull = v["sign"] * args.vortex_strength / r2
                fx += pull * dx
                fy += pull * dy
            vx = p["vel"][0] + (fx - args.drag * p["vel"][0]) * dt
            vy = p["vel"][1] + (fy - args.drag * p["vel"][1]) * dt
            p["vel"] = [vx, vy]
            p["pos"] = [(x + vx * dt) % W, (y + vy * dt) % H]
            frame.append((p["pos"][0], p["pos"][1]))
        traj.append(frame)
    return traj


def seam(traj, parts):
    # blend the final SEAM frames back to frame 0 for a closed loop
    start = traj[0]
    for k in range(1, SEAM + 1):
        idx = FRAMES - k
        s = k / SEAM                      # 0 at the seam start, 1 at the last frame
        b = s * s * (3 - 2 * s)           # smoothstep
        for i, p in enumerate(parts):
            x0, y0 = start[i]
            x, y = traj[idx][i]
            traj[idx][i] = (x + (x0 - x) * b, y + (y0 - y) * b)
    return traj


def build(args):
    import types
    out_override = args.out
    base = dict(count=90, size=3, opacity=0.45, gravity=0.0, wind=0.0,
                turbulence=6.0, drag=0.9, vortex=0, vortex_strength=1200.0)
    base.update(PRESETS[args.preset])
    base["theme"] = args.theme
    base["preset"] = args.preset
    base["out"] = out_override
    args = types.SimpleNamespace(**base)

    parts = init_particles(args)
    traj = simulate(args, parts)
    traj = seam(traj, parts)
    bg = THEMES[args.theme]["bg"]
    frames = []
    for t in range(FRAMES):
        img = Image.new("RGB", (W, H), bg)
        draw = ImageDraw.Draw(img)
        for i, p in enumerate(parts):
            x, y = traj[t][i]
            a = p["base_alpha"] + p["flicker"] * math.sin(0.35 * t + p["phase"])
            a = max(0.15, min(0.8, a))
            c = blend(p["color"], bg, a)
            r = args.size / 2
            draw.ellipse([x - r, y - r, x + r, y + r], fill=c)
        frames.append(img)
    out = args.out or f"assets/particles/particles-{args.theme}-{args.preset}.gif"
    if args.verify:
        import io
        buf = io.BytesIO()
        frames[0].save(buf, save_all=True, append_images=frames[1:],
                       duration=int(1000 / FPS), loop=0, optimize=False)
        if os.path.exists(out):
            with open(out, "rb") as f:
                existing = f.read()
            if existing == buf.getvalue():
                print(f"VERIFY: {out} reproducible (byte-identical)")
            else:
                print(f"VERIFY: {out} DIFFERS from the committed asset")
                raise SystemExit(1)
        else:
            print(f"VERIFY: {out} does not exist; nothing to compare")
            raise SystemExit(1)
        return
    os.makedirs(os.path.dirname(out) or ".", exist_ok=True)
    frames[0].save(out, save_all=True, append_images=frames[1:],
                   duration=int(1000 / FPS), loop=0, optimize=False)
    print(f"{out}: {len(frames)} frames, preset={args.preset} gravity {args.gravity} wind {args.wind} "
          f"turb {args.turbulence} drag {args.drag} vortex {args.vortex}")


if __name__ == "__main__":
    build(parse_args())
