// =============================================================================
//   HYPERION STRIKE - p5.js build
//   A retro vertical arcade shoot 'em up.  Game logic is a direct port of the
//   Processing sketch in ../hyperion_strike/hyperion_strike.pde; the browser layer
//   (assets, sound, input, scaling) is at the bottom of this file.
//   Requires p5.js 1.x (js/p5.min.js) and the sprites in ./assets.
// =============================================================================
// every sprite the game can request (kept in sync with ./assets)
const ASSET_FILES = [
  "asteroid_brown_large.png",
  "asteroid_brown_medium.png",
  "asteroid_brown_small.png",
  "asteroid_grey_large.png",
  "asteroid_grey_medium.png",
  "asteroid_grey_small.png",
  "background_star_0.png",
  "background_star_1.png",
  "bonus_empty.png",
  "bonus_helper.png",
  "bonus_invincible.png",
  "bonus_laser.png",
  "bonus_life.png",
  "bonus_lightning.png",
  "bonus_shield.png",
  "bonus_spiky_shield.png",
  "boss_UFO_0.png",
  "boss_UFO_1.png",
  "boss_UFO_2.png",
  "boss_UFO_chain.png",
  "boss_UFO_glove.png",
  "boss_glider.png",
  "boss_glider_axe_0.png",
  "boss_glider_axe_1.png",
  "boss_goddess_0.png",
  "boss_goddess_1.png",
  "boss_goddess_2.png",
  "boss_goddess_halo.png",
  "boss_kraken_0.png",
  "boss_kraken_1.png",
  "boss_kraken_2.png",
  "boss_kraken_bubble_0.png",
  "boss_kraken_bubble_1.png",
  "boss_kraken_bubble_2.png",
  "boss_shield.png",
  "boss_wasp_0.png",
  "boss_wasp_1.png",
  "boss_wasp_2.png",
  "boss_wasp_stinger.png",
  "brick_blue.png",
  "brick_brown.png",
  "brick_green.png",
  "brick_purple.png",
  "brick_red.png",
  "brick_yellow.png",
  "bullet_blue.png",
  "bullet_green.png",
  "bullet_red.png",
  "bullet_white.png",
  "bullet_yellow.png",
  "circular_health_0.png",
  "circular_health_1.png",
  "circular_health_10.png",
  "circular_health_11.png",
  "circular_health_12.png",
  "circular_health_13.png",
  "circular_health_14.png",
  "circular_health_15.png",
  "circular_health_16.png",
  "circular_health_2.png",
  "circular_health_3.png",
  "circular_health_4.png",
  "circular_health_5.png",
  "circular_health_6.png",
  "circular_health_7.png",
  "circular_health_8.png",
  "circular_health_9.png",
  "coin_bronze_0.png",
  "coin_bronze_1.png",
  "coin_bronze_2.png",
  "coin_bronze_3.png",
  "coin_gold_0.png",
  "coin_gold_1.png",
  "coin_gold_2.png",
  "coin_gold_3.png",
  "coin_silver_0.png",
  "coin_silver_1.png",
  "coin_silver_2.png",
  "coin_silver_3.png",
  "crosshair_0_blue.png",
  "crosshair_0_green.png",
  "crosshair_0_red.png",
  "crosshair_0_white.png",
  "crosshair_0_yellow.png",
  "crosshair_1_blue.png",
  "crosshair_1_green.png",
  "crosshair_1_red.png",
  "crosshair_1_white.png",
  "crosshair_1_yellow.png",
  "diamond_blue.png",
  "diamond_bullet_blue.png",
  "diamond_bullet_green.png",
  "diamond_bullet_red.png",
  "diamond_bullet_white.png",
  "diamond_bullet_yellow.png",
  "diamond_green.png",
  "diamond_purple.png",
  "diamond_red.png",
  "diamond_white.png",
  "diamond_yellow.png",
  "enemy_UFO_0.png",
  "enemy_UFO_1.png",
  "enemy_ant_0.png",
  "enemy_ant_1.png",
  "enemy_cruiser.png",
  "enemy_glider.png",
  "enemy_octopus_0.png",
  "enemy_octopus_1.png",
  "enemy_satellite.png",
  "enemy_squid_0.png",
  "enemy_squid_1.png",
  "enemy_stealth.png",
  "enemy_sucker_0.png",
  "enemy_sucker_1.png",
  "enemy_wasp_0.png",
  "enemy_wasp_1.png",
  "explosion_0.png",
  "explosion_1.png",
  "explosion_2.png",
  "explosion_3.png",
  "explosion_4.png",
  "explosion_5.png",
  "explosion_6.png",
  "fireball_0.png",
  "fireball_1.png",
  "fireball_2.png",
  "fireball_3.png",
  "healthbar_blue.png",
  "healthbar_green.png",
  "healthbar_red.png",
  "healthbar_yellow.png",
  "heart_black.png",
  "heart_blue.png",
  "heart_green.png",
  "heart_purple.png",
  "heart_red.png",
  "heart_yellow.png",
  "helper.png",
  "hud_healthbar.png",
  "hud_nineslice.png",
  "icon_life.png",
  "icon_ship.png",
  "jewel_black.png",
  "jewel_blue.png",
  "jewel_green.png",
  "jewel_purple.png",
  "jewel_red.png",
  "jewel_yellow.png",
  "laser_blue.png",
  "laser_green.png",
  "laser_red.png",
  "laser_white.png",
  "laser_yellow.png",
  "lightning_blue_0.png",
  "lightning_blue_1.png",
  "lightning_blue_2.png",
  "lightning_green_0.png",
  "lightning_green_1.png",
  "lightning_green_2.png",
  "lightning_purple_0.png",
  "lightning_purple_1.png",
  "lightning_purple_2.png",
  "lightning_red_0.png",
  "lightning_red_1.png",
  "lightning_red_2.png",
  "lightning_white_0.png",
  "lightning_white_1.png",
  "lightning_white_2.png",
  "lightning_yellow_0.png",
  "lightning_yellow_1.png",
  "lightning_yellow_2.png",
  "mine_blue.png",
  "mine_green.png",
  "mine_red.png",
  "mine_white.png",
  "mine_yellow.png",
  "ore_blue.png",
  "ore_green.png",
  "ore_purple.png",
  "ore_red.png",
  "ore_white.png",
  "ore_yellow.png",
  "player_UFO_blue.png",
  "player_UFO_red.png",
  "player_UFO_white.png",
  "player_UFO_yellow.png",
  "player_dart_blue.png",
  "player_dart_green.png",
  "player_dart_red.png",
  "player_dart_white.png",
  "player_dart_yellow.png",
  "player_rocket_blue.png",
  "player_rocket_green.png",
  "player_rocket_red.png",
  "player_rocket_white.png",
  "player_rocket_yellow.png",
  "player_ship_blue.png",
  "player_ship_green.png",
  "player_ship_red.png",
  "player_ship_white.png",
  "player_ship_yellow.png",
  "player_shuttle_blue.png",
  "player_shuttle_green.png",
  "player_shuttle_red.png",
  "player_shuttle_white.png",
  "player_shuttle_yellow.png",
  "player_ufo_green.png",
  "player_wide_blue.png",
  "player_wide_green.png",
  "player_wide_red.png",
  "player_wide_white.png",
  "player_wide_yellow.png",
  "powerup_shield.png",
  "powerup_spiky_shield.png",
  "rocket_blue_0.png",
  "rocket_blue_1.png",
  "rocket_blue_2.png",
  "rocket_blue_3.png",
  "rocket_blue_4.png",
  "rocket_blue_5.png",
  "rocket_blue_6.png",
  "rocket_blue_7.png",
  "rocket_green_0.png",
  "rocket_green_1.png",
  "rocket_green_2.png",
  "rocket_green_3.png",
  "rocket_green_4.png",
  "rocket_green_5.png",
  "rocket_green_6.png",
  "rocket_green_7.png",
  "rocket_red_0.png",
  "rocket_red_1.png",
  "rocket_red_2.png",
  "rocket_red_3.png",
  "rocket_red_4.png",
  "rocket_red_5.png",
  "rocket_red_6.png",
  "rocket_red_7.png",
  "rocket_white_0.png",
  "rocket_white_1.png",
  "rocket_white_2.png",
  "rocket_white_3.png",
  "rocket_white_4.png",
  "rocket_white_5.png",
  "rocket_white_6.png",
  "rocket_white_7.png",
  "rocket_yellow_0.png",
  "rocket_yellow_1.png",
  "rocket_yellow_2.png",
  "rocket_yellow_3.png",
  "rocket_yellow_4.png",
  "rocket_yellow_5.png",
  "rocket_yellow_6.png",
  "rocket_yellow_7.png",
  "round_bullet_blue.png",
  "round_bullet_green.png",
  "round_bullet_red.png",
  "round_bullet_white.png",
  "round_bullet_yellow.png",
  "smoke_0.png",
  "smoke_1.png",
  "smoke_3.png",
  "spark_blue_0.png",
  "spark_blue_1.png",
  "spark_green_0.png",
  "spark_green_1.png",
  "spark_purple_0.png",
  "spark_purple_1.png",
  "spark_red_0.png",
  "spark_red_1.png",
  "spark_white_0.png",
  "spark_white_1.png",
  "spark_yellow_0.png",
  "spark_yellow_1.png",
  "sparkle_big_0.png",
  "sparkle_big_1.png",
  "sparkle_small_0.png",
  "sparkle_small_1.png",
  "speed_boost.png",
  "star_blue.png",
  "star_green.png",
  "star_purple.png",
  "star_red.png",
  "star_white.png",
  "star_yellow.png"
];

// =============================================================================
//   S T A R F I E L D   D E F E N D E R
//   A retro vertical arcade shoot 'em up for Processing 4 (Java mode)
//
//   The PNG sprites are looked up in the repository's shared "assets" folder
//   (../assets), or an "assets" / "data" folder next to this file, then press Run.
//
//   CONTROLS
//     Move ........ Arrow keys / WASD
//     Fire ........ SPACE / Z / J   (hold)
//     Focus ....... SHIFT / C       (hold: slow, precise movement + shows hitbox)
//     Skill ....... X / K           (when the energy ring is full)
//     Pause ....... P / ESC         Mute: M
//     MOUSE ....... move = steer ship, LEFT click = fire, RIGHT click = skill,
//                   MIDDLE click = pause  (menus are clickable too)
//     Title ....... LEFT/RIGHT pick ship, UP/DOWN pick difficulty, ENTER start
// =============================================================================

const W = 540;
const H = 720;
const K = 3;                       // base sprite upscale (16px -> 48px)

const ST_TITLE = 0;
const ST_INTRO = 1;
const ST_PLAY = 2;
const ST_WARN = 3;
const ST_BOSS = 4;
const ST_CLEAR = 5;
const ST_OVER = 6;
const ST_WIN = 7;

// palette taken from the sprite art
const C_WHITE = 0xFFFFFFFF;
const C_BLACK = 0xFF000000;
const C_NAVY = 0xFF1A2C54;
const C_RED = 0xFFDF2540;
const C_PINK = 0xFFFF7993;
const C_ORANGE = 0xFFFFAF2C;
const C_YELLOW = 0xFFFFCD4C;
const C_GREEN = 0xFF79B359;
const C_DGREEN = 0xFF3C7317;
const C_BLUE = 0xFF4EA8E8;
const C_PURPLE = 0xFF9366CD;
const C_GRAY = 0xFFABB9C3;
const C_DGRAY = 0xFF4C5861;

// ---------------------------------------------------------------- ship data
let SHIP_NAME = [ "DART", "WIDE", "ROCKET", "AEGIS", "ORBIT" ];
let SHIP_FILE = [ "player_dart_blue.png", "player_wide_red.png", "player_rocket_yellow.png",
                        "player_shuttle_green.png", "player_UFO_white.png" ];
let SHIP_GUN = [ "Twin rapid blasters", "Wide fan cannon", "Heavy shot + homing missiles",
                        "Plasma cannons + drones", "Piercing laser needles" ];
let SHIP_SKILL = [ "CHAIN LIGHTNING", "HYPER LASER", "MISSILE BARRAGE", "SPIKY SHIELD", "GRAVITY NOVA" ];
let SHIP_SKILL_TXT = [ "Arcs of lightning strike 10 foes",
                            "A 2.5s beam melts everything ahead",
                            "A swarm of 16 homing missiles",
                            "5s of invulnerable razor armor",
                            "Shockwave wipes bullets, hurts all" ];
let SHIP_SPD = [ 5.2, 4.5, 4.1, 3.7, 4.7 ];
let SHIP_HP = [ 3, 4, 4, 6, 3 ];
let SHIP_DELAY = [ 5, 7, 8, 6, 11 ];
let SHIP_RATE = [ [5, 2, 4], [3, 3, 4], [3, 3, 3], [2, 5, 3], [4, 2, 5] ];   // speed, hull, power (1..5)

let DIFF_NAME = [ "EASY", "NORMAL", "HARD" ];
let D_HP = [ 0.8, 1.0, 1.3 ];
let D_BSPD = [ 0.85, 1.0, 1.15 ];
let D_FIRE = [ 0.75, 1.0, 1.3 ];
let D_LIVES = [ 5, 3, 2 ];

let STAGE_NAME = [ "ASTEROID BELT", "ORBITAL BLOCKADE", "HIVE NEBULA", "ABYSSAL RIFT", "CELESTIAL CORE" ];
let BOSS_NAME = [ "ARMORED GLIDER", "MOTHERSHIP", "QUEEN WASP", "COSMIC KRAKEN", "STAR GODDESS" ];

// ------------------------------------------------------------------- state
let state = ST_TITLE;
let stateT = 0;
let paused = false;
let soundOn = true;
let stage = 1;
let loopNo = 0;
let theme = 0;
let score = 0;
let hiScore = 0;
let coins = 0;
let nextLife = 30000;
let combo = 0;
let comboT = 0;
let maxCombo = 0;
let grazeCount = 0;
let shipSel = 0;
let diffSel = 1;
let shake = 0;
let hitStop = 0;
let flashT = 0;
let flashCol = 0xFFFFFFFF;
let stageTime = 0;
let spawnIdx = 0;
let asteroidT = 0;
let stormT = 0;
let newHi = false;
let skillReq = false;
let stageDamageTaken = 0;
let bossBonus = 0;
let hpBonus = 0;
let clearBonus = 0;

let kd = new Array(1024).fill(false);
let kLeft = false;
let kRight = false;
let kUp = false;
let kDown = false;
let kFire = false;
let kFocus = false;
let kSkill = false;
let mouseMode = false;
let mFire = false;
let cursorHidden = false;

let player = null;
let boss = null;
let pbs = [];
let ebs = [];
let enemies = [];
let asteroids = [];
let pickups = [];
let fxs = [];
let hazards = [];
let spawns = [];
let stars = [];

let bgY = 0;

// ------------------------------------------------------------------- setup
/* settings(): provided by platform.js */

/* setup(): provided by platform.js */

function gameDraw() {
  updateCursor();
  if (paused && state >= ST_INTRO && state <= ST_CLEAR) {
    render();
    drawPauseOverlay();
    return;
  }
  if (hitStop > 0) hitStop--; else update();
  render();
}

// ------------------------------------------------------------------ update
function update() {
  stateT++;
  readKeys();
  for (let i = 0; i < stars.length; i++) stars[i].update();
  if (shake > 0) { shake *= 0.86; if (shake < 0.3) shake = 0; }
  if (flashT > 0) flashT--;
  bgY += (state == ST_INTRO || state == ST_CLEAR) ? 2.2 : 0.55;

  switch (state) {
    case ST_TITLE: updateTitle(); break;
    case ST_INTRO:
      updateWorld();
      if (stateT > 150) { state = ST_PLAY; stateT = 0; }
      break;
    case ST_PLAY:
      stageTime++;
      runSpawner();
      updateWorld();
      if (spawnIdx >= spawns.length && enemies.length == 0 && stageTime > 300) {
        state = ST_WARN; stateT = 0; sfx(SF_WARN);
      }
      break;
    case ST_WARN:
      updateWorld();
      if (stateT == 60 || stateT == 120) sfx(SF_WARN);
      if (stateT > 170) {
        boss = new Boss(theme);
        state = ST_BOSS; stateT = 0;
      }
      break;
    case ST_BOSS:
      updateWorld();
      break;
    case ST_CLEAR:
      updateWorld();
      if (stateT > 330) nextStage();
      break;
    case ST_OVER:
      updateWorld();
      break;
    case ST_WIN:
      updateWorld();
      break;
  }
  skillReq = false;

  for (let i = fxs.length - 1; i >= 0; i--) {
    let f = fxs[i];
    f.update();
    if (f.dead) fxs.splice(i, 1);
  }
}

function updateTitle() {
  if (stateT % 90 == 0 && fxs.length < 40) {
    // decorative drifting enemies on the title screen
    let t = Math.trunc(random(10));
    let e = new Enemy(t, random(40, W - 40), -30, 0, random(1.0, 2.0), random(-0.4, 0.4), -1);
    e.deco = true;
    enemies.push(e);
  }
  for (let i = enemies.length - 1; i >= 0; i--) {
    let e = enemies[i];
    e.update();
    if (e.dead) enemies.splice(i, 1);
  }
}

// updates everything that lives in the playfield
function updateWorld() {
  if (player != null) player.update();

  for (let i = pbs.length - 1; i >= 0; i--) {
    let b = pbs[i];
    b.update();
    if (b.dead) pbs.splice(i, 1);
  }
  for (let i = enemies.length - 1; i >= 0; i--) {
    let e = enemies[i];
    e.update();
    if (e.dead) enemies.splice(i, 1);
  }
  for (let i = asteroids.length - 1; i >= 0; i--) {
    let a = asteroids[i];
    a.update();
    if (a.dead) asteroids.splice(i, 1);
  }
  if (boss != null) boss.update();
  for (let i = hazards.length - 1; i >= 0; i--) {
    let h = hazards[i];
    h.update();
    if (h.dead) hazards.splice(i, 1);
  }
  for (let i = ebs.length - 1; i >= 0; i--) {
    let b = ebs[i];
    b.update();
    if (b.dead) ebs.splice(i, 1);
  }
  for (let i = pickups.length - 1; i >= 0; i--) {
    let p = pickups[i];
    p.update();
    if (p.dead) pickups.splice(i, 1);
  }

  if (player != null && state != ST_TITLE) collideAll();

  if (comboT > 0) { comboT--; if (comboT == 0) combo = 0; }
}

// ------------------------------------------------------------- state flow
function startGame() {
  score = 0; coins = 0; combo = 0; comboT = 0; maxCombo = 0; grazeCount = 0;
  nextLife = 30000; newHi = false; paused = false;
  enemies.length = 0; fxs.length = 0;
  player = new Player(shipSel);
  startStage(1);
  sfx(SF_MENU);
}

function startStage(s) {
  stage = s;
  loopNo = Math.floor((s - 1) / 5);
  theme = (s - 1) % 5;
  pbs.length = 0; ebs.length = 0; enemies.length = 0; asteroids.length = 0;
  pickups.length = 0; hazards.length = 0;
  boss = null;
  buildStage();
  buildBg(theme);
  stageTime = 0; spawnIdx = 0; asteroidT = 140; stormT = 0;
  stageDamageTaken = 0;
  state = ST_INTRO; stateT = 0;
  if (player != null) player.stageReset();
}

// collect every pickup still on screen (used when leaving a cleared stage)
function collectAllPickups() {
  if (player == null || !player.alive) return;
  for (let i = 0; i < pickups.length; i++) if (!pickups[i].dead) pickups[i].collect();
}

function nextStage() {
  collectAllPickups();
  if (stage % 5 == 0 && loopNo == 0) {
    state = ST_WIN; stateT = 0;
    saveHiScore();
    return;
  }
  startStage(stage + 1);
}

function toTitle() {
  state = ST_TITLE; stateT = 0;
  pbs.length = 0; ebs.length = 0; enemies.length = 0; asteroids.length = 0;
  pickups.length = 0; hazards.length = 0; boss = null;
  buildBg(0);
  player = new Player(shipSel);
  sfx(SF_MENU);
}

function gameOver() {
  if (state == ST_OVER) return;
  state = ST_OVER; stateT = 0;
  newHi = score > hiScore;
  saveHiScore();
}

function togglePause() { paused = !paused; sfx(SF_MENU); }

// -------------------------------------------------------------------- input
/* readKeys(): provided by platform.js */

/* keyPressed(): provided by platform.js */

/* keyReleased(): provided by platform.js */

/* focusLost(): provided by platform.js */

/* onKeyDown(): provided by platform.js */

// -------------------------------------------------------------- mouse input
/* mouseMoved(): provided by platform.js */
/* mouseDragged(): provided by platform.js */

/* mousePressed(): provided by platform.js */

/* mouseReleased(): provided by platform.js */

function titleClick() {
  if (ptr.y > 250 && ptr.y < 350 && ptr.x < W / 2 - 70)      { shipSel = (shipSel + 4) % 5; sfx(SF_MENU); }
  else if (ptr.y > 250 && ptr.y < 350 && ptr.x > W / 2 + 70) { shipSel = (shipSel + 1) % 5; sfx(SF_MENU); }
  else if (ptr.y > 525 && ptr.y < 570)                        { diffSel = (diffSel + 1) % 3; sfx(SF_MENU); }
  else startGame();
}

// hide the pointer while the mouse is steering the ship
function updateCursor() {
  let hide = mouseMode && !paused && state >= ST_INTRO && state <= ST_CLEAR;
  if (hide && !cursorHidden) { noCursor(); cursorHidden = true; }
  else if (!hide && cursorHidden) { cursor(ARROW); cursorHidden = false; }
}

// ------------------------------------------------------------- hi-score io
/* loadHiScore(): provided by platform.js */

/* saveHiScore(): provided by platform.js */

// =============================================================================
//   ASSETS
// =============================================================================
const EN_ANT = 0;
const EN_GLIDER = 1;
const EN_SAT = 2;
const EN_STEALTH = 3;
const EN_CRUISER = 4;
const EN_UFO = 5;
const EN_WASP = 6;
const EN_SUCKER = 7;
const EN_SQUID = 8;
const EN_OCTO = 9;

const EB_RR = 0;
const EB_RY = 1;
const EB_RB = 2;
const EB_RG = 3;
const EB_RW = 4;
const EB_DY = 5;
const EB_DR = 6;
const EB_DB = 7;
const EB_PR = 8;
const EB_FIRE = 9;
const EB_STING = 10;
const EB_BUBS = 11;
const EB_BUBL = 12;
const EB_AXE = 13;
const EB_PB = 14;

const P_COIN_B = 0;
const P_COIN_S = 1;
const P_COIN_G = 2;
const P_WEAPON = 3;
const P_HEART = 4;
const P_SHIELD = 5;
const P_SPIKY = 6;
const P_HELPER = 7;
const P_ENERGY = 8;
const P_RAPID = 9;
const P_INVINC = 10;
const P_LIFE = 11;
const P_JEWEL = 12;
const P_ORE = 13;

let imgShip = new Array(5).fill(null);
let imgShipBig = new Array(5).fill(null);
let imgPB = new Array(5).fill(null);
let imgMissile = new Array(8).fill(null);
let imgHelper = null;
let imgShield = null;
let imgSpiky = null;
let imgCross = null;
let imgBeam = new Array(3).fill(null);

let ebImg = new Array(16).fill(null);
let ebRad = new Array(16).fill(0);
let ebRot = new Array(16).fill(false);

let enImg = new Array(10).fill(null);
let enFlash = new Array(10).fill(null);
let enGhost = new Array(10).fill(null);
let enFrames = [ 2, 1, 1, 1, 1, 2, 2, 2, 2, 2 ];
let enK = [ 3, 3, 3, 3, 4, 3, 3, 3, 3, 3 ];
let enFile = [ "enemy_ant", "enemy_glider", "enemy_satellite", "enemy_stealth", "enemy_cruiser",
                    "enemy_UFO", "enemy_wasp", "enemy_sucker", "enemy_squid", "enemy_octopus" ];

let bossImg = new Array(5).fill(null);
let bossFlash = new Array(5).fill(null);
let bossFrames = [ 1, 3, 3, 3, 3 ];
let bossFile = [ "boss_glider", "boss_UFO", "boss_wasp", "boss_kraken", "boss_goddess" ];
let imgBossShield = null;
let imgGlove = null;
let imgChain = null;
let imgHalo = null;
let imgAxe = null;

let astBrown = new Array(3).fill(null);
let astGrey = new Array(3).fill(null);
let astBrownF = new Array(3).fill(null);
let astGreyF = new Array(3).fill(null);

let imgExp = null;
let imgExpBig = null;
let imgSmoke = null;
let imgSparkle = null;
let imgSpark = new Array(6).fill(null);
let imgLight = new Array(3).fill(null);
let pkImg = new Array(14).fill(null);
let imgJewel = new Array(6).fill(null);
let imgOre = new Array(6).fill(null);
let imgGauge = new Array(17).fill(null);
let imgHeart = null;
let imgHeartEmpty = null;
let imgLifeIcon = null;
let imgCoinIcon = null;
let imgStarDot0 = null;
let imgStarDot1 = null;

/* rawImg(): provided by platform.js */

// nearest-neighbour upscale so the pixel art stays razor sharp
/* up(): provided by platform.js */

function S(file, k) { return up(rawImg(file), k); }

function SN(base, n, k) {
  let a = new Array(n).fill(null);
  for (let i = 0; i < n; i++) a[i] = S(base + "_" + i + ".png", k);
  return a;
}

/* whiten(): provided by platform.js */

/* ghost(): provided by platform.js */

function whitenAll(a) {
  let o = new Array(a.length).fill(null);
  for (let i = 0; i < a.length; i++) o[i] = whiten(a[i]);
  return o;
}

function frames1(file, k) { return [ S(file, k) ]; }

function loadAssets() {
  for (let i = 0; i < 5; i++) {
    imgShip[i] = S(SHIP_FILE[i], K);
    imgShipBig[i] = S(SHIP_FILE[i], 6);
  }
  imgHelper = S("helper.png", K);
  imgShield = S("powerup_shield.png", 2);
  imgSpiky = S("powerup_spiky_shield.png", 3);
  imgCross = S("crosshair_0_white.png", 2);
  imgBeam[0] = S("laser_white.png", 5);
  imgBeam[1] = S("laser_blue.png", 5);
  imgBeam[2] = S("laser_yellow.png", 5);

  imgPB[0] = S("bullet_blue.png", K);
  imgPB[1] = S("bullet_red.png", K);
  imgPB[2] = S("bullet_yellow.png", 4);
  imgPB[3] = S("bullet_green.png", 4);
  imgPB[4] = S("laser_white.png", K);
  for (let i = 0; i < 8; i++) imgMissile[i] = S("rocket_yellow_" + i + ".png", K);

  // ---- enemy bullets
  let rb = [ "round_bullet_red", "round_bullet_yellow", "round_bullet_blue", "round_bullet_green", "round_bullet_white" ];
  for (let i = 0; i < 5; i++) { ebImg[i] = frames1(rb[i] + ".png", K); ebRad[i] = 8; }
  ebImg[EB_DY] = frames1("diamond_bullet_yellow.png", K); ebRad[EB_DY] = 8;
  ebImg[EB_DR] = frames1("diamond_bullet_red.png", K);    ebRad[EB_DR] = 8;
  ebImg[EB_DB] = frames1("diamond_bullet_blue.png", K);   ebRad[EB_DB] = 8;
  ebImg[EB_PR] = frames1("bullet_red.png", K);            ebRad[EB_PR] = 6;  ebRot[EB_PR] = true;
  ebImg[EB_PB] = frames1("bullet_blue.png", K);           ebRad[EB_PB] = 6;  ebRot[EB_PB] = true;
  ebImg[EB_FIRE] = SN("fireball", 4, 4);                  ebRad[EB_FIRE] = 12;
  ebImg[EB_STING] = frames1("boss_wasp_stinger.png", 4);  ebRad[EB_STING] = 8; ebRot[EB_STING] = true;
  ebImg[EB_BUBS] = SN("boss_kraken_bubble", 3, K);        ebRad[EB_BUBS] = 13;
  ebImg[EB_BUBL] = SN("boss_kraken_bubble", 3, 6);        ebRad[EB_BUBL] = 26;
  imgAxe = SN("boss_glider_axe", 2, 4);
  ebImg[EB_AXE] = imgAxe;                                 ebRad[EB_AXE] = 22;

  // ---- enemies
  for (let t = 0; t < 10; t++) {
    if (enFrames[t] == 1) enImg[t] = frames1(enFile[t] + ".png", enK[t]);
    else enImg[t] = SN(enFile[t], enFrames[t], enK[t]);
    enFlash[t] = whitenAll(enImg[t]);
  }
  enGhost[EN_STEALTH] = [ ghost(enImg[EN_STEALTH][0], 70) ];

  // ---- bosses
  for (let t = 0; t < 5; t++) {
    if (bossFrames[t] == 1) bossImg[t] = frames1(bossFile[t] + ".png", 5);
    else bossImg[t] = SN(bossFile[t], bossFrames[t], 5);
    bossFlash[t] = whitenAll(bossImg[t]);
  }
  imgBossShield = S("boss_shield.png", 4);
  imgGlove = S("boss_UFO_glove.png", 4);
  imgChain = S("boss_UFO_chain.png", 3);
  imgHalo = S("boss_goddess_halo.png", 4);

  // ---- asteroids  (large 32px, medium 16px, small 16px)
  let ab = [ "asteroid_brown_large", "asteroid_brown_medium", "asteroid_brown_small" ];
  let ag = [ "asteroid_grey_large", "asteroid_grey_medium", "asteroid_grey_small" ];
  for (let i = 0; i < 3; i++) {
    astBrown[i] = S(ab[i] + ".png", i == 0 ? 3 : 3);
    astGrey[i] = S(ag[i] + ".png", i == 0 ? 3 : 3);
    astBrownF[i] = whiten(astBrown[i]);
    astGreyF[i] = whiten(astGrey[i]);
  }

  // ---- fx
  imgExp = SN("explosion", 7, 3);
  imgExpBig = SN("explosion", 7, 6);
  imgSmoke = [ S("smoke_0.png", 2), S("smoke_1.png", 2), S("smoke_3.png", 2) ];
  imgSparkle = [ S("sparkle_big_0.png", 2), S("sparkle_big_1.png", 2), S("sparkle_small_0.png", 2), S("sparkle_small_1.png", 2) ];
  let sc = [ "yellow", "white", "red", "blue", "green", "purple" ];
  for (let i = 0; i < 6; i++) imgSpark[i] = SN("spark_" + sc[i], 2, 2);
  imgLight[0] = SN("lightning_blue", 3, 3);
  imgLight[1] = SN("lightning_yellow", 3, 3);
  imgLight[2] = SN("lightning_white", 3, 3);

  // ---- pickups
  pkImg[P_COIN_B] = SN("coin_bronze", 4, 2);
  pkImg[P_COIN_S] = SN("coin_silver", 4, 2);
  pkImg[P_COIN_G] = SN("coin_gold", 4, 2);
  pkImg[P_WEAPON] = frames1("bonus_laser.png", 2);
  pkImg[P_HEART] = frames1("heart_red.png", 2);
  pkImg[P_SHIELD] = frames1("bonus_shield.png", 2);
  pkImg[P_SPIKY] = frames1("bonus_spiky_shield.png", 2);
  pkImg[P_HELPER] = frames1("bonus_helper.png", 2);
  pkImg[P_ENERGY] = frames1("bonus_lightning.png", 2);
  pkImg[P_RAPID] = frames1("speed_boost.png", 3);
  pkImg[P_INVINC] = frames1("bonus_invincible.png", 2);
  pkImg[P_LIFE] = frames1("bonus_life.png", 2);
  let jc = [ "red", "blue", "green", "yellow", "purple", "black" ];
  for (let i = 0; i < 6; i++) {
    imgJewel[i] = S("jewel_" + jc[i] + ".png", 2);
  }
  let oc = [ "red", "blue", "green", "yellow", "purple", "white" ];
  for (let i = 0; i < 6; i++) imgOre[i] = S("ore_" + oc[i] + ".png", 2);
  pkImg[P_JEWEL] = imgJewel;
  pkImg[P_ORE] = imgOre;

  // ---- hud
  for (let i = 0; i < 17; i++) imgGauge[i] = S("circular_health_" + i + ".png", 2);
  imgHeart = S("heart_red.png", 2);
  imgHeartEmpty = S("heart_black.png", 2);
  imgLifeIcon = S("icon_ship.png", 2);
  imgCoinIcon = S("coin_gold_0.png", 2);
  imgStarDot0 = S("background_star_0.png", 3);
  imgStarDot1 = S("background_star_1.png", 3);
}

// ---------------------------------------------------------------- drawing
/* spr(): provided by platform.js */

/* sprRot(): provided by platform.js */

/* txt(): provided by platform.js */

function rectC(x, y, w, h, c) {
  fillC(c);
  rect(round(x - w / 2), round(y - h / 2), round(w), round(h));
}

// retro dithered scrolling nebula background (tileable vertically)
/* buildBg(): provided by platform.js */

/* drawBg(): provided by platform.js */

// =============================================================================
//   SOUND  (tiny chiptune synth - no audio files needed)
// =============================================================================
const SF_SHOOT = 0;
const SF_HIT = 1;
const SF_BOOM = 2;
const SF_BIGBOOM = 3;
const SF_COIN = 4;
const SF_POWER = 5;
const SF_HURT = 6;
const SF_SKILL = 7;
const SF_WARN = 8;
const SF_CLEAR = 9;
const SF_MENU = 10;
const SF_NOVA = 11;

/* tone(): provided by platform.js */

/* synthFor(): provided by platform.js */

/* initSound(): provided by platform.js */

/* sfx(): provided by platform.js */

// =============================================================================
//   HELPERS
// =============================================================================
function dist2(x1, y1, x2, y2) {
  let dx = x1 - x2, dy = y1 - y2;
  return dx * dx + dy * dy;
}

function mult() { return min(8, 1 + Math.floor(combo / 5)); }

function addScore(v) {
  score += v;
  if (score >= nextLife && player != null) {
    player.lives = min(9, player.lives + 1);
    fxText(player.x, player.y - 40, "1UP!", C_GREEN);
    sfx(SF_POWER);
    nextLife += (nextLife < 100000) ? 70000 : 100000;
  }
}

function scoreKill(base) {
  addScore(base * mult());
  combo++;
  comboT = 150;
  if (combo > maxCombo) maxCombo = combo;
}

function graze() {
  grazeCount++;
  addScore(10);
  if (player != null) player.gainEnergy(0.8);
  comboT = max(comboT, 100);
}

// removes every enemy bullet, turning them into sparks (and a little score)
function clearBullets(award) {
  for (let i = 0; i < ebs.length; i++) {
    let b = ebs[i];
    if (b.solid) continue;
    if (award) addScore(5);
    if (i % 2 == 0) fxSpark(b.x, b.y, 1, 1);
    b.dead = true;
  }
}

function findTarget(x, y) {
  let best = null;
  let bd = 1e12;
  for (let i = 0; i < enemies.length; i++) {
    let e = enemies[i];
    if (e.dead || e.deco || e.ghost() || e.y < 10) continue;
    let d = dist2(x, y, e.x, e.y);
    if (d < bd) { bd = d; best = e; }
  }
  if (boss != null && boss.alive()) {
    let d = dist2(x, y, boss.x, boss.y) * 0.5;
    if (d < bd) { bd = d; best = boss; }
  }
  return best;
}

function targetValid(o) {
  if (o instanceof Enemy) { let e = o; return !e.dead && !e.ghost() && e.y > -10 && e.y < H + 20; }
  if (o instanceof Boss) { return boss == o && boss.alive(); }
  return false;
}
function targetX(o) { return (o instanceof Enemy) ? (o).x : (o).x; }
function targetY(o) { return (o instanceof Enemy) ? (o).y : (o).y; }

// =============================================================================
//   PLAYER BULLETS
// =============================================================================
class PBullet {

  
  x = 0;
  y = 0;
  vx = 0;
  vy = 0;
  dmg = 0;
  r = 7;
  ang = 0;
  spd = 0;

  
  imgId = 0;
  kind = 0;
  life = 140;

  
  dead = false;
  pierce = false;

  
  hit = [];

  
  target = null;

  // kind: 0 straight, 1 homing missile, 2 piercing needle
  
  constructor(x, y, ang, spd, dmg, imgId, kind) {
    this.x = x; this.y = y; this.ang = ang; this.spd = spd; this.dmg = dmg;
    this.imgId = imgId; this.kind = kind;
    this.vx = sin(ang) * spd;
    this.vy = -cos(ang) * spd;
    this.pierce = (kind == 2);
    if (kind == 1) { this.r = 9; this.life = 200; }
    if (kind == 2) this.r = 9;
    if (imgId >= 2 && kind == 0) this.r = 9;
  }

  
  hasHit(o) { return this.hit.includes(o); }

  
  update() {
    if (this.kind == 1) this.steer();
    this.x += this.vx; this.y += this.vy;
    this.life--;
    if (this.y < -50 || this.y > H + 50 || this.x < -50 || this.x > W + 50 || this.life <= 0) this.dead = true;
    if (this.kind == 1 && frameCount % 4 == 0) fxSmoke(this.x - this.vx * 1.6, this.y - this.vy * 1.6);
  }

  
  steer() {
    if (this.target == null || !targetValid(this.target)) this.target = findTarget(this.x, this.y);
    this.spd = min(11.5, this.spd + 0.3);
    let cur = atan2(this.vy, this.vx);
    if (this.target != null) {
      let want = atan2(targetY(this.target) - this.y, targetX(this.target) - this.x);
      let d = want - cur;
      while (d > PI) d -= TWO_PI;
      while (d < -PI) d += TWO_PI;
      cur += constrain(d, -0.14, 0.14);
    }
    this.vx = cos(cur) * this.spd;
    this.vy = sin(cur) * this.spd;
  }

  
  display() {
    if (this.kind == 1) {
      let h = atan2(this.vy, this.vx);
      let o = round(h / (PI / 4));
      o = ((o % 8) + 8) % 8;
      spr(imgMissile[(8 - o) % 8], this.x, this.y);
    } else if (abs(this.ang) > 0.02) {
      sprRot(imgPB[this.imgId], this.x, this.y, this.ang);
    } else {
      spr(imgPB[this.imgId], this.x, this.y);
    }
  }

}

function pbAt(x, y, ang, spd, dmg, imgId, kind) {
  pbs.push(new PBullet(x, y, ang, spd, dmg, imgId, kind));
}

// =============================================================================
//   PLAYER
// =============================================================================
class Player {

  
  x = W / 2;
  y = H - 120;
  spd = 0;
  energy = 0;

  
  type = 0;
  hp = 0;
  hpMax = 0;
  lives = 0;
  wl = 1;

  
  fireCd = 0;
  mslCd = 0;
  inv = 0;
  flash = 0;
  shieldHits = 0;
  spikyT = 0;
  rapidT = 0;
  helperT = 0;
  invincT = 0;

  
  skillT = 0;
  barrage = 0;
  novaT = 0;
  novaId = 0;
  shots = 0;
  respawnT = 0;

  
  alive = true;

  
  hitR = 4;

  
  hxs = new Array(2).fill(0);
  hys = new Array(2).fill(0);

  
  constructor(t) {
    this.type = t;
    this.spd = SHIP_SPD[t];
    this.hpMax = SHIP_HP[t];
    this.hp = this.hpMax;
    this.lives = D_LIVES[diffSel];
    this.hxs[0] = this.x - 40; this.hxs[1] = this.x + 40; this.hys[0] = this.y; this.hys[1] = this.y;
  }

  
  stageReset() {
    this.x = W / 2; this.y = H - 120;
    this.inv = max(this.inv, 120);
    if (!this.alive && this.lives >= 0 && this.respawnT <= 0) { this.alive = true; this.hp = this.hpMax; }
  }

  
  spikyActive() { return this.spikyT > 0 || (this.type == 3 && this.skillT > 0); }

  
  helperCount() {
    let perm = 0;
    if (this.type == 3) perm = (this.wl >= 5) ? 2 : (this.wl >= 3 ? 1 : 0);
    let tmp = this.helperT > 0 ? 2 : 0;
    return max(perm, tmp);
  }

  
  gainEnergy(e) { this.energy = min(100, this.energy + e); }

  
  canGraze() { return this.alive && this.inv <= 0; }

  
  update() {
    if (!this.alive) {
      if (this.respawnT > 0) { this.respawnT--; if (this.respawnT == 0) this.respawn(); }
      return;
    }
    if (this.inv > 0) this.inv--;
    if (this.flash > 0) this.flash--;
    if (this.spikyT > 0) this.spikyT--;
    if (this.rapidT > 0) this.rapidT--;
    if (this.helperT > 0) this.helperT--;
    if (this.invincT > 0) this.invincT--;
    if (this.fireCd > 0) this.fireCd--;

    // ---- movement
    let s = this.spd * (kFocus ? 0.45 : 1.0);
    if (this.type == 1 && this.skillT > 0) s *= 0.6;
    let dx = (kRight ? 1 : 0) - (kLeft ? 1 : 0);
    let dy = (kDown ? 1 : 0) - (kUp ? 1 : 0);
    if (dx != 0 && dy != 0) { dx *= 0.7071; dy *= 0.7071; }
    this.x = constrain(this.x + dx * s, 24, W - 24);
    this.y = constrain(this.y + dy * s, 90, H - 30);
    if (mouseMode) {                       // ship chases the mouse pointer
      let cap = kFocus ? s * 2.4 : 80;       // follow the pointer almost 1:1; Focus keeps it slow and precise
      this.x = constrain(this.x + constrain(ptr.x - this.x, -cap, cap), 24, W - 24);
      this.y = constrain(this.y + constrain(ptr.y - ptr.oy - this.y, -cap, cap), 90, H - 30);
    }

    // ---- helpers follow
    let hc = this.helperCount();
    for (let i = 0; i < 2; i++) {
      let tx = this.x + (i == 0 ? -44 : 44), ty = this.y + 10;
      this.hxs[i] = lerp(this.hxs[i], tx, 0.22);
      this.hys[i] = lerp(this.hys[i], ty, 0.22);
    }

    // ---- shooting
    let canShoot = !(this.type == 1 && this.skillT > 0);
    if (kFire && canShoot && this.fireCd <= 0) {
      this.shoot();
      this.fireCd = max(2, round(SHIP_DELAY[this.type] * (this.rapidT > 0 ? 0.6 : 1.0)));
    }
    if (this.type == 2 && this.wl >= 2 && kFire && canShoot) {
      this.mslCd--;
      if (this.mslCd <= 0) {
        this.launchMissiles();
        let cd = [ 0, 0, 28, 22, 17, 13 ];
        this.mslCd = cd[this.wl];
      }
    }

    // ---- skill
    if (skillReq && this.energy >= 100 && this.skillT <= 0 && this.novaT <= 0 && this.barrage <= 0) this.activateSkill();
    this.updateSkill();

    // ---- spiky armor hurts what it touches
    if (this.spikyActive()) {
      for (let i = 0; i < enemies.length; i++) {
        let e = enemies[i];
        if (!e.dead && !e.deco && dist2(this.x, this.y, e.x, e.y) < sq(56 + e.r)) e.damage(0.8);
      }
      for (let i = 0; i < asteroids.length; i++) {
        let a = asteroids[i];
        if (!a.dead && dist2(this.x, this.y, a.x, a.y) < sq(56 + a.r)) a.damage(0.8);
      }
      if (boss != null && boss.alive() && boss.hits(this.x, this.y, 52)) boss.damage(0.55);
    }
    if (this.invincT > 0 && frameCount % 3 == 0) fxSpark(this.x + random(-22, 22), this.y + random(-22, 22), Math.trunc(random(6)), 1);
  }

  
  shoot() {
    let L = this.wl;
    switch (this.type) {
      case 0: {
        let P = [ [ -8, 8 ], [ -10, 0, 10 ], [ -6, 6, -18, 18 ], [ 0, -10, 10, -22, 22 ], [ -6, 6, -16, 16, -26, 26 ] ];
        let a = P[L - 1];
        for (let i = 0; i < a.length; i++) pbAt(this.x + a[i], this.y - 16 + abs(a[i]) * 0.15, a[i] * 0.0045, 15, 1.0, 0, 0);
        break;
      }
      case 1: {
        let cnt = [ 3, 5, 5, 7, 9 ];
        let stp = [ 0.13, 0.10, 0.12, 0.10, 0.09 ];
        let n = cnt[L - 1];
        let dmg = (L >= 3) ? 1.15 : 1.0;
        for (let i = 0; i < n; i++) {
          let a = (i - (n - 1) / 2.0) * stp[L - 1];
          pbAt(this.x + a * 28, this.y - 14, a, 13.5, dmg, 1, 0);
        }
        break;
      }
      case 2: {
        let cnt = [ 1, 2, 2, 3, 3 ];
        let n = cnt[L - 1];
        for (let i = 0; i < n; i++) {
          let ox = (i - (n - 1) / 2.0) * 17;
          pbAt(this.x + ox, this.y - 18, 0, 14, 2.3, 2, 0);
        }
        break;
      }
      case 3: {
        let cnt = [ 2, 2, 3, 3, 4 ];
        let n = cnt[L - 1];
        for (let i = 0; i < n; i++) {
          let ox = (i - (n - 1) / 2.0) * (n > 2 ? 15 : 22);
          pbAt(this.x + ox, this.y - 16, ox * 0.003, 12, 1.5, 3, 0);
        }
        break;
      }
      default: {
        let cnt = [ 1, 2, 3, 3, 5 ];
        let n = cnt[L - 1];
        for (let i = 0; i < n; i++) {
          let c = i - (n - 1) / 2.0;
          let ox = c * ((L >= 4) ? 9 : 14);
          let a = (L >= 4) ? c * 0.07 : 0;
          pbAt(this.x + ox, this.y - 24, a, 17, 3.2, 4, 2);
        }
        break;
      }
    }
    let hc = this.helperCount();
    for (let i = 0; i < hc; i++) pbAt(this.hxs[i], this.hys[i] - 14, 0, 13, 0.9, 0, 0);
    this.shots++;
    if (this.shots % 3 == 0) sfx(SF_SHOOT);
  }

  
  launchMissiles() {
    let pairs = (this.wl >= 4) ? 2 : 1;
    for (let p = 0; p < pairs; p++) {
      let a = 0.55 + p * 0.7;
      pbAt(this.x - 14, this.y - 4, -a, 6, 3.0, 0, 1);
      pbAt(this.x + 14, this.y - 4, a, 6, 3.0, 0, 1);
    }
  }

  // ------------------------------------------------------------- skills
  
  activateSkill() {
    this.energy = 0;
    sfx(SF_SKILL);
    flashT = 8; flashCol = 0xFFFFFFFF;
    switch (this.type) {
      case 0: this.chainLightning(); this.inv = max(this.inv, 50); break;
      case 1: this.skillT = 150; this.inv = max(this.inv, 60); break;
      case 2: this.barrage = 16; this.inv = max(this.inv, 50); break;
      case 3: this.skillT = 300; break;
      default: this.novaT = 1; this.novaId = frameCount; this.inv = max(this.inv, 70); sfx(SF_NOVA); shake = 10; break;
    }
  }

  
  chainLightning() {
    let used = [];
    let cx = this.x, cy = this.y;
    for (let n = 0; n < 10; n++) {
      let best = null;
      let bd = 1e12;
      for (let i = 0; i < enemies.length; i++) {
        let e = enemies[i];
        if (e.dead || e.deco || e.y < 0 || used.includes(e)) continue;
        let d = dist2(cx, cy, e.x, e.y);
        if (d < bd) { bd = d; best = e; }
      }
      if (boss != null && boss.alive() && !used.includes(boss)) {
        let d = dist2(cx, cy, boss.x, boss.y);
        if (d < bd) { bd = d; best = boss; }
      }
      if (best == null) break;
      used.push(best);
      let tx = targetX(best), ty = targetY(best);
      fxBolt(cx, cy, tx, ty, 0);
      if (best instanceof Enemy) (best).damage(20);
      else (best).damage(150);
      fxExplosion(tx, ty, 0.8);
      cx = tx; cy = ty;
    }
    if (used.length == 0) fxBolt(this.x, this.y, this.x, 0, 0);
    shake = max(shake, 7);
  }

  
  updateSkill() {
    // HYPER LASER (WIDE)
    if (this.type == 1 && this.skillT > 0) {
      this.skillT--;
      let half = 36;
      if (frameCount % 3 == 0) {
        for (let i = 0; i < enemies.length; i++) {
          let e = enemies[i];
          if (!e.dead && !e.deco && e.y < this.y && abs(e.x - this.x) < half + e.r) e.damage(9);
        }
        for (let i = 0; i < asteroids.length; i++) {
          let a = asteroids[i];
          if (!a.dead && a.y < this.y && abs(a.x - this.x) < half + a.r) a.damage(9);
        }
        if (boss != null && boss.alive() && boss.y < this.y && abs(boss.x - this.x) < half + 60) boss.damage(9);
      }
      for (let i = 0; i < ebs.length; i++) {
        let b = ebs[i];
        if (!b.solid && !b.dead && b.y < this.y && abs(b.x - this.x) < half + b.r) { b.dead = true; fxSpark(b.x, b.y, 1, 1); addScore(5); }
      }
      if (frameCount % 2 == 0) fxSpark(this.x + random(-30, 30), random(0, this.y), 0, 1);
      shake = max(shake, 3);
    } else if (this.type == 3 && this.skillT > 0) {
      this.skillT--;
    }
    // MISSILE BARRAGE (ROCKET)
    if (this.type == 2 && this.barrage > 0) {
      if (frameCount % 3 == 0) {
        let side = (this.barrage % 2 == 0) ? -1 : 1;
        let a = side * (0.4 + random(0.9));
        pbAt(this.x + side * 16, this.y - 6, a, 5, 22, 0, 1);
        this.barrage--;
        sfx(SF_SHOOT);
      }
    }
    // GRAVITY NOVA (ORBIT)
    if (this.type == 4 && this.novaT > 0) {
      this.novaT++;
      let rad = this.novaT * 15;
      for (let i = 0; i < ebs.length; i++) {
        let b = ebs[i];
        if (!b.solid && !b.dead && dist2(b.x, b.y, this.x, this.y) < rad * rad) { b.dead = true; fxSpark(b.x, b.y, 3, 1); addScore(5); }
      }
      for (let i = 0; i < enemies.length; i++) {
        let e = enemies[i];
        if (!e.dead && !e.deco && e.novaMark != this.novaId && dist2(this.x, this.y, e.x, e.y) < sq(rad + e.r)) { e.novaMark = this.novaId; e.damage(28); }
      }
      for (let i = 0; i < asteroids.length; i++) {
        let a = asteroids[i];
        if (!a.dead && a.novaMark != this.novaId && dist2(this.x, this.y, a.x, a.y) < sq(rad + a.r)) { a.novaMark = this.novaId; a.damage(30); }
      }
      if (boss != null && boss.alive() && boss.novaMark != this.novaId && dist2(this.x, this.y, boss.x, boss.y) < sq(rad + 50)) {
        boss.novaMark = this.novaId; boss.damage(200);
      }
      if (this.novaT > 45) this.novaT = 0;
    }
  }

  // ------------------------------------------------------------- damage
  
  hurt() {
    if (!this.alive || this.inv > 0 || this.invincT > 0 || (this.type == 3 && this.skillT > 0)) return false;
    if (state == ST_CLEAR || state == ST_WIN || state == ST_OVER) return false;
    if (this.shieldHits > 0) {
      this.shieldHits--;
      this.inv = 80;
      fxRing(this.x, this.y, 70, C_BLUE, 16);
      fxSpark(this.x, this.y, 3, 8);
      sfx(SF_HURT);
      hitStop = 3;
      return true;
    }
    this.hp--;
    this.inv = 120; this.flash = 14;
    shake = max(shake, 9);
    flashT = 7; flashCol = 0xFFDF2540;
    combo = 0; comboT = 0;
    stageDamageTaken++;
    hitStop = 5;
    sfx(SF_HURT);
    fxSpark(this.x, this.y, 2, 10);
    if (this.hp <= 0) this.die();
    return true;
  }

  
  die() {
    this.alive = false;
    fxExplosionBig(this.x, this.y);
    sfx(SF_BIGBOOM);
    shake = 18;
    clearBullets(false);
    this.wl = max(1, this.wl - 1);
    this.spikyT = 0; this.skillT = 0; this.helperT = 0; this.shieldHits = 0; this.rapidT = 0; this.barrage = 0; this.novaT = 0;
    this.energy = max(this.energy, 30);
    if (this.lives > 0) {
      this.lives--;
      this.respawnT = 100;
    } else {
      this.respawnT = 0;
      gameOver();
    }
  }

  
  respawn() {
    this.alive = true;
    this.hp = this.hpMax;
    this.x = W / 2; this.y = H - 120;
    this.inv = 210;
    fxRing(this.x, this.y, 80, C_WHITE, 20);
  }

  // ------------------------------------------------------------- drawing
  
  display() {
    if (!this.alive) return;
    let blink = (this.inv > 0 && (Math.floor(frameCount / 3)) % 2 == 0);
    let hc = this.helperCount();
    for (let i = 0; i < hc; i++) {
      spr(imgHelper, this.hxs[i], this.hys[i] + sin(frameCount * 0.15 + i * 3) * 2);
    }
    if (!blink) {
      // engine flames
      let fl = 6 + random(10);
      fillC(C_ORANGE); rect(round(this.x) - 12, round(this.y) + 18, 6, round(fl));
      rect(round(this.x) + 6, round(this.y) + 18, 6, round(fl));
      fillC(C_YELLOW); rect(round(this.x) - 11, round(this.y) + 18, 4, round(fl * 0.6));
      rect(round(this.x) + 7, round(this.y) + 18, 4, round(fl * 0.6));
      spr(imgShip[this.type], this.x, this.y);
    }
    if (this.shieldHits > 0) {
      if (this.shieldHits > 1 || (Math.floor(frameCount / 5)) % 2 == 0) spr(imgShield, this.x, this.y);
    }
    if (this.spikyActive()) {
      let ending = (this.type == 3 && this.skillT < 50 && this.skillT > 0) || (this.spikyT < 90 && this.spikyT > 0 && !(this.type == 3 && this.skillT > 0));
      if (!ending || (Math.floor(frameCount / 4)) % 2 == 0) sprRot(imgSpiky, this.x, this.y, frameCount * 0.07);
    }
    if (this.invincT > 0 && (this.invincT > 90 || (Math.floor(frameCount / 4)) % 2 == 0)) {
      noFill();
      strokeC(C_YELLOW);
      strokeWeight(3);
      ellipse(round(this.x), round(this.y), 62 + sin(frameCount * 0.3) * 4, 62 + sin(frameCount * 0.3) * 4);
      noStroke();
    }
    if (kFocus) {
      sprRot(imgCross, this.x, this.y, frameCount * 0.04);
      rectC(this.x, this.y, 8, 8, C_RED);
      rectC(this.x, this.y, 4, 4, C_WHITE);
    }
    // hyper laser beam
    if (this.type == 1 && this.skillT > 0) this.drawBeam();
    // gravity nova ring
    if (this.type == 4 && this.novaT > 0) {
      let rad = this.novaT * 15;
      noFill();
      strokeC(C_BLUE); strokeWeight(10);
      ellipse(round(this.x), round(this.y), rad * 2, rad * 2);
      strokeC(C_WHITE); strokeWeight(4);
      ellipse(round(this.x), round(this.y), rad * 2 - 12, rad * 2 - 12);
      strokeC(C_PURPLE); strokeWeight(3);
      ellipse(round(this.x), round(this.y), rad * 2 + 18, rad * 2 + 18);
      noStroke();
    }
  }

  
  drawBeam() {
    let w = (this.skillT > 130) ? (150 - this.skillT) * 2.2 : 36;
    if (this.skillT < 20) w = this.skillT * 1.8;
    w = max(6, w);
    fillC(C_BLUE, 120);
    rect(round(this.x - w - 6), 0, round(w * 2 + 12), round(this.y - 10));
    let seg = 80;
    for (let yy = Math.trunc(this.y) - 40, i = 0; yy > -seg; yy -= seg, i++) {
      let im = imgBeam[((Math.floor(frameCount / 2)) + i) % 3];
      imgC(im, round(this.x), yy, round(w * 2), seg);
    }
    fillC(C_WHITE);
    rect(round(this.x - w * 0.25), 0, round(w * 0.5), round(this.y - 10));
  }

}

// =============================================================================
//   COLLISIONS
// =============================================================================
function collideAll() {
  let p = player;

  // ---- player bullets
  for (let i = pbs.length - 1; i >= 0; i--) {
    let b = pbs[i];
    if (b.dead) continue;
    for (let j = 0; j < asteroids.length && !b.dead; j++) {
      let a = asteroids[j];
      if (a.dead || b.hasHit(a)) continue;
      if (dist2(b.x, b.y, a.x, a.y) < sq(a.r + b.r)) {
        a.damage(b.dmg);
        fxSpark(b.x, b.y, 0, 1);
        if (b.pierce) b.hit.push(a); else b.dead = true;
      }
    }
    for (let j = 0; j < enemies.length && !b.dead; j++) {
      let e = enemies[j];
      if (e.dead || e.deco || e.y < -10 || b.hasHit(e)) continue;
      if (dist2(b.x, b.y, e.x, e.y) < sq(e.r + b.r)) {
        if (e.ghost()) continue;
        e.damage(b.dmg);
        fxSpark(b.x, b.y, 0, 1);
        if (b.pierce) b.hit.push(e); else b.dead = true;
      }
    }
    if (!b.dead && boss != null && boss.haloBlock(b.x, b.y, b.r)) {
      b.dead = true;
      fxSpark(b.x, b.y, 5, 2);
    }
    if (!b.dead && boss != null && boss.alive() && !b.hasHit(boss) && boss.hits(b.x, b.y, b.r)) {
      boss.damage(b.dmg);
      fxSpark(b.x, b.y, 0, 1);
      if (b.pierce) b.hit.push(boss); else b.dead = true;
    }
  }

  if (!p.alive) return;

  // ---- enemy bullets
  let spiky = p.spikyActive();
  for (let i = 0; i < ebs.length; i++) {
    let b = ebs[i];
    if (b.dead) continue;
    let d2 = dist2(b.x, b.y, p.x, p.y);
    if (spiky && !b.solid && d2 < sq(56 + b.r)) {
      b.dead = true;
      fxSpark(b.x, b.y, 1, 1);
      addScore(5);
      continue;
    }
    if (d2 < sq(b.r + p.hitR)) {
      if (p.hurt() && !b.solid) b.dead = true;
    } else if (!b.grazed && d2 < sq(b.r + 24) && p.canGraze()) {
      b.grazed = true;
      graze();
      fxSpark(b.x, b.y, 1, 1);
    }
  }

  // ---- bodies
  for (let i = 0; i < enemies.length; i++) {
    let e = enemies[i];
    if (e.dead || e.deco || e.y < 0 || e.ghost()) continue;
    if (dist2(e.x, e.y, p.x, p.y) < sq(e.r * 0.8 + p.hitR + 3)) {
      if (p.hurt()) e.damage(6);
    }
  }
  for (let i = 0; i < asteroids.length; i++) {
    let a = asteroids[i];
    if (a.dead) continue;
    if (dist2(a.x, a.y, p.x, p.y) < sq(a.r * 0.85 + p.hitR + 3)) {
      if (p.hurt()) a.damage(8);
    }
  }
  if (boss != null && boss.alive() && boss.touch(p.x, p.y, p.hitR)) p.hurt();
  for (let i = 0; i < hazards.length; i++) {
    let h = hazards[i];
    if (h.hits(p.x, p.y, p.hitR)) p.hurt();
  }

  // ---- pickups
  for (let i = 0; i < pickups.length; i++) {
    let k = pickups[i];
    if (!k.dead && k.age > 8 && dist2(k.x, k.y, p.x, p.y) < sq(k.r + 18)) k.collect();
  }
}

// =============================================================================
//   DIFFICULTY
// =============================================================================
function hpMul() { return D_HP[diffSel] * (1 + 0.30 * loopNo) * (1 + 0.05 * theme); }
function fireMul() { return D_FIRE[diffSel] * (1 + 0.08 * min(loopNo, 5)) * (1 + 0.03 * theme); }
function bspd() { return D_BSPD[diffSel] * (1 + 0.05 * min(loopNo, 4)); }
function interval(base) { return max(22, round(base / fireMul())); }

// =============================================================================
//   ENEMY BULLETS
// =============================================================================
class EBullet {

  
  x = 0;
  y = 0;
  vx = 0;
  vy = 0;
  r = 0;
  acc = 1;
  curve = 0;
  spin = 0;

  
  kind = 0;
  t = 0;
  burstT = -1;
  burstN = 0;
  life = 900;

  
  dead = false;
  grazed = false;
  solid = false;

  
  constructor(x, y, ang, spd, kind) {
    this.x = x; this.y = y; this.kind = kind;
    this.vx = cos(ang) * spd;
    this.vy = sin(ang) * spd;
    this.r = ebRad[kind];
  }

  
  update() {
    this.t++;
    if (this.curve != 0) {
      let c = cos(this.curve), s = sin(this.curve);
      let nx = this.vx * c - this.vy * s, ny = this.vx * s + this.vy * c;
      this.vx = nx; this.vy = ny;
    }
    if (this.acc != 1) { this.vx *= this.acc; this.vy *= this.acc; }
    this.x += this.vx; this.y += this.vy;
    this.life--;
    if (this.burstT > 0 && this.t >= this.burstT) {
      for (let i = 0; i < this.burstN; i++) {
        let a = TWO_PI * i / this.burstN + this.t * 0.1;
        let b = new EBullet(this.x, this.y, a, 2.4 * bspd(), EB_BUBS);
        ebs.push(b);
      }
      fxSpark(this.x, this.y, 3, 6);
      this.dead = true;
    }
    if (this.x < -70 || this.x > W + 70 || this.y < -90 || this.y > H + 70 || this.life <= 0) this.dead = true;
  }

  
  display() {
    let fr = ebImg[this.kind];
    let fi = 0;
    if (fr.length > 1) fi = (this.kind == EB_BUBS || this.kind == EB_BUBL) ? ((Math.floor(this.t / 7)) % 3) : ((Math.floor(this.t / 4)) % fr.length);
    if (this.kind == EB_AXE) {
      sprRot(fr[(Math.floor(this.t / 5)) % 2], this.x, this.y, this.t * 0.22);
    } else if (ebRot[this.kind]) {
      sprRot(fr[0], this.x, this.y, atan2(this.vy, this.vx) + HALF_PI);
    } else {
      spr(fr[fi], this.x, this.y);
    }
  }

}

function ebAng(x, y, ang, spd, kind) {
  let b = new EBullet(x, y, ang, spd * bspd(), kind);
  if (ebs.length < 900) ebs.push(b);
  return b;
}

function aimAng(x, y) {
  let px = (player != null) ? player.x : W / 2;
  let py = (player != null) ? player.y : H - 100;
  return atan2(py - y, px - x);
}

function ebAim(x, y, spd, kind, off) {
  return ebAng(x, y, aimAng(x, y) + off, spd, kind);
}

function ebRing(x, y, n, spd, kind, rot) {
  for (let i = 0; i < n; i++) ebAng(x, y, rot + TWO_PI * i / n, spd, kind);
}

// fan of n bullets centred on `base`, `spread` radians wide in total
function ebFan(x, y, n, spread, spd, kind, base) {
  for (let i = 0; i < n; i++) {
    let a = (n == 1) ? base : base - spread / 2 + spread * i / (n - 1);
    ebAng(x, y, a, spd, kind);
  }
}

// =============================================================================
//   ENEMIES
// =============================================================================
let EN_HP = [ 3, 5, 8, 6, 36, 10, 6, 7, 12, 16 ];
let EN_PTS = [ 100, 150, 250, 300, 1500, 350, 200, 250, 300, 500 ];
let EN_R = [ 17, 17, 19, 17, 28, 19, 17, 19, 19, 19 ];

class Enemy {

  
  type = 0;
  mode = 0;
  t = 0;
  drop = 0;
  flash = 0;
  fireT = 0;
  burst = 0;
  cnt = 0;
  st2 = 0;
  t2 = 0;
  novaMark = 0;

  
  x = 0;
  y = 0;
  x0 = 0;
  y0 = 0;
  a = 0;
  b = 0;
  ph = 0;
  r = 0;
  hp = 0;

  
  dead = false;
  deco = false;

  
  constructor(type, x, y, mode, a, b, drop) {
    this.type = type; this.x = x; this.y = y; this.x0 = x; this.y0 = y;
    this.mode = mode; this.a = a; this.b = b; this.drop = drop;
    this.hp = max(1, EN_HP[type] * hpMul());
    this.r = EN_R[type];
    this.fireT = interval(60 + random(60));
    this.ph = random(TWO_PI);
  }

  
  ghost() { return this.type == EN_STEALTH && (this.t % 150) >= 95; }

  
  update() {
    this.t++;
    if (this.flash > 0) this.flash--;
    switch (this.mode) {
      case 0: this.x += this.b; this.y += this.a; break;
      case 1: this.y += this.a; this.x = this.x0 + sin(this.t * 0.045 + this.ph) * this.b; break;
      case 2:
        if (this.st2 == 0) { this.y += 2.4; if (this.y >= this.a) { this.y = this.a; this.st2 = 1; this.t2 = 0; } }
        else if (this.st2 == 1) { this.t2++; this.x = this.x0 + sin(this.t * 0.03 + this.ph) * 28; if (this.t2 >= this.b) this.st2 = 2; }
        else { this.y -= 2.4; }
        break;
      case 3: this.x += this.a; this.y += this.b; break;
      case 4: {
        let ta = aimAng(this.x, this.y);
        if (player == null || !player.alive) ta = HALF_PI;
        if (this.t2 == 0) { this.t2 = 1; this.st2 = 0; this.a = max(this.a, 0.5); this.ph = HALF_PI; }
        let d = ta - this.ph;
        while (d > PI) d -= TWO_PI;
        while (d < -PI) d += TWO_PI;
        this.ph += constrain(d, -this.b, this.b);
        this.x += cos(this.ph) * this.a; this.y += sin(this.ph) * this.a;
        break;
      }
      case 5:
        this.y0 += this.a;
        this.x = this.x0 + cos(this.t * 0.06 + this.ph) * this.b;
        this.y = this.y0 + sin(this.t * 0.06 + this.ph) * this.b * 0.8;
        break;
      default: break;
    }

    if (!this.deco && this.type == EN_STEALTH && this.mode == 0 && player != null && player.alive && !this.ghost()) {
      this.x += constrain((player.x - this.x) * 0.012, -1.2, 1.2);       // slowly drifts toward the player
    }

    if (!this.deco) {
      this.fireT--;
      if (this.fireT <= 0 && this.y > 25 && this.y < H - 90 && !(this.mode == 2 && this.st2 == 2)) this.fire();
    }
    if (this.y > H + 60 || this.x < -90 || this.x > W + 90 || this.y < -260 || (this.mode == 2 && this.st2 == 2 && this.y < -60)) this.dead = true;
  }

  
  fire() {
    switch (this.type) {
      case EN_ANT:
        if (loopNo > 0 || diffSel == 2) ebAim(this.x, this.y + 10, 2.8, EB_RR, 0);
        this.fireT = interval(170);
        break;
      case EN_GLIDER:
        ebAim(this.x, this.y + 10, 3.3, EB_RR, 0);
        this.fireT = interval(120);
        break;
      case EN_SAT:
        ebFan(this.x, this.y + 12, 3, 0.55, 2.8, EB_RY, HALF_PI);
        this.fireT = interval(100);
        break;
      case EN_STEALTH:
        if (!this.ghost()) { ebAim(this.x, this.y + 8, 3.6, EB_DB, -0.12); ebAim(this.x, this.y + 8, 3.6, EB_DB, 0.12); }
        this.fireT = interval(95);
        break;
      case EN_CRUISER:
        this.cnt++;
        if (this.cnt % 3 != 0) {
          for (let i = 0; i < 3; i++) ebAim(this.x, this.y + 20, 4.2 + i * 0.5, EB_PR, 0);
          this.fireT = interval(32);
        } else {
          ebRing(this.x, this.y + 10, 14, 2.6, EB_RY, this.t * 0.05);
          this.fireT = interval(75);
        }
        break;
      case EN_UFO:
        ebRing(this.x, this.y + 8, 8, 2.5, EB_DY, this.t * 0.07);
        this.fireT = interval(105);
        break;
      case EN_WASP:
        ebAim(this.x, this.y + 8, 3.7, EB_DR, -0.08);
        ebAim(this.x, this.y + 8, 3.7, EB_DR, 0.08);
        this.fireT = interval(85);
        break;
      case EN_SQUID:
        ebAng(this.x - 8, this.y + 12, HALF_PI - 0.2, 3.0, EB_RB);
        ebAng(this.x + 8, this.y + 12, HALF_PI + 0.2, 3.0, EB_RB);
        this.fireT = interval(72);
        break;
      case EN_OCTO:
        this.burst++;
        for (let arm = 0; arm < 3; arm++) ebAng(this.x, this.y + 8, this.burst * 0.42 + arm * TWO_PI / 3, 2.6, EB_RG);
        if (this.burst % 10 == 0) this.fireT = interval(90); else this.fireT = interval(7);
        break;
      default:
        this.fireT = 9999;
        break;
    }
  }

  
  damage(d) {
    if (this.dead || this.ghost()) return;
    this.hp -= d;
    this.flash = 3;
    if (this.hp <= 0) this.kill(); else sfx(SF_HIT);
  }

  
  kill() {
    this.dead = true;
    if (this.deco) return;
    scoreKill(EN_PTS[this.type]);
    let big = (this.type == EN_CRUISER);
    fxExplosion(this.x, this.y, big ? 1.8 : 1.0);
    sfx(big ? SF_BIGBOOM : SF_BOOM);
    if (player != null) player.gainEnergy(2.5 + EN_HP[this.type] * 0.25);
    if (big) { shake = max(shake, 8); hitStop = 3; for (let i = 0; i < 4; i++) pickups.push(new Pickup(this.x, this.y, P_ORE, 0)); }
    if (this.drop >= 0) pickups.push(new Pickup(this.x, this.y, this.drop, 0));
    else if (random(1) < 0.30) dropCoin(this.x, this.y);
    if (this.type == EN_SUCKER) ebRing(this.x, this.y, 6, 2.3, EB_RR, random(TWO_PI));
    fxText(this.x, this.y - 20, "+" + (EN_PTS[this.type] * mult()), C_WHITE);
  }

  
  display() {
    let nf = enFrames[this.type];
    let fi = (nf > 1) ? (Math.floor(this.t / 10)) % nf : 0;
    if (this.ghost()) { spr(enGhost[this.type][0], this.x, this.y); return; }
    let im = enImg[this.type][fi];
    if (this.flash > 0 || (this.drop >= 0 && (Math.floor(frameCount / 7)) % 2 == 0)) im = enFlash[this.type][fi];
    spr(im, this.x, this.y);
  }

}

function dropCoin(x, y) {
  let r = random(1);
  let t = (r < 0.70) ? P_COIN_B : (r < 0.93 ? P_COIN_S : P_COIN_G);
  pickups.push(new Pickup(x, y, t, 0));
}

// =============================================================================
//   STAGE SCRIPT
// =============================================================================
class Spawn {

  
  t = 0;
  type = 0;
  mode = 0;
  drop = 0;

  
  x = 0;
  y = 0;
  a = 0;
  b = 0;
  c = 0;

  
  constructor(t, type, mode, x, y, a, b, c) {
    this.t = t; this.type = type; this.mode = mode; this.x = x; this.y = y;
    this.a = a; this.b = b; this.c = c; this.drop = -1;
  }

}

function addSpawn(t, type, mode, x, y, a, b, c) {
  spawns.push(new Spawn(t, type, mode, x, y, a, b, c));
}

function patRow(t, type, n, mode, a, b) {
  for (let i = 0; i < n; i++) addSpawn(t, type, mode, lerp(70, W - 70, (i + 0.5) / n), -30, a, b, i * 0.4);
}
function patColumn(t, type, n, x, mode, a, b) {
  for (let i = 0; i < n; i++) addSpawn(t + i * 16, type, mode, x, -30, a, b, 0);
}
function patVee(t, type, n, a) {
  let cx = random(150, W - 150);
  addSpawn(t, type, 0, cx, -30, a, 0, 0);
  for (let k = 1; k <= Math.floor((n - 1) / 2) + 1 && k * 2 <= n; k++) {
    addSpawn(t, type, 0, cx - k * 50, -30 - k * 36, a, 0, 0);
    addSpawn(t, type, 0, cx + k * 50, -30 - k * 36, a, 0, 0);
  }
}
function patSide(t, type, n, fromLeft, vx, vy) {
  let yy = random(70, 220);
  for (let i = 0; i < n; i++)
    addSpawn(t + i * 18, type, 3, fromLeft ? -30 : W + 30, yy, fromLeft ? vx : -vx, vy, 0);
}
function patHover(t, type, n, hold) {
  for (let i = 0; i < n; i++)
    addSpawn(t + i * 10, type, 2, lerp(110, W - 110, (i + 0.5) / n), -30, 120 + (i % 2) * 55, hold, i);
}
function patChase(t, type, n, spd) {
  for (let i = 0; i < n; i++) addSpawn(t + i * 24, type, 4, random(60, W - 60), -30, spd, 0.035, 0);
}
function patLoop(t, type, n) {
  let cx = random(150, W - 150);
  for (let i = 0; i < n; i++) addSpawn(t + i * 20, type, 5, cx, -90, 1.3, 70, 0);
}

function chooseDrop() {
  let ty = [ P_WEAPON, P_HEART, P_SHIELD, P_HELPER, P_ENERGY, P_RAPID, P_SPIKY, P_INVINC, P_LIFE ];
  let wt = [ 30, 13, 13, 12, 14, 10, 5, 3, 2 ];
  let tot = 0;
  for (let i = 0; i < wt.length; i++) tot += wt[i];
  let r = Math.trunc(random(tot));
  for (let i = 0; i < wt.length; i++) { r -= wt[i]; if (r < 0) return ty[i]; }
  return P_ENERGY;
}

function markCarrier(start, drop) {
  if (start >= spawns.length) return;
  let i = start + Math.trunc(random(spawns.length - start));
  spawns[i].drop = drop;
}

function makeGroup(t, type, prog) {
  let n = 3 + Math.trunc((prog * 3)) + min(loopNo, 2);
  switch (type) {
    case EN_ANT: {
      let f = Math.trunc(random(3));
      if (f == 0) patRow(t, type, n + 1, 1, 2.0, 36);
      else if (f == 1) patColumn(t, type, n + 2, random(110, W - 110), 1, 2.3, (random(1) < 0.5 ? 1 : -1) * 70);
      else patVee(t, type, n + 1, 2.5);
      break;
    }
    case EN_GLIDER:
      if (random(1) < 0.5) patVee(t, type, n, 3.4); else patSide(t, type, n, random(1) < 0.5, 3.2, 1.7);
      break;
    case EN_SAT:     patHover(t, type, 2 + Math.trunc((prog * 1.6)), 420); break;
    case EN_STEALTH:
      if (random(1) < 0.5) patRow(t, type, min(n, 5), 0, 1.7, 0); else patSide(t, type, n, random(1) < 0.5, 2.6, 1.3);
      break;
    case EN_CRUISER: addSpawn(t, type, 2, random(160, W - 160), -40, 140, 600, 0); break;
    case EN_UFO:     patHover(t, type, 2 + Math.trunc((prog * 1.6)), 460); break;
    case EN_WASP: {
      let f = Math.trunc(random(3));
      if (f == 0) patLoop(t, type, n);
      else if (f == 1) patSide(t, type, n, random(1) < 0.5, 3.4, 1.9);
      else patColumn(t, type, n + 1, random(130, W - 130), 1, 2.7, 85);
      break;
    }
    case EN_SUCKER:  patChase(t, type, n, 1.9); break;
    case EN_SQUID:
      if (random(1) < 0.5) patLoop(t, type, n); else patColumn(t, type, n, random(120, W - 120), 1, 2.0, 100);
      break;
    default:         patHover(t, type, 1 + Math.trunc((prog * 1.5)), 540); break;   // octopus
  }
}

function buildStage() {
  spawns.length = 0;
  let th = (stage - 1) % 5;
  let pal = [
    [ EN_ANT, EN_ANT, EN_GLIDER ],
    [ EN_UFO, EN_SAT, EN_STEALTH, EN_GLIDER ],
    [ EN_WASP, EN_SUCKER, EN_ANT, EN_WASP ],
    [ EN_SQUID, EN_OCTO, EN_SUCKER, EN_SQUID ],
    [ EN_STEALTH, EN_UFO, EN_OCTO, EN_WASP, EN_SQUID, EN_GLIDER ]
  ];
  let len = 3300 + loopNo * 200;
  let gap = max(70, 140 - th * 7 - loopNo * 10);
  let t = 90;
  let first = true;
  while (t < len) {
    let type = pal[th][Math.trunc(random(pal[th].length))];
    let start = spawns.length;
    makeGroup(t, type, t / len);
    if (first) { markCarrier(start, P_WEAPON); first = false; }
    else if (random(1) < 0.26) markCarrier(start, chooseDrop());
    t += gap + Math.trunc(random(-20, 40));
  }
  // elites around 40% and 72% of the stage
  for (let e = 0; e < 2; e++) {
    let et = Math.trunc((len * (e == 0 ? 0.40 : 0.72)));
    let guaranteed = (e == 0) ? P_WEAPON : chooseDrop();
    let start = spawns.length;
    if (th == 0) patHover(et, EN_SAT, 2, 520);
    else addSpawn(et, EN_CRUISER, 2, W / 2 + (e == 0 ? -80 : 80), -40, 140, 640, 0);
    markCarrier(start, guaranteed);
  }
  spawns.sort((p, q) => p.t - q.t);
}

function runSpawner() {
  while (spawnIdx < spawns.length && spawns[spawnIdx].t <= stageTime) {
    let s = spawns[spawnIdx];
    let e = new Enemy(s.type, s.x, s.y, s.mode, s.a, s.b, s.drop);
    e.ph = s.c;
    enemies.push(e);
    spawnIdx++;
  }
  // drifting asteroids (storms in some stages)
  asteroidT--;
  if (asteroidT <= 0) {
    let base = [ 80, 260, 210, 280, 190 ];
    let storm = (theme == 0 && stageTime > 1500 && stageTime < 1950)
                 || (theme == 2 && stageTime > 1200 && stageTime < 1500)
                 || (theme == 4 && stageTime > 2000 && stageTime < 2300);
    if (storm && stormT == 0) { stormT = 1; fxText(W / 2, 140, "ASTEROID STORM!", C_ORANGE); sfx(SF_WARN); }
    spawnAsteroid(random(30, W - 30), -70, Math.trunc(random(3)) == 0 ? 0 : Math.trunc(random(1, 3)));
    asteroidT = storm ? 18 : Math.trunc((base[theme] * random(0.7, 1.3)));
  }
}

// =============================================================================
//   ASTEROIDS
// =============================================================================
class Asteroid {

  
  x = 0;
  y = 0;
  vx = 0;
  vy = 0;
  r = 0;
  rot = 0;
  spin = 0;
  hp = 0;

  
  size = 0;
  flash = 0;
  novaMark = 0;

  
  dead = false;
  grey = false;

  
  constructor(x, y, size, vx, vy, grey) {
    this.x = x; this.y = y; this.size = size; this.vx = vx; this.vy = vy; this.grey = grey;
    let rr = [ 38, 19, 13 ];
    let hh = [ 14, 5, 2 ];
    this.r = rr[size];
    this.hp = hh[size] * max(0.8, D_HP[diffSel]);
    this.spin = random(-0.05, 0.05);
    this.rot = random(TWO_PI);
  }

  
  update() {
    this.x += this.vx; this.y += this.vy; this.rot += this.spin;
    if (this.flash > 0) this.flash--;
    if (this.y > H + 90 || this.x < -110 || this.x > W + 110 || this.y < -200) this.dead = true;
  }

  
  damage(d) {
    if (this.dead) return;
    this.hp -= d;
    this.flash = 3;
    if (this.hp <= 0) this.kill(); else sfx(SF_HIT);
  }

  
  kill() {
    this.dead = true;
    addScore(this.size == 0 ? 150 : (this.size == 1 ? 60 : 30));
    fxExplosion(this.x, this.y, this.size == 0 ? 1.5 : (this.size == 1 ? 1.0 : 0.7));
    sfx(SF_BOOM);
    if (this.size < 2) {
      for (let i = 0; i < 2; i++) {
        let a = random(TWO_PI);
        asteroids.push(new Asteroid(this.x + cos(a) * 8, this.y + sin(a) * 8, this.size + 1, this.vx + cos(a) * 1.4, this.vy + sin(a) * 1.4 + 0.3, this.grey));
      }
    }
    if (random(1) < 0.14) pickups.push(new Pickup(this.x, this.y, P_ORE, 0));
    else if (random(1) < 0.25) dropCoin(this.x, this.y);
    if (player != null) player.gainEnergy(this.size == 0 ? 3 : 1);
  }

  
  display() {
    let im = (this.flash > 0) ? (this.grey ? astGreyF[this.size] : astBrownF[this.size]) : (this.grey ? astGrey[this.size] : astBrown[this.size]);
    sprRot(im, this.x, this.y, this.rot);
  }

}

function spawnAsteroid(x, y, size) {
  asteroids.push(new Asteroid(x, y, size, random(-0.8, 0.8), size == 0 ? random(0.9, 1.6) : random(1.4, 2.6), random(1) < 0.5));
}

// =============================================================================
//   PICKUPS
// =============================================================================
class Pickup {

  
  x = 0;
  y = 0;
  vx = 0;
  vy = 0;
  r = 0;

  
  type = 0;
  sub = 0;
  age = 0;

  
  dead = false;

  
  constructor(x, y, type, sub) {
    this.x = x; this.y = y; this.type = type;
    this.sub = (type == P_JEWEL || type == P_ORE) ? Math.trunc(random(6)) : sub;
    this.vx = random(-1.0, 1.0);
    this.vy = -random(1.8, 3.2);
    this.r = (type <= P_COIN_G || type == P_JEWEL || type == P_ORE) ? 12 : 17;
  }

  
  isItem() { return this.type >= P_WEAPON && this.type <= P_LIFE; }

  
  update() {
    this.age++;
    this.vy = min(this.vy + 0.07, this.isItem() ? 1.5 : 1.8);
    this.vx *= 0.985;
    this.x += this.vx; this.y += this.vy;
    if (this.x < 16 || this.x > W - 16) this.vx = -this.vx;
    if (player != null && player.alive) {
      let mr = this.isItem() ? 46 : (player.type == 4 ? 150 : 92);
      let d2 = dist2(this.x, this.y, player.x, player.y);
      let sweep = (state == ST_CLEAR);       // boss down: vacuum up everything on screen
      if ((sweep || d2 < mr * mr) && this.age > 14) {
        let d = sqrt(d2) + 0.001;
        let pull = sweep ? min(d, 9 + stateT * 0.12) : 6.5;
        this.x += (player.x - this.x) / d * pull;
        this.y += (player.y - this.y) / d * pull;
      }
    }
    if (this.y > H + 40) this.dead = true;
  }

  
  collect() {
    this.dead = true;
    let p = player;
    let fxc = 0;
    switch (this.type) {
      case P_COIN_B: coins++; addScore(50);  sfx(SF_COIN); break;
      case P_COIN_S: coins++; addScore(100); sfx(SF_COIN); break;
      case P_COIN_G: coins++; addScore(250); sfx(SF_COIN); break;
      case P_JEWEL:  addScore(1000); sfx(SF_COIN); fxText(this.x, this.y - 14, "+1000", C_PINK); break;
      case P_ORE:    addScore(300);  sfx(SF_COIN); fxText(this.x, this.y - 14, "+300", C_BLUE); break;
      case P_WEAPON:
        if (p.wl < 5) { p.wl++; fxText(this.x, this.y - 20, "WEAPON LV" + p.wl, C_YELLOW); }
        else { addScore(2000); p.gainEnergy(25); fxText(this.x, this.y - 20, "MAX! +2000", C_YELLOW); }
        sfx(SF_POWER); break;
      case P_HEART:
        if (p.hp < p.hpMax) { p.hp++; fxText(this.x, this.y - 20, "HULL +1", C_PINK); }
        else { addScore(1000); fxText(this.x, this.y - 20, "+1000", C_PINK); }
        sfx(SF_POWER); break;
      case P_SHIELD: p.shieldHits = min(3, p.shieldHits + 2); fxText(this.x, this.y - 20, "SHIELD", C_BLUE); sfx(SF_POWER); break;
      case P_SPIKY:  p.spikyT = 660; fxText(this.x, this.y - 20, "SPIKY ARMOR", C_RED); sfx(SF_POWER); break;
      case P_HELPER: p.helperT = 1800; fxText(this.x, this.y - 20, "WINGMEN", C_GRAY); sfx(SF_POWER); break;
      case P_ENERGY: p.gainEnergy(50); fxText(this.x, this.y - 20, "ENERGY +50", C_PURPLE); sfx(SF_POWER); break;
      case P_RAPID:  p.rapidT = 900; fxText(this.x, this.y - 20, "RAPID FIRE", C_ORANGE); sfx(SF_POWER); break;
      case P_INVINC: p.invincT = 420; fxText(this.x, this.y - 20, "INVINCIBLE", C_YELLOW); sfx(SF_POWER); break;
      case P_LIFE:   p.lives = min(9, p.lives + 1); fxText(this.x, this.y - 20, "1UP!", C_GREEN); sfx(SF_POWER); break;
    }
    if (this.type <= P_COIN_G) comboT = max(comboT, 80);
    fxSpark(this.x, this.y, (this.type == P_WEAPON) ? 0 : 1, 4);
  }

  
  display() {
    let fr = pkImg[this.type];
    let im;
    if (this.type == P_JEWEL || this.type == P_ORE) im = fr[this.sub];
    else im = fr[(fr.length > 1) ? (Math.floor(this.age / 6)) % fr.length : 0];
    let by = this.isItem() ? sin(this.age * 0.1) * 3 : 0;
    if (this.isItem() && (Math.floor(frameCount / 8)) % 2 == 0) {
      noFill(); strokeC(255, 255, 255, 120); strokeWeight(2);
      rect(round(this.x) - 20, round(this.y + by) - 20, 40, 40);
      noStroke();
    }
    spr(im, this.x, this.y + by);
  }

}

// =============================================================================
//   HAZARDS  (lightning columns)
// =============================================================================
class Hazard {

  
  x = 0;
  w = 34;

  
  t = 0;
  warn = 0;
  dur = 0;

  
  dead = false;

  
  constructor(x, warn, dur) { this.x = x; this.warn = warn; this.dur = dur; }

  
  active() { return this.t > this.warn; }

  
  update() { this.t++; if (this.t > this.warn + this.dur) this.dead = true; }

  
  hits(px, py, r) { return this.active() && abs(px - this.x) < this.w / 2 + r; }

  
  display() {
    if (!this.active()) {
      if ((Math.floor(this.t / 3)) % 2 == 0) { fillC(255, 90, 90, 170); rect(round(this.x) - 2, 0, 4, H); }
      return;
    }
    fillC(C_BLUE, 90);
    rect(round(this.x - this.w / 2), 0, round(this.w), H);
    for (let yy = 24, i = 0; yy < H + 48; yy += 48, i++)
      spr(imgLight[(Math.floor(frameCount / 3) + i) % 3 == 0 ? 2 : 0][(Math.floor(frameCount / 2) + i) % 3], this.x, yy);
  }

}

// =============================================================================
//   BOSSES
// =============================================================================
let BOSS_HP = [ 1300, 1600, 1900, 2200, 2700 ];

class Boss {

  
  type = 0;
  t = 0;
  pt = 0;
  phase = 0;
  shieldT = 0;
  flash = 0;
  dying = 0;
  novaMark = 0;

  
  x = W / 2;
  y = -130;
  hp = 0;
  maxHp = 0;
  baseY = 0;

  
  entered = false;

  // generic state
  
  dashS = 0;
  dashT = 0;

  
  dashX = 0;
  spA = 0;

  // mothership glove
  
  gS = 0;

  
  gx = 0;
  gy = 0;
  gAng = 0;
  gLen = 0;

  // goddess halos
  
  hA = 0;

  
  constructor(type) {
    this.type = type;
    this.maxHp = BOSS_HP[type] * hpMul();
    this.hp = this.maxHp;
    this.baseY = (type == 4) ? 190 : 170;
    this.shieldT = 999;
    sfx(SF_WARN);
  }

  
  alive() { return this.hp > 0 && this.dying == 0; }

  
  hits(px, py, r) {
    let rx = 64 + r, ry = 56 + r;
    let dx = (px - this.x) / rx, dy = (py - this.y) / ry;
    return dx * dx + dy * dy < 1;
  }

  
  touch(px, py, r) {
    if (!this.alive() || !this.entered) return false;
    if (this.hits(px, py, r)) return true;
    if (this.type == 1 && this.gS != 0 && dist2(px, py, this.gx, this.gy) < sq(24 + r)) return true;
    if (this.type == 4) {
      let n = this.haloCount();
      for (let i = 0; i < n; i++) {
        let a = this.hA + TWO_PI * i / n;
        if (dist2(px, py, this.x + cos(a) * 108, this.y + sin(a) * 100) < sq(17 + r)) return true;
      }
    }
    return false;
  }

  
  haloCount() { return 4 + this.phase * 2; }

  
  haloBlock(px, py, r) {
    if (this.type != 4 || !this.entered || this.dying > 0) return false;
    let n = this.haloCount();
    for (let i = 0; i < n; i++) {
      let a = this.hA + TWO_PI * i / n;
      if (dist2(px, py, this.x + cos(a) * 108, this.y + sin(a) * 100) < sq(18 + r)) return true;
    }
    return false;
  }

  
  damage(d) {
    if (!this.alive() || this.shieldT > 0 || !this.entered) return;
    this.hp -= d;
    this.flash = 2;
    if (player != null) player.gainEnergy(d * 0.012);
    if (this.hp <= 0) { this.startDying(); return; }
    let np = (this.hp > this.maxHp * 0.66) ? 0 : (this.hp > this.maxHp * 0.33 ? 1 : 2);
    if (np > this.phase) {
      this.phase = np;
      this.pt = 0; this.dashS = 0; this.gS = 0;
      this.shieldT = 80;
      clearBullets(true);
      hazards.length = 0;
      shake = 10; flashT = 6; flashCol = 0xFFFFFFFF;
      fxRing(this.x, this.y, 160, C_WHITE, 24);
      sfx(SF_BIGBOOM);
      fxText(this.x, this.y + 80, "PHASE " + (this.phase + 1), C_ORANGE);
    }
    if (frameCount % 4 == 0) sfx(SF_HIT);
  }

  
  startDying() {
    this.hp = 0; this.dying = 1;
    clearBullets(true);
    hazards.length = 0;
    sfx(SF_BIGBOOM);
    hitStop = 8; shake = 14; flashT = 8; flashCol = 0xFFFFFFFF;
    for (let i = enemies.length - 1; i >= 0; i--) { let e = enemies[i]; if (!e.deco) e.damage(999); }
  }

  
  update() {
    this.t++;
    if (this.flash > 0) this.flash--;
    if (this.dying > 0) { this.updateDying(); return; }
    if (!this.entered) {
      this.y += 2.2;
      if (this.y >= this.baseY) { this.y = this.baseY; this.entered = true; this.shieldT = 45; }
      return;
    }
    if (this.shieldT > 0) this.shieldT--;
    this.pt++;
    let atk = this.shieldT <= 0 && player != null && player.alive;
    switch (this.type) {
      case 0: this.updGlider(atk); break;
      case 1: this.updMother(atk); break;
      case 2: this.updWasp(atk); break;
      case 3: this.updKraken(atk); break;
      default: this.updGoddess(atk); break;
    }
  }

  
  updateDying() {
    this.dying++;
    shake = max(shake, 5);
    if (this.dying % 5 == 0) {
      fxExplosion(this.x + random(-70, 70), this.y + random(-60, 60), 1.4);
      sfx(SF_BOOM);
    }
    if (this.dying >= 130) this.finish();
  }

  
  finish() {
    for (let i = 0; i < 4; i++) fxExplosionBig(this.x + random(-50, 50), this.y + random(-40, 40));
    for (let i = 0; i < 10; i++) pickups.push(new Pickup(this.x + random(-40, 40), this.y + random(-30, 30), P_JEWEL, 0));
    for (let i = 0; i < 12; i++) dropCoin(this.x + random(-50, 50), this.y + random(-30, 30));
    pickups.push(new Pickup(this.x, this.y, P_HEART, 0));
    pickups.push(new Pickup(this.x + 20, this.y, P_ENERGY, 0));
    bossBonus = 5000 + 2500 * stage;
    hpBonus = (player != null && player.alive) ? player.hp * 1000 : 0;
    clearBonus = (stageDamageTaken == 0) ? 10000 : 0;
    addScore(bossBonus + hpBonus + clearBonus);
    scoreKill(3000);
    flashT = 14; flashCol = 0xFFFFFFFF;
    hitStop = 6;
    sfx(SF_CLEAR);
    clearBullets(true);
    state = ST_CLEAR; stateT = 0;
    saveHiScore();
    boss = null;
  }

  // --------------------------------------------------------- shared dash move
  
  dashLogic(every, minPhase, ringN) {
    if (this.dashS == 0) {
      if (this.phase >= minPhase && this.pt > 60 && this.pt % every == 0) { this.dashS = 1; this.dashT = 0; }
      return;
    }
    this.dashT++;
    if (this.dashS == 1) {
      if (this.dashT == 1) this.dashX = (player != null) ? player.x : W / 2;
      this.x += (this.dashX - this.x) * 0.1;
      if (this.dashT > 42) { this.dashS = 2; this.dashT = 0; }
    } else if (this.dashS == 2) {
      this.y += 17;
      if (this.y >= 520) {
        this.y = 520;
        ebRing(this.x, this.y, ringN, 3.0, EB_DR, 0);
        ebRing(this.x, this.y, ringN, 2.0, EB_RY, PI / ringN);
        shake = 7;
        this.dashS = 3; this.dashT = 0;
      }
    } else {
      this.y -= 6;
      if (this.y <= this.baseY) { this.y = this.baseY; this.dashS = 0; }
    }
  }

  
  drift(tx, ty) {
    if (this.dashS == 0) {
      this.x += (tx - this.x) * 0.05;
      this.y += (ty - this.y) * 0.08;
    }
    return 0;
  }

  // ------------------------------------------------------------- 0 GLIDER
  
  throwAxes(n) {
    for (let i = 0; i < n; i++) {
      let side = (i % 2 == 0) ? -1 : 1;
      let a = ebAng(this.x + side * 30, this.y + 30, HALF_PI, 1, EB_AXE);
      let sp = bspd();
      a.vx = side * (3.2 + i * 0.5) * sp;
      a.vy = (2.2 + i * 0.2) * sp;
      a.curve = -side * 0.013;
      a.solid = true;
      a.life = 420;
    }
  }

  
  updGlider(atk) {
    this.drift(W / 2 + sin(this.t * 0.017) * (this.phase == 2 ? 140 : 170), this.baseY + sin(this.t * 0.03) * 14);
    if (!atk) return;
    if (this.phase == 0) {
      if (this.pt % 55 == 0) { for (let i = -1; i <= 1; i++) ebAim(this.x, this.y + 40, 3.4, EB_RR, i * 0.2); }
      if (this.pt % 170 == 90) this.throwAxes(2);
    } else if (this.phase == 1) {
      if (this.pt % 75 == 0) ebFan(this.x, this.y + 40, 7, 1.5, 3.0, EB_DR, HALF_PI);
      if (this.pt % 70 == 35) { for (let i = -1; i <= 1; i++) ebAim(this.x, this.y + 40, 3.8, EB_RR, i * 0.14); }
      if (this.pt % 140 == 100) this.throwAxes(2);
    } else {
      if (this.pt % 50 == 0) ebFan(this.x, this.y + 40, 5, 1.2, 3.3, EB_DR, aimAng(this.x, this.y));
      if (this.pt % 120 == 60) this.throwAxes(3);
      this.dashLogic(230, 2, 12);
    }
  }

  // ------------------------------------------------------------ 1 MOTHERSHIP
  
  updMother(atk) {
    this.drift(W / 2 + sin(this.t * 0.014) * 150, this.baseY + sin(this.t * 0.035) * 10);
    // glove state machine
    if (this.gS == 0) { this.gx = this.x; this.gy = this.y + 58; }
    else if (this.gS == 1) {
      this.gLen += 11;
      this.gx = this.x + cos(this.gAng) * this.gLen; this.gy = this.y + 58 + sin(this.gAng) * this.gLen;
      if (this.gLen > 430 || this.gx < 0 || this.gx > W || this.gy > H) this.gS = 2;
    } else {
      this.gLen -= 8;
      this.gx = this.x + cos(this.gAng) * this.gLen; this.gy = this.y + 58 + sin(this.gAng) * this.gLen;
      if (this.gLen <= 0) { this.gS = 0; this.gLen = 0; }
    }
    if (!atk) return;
    let every = (this.phase == 0) ? 210 : (this.phase == 1 ? 165 : 125);
    if (this.gS == 0 && this.pt % every == 80) { this.gS = 1; this.gLen = 0; this.gAng = aimAng(this.x, this.y + 58); }
    if (this.phase == 0) {
      if (this.pt % 90 == 0) ebRing(this.x, this.y + 30, 12, 2.5, EB_DY, this.pt * 0.03);
    } else if (this.phase == 1) {
      if (this.pt % 110 == 0) ebRing(this.x, this.y + 30, 14, 2.5, EB_DY, this.pt * 0.03);
      if (this.pt % 240 < 110 && this.pt % 5 == 0) {
        this.spA += 0.38;
        ebAng(this.x, this.y + 30, this.spA, 2.7, EB_RR);
        ebAng(this.x, this.y + 30, this.spA + PI, 2.7, EB_RR);
      }
    } else {
      if (this.pt % 100 == 0) ebRing(this.x, this.y + 30, 16, 2.6, EB_DY, this.pt * 0.03);
      if (this.pt % 200 < 100 && this.pt % 5 == 0) {
        this.spA += 0.31;
        for (let i = 0; i < 3; i++) ebAng(this.x, this.y + 30, this.spA + i * TWO_PI / 3, 2.8, EB_RR);
      }
      if (this.pt % 60 == 30) ebAim(this.x, this.y + 40, 4.2, EB_PR, 0);
    }
  }

  // --------------------------------------------------------------- 2 WASP
  
  summonWasps() {
    enemies.push(new Enemy(EN_WASP, -30, 150, 3, 3.2, 1.6, -1));
    enemies.push(new Enemy(EN_WASP, W + 30, 190, 3, -3.2, 1.6, -1));
  }

  
  updWasp(atk) {
    this.drift(W / 2 + sin(this.t * 0.022) * 190, this.baseY + sin(this.t * 0.05) * 18);
    if (!atk) return;
    if (this.phase == 0) {
      if (this.pt % 55 == 0) { for (let i = -1; i <= 1; i++) ebAim(this.x, this.y + 40, 5.0, EB_STING, i * 0.13); }
      if (this.pt % 280 == 200) this.summonWasps();
    } else if (this.phase == 1) {
      if (this.pt % 60 == 0) { for (let i = -1; i <= 1; i++) ebAim(this.x, this.y + 40, 5.2, EB_STING, i * 0.13); }
      if (this.pt % 100 == 50) ebFan(this.x, this.y + 40, 5, 1.4, 3.2, EB_DR, HALF_PI);
      if (this.pt % 230 == 160) this.summonWasps();
      this.dashLogic(320, 1, 12);
    } else {
      if (this.pt % 42 == 0) ebFan(this.x, this.y + 40, 5, 0.9, 5.2, EB_STING, aimAng(this.x, this.y));
      if (this.pt % 95 == 40) ebRing(this.x, this.y + 30, 14, 2.7, EB_DR, this.pt * 0.05);
      if (this.pt % 200 == 140) this.summonWasps();
      this.dashLogic(220, 2, 14);
    }
  }

  // ------------------------------------------------------------- 3 KRAKEN
  
  bubbles(n, spread, burstN) {
    for (let i = 0; i < n; i++) {
      let a = HALF_PI - spread / 2 + (n == 1 ? spread / 2 : spread * i / (n - 1));
      let b = ebAng(this.x, this.y + 40, a, 1.5, EB_BUBL);
      b.burstT = 70 + Math.trunc(random(35));
      b.burstN = burstN;
    }
  }

  
  updKraken(atk) {
    this.drift(W / 2 + sin(this.t * 0.013) * 170, this.baseY + sin(this.t * 0.026) * 28);
    if (!atk) return;
    if (this.phase == 0) {
      if (this.pt % 80 == 0) this.bubbles(3, 0.9, 8);
      if (this.pt % 220 >= 120 && this.pt % 220 < 160 && this.pt % 5 == 0) ebAim(this.x, this.y + 40, 3.5, EB_RB, random(-0.1, 0.1));
    } else if (this.phase == 1) {
      if (this.pt % 65 == 0) this.bubbles(4, 1.2, 10);
      if (this.pt % 180 >= 90 && this.pt % 180 < 140 && this.pt % 4 == 0) ebAim(this.x, this.y + 40, 3.7, EB_RB, random(-0.14, 0.14));
    } else {
      if (this.pt % 58 == 0) this.bubbles(5, 1.5, 12);
      if (this.pt % 6 == 0 && this.pt % 240 < 120) {
        this.spA += 0.33;
        ebAng(this.x, this.y + 40, this.spA, 2.9, EB_RB);
        ebAng(this.x, this.y + 40, this.spA + PI, 2.9, EB_RB);
      }
      if (this.pt % 90 == 45) ebAim(this.x, this.y + 40, 4.0, EB_PB, 0);
    }
  }

  // ----------------------------------------------------------- 4 GODDESS
  
  columns(n, aimed) {
    for (let i = 0; i < n; i++) {
      let cx = (aimed && i == 0 && player != null) ? player.x : random(40, W - 40);
      hazards.push(new Hazard(cx, 55, 32));
    }
  }

  
  updGoddess(atk) {
    this.hA += (this.phase == 0) ? 0.022 : (this.phase == 1 ? 0.034 : 0.047);
    this.drift(W / 2 + sin(this.t * 0.012) * 150, this.baseY + sin(this.t * 0.03) * 14);
    if (!atk) return;
    let n = this.haloCount();
    if (this.pt % 120 == 60) {
      for (let i = 0; i < n; i += 2) {
        let a = this.hA + TWO_PI * i / n;
        ebAim(this.x + cos(a) * 108, this.y + sin(a) * 100, 3.2, EB_RY, 0);
      }
    }
    if (this.phase == 0) {
      if (this.pt % 240 < 130 && this.pt % 6 == 0) { this.spA += 0.36; ebAng(this.x, this.y + 30, this.spA, 2.7, EB_RW); ebAng(this.x, this.y + 30, this.spA + PI, 2.7, EB_RW); }
      if (this.pt % 110 == 0) ebRing(this.x, this.y + 30, 14, 2.4, EB_DY, this.pt * 0.04);
      if (this.pt % 260 == 100) this.columns(2, true);
    } else if (this.phase == 1) {
      if (this.pt % 200 < 120 && this.pt % 5 == 0) { this.spA += 0.33; for (let i = 0; i < 3; i++) ebAng(this.x, this.y + 30, this.spA + i * TWO_PI / 3, 2.8, EB_RW); }
      if (this.pt % 90 == 0) ebRing(this.x, this.y + 30, 18, 2.5, EB_DY, this.pt * 0.04);
      if (this.pt % 200 == 90) this.columns(3, true);
    } else {
      if (this.pt % 180 < 100 && this.pt % 5 == 0) { this.spA += 0.27; for (let i = 0; i < 4; i++) ebAng(this.x, this.y + 30, this.spA + i * HALF_PI, 2.9, EB_RW); }
      if (this.pt % 85 == 0) ebRing(this.x, this.y + 30, 20, 2.6, EB_DY, this.pt * 0.04);
      if (this.pt % 70 == 35) ebFan(this.x, this.y + 30, 5, 0.8, 4.0, EB_PR, aimAng(this.x, this.y));
      if (this.pt % 170 == 80) this.columns(4, true);
    }
  }

  // ------------------------------------------------------------- drawing
  
  display() {
    let dx = (this.dying > 0) ? random(-4, 4) : 0;
    let fi = (bossFrames[this.type] > 1) ? (Math.floor(this.t / 10)) % bossFrames[this.type] : 0;
    // mothership chain + glove behind the body
    if (this.type == 1) {
      let ax = this.x, ay = this.y + 58;
      let gx2 = (this.gS == 0) ? this.x : this.gx, gy2 = (this.gS == 0) ? this.y + 58 : this.gy;
      let d = dist(ax, ay, gx2, gy2);
      let links = Math.trunc((d / 22));
      for (let i = 1; i < links; i++) spr(imgChain, lerp(ax, gx2, i / links), lerp(ay, gy2, i / links));
      spr(imgGlove, gx2, gy2);
    }
    let im = bossImg[this.type][fi];
    if ((this.flash > 0 && this.t % 2 == 0) || (this.dying > 0 && (Math.floor(this.dying / 3)) % 2 == 0)) im = bossFlash[this.type][fi];
    if (this.type == 4 && this.entered && this.dying == 0) {
      // soft halo glow behind the goddess
      noFill(); strokeC(255, 205, 76, 60); strokeWeight(6);
      ellipse(round(this.x), round(this.y), 190 + sin(this.t * 0.1) * 6, 190 + sin(this.t * 0.1) * 6);
      noStroke();
    }
    if (this.dashS == 1 && (Math.floor(this.t / 3)) % 2 == 0) im = bossFlash[this.type][fi];
    spr(im, this.x + dx, this.y);
    if (this.type == 4 && this.dying == 0) {
      let n = this.haloCount();
      for (let i = 0; i < n; i++) {
        let a = this.hA + TWO_PI * i / n;
        spr(imgHalo, this.x + cos(a) * 108, this.y + sin(a) * 100);
      }
    }
    if (this.shieldT > 0 && this.dying == 0 && (this.shieldT > 30 || (Math.floor(this.t / 3)) % 2 == 0)) spr(imgBossShield, this.x, this.y);
  }

}

// =============================================================================
//   EFFECTS
// =============================================================================
let SPARK_COL = [ 0xFFFFCD4C, 0xFFFFFFFF, 0xFFDF2540, 0xFF4EA8E8, 0xFF79B359, 0xFF9366CD ];

class FX {

  
  kind = 0;
  t = 0;
  life = 0;
  col = 0;
  ci = 0;

  
  x = 0;
  y = 0;
  vx = 0;
  vy = 0;
  grav = 0;
  r1 = 0;
  sz = 0;
  x2 = 0;
  y2 = 0;

  
  s = null;

  
  fr = null;

  
  bx = null;
  by = null;

  
  dead = false;

  
  update() {
    this.t++;
    if (this.t >= this.life) { this.dead = true; return; }
    this.x += this.vx; this.y += this.vy;
    this.vy += this.grav;
  }

  
  display() {
    let k = this.t / this.life;
    switch (this.kind) {
      case 0: {
        let fi = min(this.fr.length - 1, Math.trunc((k * this.fr.length)));
        spr(this.fr[fi], this.x, this.y);
        break;
      }
      case 1: {
        fillC((this.col & 0xFFFFFF) | (Math.trunc((255 * (1 - k))) << 24));
        let z = (k < 0.6) ? Math.trunc(this.sz) : max(3, Math.trunc(this.sz) - 3);
        rect(round(this.x), round(this.y), z, z);
        break;
      }
      case 2: {
        let a = Math.trunc((255 * constrain(2 - k * 2, 0, 1)));
        textFont(fnt); textSize(15); textAlign(CENTER, CENTER);
        fillC(0, 0, 0, a * 0.7); text(this.s, round(this.x) + 1, round(this.y) + 1);
        fillC((this.col & 0xFFFFFF) | (a << 24)); text(this.s, round(this.x), round(this.y));
        break;
      }
      case 3: {
        let rr = this.r1 * (0.25 + 0.75 * sqrt(k));
        noFill();
        strokeC((this.col & 0xFFFFFF) | (Math.trunc((230 * (1 - k))) << 24));
        strokeWeight(6 * (1 - k) + 2);
        ellipse(round(this.x), round(this.y), rr * 2, rr * 2);
        noStroke();
        break;
      }
      case 4: {
        noFill();
        let c = SPARK_COL[this.ci == 0 ? 3 : this.ci];
        let al = 255 * (1 - k);
        for (let pass = 0; pass < 2; pass++) {
          strokeC(pass == 0 ? ((c & 0xFFFFFF) | ((Math.trunc(al)) << 24)) : (0xFFFFFF | ((Math.trunc(al)) << 24)));
          strokeWeight(pass == 0 ? 9 : 3);
          beginShape();
          for (let i = 0; i < this.bx.length; i++) vertex(round(this.bx[i]), round(this.by[i]));
          endShape();
        }
        noStroke();
        break;
      }
      default: {
        let fi = min(this.fr.length - 1, Math.trunc((k * this.fr.length)));
        spr(this.fr[fi], this.x, this.y);
        break;
      }
    }
  }

}

function addFX(f) { if (fxs.length < 450) fxs.push(f); }

function fxExplosion(x, y, sc) {
  let f = new FX();
  f.kind = 0; f.x = x; f.y = y; f.life = 22;
  f.fr = (sc >= 1.3) ? imgExpBig : imgExp;
  addFX(f);
  fxSpark(x, y, Math.trunc(random(3)) == 0 ? 2 : 0, Math.trunc((4 + sc * 3)));
  if (sc >= 1.0 && random(1) < 0.5) fxSmoke(x + random(-8, 8), y + random(-8, 8));
}

function fxExplosionBig(x, y) {
  for (let i = 0; i < 5; i++) {
    let f = new FX();
    f.kind = 0; f.x = x + random(-30, 30); f.y = y + random(-30, 30);
    f.life = 20 + i * 4; f.fr = imgExpBig;
    addFX(f);
  }
  fxRing(x, y, 120, C_ORANGE, 26);
  fxSpark(x, y, 0, 18);
  fxSpark(x, y, 2, 10);
}

function fxSpark(x, y, ci, n) {
  for (let i = 0; i < n; i++) {
    let f = new FX();
    f.kind = 1; f.x = x; f.y = y;
    let a = random(TWO_PI), sp = random(0.8, 4.6);
    f.vx = cos(a) * sp; f.vy = sin(a) * sp;
    f.grav = 0.04;
    f.life = 14 + Math.trunc(random(14));
    f.col = SPARK_COL[ci % 6];
    f.sz = (random(1) < 0.4) ? 6 : 3;
    addFX(f);
  }
}

function fxText(x, y, s, c) {
  let f = new FX();
  f.kind = 2; f.x = constrain(x, 60, W - 60); f.y = y; f.vy = -0.7; f.life = 55; f.s = s; f.col = c;
  addFX(f);
}

function fxRing(x, y, r1, c, life) {
  let f = new FX();
  f.kind = 3; f.x = x; f.y = y; f.r1 = r1; f.col = c; f.life = life;
  addFX(f);
}

function fxSmoke(x, y) {
  let f = new FX();
  f.kind = 5; f.x = x; f.y = y; f.vy = 0.3; f.life = 14; f.fr = [ imgSmoke[0], imgSmoke[1] ];
  addFX(f);
}

function fxBolt(x1, y1, x2, y2, ci) {
  let f = new FX();
  f.kind = 4; f.life = 16; f.ci = ci;
  let n = 9;
  f.bx = new Array(n + 1).fill(0); f.by = new Array(n + 1).fill(0);
  for (let i = 0; i <= n; i++) {
    let k = i / n;
    let off = (i == 0 || i == n) ? 0 : random(-16, 16);
    f.bx[i] = lerp(x1, x2, k) + off;
    f.by[i] = lerp(y1, y2, k) + off * 0.6;
  }
  addFX(f);
  fxSpark(x2, y2, 3, 6);
}

// =============================================================================
//   BACKGROUND STARS
// =============================================================================
class Star {

  
  x = 0;
  y = 0;
  s = 0;

  
  layer = 0;
  ci = 0;

  
  constructor(init) {
    this.x = random(W);
    this.y = init ? random(H) : -10;
    this.layer = Math.trunc(random(3));
    this.s = [ 0.7, 1.5, 2.9 ][this.layer] * random(0.85, 1.2);
    this.ci = Math.trunc(random(4));
  }

  
  update() {
    let f = (state == ST_INTRO || state == ST_CLEAR || state == ST_WIN) ? 6 : 1;
    this.y += this.s * f;
    if (this.y > H + 12) { this.y = -12 - random(30); this.x = random(W); }
  }

  
  display() {
    let f = (state == ST_INTRO || state == ST_CLEAR || state == ST_WIN) ? 6 : 1;
    let cs = [ 0xFFABB9C3, 0xFF4EA8E8, 0xFFFFFFFF, 0xFFFFCD4C ];
    if (this.layer == 0) { fillC(cs[this.ci], 110); rect(round(this.x), round(this.y), 3, 3); }
    else if (this.layer == 1) { fillC(cs[this.ci], 190); rect(round(this.x), round(this.y), 3, Math.trunc((3 + this.s * (f - 1) * 1.4))); }
    else {
      if (f > 1) { fillC(255, 255, 255, 150); rect(round(this.x), round(this.y), 3, Math.trunc((this.s * f * 1.6))); }
      else spr((this.ci % 2 == 0) ? imgStarDot0 : imgStarDot1, this.x, this.y);
    }
  }

}

// =============================================================================
//   RENDER
// =============================================================================
function render() {
  drawBg();
  for (let i = 0; i < stars.length; i++) stars[i].display();

  push();
  if (shake > 0) translate(random(-shake, shake), random(-shake, shake));
  if (state == ST_TITLE) {
    for (let i = 0; i < enemies.length; i++) enemies[i].display();
  } else {
    for (let i = 0; i < asteroids.length; i++) asteroids[i].display();
    for (let i = 0; i < pickups.length; i++) pickups[i].display();
    for (let i = 0; i < hazards.length; i++) hazards[i].display();
    for (let i = 0; i < enemies.length; i++) enemies[i].display();
    if (boss != null) boss.display();
    for (let i = 0; i < pbs.length; i++) pbs[i].display();
    if (player != null) player.display();
    for (let i = 0; i < ebs.length; i++) ebs[i].display();
  }
  for (let i = 0; i < fxs.length; i++) fxs[i].display();
  pop();

  if (flashT > 0) { fillC((flashCol & 0xFFFFFF) | (min(255, flashT * 28) << 24)); rect(0, 0, W, H); }

  if (state == ST_TITLE) drawTitle();
  else { drawHUD(); drawOverlays(); }
}

// =============================================================================
//   HUD
// =============================================================================
function drawHUD() {
  let p = player;
  if (p == null) return;
  // top bar
  fillC(0, 0, 0, 120); rect(0, 0, W, 46);
  txt("SCORE", 12, 12, 12, C_GRAY, LEFT);
  txt(nf(score, 8), 12, 31, 20, C_WHITE, LEFT);
  txt("STAGE " + stage, W / 2, 12, 12, C_YELLOW, CENTER);
  txt("HI " + nf(max(hiScore, score), 8), W / 2, 31, 14, C_GRAY, CENTER);
  spr(imgCoinIcon, W - 128, 14);
  txt("x" + coins, W - 112, 14, 14, C_YELLOW, LEFT);
  if (combo > 1) {
    let m = mult();
    txt("COMBO " + combo + "  x" + m, W - 10, 31, 14, m >= 8 ? C_ORANGE : (m >= 4 ? C_YELLOW : C_WHITE), RIGHT);
    fillC(C_DGRAY); rect(W - 130, 40, 120, 4);
    fillC(C_ORANGE); rect(W - 130, 40, round(120 * comboT / 150.0), 4);
  }

  // boss bar
  if (boss != null && boss.entered && boss.dying == 0) {
    let k = constrain(boss.hp / boss.maxHp, 0, 1);
    txt(BOSS_NAME[boss.type], W / 2, 60, 14, C_WHITE, CENTER);
    fillC(0, 0, 0, 170); rect(W / 2 - 176, 70, 352, 14);
    fillC(boss.shieldT > 0 ? C_BLUE : C_RED); rect(W / 2 - 172, 73, round(344 * k), 8);
    fillC(C_WHITE, 160); rect(W / 2 - 172 + round(344 * 0.33), 70, 2, 14); rect(W / 2 - 172 + round(344 * 0.66), 70, 2, 14);
  }

  // bottom bar
  fillC(0, 0, 0, 120); rect(0, H - 62, W, 62);
  for (let i = 0; i < p.hpMax; i++) spr(i < p.hp ? imgHeart : imgHeartEmpty, 24 + i * 30, H - 20);
  spr(imgLifeIcon, 20, H - 46);
  txt("x" + max(0, p.lives), 38, H - 46, 14, C_WHITE, LEFT);
  txt(SHIP_NAME[p.type], 76, H - 46, 12, C_GRAY, LEFT);

  // weapon level pips
  txt("WEAPON", W / 2 - 40, H - 46, 12, C_GRAY, CENTER);
  for (let i = 0; i < 5; i++) { fillC(i < p.wl ? C_YELLOW : C_DGRAY); rect(W / 2 + 4 + i * 14, H - 52, 10, 12); }
  // status icons with timers
  let sx = 214;
  sx = statusIcon(sx, P_SHIELD, p.shieldHits > 0 ? 1.0 : 0, p.shieldHits > 1 ? "x" + p.shieldHits : "");
  sx = statusIcon(sx, P_SPIKY, p.spikyT / 660.0, "");
  sx = statusIcon(sx, P_RAPID, p.rapidT / 900.0, "");
  sx = statusIcon(sx, P_HELPER, p.helperT / 1800.0, "");
  sx = statusIcon(sx, P_INVINC, p.invincT / 420.0, "");

  // skill gauge
  let gi = round(constrain(p.energy, 0, 100) / 100.0 * 16);
  spr(imgGauge[gi], W - 44, H - 34);
  let ready = p.energy >= 100;
  txt("X", W - 44, H - 34, 18, ready ? ((Math.floor(frameCount / 6)) % 2 == 0 ? C_YELLOW : C_WHITE) : C_DGRAY, CENTER);
  if (ready) txt("SKILL READY", W - 88, H - 34, 12, C_YELLOW, RIGHT);
  else txt(SHIP_SKILL[p.type], W - 88, H - 34, 10, C_DGRAY, RIGHT);
}

function statusIcon(sx, type, frac, label) {
  if (frac <= 0) return sx;
  spr(pkImg[type][0], sx, H - 22);
  if (label.length > 0) txt(label, sx + 10, H - 36, 11, C_WHITE, LEFT);
  fillC(C_DGRAY); rect(sx - 14, H - 6, 28, 4);
  fillC(C_GREEN); rect(sx - 14, H - 6, round(28 * min(1, frac)), 4);
  return sx + 38;
}

// =============================================================================
//   OVERLAYS
// =============================================================================
function banner(y, h, c, a) {
  fillC((c & 0xFFFFFF) | (a << 24));
  rect(0, round(y), W, round(h));
}

function drawOverlays() {
  switch (state) {
    case ST_INTRO: {
      let k = stateT / 150.0;
      let a = Math.trunc((255 * constrain(min(k * 6, (1 - k) * 6), 0, 1)));
      let slide = (1 - constrain(k * 6, 0, 1)) * 120;
      banner(250, 110, C_BLACK, a / 2);
      fillC(255, 255, 255, a);
      txt("STAGE " + stage, W / 2 - slide, 290, 44, C_YELLOW, CENTER);
      txt(STAGE_NAME[theme], W / 2 + slide, 330, 20, C_WHITE, CENTER);
      if (loopNo > 0) txt("LOOP " + (loopNo + 1), W / 2, 262, 12, C_ORANGE, CENTER);
      break;
    }
    case ST_WARN: {
      let on = (Math.floor(stateT / 10)) % 2 == 0;
      let a = on ? 150 : 40;
      banner(150, 36, C_RED, a); banner(H - 230, 36, C_RED, a);
      banner(290, 120, C_BLACK, 130);
      if (on) txt("WARNING", W / 2, 330, 56, C_RED, CENTER);
      txt(BOSS_NAME[theme], W / 2, 384, 20, C_WHITE, CENTER);
      break;
    }
    case ST_CLEAR: {
      banner(210, 280, C_BLACK, 150);
      txt("STAGE CLEAR", W / 2, 250, 40, C_YELLOW, CENTER);
      if (stateT > 40)  clearLine(300, "BOSS BONUS", bossBonus);
      if (stateT > 70)  clearLine(332, "HULL BONUS", hpBonus);
      if (stateT > 100) clearLine(364, "NO DAMAGE BONUS", clearBonus);
      if (stateT > 140) clearLine(410, "SCORE", score);
      if (stateT > 150 && (Math.floor(stateT / 20)) % 2 == 0) txt("PRESS ENTER", W / 2, 462, 14, C_GRAY, CENTER);
      break;
    }
    case ST_OVER: {
      let k = constrain(stateT / 40.0, 0, 1);
      banner(190, 330, C_BLACK, Math.trunc((170 * k)));
      if (stateT > 15) {
        txt("GAME OVER", W / 2, 240, 52, C_RED, CENTER);
        txt("SCORE  " + nf(score, 8), W / 2, 300, 22, C_WHITE, CENTER);
        txt("BEST   " + nf(hiScore, 8), W / 2, 332, 18, C_YELLOW, CENTER);
        if (newHi && (Math.floor(stateT / 10)) % 2 == 0) txt("NEW HIGH SCORE!", W / 2, 368, 20, C_ORANGE, CENTER);
        txt("COINS " + coins + "   MAX COMBO " + maxCombo + "   GRAZE " + grazeCount, W / 2, 412, 13, C_GRAY, CENTER);
        txt("REACHED STAGE " + stage + "  -  " + SHIP_NAME[shipSel] + " / " + DIFF_NAME[diffSel], W / 2, 438, 13, C_GRAY, CENTER);
        if (stateT > 70 && (Math.floor(stateT / 20)) % 2 == 0) txt("PRESS ENTER", W / 2, 484, 16, C_WHITE, CENTER);
      }
      break;
    }
    case ST_WIN: {
      banner(150, 400, C_BLACK, 170);
      txt("YOU SAVED", W / 2, 205, 40, C_YELLOW, CENTER);
      txt("THE GALAXY!", W / 2, 250, 40, C_YELLOW, CENTER);
      txt("FINAL SCORE  " + nf(score, 8), W / 2, 318, 22, C_WHITE, CENTER);
      txt("COINS " + coins + "   MAX COMBO " + maxCombo + "   GRAZE " + grazeCount, W / 2, 360, 13, C_GRAY, CENTER);
      txt("THE INVASION RETURNS STRONGER...", W / 2, 410, 14, C_ORANGE, CENTER);
      if (stateT > 100 && (Math.floor(stateT / 20)) % 2 == 0) txt("PRESS ENTER FOR LOOP " + (loopNo + 2), W / 2, 470, 16, C_WHITE, CENTER);
      break;
    }
  }
}

function clearLine(y, label, v) {
  txt(label, 90, y, 16, C_GRAY, LEFT);
  txt(nf(v, 0), W - 90, y, 16, C_WHITE, RIGHT);
}

function drawPauseOverlay() {
  fillC(0, 0, 0, 160); rect(0, 0, W, H);
  txt("PAUSED", W / 2, 250, 52, C_YELLOW, CENTER);
  txt("P / ESC / click  resume", W / 2, 330, 16, C_WHITE, CENTER);
  txt("Q  quit to title", W / 2, 358, 16, C_WHITE, CENTER);
  txt("M  sound " + (soundOn ? "ON" : "OFF"), W / 2, 386, 16, C_WHITE, CENTER);
  txt("MOVE arrows/WASD   FIRE space/Z/J", W / 2, 450, 12, C_GRAY, CENTER);
  txt("FOCUS shift/C   SKILL X/K", W / 2, 472, 12, C_GRAY, CENTER);
  txt("MOUSE  move  |  LEFT fire  |  RIGHT skill", W / 2, 494, 12, C_GRAY, CENTER);
}

// =============================================================================
//   TITLE
// =============================================================================
function waveText(s, cx, y, sz, cols) {
  textFont(fnt); textSize(sz);
  let tw = textWidth(s);
  let x = cx - tw / 2;
  textAlign(LEFT, CENTER);
  for (let i = 0; i < s.length; i++) {
    let ch = s.substring(i, i + 1);
    let yy = y + sin(frameCount * 0.07 + i * 0.6) * 5;
    fillC(0, 0, 0, 200); text(ch, round(x) + 4, round(yy) + 4);
    fillC(cols[(i + Math.floor(frameCount / 8)) % cols.length]); text(ch, round(x), round(yy));
    x += textWidth(ch);
  }
}

function drawTitle() {
  let cols = [ C_YELLOW, C_ORANGE, C_PINK, C_BLUE, C_WHITE ];
  waveText("HYPERION", W / 2, 100, 62, cols);
  waveText("STRIKE", W / 2, 162, 54, cols);
  txt("A RETRO ARCADE SHOOT 'EM UP", W / 2, 210, 13, C_GRAY, CENTER);

  // ship carousel
  let by = 300 + sin(frameCount * 0.06) * 6;
  for (let d = -2; d <= 2; d++) {
    let idx = (shipSel + d + 50) % 5;
    if (d == 0) {
      spr(imgShipBig[idx], W / 2, by);
      let fl = 8 + random(12);
      fillC(C_ORANGE); rect(W / 2 - 20, round(by) + 44, 10, round(fl)); rect(W / 2 + 10, round(by) + 44, 10, round(fl));
      fillC(C_YELLOW); rect(W / 2 - 18, round(by) + 44, 6, round(fl * 0.6)); rect(W / 2 + 12, round(by) + 44, 6, round(fl * 0.6));
    } else {
      spr(imgShip[idx], W / 2 + d * 110, 300 + (abs(d) - 1) * 10);
      fillC(C_NAVY, 130); rect(W / 2 + d * 110 - 24, 300 + (abs(d) - 1) * 10 - 24, 48, 48);
    }
  }
  if ((Math.floor(frameCount / 20)) % 2 == 0) {
    txt("<", W / 2 - 90, 300, 34, C_YELLOW, CENTER);
    txt(">", W / 2 + 90, 300, 34, C_YELLOW, CENTER);
  }
  txt(SHIP_NAME[shipSel], W / 2, 372, 28, C_WHITE, CENTER);
  txt("GUN    " + SHIP_GUN[shipSel], W / 2, 402, 13, C_GRAY, CENTER);
  txt("SKILL  " + SHIP_SKILL[shipSel], W / 2, 424, 13, C_PINK, CENTER);
  txt(SHIP_SKILL_TXT[shipSel], W / 2, 444, 11, C_GRAY, CENTER);
  let lab = [ "SPEED", "HULL", "POWER" ];
  for (let i = 0; i < 3; i++) {
    txt(lab[i], 150, 478 + i * 20, 12, C_GRAY, LEFT);
    for (let j = 0; j < 5; j++) { fillC(j < SHIP_RATE[shipSel][i] ? C_GREEN : C_DGRAY); rect(230 + j * 24, 472 + i * 20, 20, 12); }
  }
  txt("DIFFICULTY", 150, 546, 14, C_GRAY, LEFT);
  txt("< " + DIFF_NAME[diffSel] + " >", 390, 546, 16, diffSel == 2 ? C_RED : (diffSel == 0 ? C_GREEN : C_YELLOW), CENTER);
  if ((Math.floor(frameCount / 25)) % 2 == 0) txt("PRESS ENTER", W / 2, 600, 22, C_WHITE, CENTER);
  txt("HIGH SCORE  " + nf(hiScore, 8), W / 2, 640, 16, C_YELLOW, CENTER);
  txt("LEFT/RIGHT ship   UP/DOWN difficulty   (or click them)", W / 2, 668, 11, C_GRAY, CENTER);
  txt("MOVE wasd/arrows  FIRE space  FOCUS shift  SKILL x  PAUSE p  MUTE m", W / 2, 688, 10, C_DGRAY, CENTER);
  txt("MOUSE: move steers, LEFT fire, RIGHT skill, MIDDLE pause", W / 2, 704, 10, C_DGRAY, CENTER);
}

// =============================================================================
//   BROWSER / p5.js PLATFORM LAYER  (hand-written)
//   Everything below replaces the Processing-specific parts of the game:
//   asset loading, sprite scaling, colours, sound, input, canvas fitting, boot.
// =============================================================================
const FONT_STACK = 'Consolas,Menlo,monospace'; // no spaces: p5 would quote the whole list and the browser would ignore it
let fnt = FONT_STACK;
let bg = null;
const TOUCH_OFFSET = 70;                      // ship floats this far above a finger
const HI_KEY = 'hyperion-strike.hiscore';
const ptr = { x: W / 2, y: H / 2, button: 'left', touch: false, oy: 0, id: -1 };
let canvasEl = null;

// ------------------------------------------------------------------ assets
const ASSET_DIR = 'assets/';
const RAWI = {};

function loadAllImages(onProgress) {
  let done = 0;
  return Promise.all(ASSET_FILES.map(f => new Promise(resolve => {
    const im = new Image();
    const fin = () => { done++; if (onProgress) onProgress(done / ASSET_FILES.length); resolve(); };
    im.onload = () => { RAWI[f] = im; fin(); };
    im.onerror = () => { console.warn('Missing sprite: ' + f); fin(); };
    im.src = ASSET_DIR + f;
  })));
}

function makeCanvas(w, h) {
  const c = document.createElement('canvas');
  c.width = w; c.height = h;
  return c;
}

function rawImg(file) {
  let im = RAWI[file];
  if (im) return im;
  const ph = makeCanvas(16, 16);              // placeholder keeps the game running
  const g = ph.getContext('2d');
  g.fillStyle = '#ff00ff'; g.fillRect(0, 0, 16, 16);
  g.fillStyle = '#000'; g.fillRect(0, 0, 8, 8); g.fillRect(8, 8, 8, 8);
  RAWI[file] = ph;
  return ph;
}

// nearest-neighbour upscale so the pixel art stays razor sharp
function up(src, k) {
  const w = src.naturalWidth || src.width, h = src.naturalHeight || src.height;
  const o = makeCanvas(w * k, h * k);
  const g = o.getContext('2d');
  g.imageSmoothingEnabled = false;
  g.drawImage(src, 0, 0, w * k, h * k);
  return o;
}

function whiten(s) {
  const o = makeCanvas(s.width, s.height);
  const g = o.getContext('2d');
  g.drawImage(s, 0, 0);
  try {
    const d = g.getImageData(0, 0, o.width, o.height), p = d.data;
    for (let i = 0; i < p.length; i += 4) {
      if (p[i + 3] === 0) continue;
      p[i]     += (255 - p[i])     * 0.8;
      p[i + 1] += (255 - p[i + 1]) * 0.8;
      p[i + 2] += (255 - p[i + 2]) * 0.8;
    }
    g.putImageData(d, 0, 0);
  } catch (e) {
    // pixel access is blocked when the page is opened from disk (file://):
    // fall back to a plain copy - the game works, just without the white hit-flash
  }
  return o;
}

function ghost(s, alpha) {
  const o = makeCanvas(s.width, s.height);
  const g = o.getContext('2d');
  try {
    g.globalAlpha = alpha / 255;                 // no pixel access needed
    g.drawImage(s, 0, 0);
  } catch (e) { /* ignore */ }
  return o;
}

// ----------------------------------------------------------------- drawing
function spr(im, x, y) {
  drawingContext.drawImage(im, Math.round(x) - (im.width >> 1), Math.round(y) - (im.height >> 1));
}

function sprRot(im, x, y, a) {
  push();
  translate(Math.round(x), Math.round(y));
  rotate(a);
  drawingContext.drawImage(im, -(im.width >> 1), -(im.height >> 1));
  pop();
}

function imgC(im, x, y, w, h) {
  drawingContext.drawImage(im, Math.round(x - w / 2), Math.round(y - h / 2), Math.round(w), Math.round(h));
}

function txt(s, x, y, sz, c, al) {
  textFont(fnt);
  textStyle(BOLD);
  textSize(sz);
  textAlign(al, CENTER);
  const o = Math.max(1, Math.round(sz / 12));
  fill(0, 0, 0, 190);
  text(s, Math.round(x) + o, Math.round(y) + o);
  fillC(c);
  text(s, Math.round(x), Math.round(y));
}

// colours are packed ARGB ints (like Processing's `color`)
function fillC(a, b, c, d) {
  if (c === undefined) {
    fill((a >> 16) & 255, (a >> 8) & 255, a & 255, b === undefined ? (a >>> 24) & 255 : b);
  } else {
    fill(a, b, c, d === undefined ? 255 : d);
  }
}

function strokeC(a, b, c, d) {
  if (c === undefined) {
    stroke((a >> 16) & 255, (a >> 8) & 255, a & 255, b === undefined ? (a >>> 24) & 255 : b);
  } else {
    stroke(a, b, c, d === undefined ? 255 : d);
  }
}

function lerpCol(a, b, t) {
  const r = Math.round(lerp((a >> 16) & 255, (b >> 16) & 255, t));
  const g = Math.round(lerp((a >> 8) & 255, (b >> 8) & 255, t));
  const bl = Math.round(lerp(a & 255, b & 255, t));
  return (255 << 24) | (r << 16) | (g << 8) | bl;
}

// retro dithered scrolling nebula background (tileable vertically)
function buildBg(th) {
  const pal = [
    [0xFF070B1E, 0xFF1E3A6E], [0xFF06161C, 0xFF1F5560], [0xFF1A0A26, 0xFF5B2A74],
    [0xFF02101A, 0xFF105A68], [0xFF240810, 0xFF7A3320]
  ];
  const c0 = pal[th][0], c1 = pal[th][1];
  const cell = 3, cols = W / cell, rows = (H * 2) / cell, levels = 7;
  const bayer = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]];
  const ramp = [];
  for (let i = 0; i < levels; i++) {
    const c = lerpCol(c0, c1, i / (levels - 1));
    ramp.push([(c >> 16) & 255, (c >> 8) & 255, c & 255]);
  }
  noiseSeed(1000 + th * 77);
  const cv = makeCanvas(W, H * 2);
  const g = cv.getContext('2d');
  const img = g.createImageData(W, H * 2), px = img.data;
  for (let cy = 0; cy < rows; cy++) {
    const u = cy / rows * TWO_PI;
    for (let cx = 0; cx < cols; cx++) {
      let n = noise(cx * 0.045, Math.cos(u) * 2.2 + 10, Math.sin(u) * 2.2 + 10);
      n = constrain((n - 0.25) * 1.6, 0, 1);
      n = n * n * 0.9;
      const v = n * (levels - 1), lo = Math.floor(v), f = v - lo;
      const idx = Math.min(levels - 1, lo + ((f > (bayer[cy & 3][cx & 3] + 0.5) / 16.0) ? 1 : 0));
      const col = ramp[idx];
      for (let py = 0; py < cell; py++) {
        let o = ((cy * cell + py) * W + cx * cell) * 4;
        for (let qx = 0; qx < cell; qx++) { px[o++] = col[0]; px[o++] = col[1]; px[o++] = col[2]; px[o++] = 255; }
      }
    }
  }
  g.putImageData(img, 0, 0);
  bg = cv;
  noiseSeed(Math.floor(Math.random() * 100000));
}

function drawBg() {
  const y0 = (bgY % (H * 2)) - H * 2;
  drawingContext.drawImage(bg, 0, Math.round(y0));
  drawingContext.drawImage(bg, 0, Math.round(y0 + H * 2));
}

// =============================================================================
//   SOUND  (chiptune synth on the Web Audio API - no audio files needed)
// =============================================================================
const SR = 22050;
let audioCtx = null, sfxBuf = null, sfxMaster = null;
const sfxLast = new Array(12).fill(-99);

function tone(f0, f1, ms, wave, vol) {
  const n = Math.floor(SR * ms / 1000);
  const b = new Float32Array(n);
  let ph = 0, nz = 0;
  for (let i = 0; i < n; i++) {
    const t = i / n;
    const f = lerp(f0, f1, t);
    ph += f / SR;
    ph -= Math.floor(ph);
    let o;
    if (wave === 0) o = ph < 0.5 ? 1 : -1;
    else if (wave === 1) o = ph < 0.25 ? 1 : -1;
    else if (wave === 2) {
      if (i % Math.max(1, Math.floor(SR / Math.max(40, f))) === 0) nz = random(-1, 1);
      o = nz;
    } else o = 4 * Math.abs(ph - 0.5) - 1;
    let env = Math.pow(1 - t, 1.4);
    if (i < 60) env *= i / 60;
    b[i] = constrain(o * env * vol * 0.97, -1, 1);
  }
  return b;
}

function cat() {
  let n = 0;
  for (const a of arguments) n += a.length;
  const o = new Float32Array(n);
  let p = 0;
  for (const a of arguments) { o.set(a, p); p += a.length; }
  return o;
}

function synthFor(id) {
  switch (id) {
    case SF_SHOOT:   return tone(900, 380, 45, 1, 0.16);
    case SF_HIT:     return tone(420, 160, 30, 2, 0.22);
    case SF_BOOM:    return tone(1500, 220, 230, 2, 0.42);
    case SF_BIGBOOM: return cat(tone(900, 60, 700, 2, 0.55), tone(120, 40, 400, 3, 0.4));
    case SF_COIN:    return cat(tone(988, 988, 45, 0, 0.2), tone(1319, 1319, 110, 0, 0.2));
    case SF_POWER:   return cat(tone(523, 523, 60, 1, 0.28), tone(659, 659, 60, 1, 0.28),
                                tone(784, 784, 60, 1, 0.28), tone(1047, 1047, 160, 1, 0.28));
    case SF_HURT:    return cat(tone(260, 70, 300, 0, 0.42), tone(300, 60, 200, 2, 0.35));
    case SF_SKILL:   return tone(200, 1700, 380, 1, 0.38);
    case SF_WARN:    return cat(tone(500, 900, 240, 0, 0.3), tone(900, 500, 240, 0, 0.3));
    case SF_CLEAR:   return cat(tone(523, 523, 110, 1, 0.3), tone(523, 523, 110, 1, 0.3),
                                tone(659, 659, 110, 1, 0.3), tone(784, 784, 420, 1, 0.3));
    case SF_MENU:    return tone(660, 880, 60, 1, 0.25);
    default:         return tone(1300, 90, 650, 3, 0.55);
  }
}

// browsers only allow audio after a user gesture, so this runs on the first key/click/tap
function unlockAudio() {
  try {
    if (!audioCtx) {
      const AC = window.AudioContext || window.webkitAudioContext;
      if (!AC) return;
      audioCtx = new AC();
      sfxMaster = audioCtx.createGain();
      sfxMaster.gain.value = 0.5;
      sfxMaster.connect(audioCtx.destination);
      sfxBuf = [];
      for (let id = 0; id < 12; id++) {
        const d = synthFor(id);
        const buf = audioCtx.createBuffer(1, d.length, SR);
        buf.copyToChannel(d, 0);
        sfxBuf.push(buf);
      }
    }
    if (audioCtx.state === 'suspended') audioCtx.resume();
  } catch (e) {
    audioCtx = null; sfxBuf = null;
  }
}

function sfx(id) {
  if (!soundOn || !audioCtx || !sfxBuf || audioCtx.state !== 'running') return;
  if (frameCount - sfxLast[id] < 3) return;      // throttle spam
  sfxLast[id] = frameCount;
  try {
    const s = audioCtx.createBufferSource();
    s.buffer = sfxBuf[id];
    s.connect(sfxMaster);
    s.start();
  } catch (e) { /* ignore */ }
}

// -------------------------------------------------------------- hi-score io
function loadHiScore() {
  try { hiScore = Math.max(0, parseInt(localStorage.getItem(HI_KEY), 10) || 0); }
  catch (e) { hiScore = 0; }
}

function saveHiScore() {
  if (score > hiScore) {
    hiScore = score;
    try { localStorage.setItem(HI_KEY, String(hiScore)); } catch (e) { /* private mode */ }
  }
}

// =============================================================================
//   INPUT  (keyboard, mouse, touch)
// =============================================================================
function readKeys() {
  kLeft  = kd[37] || kd[65];
  kRight = kd[39] || kd[68];
  kUp    = kd[38] || kd[87];
  kDown  = kd[40] || kd[83];
  kFire  = kd[32] || kd[90] || kd[74] || mFire;
  kFocus = kd[16] || kd[67];
  kSkill = kd[88] || kd[75];
}

const PREVENT_KEYS = [32, 37, 38, 39, 40, 80, 77, 70, 27, 13, 81, 88, 75, 90, 74, 67, 87, 65, 83, 68, 16, 49, 50, 51, 52, 53];

function keyPressed(e) {
  const c = keyCode;
  unlockAudio();
  if (c >= 0 && c < kd.length) {
    if (c === 37 || c === 39 || c === 38 || c === 40 || c === 65 || c === 68 || c === 87 || c === 83) mouseMode = false;
    const first = !kd[c];
    kd[c] = true;
    if (first && !(e && (e.ctrlKey || e.metaKey || e.altKey))) onKeyDown(c);
  }
  if (e && (e.ctrlKey || e.metaKey || e.altKey)) return true;
  return PREVENT_KEYS.indexOf(c) >= 0 ? false : true;
}

function keyReleased() {
  const c = keyCode;
  if (c >= 0 && c < kd.length) kd[c] = false;
  return PREVENT_KEYS.indexOf(c) >= 0 ? false : true;
}

function focusLost() {
  for (let i = 0; i < kd.length; i++) kd[i] = false;
  mFire = false;
  if (state >= ST_INTRO && state <= ST_CLEAR) paused = true;
}

function onKeyDown(c) {
  const confirm = (c === 13 || c === 32);
  if (c === 77) { soundOn = !soundOn; return; }               // M  mute
  if (c === 70) { toggleFullscreen(); return; }               // F  fullscreen
  if (c === 88 || c === 75) skillReq = true;                  // X / K  skill

  if (state === ST_TITLE) {
    if (c === 37 || c === 65) { shipSel = (shipSel + 4) % 5; sfx(SF_MENU); }
    if (c === 39 || c === 68) { shipSel = (shipSel + 1) % 5; sfx(SF_MENU); }
    if (c === 38 || c === 87) { diffSel = (diffSel + 2) % 3; sfx(SF_MENU); }
    if (c === 40 || c === 83) { diffSel = (diffSel + 1) % 3; sfx(SF_MENU); }
    if (c >= 49 && c <= 53) { shipSel = c - 49; sfx(SF_MENU); }
    if (confirm) startGame();
  } else if (state === ST_OVER) {
    if (stateT > 70 && confirm) toTitle();
  } else if (state === ST_WIN) {
    if (stateT > 100 && confirm) startStage(stage + 1);
  } else {
    if (c === 80 || c === 27) togglePause();                   // P / Esc
    if (paused && c === 81) { paused = false; toTitle(); }     // Q
    if (state === ST_CLEAR && stateT > 60 && c === 13) nextStage();
  }
}

function inGameplay() { return state >= ST_INTRO && state <= ST_CLEAR; }

function toCanvas(e) {
  const r = canvasEl.getBoundingClientRect();
  return { x: (e.clientX - r.left) * W / r.width, y: (e.clientY - r.top) * H / r.height };
}

function handlePress(btn) {
  mouseMode = true;
  if (btn === 'center') { if (inGameplay()) togglePause(); return; }
  if (state === ST_TITLE) { titleClick(); return; }
  if (state === ST_OVER)  { if (stateT > 70) toTitle(); return; }
  if (state === ST_WIN)   { if (stateT > 100) startStage(stage + 1); return; }
  if (paused) { togglePause(); return; }
  if (btn === 'right') skillReq = true;
  else if (btn === 'left') {
    mFire = true;
    if (state === ST_CLEAR && stateT > 60) nextStage();
  }
}

function onPointerDown(e) {
  e.preventDefault();
  unlockAudio();
  const p = toCanvas(e);
  const touch = e.pointerType === 'touch';
  ptr.touch = touch;
  ptr.oy = touch ? TOUCH_OFFSET : 0;
  if (touch && inGameplay() && !paused) {
    if (p.x > W - 100 && p.y > H - 100) { skillReq = true; return; }        // tap the skill ring
    if (p.x < 70 && p.y < 50) { togglePause(); return; }                   // pause button
  }
  if (ptr.id !== -1 && touch) return;                                       // 1 finger steers
  ptr.id = e.pointerId;
  try { canvasEl.setPointerCapture(e.pointerId); } catch (err) { /* ignore */ }
  ptr.x = p.x; ptr.y = p.y;
  ptr.button = e.button === 2 ? 'right' : (e.button === 1 ? 'center' : 'left');
  handlePress(ptr.button);
}

function onPointerMove(e) {
  if (ptr.id !== -1 && e.pointerId !== ptr.id) return;
  const p = toCanvas(e);
  ptr.x = p.x; ptr.y = p.y;
  if (e.pointerType !== 'touch') { ptr.touch = false; ptr.oy = 0; }
  mouseMode = true;
}

function onPointerUp(e) {
  if (e.pointerId !== ptr.id) return;
  ptr.id = -1;
  if (e.pointerType === 'touch' || e.button === 0 || e.type === 'pointercancel') mFire = false;
}

function toggleFullscreen() {
  const d = document;
  if (!d.fullscreenElement) { if (d.documentElement.requestFullscreen) d.documentElement.requestFullscreen().catch(() => {}); }
  else if (d.exitFullscreen) d.exitFullscreen();
}

function fitCanvas() {
  if (!canvasEl) return;
  const foot = document.getElementById('foot');
  const fh = (foot && foot.offsetParent !== null) ? foot.offsetHeight : 0;
  const s = Math.max(0.2, Math.min(window.innerWidth / W, (window.innerHeight - fh) / H));
  canvasEl.style.width = Math.floor(W * s) + 'px';
  canvasEl.style.height = Math.floor(H * s) + 'px';
}

function initInput() {
  canvasEl.style.touchAction = 'none';
  canvasEl.addEventListener('contextmenu', e => e.preventDefault());
  canvasEl.addEventListener('pointerdown', onPointerDown);
  canvasEl.addEventListener('pointermove', onPointerMove);
  canvasEl.addEventListener('pointerup', onPointerUp);
  canvasEl.addEventListener('pointercancel', onPointerUp);
  window.addEventListener('blur', focusLost);
  document.addEventListener('visibilitychange', () => { if (document.hidden) focusLost(); });
  window.addEventListener('resize', fitCanvas);
  document.addEventListener('fullscreenchange', fitCanvas);
}

// =============================================================================
//   p5.js ENTRY POINTS
// =============================================================================
function sketchSetup() {
  const cnv = createCanvas(W, H);
  cnv.parent('game');
  canvasEl = cnv.elt;
  pixelDensity(1);
  noSmooth();
  frameRate(60);
  imageMode(CENTER);
  noStroke();
  textStyle(BOLD);
  loadAssets();
  loadHiScore();
  buildBg(0);
  for (let i = 0; i < 90; i++) stars.push(new Star(true));
  player = new Player(shipSel);
  initInput();
  fitCanvas();
  const l = document.getElementById('loading');
  if (l) l.remove();
}

function sketchDraw() {
  gameDraw();
  // on-screen pause button for touch devices
  if (ptr.touch && inGameplay() && !paused) {
    fill(255, 255, 255, 110);
    rect(14, 14, 6, 20); rect(26, 14, 6, 20);
  }
}

(function boot() {
  p5.disableFriendlyErrors = true;             // faster: skips p5's argument checking
  const pct = document.getElementById('pct');
  const loaded = new Promise(res => { if (document.readyState === 'complete') res(); else window.addEventListener('load', res); });
  Promise.all([loadAllImages(f => { if (pct) pct.textContent = ' ' + Math.round(f * 100) + '%'; }), loaded]).then(() => {
    window.setup = sketchSetup;
    window.draw = sketchDraw;
    new p5();
  });
})();
