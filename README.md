# Hyperion Strike

**A retro vertical arcade shoot 'em up — five ships, five stages, five bosses, and endless harder loops. Play it in your browser or run it in [Processing](https://processing.org/).**

[![Play online](https://img.shields.io/badge/%E2%96%B6%20PLAY%20ONLINE-wyattmatt.github.io%2Fhyperion--strike-ffcd4c?style=for-the-badge&labelColor=1a2c54)](https://wyattmatt.github.io/hyperion-strike/)

![p5.js](https://img.shields.io/badge/p5.js-1.9-ed225d)
![Processing 4](https://img.shields.io/badge/Processing-4-1a2c54?logo=processingfoundation&logoColor=white)
![Genre](https://img.shields.io/badge/genre-shmup-df2540)
![License: MIT](https://img.shields.io/badge/license-MIT-79b359)

<p align="center">
  <img src="docs/screenshots/title.png" width="23%" alt="Title screen">
  <img src="docs/screenshots/select.png" width="23%" alt="Ship select coverflow">
  <img src="docs/screenshots/gameplay.png" width="23%" alt="Stage 1 gameplay with combo and skill bar">
  <img src="docs/screenshots/boss.png" width="23%" alt="Boss fight against the Mothership">
</p>

Dodge bullet patterns, graze close calls for energy, chain kills into a combo multiplier, and unleash a ship-specific super skill to turn a fight around. Everything is drawn from a single 16×16 pixel-art sprite set and scaled up with crisp nearest-neighbour rendering, and the sound effects are synthesized in code, so there are **no audio files and nothing to install** to play the web version.

## Highlights

- **Play anywhere:** in any modern browser (keyboard, mouse **or touch**), or as a Processing sketch. Both versions share the same sprites and the same gameplay.
- **5 playable ships**, each with its own 5-level weapon *and* its own skill.
- **5 stages** with their own enemy mix, background palette and hazards, each ending in a **three-phase boss**.
- **10 enemy types** with distinct movement and bullet patterns, plus tanky elites mid-stage.
- **Classic shmup feel:** a tiny 4 px hitbox, a slow *focus* mode that reveals it, graze bonuses and a combo multiplier up to **x8**.
- **A full set of pickups:** weapon upgrades, wingman drones, shields, spiky armor, invincibility, extra lives, and more.
- **3 difficulties** and **endless loops** after you save the galaxy.
- **Auto-pause** when the window or tab loses focus.
- **Persistent high score**, saved in your browser (web) or next to the sketch (Processing).
- **Options menu** (from the title or pause menu): **custom key bindings** (a primary and a secondary key for every action), sound with a volume slider, screen shake, flash effects, particles, hitbox display, which side the touch skill button sits on, and **English / Bahasa Indonesia**. Saved between sessions.
- **Boss rewards stay on screen** after a boss falls: fly through them yourself, or click, or press `F` / `Space` / `Enter`: the first press shows the whole result panel, the next one sends every drop flying into your ship and continues.

## Play

### In your browser

**▶ <https://wyattmatt.github.io/hyperion-strike/>**

Works on desktop and on phones and tablets. Tap or click START on the title screen (or press `Enter`). Browsers keep the game silent until your first key press or tap, so the sound starts then.

### Run the web version locally

The web version is plain static files, so any local web server works:

```bash
git clone https://github.com/wyattmatt/hyperion-strike.git
cd hyperion-strike
python3 -m http.server 8000      # or: npx serve
```

Then open <http://localhost:8000>.

> Opening `index.html` straight from disk also works, but browsers block some pixel effects on `file://` pages, so the white hit-flash on sprites is skipped. Use a local server for the full look.

### Run it in Processing

**Requirements:** [Processing 4](https://processing.org/download) (Java mode). No libraries needed.

1. Open `hyperion_strike/hyperion_strike.pde` in the Processing IDE.
2. Press **Run** (▶).

The window is 540 × 720 and runs at 60 fps. The sketch loads its sprites from the shared top-level `assets/` folder.

> **Keep the sketch name as `hyperion_strike`.** Processing only accepts sketch names made of letters, digits and underscores, so a hyphenated name like `hyperion-strike.pde` will not open. The folder name and the `.pde` file name must also match.

## Controls

| Action | Keyboard | Mouse | Touch |
|---|---|---|---|
| Move | Arrow keys / `WASD` | Move the pointer — the ship follows it | Drag — the ship floats just above your finger |
| Fire | `Space` / `Z` (hold) | Left click (hold) | Automatic while a finger is down |
| Precision move (slow + show hitbox) | `Shift` / `C` (hold) | — | — |
| Skill (when the energy bar is full) | `E` / `K` | Right click | Tap the SKILL button (bottom-left by default, switchable in Options on touch screens) |
| Pause | `P` / `Esc` | Middle click, or the pause icon (bottom-right) | Tap the pause icon (bottom-right) |
| Menus (title, ship select, pause, options) | `W` `S` / arrows to move, `A` `D` / arrows to change, `Enter` / `Space` / `F` to confirm, `Esc` to go back | Hover and click | Tap |
| Skip the result panel, then collect and continue (after a boss) | `F` / `Space` / `Enter` | Left click | Tap anywhere |
| Mute sound | `M` | — | — (use Options) |
| Fullscreen *(web only, during play)* | `F` | — | — |

These are the defaults. On desktop, **Options → Controls** lets you give every action its own primary and secondary key (`Del` clears a slot, `Esc` cancels, and a key that is already taken is swapped over). Menus always use `W` `A` `S` `D` / arrows plus `Enter` / `Space` / `F`.

**Title screen:** START and OPTIONS (the Processing version also has EXIT). START opens the **ship select** screen: a coverflow of ship cards, each with its gun, skill and stats. `A` / `D` rotate the ships, `W` / `S` move between ship, DIFFICULTY and START, `F` / `Space` / `Enter` confirm and `Esc` goes back. You can also click or tap a card, the difficulty row and the buttons.

Keyboard and mouse can be mixed. Moving the mouse switches to mouse steering, and pressing a movement key switches back.

## How to play

Survive each stage, then beat its boss. Wave after wave of enemies fly in, and enemies that **blink white carry a power-up**.

- **Hitbox:** your real hitbox is only a few pixels wide. Hold **Shift** (precision move) to slow down and see it.
- **Graze:** a bullet that passes through the thin ring around your core hitbox (twice its radius, drawn while Shift is held) without touching the core scores 25 points, charges your skill and pops a gold "+GRAZE". Each bullet grazes once.
- **Combo:** every kill extends a 2.5 s combo timer. The multiplier is `1 + combo / 5`, capped at **x8**. Getting hit resets it.
- **Skill energy:** the energy bar at the top left fills from kills, grazes, damage dealt to bosses and Energy pickups. When it is full, use your skill.
- **Weapon level:** weapon pickups raise your weapon from level 1 to 5. Losing a life drops it by one level.
- **Lives and hull:** each life has a number of hearts (hull). Run out of hearts and you lose a life, then respawn with 3.5 s of invulnerability.

### HUD

| Where | What |
|---|---|
| Top left | `SHIP ×lives`, hull hearts, skill energy bar (with the skill key cap on desktop), **gun** level |
| Top right | Stage, score, high score, coins and combo with its timer bar |
| Under the top | Boss name and health bar (phase markers at 66% and 33%) |
| Bottom centre | Active power-up icons with timers |
| Bottom right | Pause button |
| Bottom left *(touch only)* | Skill button — it fills as your energy builds |

The HUD is plain text and thin bars drawn over the game, with no panels. On tall phone screens the web version makes the playfield taller (up to 540 × 880) so it uses more of the screen.

## Ships

| Ship | Weapon | Skill | Hull | Speed | Power |
|---|---|---|:---:|:---:|:---:|
| **DART** | Twin rapid blasters, up to 6 streams | **Chain Lightning** — arcs of lightning strike up to 10 foes | 3 ♥ | ★★★★★ | ★★★★ |
| **WIDE** | Fan cannon, up to a 9-shot spread | **Hyper Laser** — a 2.5 s beam that melts everything ahead and erases bullets | 4 ♥ | ★★★ | ★★★★ |
| **ROCKET** | Heavy shots, plus **homing missiles** from level 2 | **Missile Barrage** — 16 homing missiles | 4 ♥ | ★★★ | ★★★ |
| **AEGIS** | Dual plasma cannons, plus permanent **drones** at levels 3 and 5 | **Spiky Shield** — 5 s of invulnerable razor armor | 6 ♥ | ★★ | ★★★ |
| **ORBIT** | **Piercing** laser needles, up to 5 at once, with a larger coin magnet | **Gravity Nova** — a shockwave that wipes bullets and hurts everything on screen | 3 ♥ | ★★★★ | ★★★★★ |

## Stages and bosses

| # | Stage | Enemies | Boss |
|---|---|---|---|
| 1 | Asteroid Belt | Ants, Gliders, a late asteroid storm | **Armored Glider** — boomerang axes, bullet fans, and a telegraphed dash attack in the last phase |
| 2 | Orbital Blockade | UFOs, Satellites, Stealth ships, Gliders | **Mothership** — punches a chained glove at you, plus rotating rings and spirals |
| 3 | Hive Nebula | Wasps, Suckers, Ants | **Queen Wasp** — fast stingers, summons wasps, dive attacks |
| 4 | Abyssal Rift | Squids, Octopuses, Suckers | **Cosmic Kraken** — big bubbles that burst into rings, ink jets, spirals |
| 5 | Celestial Core | A mix of everything | **Star Goddess** — orbiting halos that block your shots *and* hurt on contact, spirals, rings and lightning columns that flash a warning before striking |

Each boss has **three phases**. At 66% and 33% health it raises a brief shield and wipes the screen of bullets before switching to a harder pattern. Stages 2–5 also send in a tanky **Cruiser** elite twice per stage.

### Enemy types

| Enemy | Behaviour |
|---|---|
| Ant | Swarms in sine-wave rows, columns and V formations |
| Glider | Fast dives and side sweeps with aimed shots |
| Satellite | Hovers and fires 3-way fans |
| Stealth | Periodically turns into an **invulnerable ghost**; drifts toward you |
| Cruiser | Elite: tanky, fires aimed bursts and rings |
| UFO | Hovers and spits rotating rings of bullets |
| Wasp | Loops, sweeps and zig-zags, firing paired diamonds |
| Sucker | Homes in on you and **pops into bullets** when killed |
| Squid | Loops and fires diverging pairs |
| Octopus | Hovers and sprays three-armed spirals |

Asteroids drift through every stage. They block shots, hurt on contact, and split into smaller rocks when destroyed.

## Power-ups

Blinking enemies always drop one. Ordinary kills sometimes drop coins.

| Pickup | Effect |
|---|---|
| Weapon | +1 weapon level (max 5; extra copies give 2,000 points and some energy) |
| Heart | +1 hull heart (1,000 points if already full) |
| Shield | Absorbs 2 hits (stacks up to 3) |
| Spiky Armor | 11 s of armor that destroys bullets and damages whatever it touches |
| Wingmen | 30 s of two drones that fire alongside you |
| Energy | +50 skill energy |
| Rapid Fire | 15 s of much faster shooting |
| Invincible | 7 s of invincibility |
| 1UP | An extra life |
| Coins | 50 / 100 / 250 points (bronze / silver / gold) |
| Ore, Jewels | 300 / 1,000 points (jewels drop from bosses) |

## Scoring

- Kills score `base points × combo multiplier`.
- A graze is worth 25 points, and collecting coins helps keep your combo alive.
- Boss defeat gives a bonus of `5,000 + 2,500 × stage`, plus **1,000 per remaining heart** and a **10,000 no-damage bonus** if you took no hits in the stage.
- You earn an **extra life** at 30,000 points, at 100,000, and then every 100,000.
- Options are stored the same way (`settings.txt` next to the sketch for Processing).
- The high score is stored in your browser's local storage (web version) or in `highscore.txt` next to the sketch (Processing version). Clear your site data or delete the file to reset it.

## Difficulty and loops

| | Easy | Normal | Hard |
|---|:---:|:---:|:---:|
| Starting lives | 5 | 3 | 2 |
| Enemy health | ×0.8 | ×1.0 | ×1.3 |
| Bullet speed | ×0.85 | ×1.0 | ×1.15 |
| Fire rate | ×0.75 | ×1.0 | ×1.3 |

Beat stage 5 and the invasion **returns stronger**: you keep going into **Loop 2**, **3** and beyond. Each loop adds enemy health, faster and denser bullets, and shorter gaps between waves. Stages also ramp up slightly within a loop.

## Project structure

```
hyperion-strike/
├── index.html                  # web version entry point
├── js/
│   ├── game.js                 # the game, ported to p5.js, plus the browser layer
│   └── p5.min.js               # p5.js 1.9.4, bundled so the site works offline
├── assets/                     # ~290 PNG sprites shared by both versions
├── hyperion_strike/
│   └── hyperion_strike.pde     # the Processing version (single sketch file)
├── docs/
│   └── screenshots/            # images used in this README
├── .nojekyll
├── .gitignore
├── LICENSE.txt
└── README.md
```

### The Processing sketch

`hyperion_strike.pde` is organised into clearly marked sections:

| Section | Contents |
|---|---|
| Globals, setup, state flow | Game states (title → intro → play → boss warning → boss → clear → game over / win), input handling, mouse and keyboard |
| Assets | Sprite loading with nearest-neighbour upscaling, white-flash and ghost variants, the dithered nebula background, the chiptune sound synthesizer |
| Player | The five ships, weapons, skills, damage and respawn, plus the collision pass |
| Enemies | Enemy types, enemy bullets, the stage script generator, asteroids, pickups |
| Bosses | The five boss fights and the lightning hazards |
| Effects, HUD, screens | Particles, parallax stars, HUD, overlays, title screen |

### The web version

`js/game.js` is a direct port of the Processing sketch: same classes, same functions, same balance tables. It is laid out in three parts:

1. **Asset manifest** — the list of sprites to load.
2. **Game logic** — the Processing code translated to JavaScript (sections as above).
3. **Browser layer** (bottom of the file) — everything that differs on the web:

| Concern | Web implementation |
|---|---|
| Sprites | Loaded as images, upscaled with canvas `drawImage` (smoothing off) into cached canvases |
| Sound | Web Audio API; the same waveforms are synthesized into buffers on the first key press, click or tap |
| Input | `keydown`/`keyup` through p5, plus Pointer Events for mouse, pen and multi-touch |
| High score | `localStorage` |
| Sizing | The 540×720 canvas is scaled to fit the window with crisp pixels; `F` toggles fullscreen |
| Focus | Auto-pauses on window blur or when the tab is hidden |

### Tweaking the game

Balance lives in a few tables near the top of each section, with the same names in both versions:

| What | Where |
|---|---|
| Ship speed, hull, fire rate, names and descriptions | `SHIP_SPD`, `SHIP_HP`, `SHIP_DELAY`, `SHIP_*` |
| Difficulty multipliers and lives | `D_HP`, `D_BSPD`, `D_FIRE`, `D_LIVES` |
| Enemy health, points and size | `EN_HP`, `EN_PTS`, `EN_R` |
| Boss health | `BOSS_HP` |
| Window size and sprite scale | `W`, `H`, `K` |

If you change gameplay, make the same change in both `hyperion_strike.pde` and `js/game.js` to keep the versions in step.

## How it works

- **Pixel-perfect rendering.** Sprites are upscaled once at load time with a nearest-neighbour filter, so drawing a frame is just fast, unscaled blits. White "hit flash" and "ghost" variants are pre-baked the same way.
- **Procedural background.** Each stage's nebula is generated from looping noise, quantized to a few colour bands and ordered-dithered for a retro look, then scrolled seamlessly.
- **Synthesized audio.** Short square, pulse, triangle and noise waveforms are generated at start-up. Processing plays them through `javax.sound.sampled` and the browser through Web Audio. If no audio device is available the game simply runs silently.
- **Scripted stages.** Each stage's waves are generated up front from formation patterns such as rows, columns, V shapes, side sweeps, hover groups, chasers and loops, then sorted by time and spawned on schedule.
- **Frame-based timing.** All timers are counted in frames at 60 fps, and impactful moments use brief hit-stop and screen shake for weight.

## Troubleshooting

| Problem | Fix |
|---|---|
| Web page is stuck on "LOADING" or blank | Open the browser's developer console. Make sure the `js/` and `assets/` folders are deployed next to `index.html`, then hard-refresh (`Ctrl+Shift+R`). |
| No sound in the browser | Browsers stay silent until the first key press or tap, so press any key. Also check that `M` hasn't muted the game and the tab isn't muted. |
| No white hit-flash when opening `index.html` from disk | Browser security on `file://` pages. Use a local web server (see above); the game itself plays fine. |
| Game pauses by itself | It auto-pauses when the window or tab loses focus. Click or press `P` to resume. |
| Controls stick after Alt-Tab | Press and release the key again. Focus loss releases all keys. |
| Processing says the name is "not a valid name for sketch code" | Sketch names can't contain hyphens. Use `hyperion_strike`, and make sure the folder and `.pde` names match. |
| Magenta/black checkered squares instead of sprites | The sprites weren't found. Keep the top-level `assets` folder in place (the Processing sketch also accepts an `assets` or `data` folder next to the `.pde`). The console prints `Missing sprite: <file>` for each one. |
| No sound in Processing | Check the console for `Sound disabled`. It means Java couldn't open an audio device. |

## License

The source code is released under the [MIT License](LICENSE.txt).

The sprite artwork in `assets/` is not part of that code and keeps whatever license its original author specified.

The web version bundles [p5.js](https://p5js.org/) (`js/p5.min.js`), which is licensed under the [GNU LGPL v2.1](https://github.com/processing/p5.js/blob/main/license.txt) and is used here unmodified.
