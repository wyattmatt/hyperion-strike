# Hyperion Strike

**A retro vertical arcade shoot 'em up for [Processing](https://processing.org/) — five ships, five stages, five bosses, and endless harder loops.**

![Processing 4](https://img.shields.io/badge/Processing-4-1a2c54?logo=processingfoundation&logoColor=white)
![Genre](https://img.shields.io/badge/genre-shmup-df2540)
![License: MIT](https://img.shields.io/badge/license-MIT-79b359)

<p align="center">
  <img src="docs/screenshots/title.png" width="30%" alt="Title and ship select screen">
  <img src="docs/screenshots/gameplay.png" width="30%" alt="Stage 1 gameplay with combo and skill ring">
  <img src="docs/screenshots/boss.png" width="30%" alt="Boss fight against the Mothership">
</p>

Dodge bullet patterns, graze close calls for energy, chain kills into a combo multiplier, and unleash a ship-specific super skill to turn a fight around. Everything is drawn from a single 16×16 pixel-art sprite set and scaled up with crisp nearest-neighbour rendering, and the sound effects are synthesized in code, so there are **no audio files and no external libraries** to install.

> **Note:** the game's working title in the code, the title screen and the window bar is still *Starfield Defender*.

---

## Highlights

- **5 playable ships**, each with its own 5-level weapon *and* its own skill.
- **5 stages** with their own enemy mix, background palette and hazards, each ending in a **three-phase boss**.
- **10 enemy types** with distinct movement and bullet patterns, plus tanky elites mid-stage.
- **Classic shmup feel:** a tiny 4 px hitbox, a slow *focus* mode that reveals it, graze bonuses and a combo multiplier up to **x8**.
- **A full set of pickups:** weapon upgrades, wingman drones, shields, spiky armor, invincibility, extra lives, and more.
- **3 difficulties** and **endless loops** after you save the galaxy.
- **Keyboard and mouse** support, with auto-pause when the window loses focus.
- **Persistent high score** saved next to the sketch.

---

## Quick start

**Requirements:** [Processing 4](https://processing.org/download) (Java mode). Nothing else.

```bash
git clone https://github.com/wyattmatt/hyperion-strike.git
```

1. Open `hyperion-strike/hyperion-strike.pde` in the Processing IDE.
2. Press **Run** (▶).

The window is 540 × 720 and runs at 60 fps.

> **Keep the sketch name as `hyperion_strike`.** Processing only accepts sketch names made of letters, digits and underscores, so a hyphenated name like `hyperion-strike.pde` will not open. The folder name and the `.pde` file name must also match.

---

## Controls

| Action | Keyboard | Mouse |
|---|---|---|
| Move | Arrow keys / `WASD` | Move the pointer — the ship follows it |
| Fire | `Space` / `Z` / `J` (hold) | Left click (hold) |
| Focus (slow + show hitbox) | `Shift` / `C` (hold) | — |
| Skill (when the ring is full) | `X` / `K` | Right click |
| Pause | `P` / `Esc` | Middle click |
| Resume | `P` / `Esc` | Any click |
| Quit to title (while paused) | `Q` | — |
| Mute sound | `M` | — |

**Title screen:** `←` / `→` (or `1`–`5`) pick a ship, `↑` / `↓` pick the difficulty, `Enter` starts. You can also click the ships, the difficulty row, or anywhere else to start.

Keyboard and mouse can be mixed. Moving the mouse switches to mouse steering, and pressing a movement key switches back.

---

## How to play

Survive each stage, then beat its boss. Wave after wave of enemies fly in, and enemies that **blink white carry a power-up**.

- **Hitbox:** your real hitbox is only a few pixels wide. Hold **Focus** to slow down and see it.
- **Graze:** flying close to a bullet without being hit gives bonus score and charges your skill.
- **Combo:** every kill extends a 2.5 s combo timer. The multiplier is `1 + combo / 5`, capped at **x8**. Getting hit resets it.
- **Skill energy:** the ring in the bottom-right fills from kills, grazes, damage dealt to bosses and Energy pickups. When it is full, press the skill key.
- **Weapon level:** weapon pickups raise your weapon from level 1 to 5. Losing a life drops it by one level.
- **Lives and hull:** each life has a number of hearts (hull). Run out of hearts and you lose a life, then respawn with 3.5 s of invulnerability.

### HUD

| Where | What |
|---|---|
| Top left | Score |
| Top centre | Stage number and high score |
| Top right | Coins collected and combo multiplier with its timer bar |
| Under the top bar | Boss name and health bar (phase markers at 66% and 33%) |
| Bottom left | Hull hearts, remaining lives, ship name |
| Bottom centre | Weapon level pips and active power-up icons with timers |
| Bottom right | Skill energy ring |

---

## Ships

| Ship | Weapon | Skill | Hull | Speed | Power |
|---|---|---|:---:|:---:|:---:|
| **DART** | Twin rapid blasters, up to 6 streams | **Chain Lightning** — arcs of lightning strike up to 10 foes | 3 ♥ | ★★★★★ | ★★★★ |
| **WIDE** | Fan cannon, up to a 9-shot spread | **Hyper Laser** — a 2.5 s beam that melts everything ahead and erases bullets | 4 ♥ | ★★★ | ★★★★ |
| **ROCKET** | Heavy shots, plus **homing missiles** from level 2 | **Missile Barrage** — 16 homing missiles | 4 ♥ | ★★★ | ★★★ |
| **AEGIS** | Dual plasma cannons, plus permanent **drones** at levels 3 and 5 | **Spiky Shield** — 5 s of invulnerable razor armor | 6 ♥ | ★★ | ★★★ |
| **ORBIT** | **Piercing** laser needles, up to 5 at once, with a larger coin magnet | **Gravity Nova** — a shockwave that wipes bullets and hurts everything on screen | 3 ♥ | ★★★★ | ★★★★★ |

---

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

---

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

---

## Scoring

- Kills score `base points × combo multiplier`.
- Grazing a bullet is worth 10 points, and collecting coins helps keep your combo alive.
- Boss defeat gives a bonus of `5,000 + 2,500 × stage`, plus **1,000 per remaining heart** and a **10,000 no-damage bonus** if you took no hits in the stage.
- You earn an **extra life** at 30,000 points, at 100,000, and then every 100,000.
- The high score is stored in `highscore.txt` next to the sketch. Delete the file to reset it.

---

## Difficulty and loops

| | Easy | Normal | Hard |
|---|:---:|:---:|:---:|
| Starting lives | 5 | 3 | 2 |
| Enemy health | ×0.8 | ×1.0 | ×1.3 |
| Bullet speed | ×0.85 | ×1.0 | ×1.15 |
| Fire rate | ×0.75 | ×1.0 | ×1.3 |

Beat stage 5 and the invasion **returns stronger**: you keep going into **Loop 2**, **3** and beyond. Each loop adds enemy health, faster and denser bullets, and shorter gaps between waves. Stages also ramp up slightly within a loop.

---

## Project structure

```
hyperion-strike/
├── hyperion_strike/
│   ├── hyperion_strike.pde   # the entire game (single sketch file)
│   └── assets/               # ~290 PNG sprites (16×16 base grid, 32×32 bosses)
├── docs/
│   └── screenshots/          # images used in this README
├── .gitignore
├── LICENSE
└── README.md
```

`hyperion_strike.pde` is organised into clearly marked sections:

| Section | Contents |
|---|---|
| Globals, setup, state flow | Game states (title → intro → play → boss warning → boss → clear → game over / win), input handling, mouse and keyboard |
| Assets | Sprite loading with nearest-neighbour upscaling, white-flash and ghost variants, the dithered nebula background, the chiptune sound synthesizer |
| Player | The five ships, weapons, skills, damage and respawn, plus the collision pass |
| Enemies | Enemy types, enemy bullets, the stage script generator, asteroids, pickups |
| Bosses | The five boss fights and the lightning hazards |
| Effects, HUD, screens | Particles, parallax stars, HUD, overlays, title screen |

### Tweaking the game

Balance lives in a few tables near the top of each section:

| What | Where |
|---|---|
| Ship speed, hull, fire rate, names and descriptions | `SHIP_SPD`, `SHIP_HP`, `SHIP_DELAY`, `SHIP_*` |
| Difficulty multipliers and lives | `D_HP`, `D_BSPD`, `D_FIRE`, `D_LIVES` |
| Enemy health, points and size | `EN_HP`, `EN_PTS`, `EN_R` |
| Boss health | `BOSS_HP` |
| Window size and sprite scale | `W`, `H`, `K` |

---

## How it works

- **Pixel-perfect rendering.** Sprites are upscaled once at load time with a nearest-neighbour filter, so drawing a frame is just fast, unscaled blits. White "hit flash" and "ghost" variants are pre-baked the same way.
- **Procedural background.** Each stage's nebula is generated from looping noise, quantized to a few colour bands and ordered-dithered for a retro look, then scrolled seamlessly.
- **Synthesized audio.** Short square, pulse, triangle and noise waveforms are generated at start-up and played through `javax.sound.sampled`. If the machine has no usable audio device the game simply runs silently.
- **Scripted stages.** Each stage's waves are generated up front from formation patterns such as rows, columns, V shapes, side sweeps, hover groups, chasers and loops, then sorted by time and spawned on schedule.
- **Frame-based timing.** All timers are counted in frames at 60 fps, and impactful moments use brief hit-stop and screen shake for weight.

---

## Troubleshooting

| Problem | Fix |
|---|---|
| Processing says the name is "not a valid name for sketch code" | Sketch names can't contain hyphens. Use `hyperion_strike`, and make sure the folder and `.pde` names match. |
| Magenta/black checkered squares instead of sprites | The sprites weren't found. Keep the `assets` folder next to the `.pde` file (a `data` folder works too). The console prints `Missing sprite: <file>` for each one. |
| No sound | Check the console for `Sound disabled`. It means Java couldn't open an audio device. Press `M` to toggle sound. |
| Game pauses by itself | It auto-pauses when the window loses focus. Click the window and press `P` or click to resume. |
| Controls stick after Alt-Tab | Press and release the key again. Focus loss releases all keys. |

---

## License

The source code is released under the [MIT License](https://github.com/wyattmatt/hyperion-strike/blob/main/LICENSE).

The sprite artwork in `assets/` is not part of that code and keeps whatever license its original author specified.
