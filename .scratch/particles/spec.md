# Spec: Particle Background (GIF presets, slash-command switching)

## Decisions (confirmed with user)

1. **Mechanism**: Windows Terminal `backgroundImage` pointing to preset GIFs
   (`stretchMode: none`, `opacity: 0.5`). The live in-terminal canvas prototype
   (top-3-row runspace animation) was **rejected** by the user — "还是之前那个版本吧".
2. **Default**: disordered drift (`calm`), applied on session start.
3. **Switching**: slash commands `/calm` `/wind` `/vortex` `/gravity` `/rain`
   `/burst` switch the preset **for new tabs** (WT hot-reload limit). Parameters
   are hard-coded per preset:
   - calm: turbulence 22, drag 0.45
   - wind: wind 35, turbulence 40, drag 0.7
   - vortex: vortex 2, vortex_strength 2500, turbulence 10, drag 0.8
   - gravity: gravity 30, turbulence 6, drag 0.6
   - rain: gravity 130, turbulence 4, drag 0.05, count 150, opacity 0.35
   - burst: vortex 3, vortex_strength 3200, turbulence 14, drag 0.9
4. **Themes**: each preset has day/night color boards; the active GIF follows
   the current theme (`TERM_THEME`). Switching theme re-mounts the current
   preset via a theme-switch hook in `Set-DsuTheme`.
5. **Assets**: 12 GIFs under `assets/particles/<theme>-<preset>.gif`, generated
   by `tools/make-particles.py` (physics: gravity/wind/turbulence/drag/vortex,
   seamless loop via trajectory seaming).
6. **State**: `~/.ps-particles.json` remembers the preset (`{"preset":"calm"}`).
7. **Language**: confirmation line in English-style ("Particles -> vortex").

> Superseded (2026-12-18): the day theme was removed (night only), the night GIF
> preset list is unchanged, and the background now uses `uniformToFill` so the
> GIF fills the terminal. See `.scratch/deepcode/spec.md`.

