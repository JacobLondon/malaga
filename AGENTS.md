# AGENTS.md

Guide for AI agents working on **Malaga**, a C99 + Raylib Galaga-like vertical space shooter with Lua-generated level definitions.

## Repository Layout

Focus changes on `rlu/`, `game/`, and `data/`.

| Directory | Role | Notes |
| --- | --- | --- |
| `rlu/` | **Focus.** Reusable Raylib utility/engine library (`librlu.a`). | Module stack, scenes/atmospheres, animations, input, UI, asset managers, utilities. |
| `game/` | **Focus.** Malaga game code (`libmg.a` + `game/malaga`). | Game screens/modules, gameplay, bullets, drops, map parser, highscores, atmospheres. |
| `data/` | **Focus.** Levels (`data/maps/`) and skins (`data/skins/`). | `.lua` level scripts compile into `.mg` map files. `data/skins/` is gitignored. |
| `collections/` | Legacy generic C data structures library (`def` code generator). | Generates typed headers (e.g., `rlu/atmosphere.gen.h` from `rlu/atmosphere.json`). Treat as a stable dependency unless updating generated container specs. |
| `lua/` | Vendored upstream Lua codebase + platform Makefiles. | Builds `liblua.a` and the `lua` CLI used to compile `data/maps/*.lua` into `.mg`. Do not edit upstream Lua sources unless fixing build issues. |
| `rlua/` | **Unused.** Experimental Lua C bindings. | Not used by the game; ignore unless explicitly asked. |
| `malaga/` | Staged runtime directory (gitignored). | Populated by `make` with the `malaga` binary, `maps/`, `skins/`, and runtime `rlu.conf`. |

## Build & Run

Shared compiler flags and platform configuration live in `include.mk`:
- Standard: `-std=c99`
- Warnings: `-Wall -Wextra -Wshadow -Wno-missing-braces` (plus `-Wno-format-truncation` on Linux/Windows)
- Platforms: macOS (`clang`, Homebrew Raylib at `/opt/homebrew/lib/`), Linux (`gcc`), Windows (`tcc`). Raylib headers are bundled in `rlu/raylib.h` (v4.5).

Common commands from the repository root:
```bash
make debug        # Build all components with -ggdb -O0 and stage ./malaga/
make release      # Build all components with -O2 and stage ./malaga/
make play         # Build and launch ./malaga from inside ./malaga/
make textures     # Re-sync data/skins/* into ./malaga/skins/
make clean        # Clean rlu, rlua, game, data, and mytextures marker
make clobber      # Full clean including collections and vendored lua
```

### Build Gotchas
- **Working directory matters:** The game resolves `maps/`, `skins/`, and `rlu.conf` relative to CWD, so always run `./malaga` from inside the staged `malaga/` directory (or use `make play`).
- **Adding/removing `.c` files:** Object lists are maintained manually in `RLU_O` (`rlu/Makefile`) and `CORE_O` (`game/Makefile`).
- **Adding/removing maps in `data/maps/`:** `data/Makefile` generates `data/generate.mk` only if it does not already exist. After adding or deleting a `.lua` map file, run `make -C data clean` before rebuilding so `data/generate.mk` is regenerated.
- **Generated headers:** Never hand-edit `*.gen.h` (e.g., `rlu/atmosphere.gen.h`). Edit the source JSON (`rlu/atmosphere.json`) and regenerate via `make -C rlu clean && make -C rlu`.
- **No automated test suite:** Verify changes by compiling cleanly (`make debug` / `make release`) with zero new warnings, and testing interactively (`make play`) when applicable.

## Architecture

### `rlu/` — Engine & Utility Library
Include `<rlu/rlu.h>` to pull in Raylib and all `rlu` modules.

- **Context & Module Stack (`context.h`, `context.c`):** Manages the main Raylib window/loop and a stack of active screen modules (`MODULES_MAX = 8`). Only the top module receives `update()`, while all stacked modules receive `draw()` bottom-to-top (allowing overlays like Pause and Highscore).
  - Transitions: `context_switch(name)` swaps the top module; `context_push(name)` pushes an overlay; `context_pop()` pops the top module.
  - Persistent settings: Reads/writes `rlu.conf` (`screen_width`, `screen_height`, `fps`, `use_audio`, `volume`, `assetdir`, `skindir`, `nickname`, etc.) via `param_*` helpers in `util.h`.
- **Assets & Animations:**
  - `texture_man.h`: Deduplicating texture cache (`TEXTURES_MAX = 32`). Use `texture_man_load_or_default()` so missing skin PNGs gracefully fall back to solid-color generated textures.
  - `anim.h` / `anim_man.h`: Sprite sheet frame animation wrapper (`width x height` frame grid).
  - `music_man.h`: Audio/music wrapper around Raylib audio.
- **Scenes & Atmospheres:**
  - `scene_object.h` (`so`): Sprite/animation entity with composable movement callbacks (`so_cb_loop_down`, `so_cb_rot_clockwise`, `so_cb_bob_vrt`, `so_cb_shift_hrz`, etc.).
  - `scene.h` / `scene_man.h`: Groups `so` instances into layered scenes and named scene sets (`ACTIVE_SCENES_MAX = 16`).
  - `atmosphere.h`: High-level facade owning a `texture_manager`, `scene_manager`, and dynamic scene/set registries (backed by `collections` vectors generated into `rlu/atmosphere.gen.h`).
  - `key_object.h` (`ko`) / `key_man.h`: State-machine one-off animations triggered by boolean keys (used for enemy explosions).
- **Input & UI:**
  - `input.h`: Unified keyboard + gamepad API (`rlu_input_prescan`, `rlu_input_key`, `rlu_input_axis`).
  - `ui.h`: Percentage-positioned `button` and `label` components.
  - `itemlist.h`: Scrollable list widget with optional directory scanning and filename suffix filtering (`ItemlistArgs.search`).
- **Utilities (`util.h`, `parray.h`):** `msg_assert`, `msg_warning`, `msg_default`, `svec` (fixed-capacity pointer stack), `parray` (heap pointer array with optional destructor), `tempbuf()` (format into a shared static buffer), and fast trig/math helpers.

### `game/` — Malaga Game Modules
`game/main.c` initializes `rlu` with default window options (`500x850`, 60 FPS) and registers 7 modules declared in `game/modules.h`:

| Module Name | File | Purpose |
| --- | --- | --- |
| `MG` | `mod_mg.c` | Main menu (`PLAY`, `SKINS`, `SCORES`). |
| `SELECT` | `mod_levelselect.c` | Map picker (`.mg` files in `maps/`), ship selector (`SHIP_COUNT = 6`), mode toggles (`ENDLESS`, `2x TROUBLE`, `INVINCIBLE`). |
| `GAME` | `mod_game.c` | Core shooter loop: player movement/shooting, enemy waves, collisions, HUD, explosions, win/lose triggers. |
| `PAUSE` | `mod_pause.c` | Overlay pushed on `GAME` via Enter (`RESUME` / `MENU`). |
| `HISCORE` | `mod_hiscore.c` | Win/lose overlay pushed on `GAME`; 3-letter nickname picker and `.sc` highscore saving. |
| `SKINS` | `mod_skins.c` | Lists subdirectories of `skins/` and persists `skindir` via `context_set_param`. |
| `SCORES` | `mod_scorelist.c` | Lists `.sc` files in `maps/` and displays sorted scores. |

Core gameplay subsystems:
- **Module messaging:** Pass configuration via `game_conf(struct game_message *)` before switching to `GAME`, and `hiscore_conf(struct hiscore_message *)` before pushing `HISCORE`.
- **Bullets (`bullet.h`, `bullet.c`):** Pool-based bullet wrappers (`DEFINE_WRAPPER` / `DEFINE_WRAPPER_NAME`, 256 bullets per wrapper). Each wrapper loads `<skindir>/<wrapper_name>.png` (falling back to a colored rectangle) and tests collisions against registered `HITTABLE_OBJECT` pointers.
- **Drops (`drop.h`, `drop_manager.h`):** 20% drop chance on enemy death (`DROP_LEVEL`, `DROP_BULLET`, `DROP_HEALTH`, `DROP_SPEED`). Uses `<skindir>/drop.png`.
- **Maps (`map.h`, `map.c`):** Parses `.mg` files into `enemy_definition` and `encounter` arrays plus `struct MapHeader` (`atmosphere`, `music`). Falls back to hardcoded default encounters if loading/parsing fails.
- **Atmospheres (`atmos.h`, `atmos.c`):** Registers all named animated backdrops (`Default`, `Asteroid`, `Dark`, `Sunspot`, `Flyby`, `PlanetField`, `Ruins`) using `rlu/atmosphere.h`.
- **Scoring (`score.h`, `score.c`, `scorefile.h`, `scorefile.c`):** Tracks points and combo multiplier during play; persists sorted binary `Score` records in `<mapname>.sc` alongside `<mapname>.mg`.
- **Asset constants (`data.h`):** Centralizes filenames, directories (`maps`, `skins`), and extensions (`.mg`, `.sc`).

### `data/` — Levels & Skins

#### Level Definitions (`data/maps/`)
Levels are authored in Lua (`data/maps/<level>.lua`) using the helper module `data/maps/mg.lua`, then compiled during build to `data/maps/<level>.mg` via `$(LUA) maps/<level>.lua > maps/<level>.mg`.

Minimal example:
```lua
local m = require('maps/mg')

m.header('Default') -- Atmosphere name from game/atmos.c

m.defencounter('wave1')
	m.enemy{'grunt', shoot='straight', move='down', hp=5, speed=2, meta=0, level=0} -- optional png='custom.png'
	m.encounter('grunt', 0.0, 50, 0) -- (enemy_name, spawn_time_sec, x_percent, y_percent)

m.group('wave1') -- Play order of defined encounters (rounds)

m.generate()
```

Reference values supported by `mg.lua`, `game/map.c`, `game/atmos.c`, `game/mod_game.c`, and `game/bullet.c`:
- **Atmospheres (`m.header`):** `Default`, `Asteroid`, `Dark`, `Sunspot`, `Flyby`, `PlanetField`, `Ruins`
- **Enemy `move`:** `down`, `downleft`, `downright`, `downsin`, `downcos`, `downstop`, `horzright`, `horzleft`, `horzrightstop`, `horzleftstop`, `track`, `downstoptrack`, `downstoptrack_l`, `downstoptrack_r` (`meta` sets stop duration in seconds for `*stop*` moves)
- **Enemy `shoot`** (`mg.lua` prepends `bullet_enemy_`): `none` (for debris), `straight`, `left`, `right`, `spin`, `flower`, `sin`, `sin_wide`, `cos`, `cos_wide`, `big`, `beam`
- **Floating debris (`m.debris{...}`):** Non-shooting obstacle enemies (`debris 1`, `shoot='none'`, default `asteroid9.png`) that absorb player bullets, damage the player on contact, allow enemy bullets to pass through, and do not block wave completion when combat enemies are present (`hp=0` = indestructible; `hp>0` = heavy destructible sponge).
- **Encounter limits:** At most `ENCOUNTER_ENEMIES_MAX` (32) enemies per `m.defencounter` block.
- **Coordinates:** `x` and `y` in `m.encounter` are percentages (`0`–`100`). Note that `enemy_new()` in `game/mod_game.c` currently scales both `x` and `y` by `screen_width`.
- **Custom enemy sprites:** Optional `png='foo.png'` resolves to `<skindir>/foo.png` (defaults to `default_enemy.png`).

#### Skins (`data/skins/`)
Each subdirectory of `data/skins/` is a selectable skin. Assets are resolved relative to `<assetdir>/<skindir>/` (default `skins/default/`). Key sprites include `default_player0.png`–`default_player5.png`, `default_enemy.png`, `drop.png`, `explosion.png` (4×4 sprite sheet), `bullet_<enemy|player>_<type>.png`, and background/prop PNGs referenced in `game/atmos.c`. Missing assets automatically fall back to generated colored rectangles.

## Code Conventions & Important Invariants

- **Struct layout compatibility:** `player_data` and `enemy_data` in `game/mod_game.h` begin with the exact fields of `HITTABLE_OBJECT` (`x`, `y`, `width`, `height`, `hp`) and are passed as `void *` to `bullet_track_hittable_*`. Preserve that leading field layout.
- **Extension length invariant:** `DATA_MAPS_EXT` (`.mg`) and `DATA_SCORE_EXT` (`.sc`) in `game/data.h` **must** remain the same length because `game/mod_game.c` overwrites the map extension in-place to form the score filename.
- **Static buffers:** `tempbuf()` (`rlu/util.c`) and `context_get_skindir()` (`rlu/context.c`) return pointers to static buffers. Copy (`strdup`/`snprintf`) if the string must outlive the next call.
- **Lifecycle assertions:** Subsystems (`context`, `map`, `drop_manager`) assert strict `init` -> `cleanup` pairing. Always clean up resources in module `*_cleanup()` callbacks.
- **Hard capacity caps:** Keep fixed-size array limits in mind (`TEXTURES_MAX = 32`, `ACTIVE_SCENES_MAX = 16`, `ENEMIES_MAX = 32`, `ENCOUNTER_ENEMIES_MAX = 32`, `DROPS_MAX = 32`, `MODULES_MAX = 8`).
- **Adding a new bullet type:** Update `game/bullet.h`, add its wrapper and lookup entries in `game/bullet.c`, and (if player-usable) update `enum bullet_player_enum` and keybinds in `game/mod_game.c`.
- **Adding a new enemy move or atmosphere:** Register enemy moves in `move_lookup[]` (`game/mod_game.c`); register atmosphere scenes and sets in `atmos_init()` (`game/atmos.c`) and document them in `data/maps/mg.lua`.
