# Changelog — bashcat

---

## v3.1.0 — 29 April 2026

### Changed
- Title pill chrome and subtitle gradient now share the same runtime `SEED`/`ANGLE`/`FREQ` as the banner art, so the pill chrome is always tonally consistent with the banner on every run
- `_bc_str` subtitle spread tightened to `2.0` for a more compact gradient across the short subtitle text
- `_mk_pill` now samples chrome colour via `_bc_rgb_seq 0 fg` (position 0 of the live gradient arc) rather than a fixed seed, ensuring the pill cap matches the leftmost hue of the banner

### Fixed
- Pill chrome was previously using a fixed freq/seed combination decoupled from the banner gradient, causing visual inconsistency between the banner colour and pill colour on each run

---

## v3.0.0 — 29 April 2026

### Added
- `-G <angle>` flag — gradient angle in degrees (0–359), randomised on every run by default; replaces the previous fixed `ANGLE=45` default
- `ANSI_PREVIEW` mode (`-A`) — renders the coloured output then immediately dumps the raw escape sequence representation beneath it, for debugging colour in scripts
- `-r` / `PRINT_HEADER` flag — prints `==> filename <==` header before each file, matching lolcat's `-r` behaviour
- `--env` emitter — outputs a self-contained block of `eval`-able shell definitions including `RESET`, `BASHCAT_FG`, `BASHCAT_BG`, full pill components (`_PL`, `_PR`, `_SPL`, `_SPR`, `_GPL`, `_GPR`), and helper functions `rainbow()`, `bashcat_var()`, `rcat()`, `BASHCAT_FG_TEXT()`, `BASHCAT_BG_TEXT()`
- Grey pill system (`_GPL`/`_GPR`) for usage section labels (EXAMPLE, OPTIONS, SHELL INTEGRATION) — fixed `48;5;239` BG with `_bc_rgb_seq`-sampled label colours staggered at different gradient offsets
- Dark-colour lift in `_bc_rgb_seq` — luminance check raises any sampled colour with luminance below 100 to ensure pill labels are always legible

### Changed
- `SPREAD` default changed to `3.0` (was per-character speed multiplier concept; now maps directly to lolcat's `-p` spread semantic)
- `FREQ` default set to `0.1` — controls the sine wave frequency multiplier
- `ASPEED` default set to `20.0` FPS for animate mode
- Python engine rewritten: `_PY` now takes 9 positional args (`spread`, `freq`, `seed`, `angle_deg`, `animate`, `frames`, `aspeed`, `mode`, `ansi_preview`)
- Gradient model switched to 2D projection: `i = seed + row * sin(angle) + (col / spread) * cos(angle)` — true diagonal wave, not horizontal bands with per-line reset
- Help page (`-h`) fully rebuilt using the bashcat pill engine: banner rendered through the gradient engine, title pill via `_mk_pill`, section pills via `_GPL`/`_GPR`, option colours via `_bc_rgb_seq` offsets

### Removed
- Fixed `ANGLE=45` default — angle is now randomised per-run

---

## v2.8.0 — 29 April 2026

### Added
- `_mk_pill <seed>` function — constructs `_PL`/`_PR`/`_SPL`/`_SPR` pill components using bashcat's own gradient engine at a caller-specified seed, allowing the usage page to colour each section's pill chrome independently

### Changed
- SHELL INTEGRATION section pill seeded at offset 30 to match its subtitle gradient
- OPTIONS section pill seeded at offset 90
- EXAMPLE section pill seeded at offset 50
- `_bc_str` spread made configurable via optional 4th argument (default `3.0`)

### Fixed
- Pill chrome colour was decoupled from subtitle gradient — chrome seed and subtitle seed now always match per section

---

## v2.6.0 — 29 April 2026

### Added
- `_bc_rgb_seq <offset> <fg|bg>` helper — samples a single truecolour ANSI sequence from the runtime gradient at the given position offset; used to build static pill colour anchors without spawning a full engine run
- Luminance lift applied to `_bc_rgb_seq` samples — dark gradient positions are brightened to maintain legibility on dark terminal backgrounds

### Changed
- Pill system migrated from fixed `_bc_rgb` / `_bc_rgb_bg` pair (fixed `freq=0.13`) to the runtime `_bc_rgb_seq` approach using the live `FREQ`/`SEED`
- `_bc_str` updated to accept the live runtime `FREQ`/`SEED`/`ANGLE` rather than fixed `freq=0.13 angle=42`

---

## v2.4.2 — 29 April 2026

### Added
- Bashcat-native pill vars — `_PL`, `_PR`, `_SPL`, `_SPR` built from inline Python samples of the gradient engine rather than standard script-writer pill vars
- `_bc_rgb <seed>` — emits a single `\e[38;2;R;G;Bm` FG sequence for a given seed position
- `_bc_rgb_bg <seed>` — emits a single `\e[48;2;R;G;Bm` BG sequence
- `_bc_str <mode> <seed> <text>` — colourises text through the engine with fixed `spread=3.0 freq=0.13 angle=42`, returns ANSI string with trailing reset stripped for concatenation

### Changed
- Help page pill chrome now uses bashcat gradient sequences rather than the script-writer `_L1/_L2/_LBG/_R1/_R2/_R3` system
- Pill geometry: `_PL = BASHCAT_FG◢ + reset-to-BG-mode + BASHCAT_BG`, `_PR = \e[0m + BASHCAT_FG◤`, `_SPL` and `_SPR` using `48;5;239` grey mid-section

---

## v2.3.2 — 29 April 2026

### Added
- `BASHCAT_FG` and `BASHCAT_BG` exported by `--env` — shell functions that wrap `bashcat_var` with the appropriate flags for inline use
- `BASHCAT_FG_TEXT()` / `BASHCAT_BG_TEXT()` — named wrappers: FG pipes through `bashcat -f`, BG pipes through `bashcat -f -i`
- `rainbow()` — alias for `BASHCAT_FG_TEXT`; `bashcat_var()` — alias for per-character rainbow FG; `rcat()` — drop-in alias for `bashcat`
- Pill-styled help page using `_L1/_L2/_LBG/_R1/_R2/_R3` script-writer components with bashcat-coloured labels

### Changed
- `--env` block restructured: now emits `RESET`, `BASHCAT_FG`, `BASHCAT_BG`, helper functions, and inline usage comments as a self-contained sourceable block

---

## v2.2.0 — 29 April 2026

### Added
- `--env` flag — prints an `eval`-able block of shell definitions for integrating bashcat colour into scripts and prompts
- `NO_COLOR` environment variable support — passes stdin/files through unmodified when set, per the `NO_COLOR` spec
- TTY passthrough — when stdout is not a TTY and `-f` is not set, passes through unmodified; safe to use in pipelines

### Changed
- `FREQ` (`-F`) introduced as the primary wave frequency control, replacing the older `SPEED` multiplier concept
- `-p` flag repurposed to `spread` (lolcat parity), matching lolcat's `-p` semantic
- `-G` introduced for gradient angle; old fixed `ANGLE=45` retired

---

## v2.0.2 — 29 April 2026

### Added
- Full lolcat argument parity: `-F <freq>`, `-p <spread>`, `-S <seed>`, `-a` animate, `-d <frames>`, `-s <fps>`, `-f` force, `-i` invert, `-r` print header, `-h` help
- Diagonal gradient — 2D sine wave projection using `sin(angle)` / `cos(angle)` row/col factors; angle configurable, randomised by default
- Continuous gradient across lines — hue counter `i` advances across the entire output block (row × sin_a + col/spread × cos_a) rather than resetting per line
- Animate mode — terminal cursor hidden during animation (`\e[?25l`/`\e[?25h`), frames reprinted in-place using cursor-up sequences
- Invert mode — `mode=2` in Python engine uses `48;2` background with `255-r/g/b` computed foreground for readable inverted output
- ANSI sequence preservation — existing escape sequences in input are passed through intact using a compiled `ANSI_RE` regex splitter; gradient is applied only to literal text characters
- UTF-8 safety — Python engine reads via `sys.stdin.buffer.read().decode('utf-8', errors='replace')` and iterates Unicode codepoints, not raw bytes
- File argument support — multiple files accepted as positional args, each processed sequentially; missing files reported to stderr and skipped

### Changed
- Complete rewrite from the earlier horizontal-band-only implementation
- Architecture: Bash wrapper for arg parsing + inline `python3 -u -c "$_PY"` engine; no heredoc, no mawk, no external colour dependencies
- Python engine takes 9 positional args: `spread freq seed angle_deg animate frames aspeed mode ansi_preview`

### Fixed
- Gradient was resetting to the same hue at the start of each line, producing horizontal bands rather than a continuous diagonal wash

---

## v1.x — Pre-release

Initial proof-of-concept. Horizontal-only sine wave gradient applied per line with independent per-line hue reset. Basic `-F`/`-S`/`-a` support. No lolcat arg parity, no TTY detection, no `NO_COLOR` support, no file arguments.
