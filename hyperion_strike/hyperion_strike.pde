// =============================================================================
//   H Y P E R I O N   S T R I K E
//   A retro vertical arcade shoot 'em up for Processing 4 (Java mode)
//
//   The PNG sprites are looked up in the repository's shared "assets" folder
//   (../assets), or an "assets" / "data" folder next to this file, then press Run.
//
//   CONTROLS
//     Move ........ Arrow keys / WASD
//     Fire ........ SPACE / Z / J   (hold)
//     Focus ....... SHIFT / C       (hold: slow, precise movement + shows hitbox)
//     Skill ....... E / K           (when the energy bar is full)
//     Pause ....... P / ESC         Mute: M     Settings: O
//     MOUSE ....... move = steer ship, LEFT click = fire, RIGHT click = skill,
//                   MIDDLE click = pause  (menus are clickable too)
//     Title ....... LEFT/RIGHT pick ship, UP/DOWN pick difficulty, ENTER start
// =============================================================================
import java.util.*;
import java.io.*;
import javax.sound.sampled.*;

final int W = 540;
final int H = 720;
final int K = 3;                       // base sprite upscale (16px -> 48px)

final int ST_TITLE = 0, ST_INTRO = 1, ST_PLAY = 2, ST_WARN = 3,
          ST_BOSS = 4, ST_CLEAR = 5, ST_OVER = 6, ST_WIN = 7;

// palette taken from the sprite art
final int C_WHITE = 0xFFFFFFFF, C_BLACK = 0xFF000000, C_NAVY = 0xFF1A2C54,
          C_RED = 0xFFDF2540, C_PINK = 0xFFFF7993, C_ORANGE = 0xFFFFAF2C,
          C_YELLOW = 0xFFFFCD4C, C_GREEN = 0xFF79B359, C_DGREEN = 0xFF3C7317,
          C_BLUE = 0xFF4EA8E8, C_PURPLE = 0xFF9366CD, C_GRAY = 0xFFABB9C3,
          C_DGRAY = 0xFF4C5861;

// ---------------------------------------------------------------- ship data
String[] SHIP_NAME  = { "DART", "WIDE", "ROCKET", "AEGIS", "ORBIT" };
String[] SHIP_FILE  = { "player_dart_blue.png", "player_wide_red.png", "player_rocket_yellow.png",
                        "player_shuttle_green.png", "player_UFO_white.png" };
float[] SHIP_SPD   = { 5.2, 4.5, 4.1, 3.7, 4.7 };
int[]   SHIP_HP    = { 3, 4, 4, 6, 3 };
int[]   SHIP_DELAY = { 5, 7, 8, 6, 11 };
int[][] SHIP_RATE  = { {5, 2, 4}, {3, 3, 4}, {3, 3, 3}, {2, 5, 3}, {4, 2, 5} };   // speed, hull, power (1..5)

float[]  D_HP      = { 0.8, 1.0, 1.3 };
float[]  D_BSPD    = { 0.85, 1.0, 1.15 };
float[]  D_FIRE    = { 0.75, 1.0, 1.3 };
int[]    D_LIVES   = { 5, 3, 2 };


// ------------------------------------------------------------------- state
int state = ST_TITLE, stateT = 0;
boolean paused = false, soundOn = true;
int stage = 1, loopNo = 0, theme = 0;
int score = 0, hiScore = 0, coins = 0, nextLife = 30000;
int combo = 0, comboT = 0, maxCombo = 0, grazeCount = 0;
int shipSel = 0, diffSel = 1;
float shake = 0;
int hitStop = 0, flashT = 0, flashCol = 0xFFFFFFFF;
int stageTime = 0, spawnIdx = 0, asteroidT = 0, stormT = 0;
boolean newHi = false, skillReq = false;
int stageDamageTaken = 0, bossBonus = 0, hpBonus = 0, clearBonus = 0;

boolean[] kd = new boolean[1024];
boolean kLeft, kRight, kUp, kDown, kFire, kFocus, kSkill;
boolean mouseMode = false, mFire = false, cursorHidden = false;

Player player;
Boss boss;
ArrayList<PBullet>  pbs       = new ArrayList<PBullet>();
ArrayList<EBullet>  ebs       = new ArrayList<EBullet>();
ArrayList<Enemy>    enemies   = new ArrayList<Enemy>();
ArrayList<Asteroid> asteroids = new ArrayList<Asteroid>();
ArrayList<Pickup>   pickups   = new ArrayList<Pickup>();
ArrayList<FX>       fxs       = new ArrayList<FX>();
ArrayList<Hazard>   hazards   = new ArrayList<Hazard>();
ArrayList<Spawn>    spawns    = new ArrayList<Spawn>();
ArrayList<Star>     stars     = new ArrayList<Star>();

PFont fnt;
PImage bg;
float bgY = 0;

// ------------------------------------------------------------------- setup
void settings() {
  size(W, H);
  noSmooth();
}

void setup() {
  surface.setTitle("Hyperion Strike");
  frameRate(60);
  imageMode(CENTER);
  noStroke();
  fnt = createFont("Monospaced", 32, false);
  loadAssets();
  initSound();
  loadHiScore();
  loadSettings();
  buildBg(0);
  for (int i = 0; i < 90; i++) stars.add(new Star(true));
  player = new Player(shipSel);
}

void draw() {
  updateCursor();
  if (paused && state >= ST_INTRO && state <= ST_CLEAR) {
    render();
    if (inSettings) drawSettings(); else drawPauseOverlay();
    return;
  }
  if (hitStop > 0) hitStop--; else update();
  render();
}

// ------------------------------------------------------------------ update
void update() {
  stateT++;
  readKeys();
  for (int i = 0; i < stars.size(); i++) stars.get(i).update();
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
      if (spawnIdx >= spawns.size() && enemies.size() == 0 && stageTime > 300) {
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
      if (stateT > 900 && !collecting) { collecting = true; collectT = 0; }
      clearTick();
      break;
    case ST_OVER:
      updateWorld();
      break;
    case ST_WIN:
      updateWorld();
      break;
  }
  skillReq = false;

  for (int i = fxs.size() - 1; i >= 0; i--) {
    FX f = fxs.get(i);
    f.update();
    if (f.dead) fxs.remove(i);
  }
}

void updateTitle() {
  if (stateT % 90 == 0 && fxs.size() < 40) {
    // decorative drifting enemies on the title screen
    int t = (int)random(10);
    Enemy e = new Enemy(t, random(40, W - 40), -30, 0, random(1.0, 2.0), random(-0.4, 0.4), -1);
    e.deco = true;
    enemies.add(e);
  }
  for (int i = enemies.size() - 1; i >= 0; i--) {
    Enemy e = enemies.get(i);
    e.update();
    if (e.dead) enemies.remove(i);
  }
}

// updates everything that lives in the playfield
void updateWorld() {
  if (player != null) player.update();

  for (int i = pbs.size() - 1; i >= 0; i--) {
    PBullet b = pbs.get(i);
    b.update();
    if (b.dead) pbs.remove(i);
  }
  for (int i = enemies.size() - 1; i >= 0; i--) {
    Enemy e = enemies.get(i);
    e.update();
    if (e.dead) enemies.remove(i);
  }
  for (int i = asteroids.size() - 1; i >= 0; i--) {
    Asteroid a = asteroids.get(i);
    a.update();
    if (a.dead) asteroids.remove(i);
  }
  if (boss != null) boss.update();
  for (int i = hazards.size() - 1; i >= 0; i--) {
    Hazard h = hazards.get(i);
    h.update();
    if (h.dead) hazards.remove(i);
  }
  for (int i = ebs.size() - 1; i >= 0; i--) {
    EBullet b = ebs.get(i);
    b.update();
    if (b.dead) ebs.remove(i);
  }
  for (int i = pickups.size() - 1; i >= 0; i--) {
    Pickup p = pickups.get(i);
    p.update();
    if (p.dead) pickups.remove(i);
  }

  if (player != null && state != ST_TITLE) collideAll();

  if (comboT > 0) { comboT--; if (comboT == 0) combo = 0; }
}

// ------------------------------------------------------------- state flow
void startGame() {
  score = 0; coins = 0; combo = 0; comboT = 0; maxCombo = 0; grazeCount = 0;
  nextLife = 30000; newHi = false; paused = false;
  enemies.clear(); fxs.clear();
  player = new Player(shipSel);
  startStage(1);
  sfx(SF_MENU);
}

void startStage(int s) {
  stage = s;
  loopNo = (s - 1) / 5;
  theme = (s - 1) % 5;
  pbs.clear(); ebs.clear(); enemies.clear(); asteroids.clear();
  pickups.clear(); hazards.clear();
  boss = null; collecting = false;
  buildStage();
  buildBg(theme);
  stageTime = 0; spawnIdx = 0; asteroidT = 140; stormT = 0;
  stageDamageTaken = 0;
  state = ST_INTRO; stateT = 0;
  if (player != null) player.stageReset();
}

// collect every pickup still on screen (used when leaving a cleared stage)
void collectAllPickups() {
  if (player == null || !player.alive) return;
  for (int i = 0; i < pickups.size(); i++) if (!pickups.get(i).dead) pickups.get(i).collect();
}

void nextStage() {
  collectAllPickups();
  if (stage % 5 == 0 && loopNo == 0) {
    state = ST_WIN; stateT = 0;
    saveHiScore();
    return;
  }
  startStage(stage + 1);
}

void toTitle() {
  state = ST_TITLE; stateT = 0;
  pbs.clear(); ebs.clear(); enemies.clear(); asteroids.clear();
  pickups.clear(); hazards.clear(); boss = null;
  collecting = false; inSelect = false;
  buildBg(0);
  player = new Player(shipSel);
  sfx(SF_MENU);
}

void gameOver() {
  if (state == ST_OVER) return;
  state = ST_OVER; stateT = 0;
  newHi = score > hiScore;
  saveHiScore();
}

void togglePause() { paused = !paused; pauseSel = 0; sfx(SF_MENU); }

// -------------------------------------------------------------------- input
void keyPressed() {
  if (key == ESC) key = 0;                 // never let ESC quit the sketch
  int c = keyCode;
  if (c < 0 || c >= kd.length) return;
  if (isMoveKey(c) || c == LEFT || c == RIGHT || c == UP || c == DOWN || c == 'A' || c == 'D' || c == 'W' || c == 'S') mouseMode = false;
  boolean first = !kd[c];
  kd[c] = true;
  if (first) onKeyDown(c);
}

void keyReleased() {
  int c = keyCode;
  if (c < 0 || c >= kd.length) return;
  kd[c] = false;
}

void focusLost() {
  mFire = false;
  for (int i = 0; i < kd.length; i++) kd[i] = false;
  if (state >= ST_INTRO && state <= ST_CLEAR) paused = true;
}

void onKeyDown(int c) {
  if (keyWait) { keyCapture(c); return; }
  if (c == 'M') { soundOn = !soundOn; saveSettings(); return; }
  int act = (c == UP || c == 'W') ? 0 : (c == DOWN || c == 'S') ? 1 : (c == LEFT || c == 'A') ? 2 :
            (c == RIGHT || c == 'D') ? 3 : (c == ENTER || c == RETURN || c == 32 || c == 'F') ? 4 : (c == ESC || c == BACKSPACE) ? 5 : -1;
  if (inKeys) { if (act >= 0) keysAct(act); return; }
  if (inSettings) { if (act >= 0) settingsAct(act); return; }     // menus: WASD / arrows + Enter, Space or F
  if (inSelect) { if (act >= 0) selectAct(act); return; }
  if (state == ST_TITLE) { if (act >= 0 && act != 5) titleAct(act); return; }
  if (paused) {
    if (isBound(c, 7) || c == ESC) { togglePause(); return; }
    if (act == 0 || act == 1 || act == 4) pauseAct(act);
    return;
  }
  if (state == ST_CLEAR && act == 4) { clearConfirm(); return; }
  if (isBound(c, 5)) skillReq = true;
  boolean go = (c == ENTER || c == RETURN || c == 32);
  if (state == ST_OVER) { if (stateT > 70 && go) toTitle(); }
  else if (state == ST_WIN) { if (stateT > 100 && go) startStage(stage + 1); }
  else {
    if (isBound(c, 7) || c == ESC) togglePause();
  }
}

// -------------------------------------------------------------- mouse input
void mouseMoved()   { mouseMode = true; }
void mouseDragged() { mouseMode = true; if (sliderDrag) setSlider(mouseX); }

void mousePressed() {
  mouseMode = true;
  if (inKeys) { if (mouseButton == LEFT) keysPress(mouseX, mouseY); return; }
  if (inSettings) { if (mouseButton == LEFT) settingsPress(mouseX, mouseY); return; }
  if (mouseButton == CENTER) {
    if (state >= ST_INTRO && state <= ST_CLEAR) togglePause();
    return;
  }
  if (state == ST_TITLE) { if (mouseButton == LEFT) titleClick(mouseX, mouseY); return; }
  if (state == ST_OVER)  { if (stateT > 70) toTitle(); return; }
  if (state == ST_WIN)   { if (stateT > 100) startStage(stage + 1); return; }
  if (paused) { if (mouseButton == LEFT) pauseClick(mouseX, mouseY); return; }
  if (mouseButton == LEFT && hudClick(mouseX, mouseY)) return;
  if (mouseButton == RIGHT) skillReq = true;
  else if (mouseButton == LEFT) {
    mFire = true;
    if (state == ST_CLEAR) clearConfirm();
  }
}

void mouseReleased() {
  settingsRelease();
  if (mouseButton == LEFT) mFire = false;
}

// hide the pointer while the mouse is steering the ship
void updateCursor() {
  boolean hide = mouseMode && !paused && state >= ST_INTRO && state <= ST_CLEAR;
  if (hide && !cursorHidden) { noCursor(); cursorHidden = true; }
  else if (!hide && cursorHidden) { cursor(ARROW); cursorHidden = false; }
}

// ------------------------------------------------------------- hi-score io
float mx() { return mouseX; }
float my() { return mouseY; }
boolean isTouch() { return false; }
boolean canExit() { return true; }
void quitGame() { exit(); }
int slen(String s) { return s.length(); }
int detectLang() {
  String l = java.util.Locale.getDefault().getLanguage();
  return (l.equals("in") || l.equals("id")) ? 1 : 0;
}

float sfxGain = 1.0;
void applyVolume() { sfxGain = volPct / 75.0; }
void applyLanguage() { }

void loadSettings() {
  String s = "";
  try {
    File f = new File(sketchPath("settings.txt"));
    if (f.exists()) {
      String[] l = loadStrings(f.getAbsolutePath());
      if (l != null && l.length > 0) s = l[0];
    }
  } catch (Exception e) { }
  settingsDecode(s);
  applyVolume();
}

void saveSettings() {
  try {
    saveStrings(sketchPath("settings.txt"), new String[] { settingsEncode() });
  } catch (Exception e) { }
}

void loadHiScore() {
  try {
    File f = new File(sketchPath("highscore.txt"));
    if (f.exists()) {
      String[] l = loadStrings(f.getAbsolutePath());
      if (l != null && l.length > 0) hiScore = max(0, Integer.parseInt(trim(l[0])));
    }
  } catch (Exception e) {
    hiScore = 0;
  }
}

void saveHiScore() {
  if (score > hiScore) {
    hiScore = score;
    try {
      saveStrings(sketchPath("highscore.txt"), new String[] { str(hiScore) });
    } catch (Exception e) { }
  }
}

// =============================================================================
//   ASSETS
// =============================================================================
final int EN_ANT = 0, EN_GLIDER = 1, EN_SAT = 2, EN_STEALTH = 3, EN_CRUISER = 4,
          EN_UFO = 5, EN_WASP = 6, EN_SUCKER = 7, EN_SQUID = 8, EN_OCTO = 9;

final int EB_RR = 0, EB_RY = 1, EB_RB = 2, EB_RG = 3, EB_RW = 4, EB_DY = 5, EB_DR = 6,
          EB_DB = 7, EB_PR = 8, EB_FIRE = 9, EB_STING = 10, EB_BUBS = 11, EB_BUBL = 12,
          EB_AXE = 13, EB_PB = 14;

final int P_COIN_B = 0, P_COIN_S = 1, P_COIN_G = 2, P_WEAPON = 3, P_HEART = 4, P_SHIELD = 5,
          P_SPIKY = 6, P_HELPER = 7, P_ENERGY = 8, P_RAPID = 9, P_INVINC = 10, P_LIFE = 11,
          P_JEWEL = 12, P_ORE = 13;

HashMap<String, PImage> rawCache = new HashMap<String, PImage>();

PImage[] imgShip = new PImage[5], imgShipBig = new PImage[5], imgPB = new PImage[5];
PImage[] imgMissile = new PImage[8];
PImage imgHelper, imgShield, imgSpiky, imgCross;
PImage[] imgBeam = new PImage[3];

PImage[][] ebImg = new PImage[16][];
int[] ebRad = new int[16];
boolean[] ebRot = new boolean[16];

PImage[][] enImg = new PImage[10][], enFlash = new PImage[10][], enGhost = new PImage[10][];
int[] enFrames = { 2, 1, 1, 1, 1, 2, 2, 2, 2, 2 };
int[] enK      = { 3, 3, 3, 3, 4, 3, 3, 3, 3, 3 };
String[] enFile = { "enemy_ant", "enemy_glider", "enemy_satellite", "enemy_stealth", "enemy_cruiser",
                    "enemy_UFO", "enemy_wasp", "enemy_sucker", "enemy_squid", "enemy_octopus" };

PImage[][] bossImg = new PImage[5][], bossFlash = new PImage[5][];
int[] bossFrames = { 1, 3, 3, 3, 3 };
String[] bossFile = { "boss_glider", "boss_UFO", "boss_wasp", "boss_kraken", "boss_goddess" };
PImage imgBossShield, imgGlove, imgChain, imgHalo;
PImage[] imgAxe;

PImage[] astBrown = new PImage[3], astGrey = new PImage[3], astBrownF = new PImage[3], astGreyF = new PImage[3];

PImage[] imgExp, imgExpBig, imgSmoke, imgSparkle;
PImage[][] imgSpark = new PImage[6][];
PImage[][] imgLight = new PImage[3][];
PImage[][] pkImg = new PImage[14][];
PImage[] imgJewel = new PImage[6], imgOre = new PImage[6];
PImage[] imgGauge = new PImage[17];
PImage imgHeart, imgHeartEmpty, imgLifeIcon, imgCoinIcon, imgStarDot0, imgStarDot1;

PImage rawImg(String file) {
  PImage im = rawCache.get(file);
  if (im != null) return im;
  File f = new File(sketchPath(file));
  if (!f.exists()) f = new File(sketchPath("assets/" + file));
  if (!f.exists()) f = new File(dataPath(file));
  if (!f.exists()) f = new File(dataPath("assets/" + file));
  if (!f.exists()) f = new File(sketchPath("../assets/" + file));
  if (f.exists()) im = loadImage(f.getAbsolutePath());
  if (im == null || im.width <= 0) {
    // placeholder: the game keeps running even if a sprite is missing
    println("Missing sprite: " + file);
    im = createImage(16, 16, ARGB);
    im.loadPixels();
    for (int i = 0; i < im.pixels.length; i++) im.pixels[i] = (i % 2 == 0) ? 0xFFFF00FF : 0xFF000000;
    im.updatePixels();
  }
  rawCache.put(file, im);
  return im;
}

// nearest-neighbour upscale so the pixel art stays razor sharp
PImage up(PImage src, int k) {
  PImage o = createImage(src.width * k, src.height * k, ARGB);
  src.loadPixels();
  o.loadPixels();
  int ow = o.width;
  for (int y = 0; y < o.height; y++) {
    int sy = (y / k) * src.width;
    for (int x = 0; x < ow; x++) o.pixels[y * ow + x] = src.pixels[sy + x / k];
  }
  o.updatePixels();
  return o;
}

PImage S(String file, int k) { return up(rawImg(file), k); }

PImage[] SN(String base, int n, int k) {
  PImage[] a = new PImage[n];
  for (int i = 0; i < n; i++) a[i] = S(base + "_" + i + ".png", k);
  return a;
}

PImage whiten(PImage s) {
  PImage o = createImage(s.width, s.height, ARGB);
  s.loadPixels();
  o.loadPixels();
  for (int i = 0; i < s.pixels.length; i++) {
    int c = s.pixels[i];
    int a = (c >>> 24) & 255;
    if (a == 0) { o.pixels[i] = 0; continue; }
    int r = (c >> 16) & 255, g = (c >> 8) & 255, b = c & 255;
    r += (255 - r) * 0.8; g += (255 - g) * 0.8; b += (255 - b) * 0.8;
    o.pixels[i] = (a << 24) | (r << 16) | (g << 8) | b;
  }
  o.updatePixels();
  return o;
}

PImage ghost(PImage s, int alpha) {
  PImage o = createImage(s.width, s.height, ARGB);
  s.loadPixels();
  o.loadPixels();
  for (int i = 0; i < s.pixels.length; i++) {
    int c = s.pixels[i];
    int a = ((c >>> 24) & 255) * alpha / 255;
    o.pixels[i] = (a << 24) | (c & 0xFFFFFF);
  }
  o.updatePixels();
  return o;
}

PImage[] whitenAll(PImage[] a) {
  PImage[] o = new PImage[a.length];
  for (int i = 0; i < a.length; i++) o[i] = whiten(a[i]);
  return o;
}

PImage[] frames1(String file, int k) { return new PImage[] { S(file, k) }; }

void loadAssets() {
  for (int i = 0; i < 5; i++) {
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
  for (int i = 0; i < 8; i++) imgMissile[i] = S("rocket_yellow_" + i + ".png", K);

  // ---- enemy bullets
  String[] rb = { "round_bullet_red", "round_bullet_yellow", "round_bullet_blue", "round_bullet_green", "round_bullet_white" };
  for (int i = 0; i < 5; i++) { ebImg[i] = frames1(rb[i] + ".png", K); ebRad[i] = 8; }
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
  for (int t = 0; t < 10; t++) {
    if (enFrames[t] == 1) enImg[t] = frames1(enFile[t] + ".png", enK[t]);
    else enImg[t] = SN(enFile[t], enFrames[t], enK[t]);
    enFlash[t] = whitenAll(enImg[t]);
  }
  enGhost[EN_STEALTH] = new PImage[] { ghost(enImg[EN_STEALTH][0], 70) };

  // ---- bosses
  for (int t = 0; t < 5; t++) {
    if (bossFrames[t] == 1) bossImg[t] = frames1(bossFile[t] + ".png", 5);
    else bossImg[t] = SN(bossFile[t], bossFrames[t], 5);
    bossFlash[t] = whitenAll(bossImg[t]);
  }
  imgBossShield = S("boss_shield.png", 4);
  imgGlove = S("boss_UFO_glove.png", 4);
  imgChain = S("boss_UFO_chain.png", 3);
  imgHalo = S("boss_goddess_halo.png", 4);

  // ---- asteroids  (large 32px, medium 16px, small 16px)
  String[] ab = { "asteroid_brown_large", "asteroid_brown_medium", "asteroid_brown_small" };
  String[] ag = { "asteroid_grey_large", "asteroid_grey_medium", "asteroid_grey_small" };
  for (int i = 0; i < 3; i++) {
    astBrown[i] = S(ab[i] + ".png", i == 0 ? 3 : 3);
    astGrey[i] = S(ag[i] + ".png", i == 0 ? 3 : 3);
    astBrownF[i] = whiten(astBrown[i]);
    astGreyF[i] = whiten(astGrey[i]);
  }

  // ---- fx
  imgExp = SN("explosion", 7, 3);
  imgExpBig = SN("explosion", 7, 6);
  imgSmoke = new PImage[] { S("smoke_0.png", 2), S("smoke_1.png", 2), S("smoke_3.png", 2) };
  imgSparkle = new PImage[] { S("sparkle_big_0.png", 2), S("sparkle_big_1.png", 2), S("sparkle_small_0.png", 2), S("sparkle_small_1.png", 2) };
  String[] sc = { "yellow", "white", "red", "blue", "green", "purple" };
  for (int i = 0; i < 6; i++) imgSpark[i] = SN("spark_" + sc[i], 2, 2);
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
  String[] jc = { "red", "blue", "green", "yellow", "purple", "black" };
  for (int i = 0; i < 6; i++) {
    imgJewel[i] = S("jewel_" + jc[i] + ".png", 2);
  }
  String[] oc = { "red", "blue", "green", "yellow", "purple", "white" };
  for (int i = 0; i < 6; i++) imgOre[i] = S("ore_" + oc[i] + ".png", 2);
  pkImg[P_JEWEL] = imgJewel;
  pkImg[P_ORE] = imgOre;

  // ---- hud
  for (int i = 0; i < 17; i++) imgGauge[i] = S("circular_health_" + i + ".png", 2);
  imgHeart = S("heart_red.png", 2);
  imgHeartEmpty = S("heart_black.png", 2);
  imgLifeIcon = S("icon_ship.png", 2);
  imgCoinIcon = S("coin_gold_0.png", 2);
  imgStarDot0 = S("background_star_0.png", 3);
  imgStarDot1 = S("background_star_1.png", 3);
}

// ---------------------------------------------------------------- drawing
void spr(PImage im, float x, float y) {
  image(im, round(x), round(y));
}

void sprRot(PImage im, float x, float y, float a) {
  pushMatrix();
  translate(round(x), round(y));
  rotate(a);
  image(im, 0, 0);
  popMatrix();
}

void txt(String s, float x, float y, float sz, int c, int al) {
  textFont(fnt);
  textSize(sz);
  textAlign(al, CENTER);
  fill(0, 0, 0, 190);
  text(s, round(x) + max(1, round(sz / 12)), round(y) + max(1, round(sz / 12)));
  fill(c);
  text(s, round(x), round(y));
}

void rectC(float x, float y, float w, float h, int c) {
  fill(c);
  rect(round(x - w / 2), round(y - h / 2), round(w), round(h));
}

// retro dithered scrolling nebula background (tileable vertically)
void buildBg(int th) {
  int[][] pal = {
    { 0xFF070B1E, 0xFF1E3A6E }, { 0xFF06161C, 0xFF1F5560 }, { 0xFF1A0A26, 0xFF5B2A74 },
    { 0xFF02101A, 0xFF105A68 }, { 0xFF240810, 0xFF7A3320 }
  };
  int c0 = pal[th][0], c1 = pal[th][1];
  int cell = 3, cols = W / cell, rows = (H * 2) / cell;
  int[][] bayer = { { 0, 8, 2, 10 }, { 12, 4, 14, 6 }, { 3, 11, 1, 9 }, { 15, 7, 13, 5 } };
  int levels = 7;
  noiseSeed(1000 + th * 77);
  bg = createImage(W, H * 2, RGB);
  bg.loadPixels();
  for (int cy = 0; cy < rows; cy++) {
    float u = (float)cy / rows * TWO_PI;
    for (int cx = 0; cx < cols; cx++) {
      float n = noise(cx * 0.045, cos(u) * 2.2 + 10, sin(u) * 2.2 + 10);
      n = constrain((n - 0.25) * 1.6, 0, 1);
      n = n * n * 0.9;
      float v = n * (levels - 1);
      int lo = floor(v);
      float f = v - lo;
      int idx = lo + ((f > (bayer[cy & 3][cx & 3] + 0.5) / 16.0) ? 1 : 0);
      int col = lerpColor(c0, c1, constrain(idx / (float)(levels - 1), 0, 1));
      for (int py = 0; py < cell; py++)
        for (int px = 0; px < cell; px++)
          bg.pixels[(cy * cell + py) * W + cx * cell + px] = col;
    }
  }
  bg.updatePixels();
  noiseSeed((long)millis());
}

void drawBg() {
  imageMode(CORNER);
  float y0 = (bgY % (H * 2)) - H * 2;
  image(bg, 0, round(y0));
  image(bg, 0, round(y0 + H * 2));
  imageMode(CENTER);
}

// =============================================================================
//   SOUND  (tiny chiptune synth - no audio files needed)
// =============================================================================
final int SF_SHOOT = 0, SF_HIT = 1, SF_BOOM = 2, SF_BIGBOOM = 3, SF_COIN = 4, SF_POWER = 5,
          SF_HURT = 6, SF_SKILL = 7, SF_WARN = 8, SF_CLEAR = 9, SF_MENU = 10, SF_NOVA = 11, SF_GRAZE = 12;
final int NSFX = 13;
final float SR = 22050;
Clip[][] sfxPool = new Clip[NSFX][];
int[] sfxIdx = new int[NSFX];
int[] sfxLast = new int[NSFX];
boolean sfxOK = false;

byte[] tone(float f0, float f1, int ms, int wave, float vol) {
  int n = (int)(SR * ms / 1000.0);
  byte[] b = new byte[n * 2];
  float ph = 0, nz = 0;
  for (int i = 0; i < n; i++) {
    float t = i / (float)n;
    float f = lerp(f0, f1, t);
    ph += f / SR;
    ph -= floor(ph);
    float o;
    if (wave == 0) o = ph < 0.5 ? 1 : -1;
    else if (wave == 1) o = ph < 0.25 ? 1 : -1;
    else if (wave == 2) {
      if (i % max(1, (int)(SR / max(40, f))) == 0) nz = random(-1, 1);
      o = nz;
    } else o = 4 * abs(ph - 0.5) - 1;
    float env = pow(1 - t, 1.4);
    if (i < 60) env *= i / 60.0;
    int s = (int)constrain(o * env * vol * 32000, -32000, 32000);
    b[i * 2] = (byte)(s & 255);
    b[i * 2 + 1] = (byte)((s >> 8) & 255);
  }
  return b;
}

byte[] synthFor(int id) {
  switch (id) {
    case SF_SHOOT:   return tone(900, 380, 45, 1, 0.16);
    case SF_HIT:     return tone(420, 160, 30, 2, 0.22);
    case SF_BOOM:    return tone(1500, 220, 230, 2, 0.42);
    case SF_BIGBOOM: return concat(tone(900, 60, 700, 2, 0.55), tone(120, 40, 400, 3, 0.4));
    case SF_COIN:    return concat(tone(988, 988, 45, 0, 0.2), tone(1319, 1319, 110, 0, 0.2));
    case SF_POWER:   return concat(concat(tone(523, 523, 60, 1, 0.28), tone(659, 659, 60, 1, 0.28)),
                                   concat(tone(784, 784, 60, 1, 0.28), tone(1047, 1047, 160, 1, 0.28)));
    case SF_HURT:    return concat(tone(260, 70, 300, 0, 0.42), tone(300, 60, 200, 2, 0.35));
    case SF_SKILL:   return tone(200, 1700, 380, 1, 0.38);
    case SF_WARN:    return concat(tone(500, 900, 240, 0, 0.3), tone(900, 500, 240, 0, 0.3));
    case SF_CLEAR:   return concat(concat(tone(523, 523, 110, 1, 0.3), tone(523, 523, 110, 1, 0.3)),
                                   concat(tone(659, 659, 110, 1, 0.3), tone(784, 784, 420, 1, 0.3)));
    case SF_MENU:    return tone(660, 880, 60, 1, 0.25);
    case SF_GRAZE:   return tone(1900, 2700, 35, 1, 0.16);
    default:         return tone(1300, 90, 650, 3, 0.55);
  }
}

void initSound() {
  try {
    AudioFormat fmt = new AudioFormat(SR, 16, 1, true, false);
    for (int id = 0; id < NSFX; id++) {
      byte[] data = synthFor(id);
      int copies = (id == SF_SHOOT || id == SF_HIT || id == SF_COIN) ? 3 : 2;
      sfxPool[id] = new Clip[copies];
      for (int c = 0; c < copies; c++) {
        Clip clip = AudioSystem.getClip();
        clip.open(fmt, data, 0, data.length);
        sfxPool[id][c] = clip;
      }
    }
    sfxOK = true;
  } catch (Throwable t) {
    sfxOK = false;
    println("Sound disabled: " + t.getClass().getSimpleName());
  }
}

void sfx(int id) {
  if (!sfxOK || !soundOn) return;
  if (frameCount - sfxLast[id] < 3) return;      // throttle spam
  sfxLast[id] = frameCount;
  try {
    Clip c = sfxPool[id][sfxIdx[id]];
    sfxIdx[id] = (sfxIdx[id] + 1) % sfxPool[id].length;
    if (c.isRunning()) c.stop();
    c.setFramePosition(0);
    c.start();
  } catch (Throwable t) {
    sfxOK = false;
  }
}

// =============================================================================
//   HELPERS
// =============================================================================
float dist2(float x1, float y1, float x2, float y2) {
  float dx = x1 - x2, dy = y1 - y2;
  return dx * dx + dy * dy;
}

int mult() { return min(8, 1 + combo / 5); }

void addScore(int v) {
  score += v;
  if (score >= nextLife && player != null) {
    player.lives = min(9, player.lives + 1);
    fxText(player.x, player.y - 40, "1UP!", C_GREEN);
    sfx(SF_POWER);
    nextLife += (nextLife < 100000) ? 70000 : 100000;
  }
}

void scoreKill(int base) {
  addScore(base * mult());
  combo++;
  comboT = 150;
  if (combo > maxCombo) maxCombo = combo;
}

void graze() {
  grazeCount++;
  addScore(25);
  if (player != null) player.gainEnergy(2.0);
  comboT = max(comboT, 100);
}

// removes every enemy bullet, turning them into sparks (and a little score)
void clearBullets(boolean award) {
  for (int i = 0; i < ebs.size(); i++) {
    EBullet b = ebs.get(i);
    if (b.solid) continue;
    if (award) addScore(5);
    if (i % 2 == 0) fxSpark(b.x, b.y, 1, 1);
    b.dead = true;
  }
}

Object findTarget(float x, float y) {
  Object best = null;
  float bd = 1e12f;
  for (int i = 0; i < enemies.size(); i++) {
    Enemy e = enemies.get(i);
    if (e.dead || e.deco || e.ghost() || e.y < 10) continue;
    float d = dist2(x, y, e.x, e.y);
    if (d < bd) { bd = d; best = e; }
  }
  if (boss != null && boss.alive()) {
    float d = dist2(x, y, boss.x, boss.y) * 0.5;
    if (d < bd) { bd = d; best = boss; }
  }
  return best;
}

boolean targetValid(Object o) {
  if (o instanceof Enemy) { Enemy e = (Enemy)o; return !e.dead && !e.ghost() && e.y > -10 && e.y < H + 20; }
  if (o instanceof Boss) { return boss == o && boss.alive(); }
  return false;
}
float targetX(Object o) { return (o instanceof Enemy) ? ((Enemy)o).x : ((Boss)o).x; }
float targetY(Object o) { return (o instanceof Enemy) ? ((Enemy)o).y : ((Boss)o).y; }

// =============================================================================
//   PLAYER BULLETS
// =============================================================================
class PBullet {
  float x, y, vx, vy, dmg, r = 7, ang, spd;
  int imgId, kind, life = 140;
  boolean dead, pierce;
  ArrayList<Object> hit = new ArrayList<Object>();
  Object target;

  // kind: 0 straight, 1 homing missile, 2 piercing needle
  PBullet(float x, float y, float ang, float spd, float dmg, int imgId, int kind) {
    this.x = x; this.y = y; this.ang = ang; this.spd = spd; this.dmg = dmg;
    this.imgId = imgId; this.kind = kind;
    vx = sin(ang) * spd;
    vy = -cos(ang) * spd;
    pierce = (kind == 2);
    if (kind == 1) { r = 9; life = 200; }
    if (kind == 2) r = 9;
    if (imgId >= 2 && kind == 0) r = 9;
  }

  boolean hasHit(Object o) { return hit.contains(o); }

  void update() {
    if (kind == 1) steer();
    x += vx; y += vy;
    life--;
    if (y < -50 || y > H + 50 || x < -50 || x > W + 50 || life <= 0) dead = true;
    if (kind == 1 && frameCount % 4 == 0) fxSmoke(x - vx * 1.6, y - vy * 1.6);
  }

  void steer() {
    if (target == null || !targetValid(target)) target = findTarget(x, y);
    spd = min(11.5, spd + 0.3);
    float cur = atan2(vy, vx);
    if (target != null) {
      float want = atan2(targetY(target) - y, targetX(target) - x);
      float d = want - cur;
      while (d > PI) d -= TWO_PI;
      while (d < -PI) d += TWO_PI;
      cur += constrain(d, -0.14, 0.14);
    }
    vx = cos(cur) * spd;
    vy = sin(cur) * spd;
  }

  void display() {
    if (kind == 1) {
      float h = atan2(vy, vx);
      int o = round(h / (PI / 4));
      o = ((o % 8) + 8) % 8;
      spr(imgMissile[(8 - o) % 8], x, y);
    } else if (abs(ang) > 0.02) {
      sprRot(imgPB[imgId], x, y, ang);
    } else {
      spr(imgPB[imgId], x, y);
    }
  }
}

void pbAt(float x, float y, float ang, float spd, float dmg, int imgId, int kind) {
  pbs.add(new PBullet(x, y, ang, spd, dmg, imgId, kind));
}

// =============================================================================
//   PLAYER
// =============================================================================
class Player {
  float x = W / 2, y = H - 120, spd, energy;
  int type, hp, hpMax, lives, wl = 1;
  int fireCd, mslCd, inv, flash, shieldHits, spikyT, rapidT, helperT, invincT;
  int skillT, barrage, novaT, novaId, shots, respawnT;
  boolean alive = true;
  float hitR = 4;
  float[] hxs = new float[2], hys = new float[2];

  Player(int t) {
    type = t;
    spd = SHIP_SPD[t];
    hpMax = SHIP_HP[t];
    hp = hpMax;
    lives = D_LIVES[diffSel];
    hxs[0] = x - 40; hxs[1] = x + 40; hys[0] = y; hys[1] = y;
  }

  void stageReset() {
    x = W / 2; y = H - 120;
    inv = max(inv, 120);
    if (!alive && lives >= 0 && respawnT <= 0) { alive = true; hp = hpMax; }
  }

  boolean spikyActive() { return spikyT > 0 || (type == 3 && skillT > 0); }
  int helperCount() {
    int perm = 0;
    if (type == 3) perm = (wl >= 5) ? 2 : (wl >= 3 ? 1 : 0);
    int tmp = helperT > 0 ? 2 : 0;
    return max(perm, tmp);
  }
  void gainEnergy(float e) { energy = min(100, energy + e); }
  boolean canGraze() { return alive && inv <= 0; }

  void update() {
    if (!alive) {
      if (respawnT > 0) { respawnT--; if (respawnT == 0) respawn(); }
      return;
    }
    if (inv > 0) inv--;
    if (flash > 0) flash--;
    if (spikyT > 0) spikyT--;
    if (rapidT > 0) rapidT--;
    if (helperT > 0) helperT--;
    if (invincT > 0) invincT--;
    if (fireCd > 0) fireCd--;

    // ---- movement
    float s = spd * (kFocus ? 0.45 : 1.0);
    if (type == 1 && skillT > 0) s *= 0.6;
    float dx = (kRight ? 1 : 0) - (kLeft ? 1 : 0);
    float dy = (kDown ? 1 : 0) - (kUp ? 1 : 0);
    if (dx != 0 && dy != 0) { dx *= 0.7071; dy *= 0.7071; }
    x = constrain(x + dx * s, 24, W - 24);
    y = constrain(y + dy * s, 30, H - 30);
    if (mouseMode) {                       // ship chases the mouse pointer
      float cap = kFocus ? s * 2.4 : 80;   // follow the pointer almost 1:1; Focus keeps it slow and precise
      x = constrain(x + constrain(mouseX - x, -cap, cap), 24, W - 24);
      y = constrain(y + constrain(mouseY - y, -cap, cap), 30, H - 30);
    }

    // ---- helpers follow
    int hc = helperCount();
    for (int i = 0; i < 2; i++) {
      float tx = x + (i == 0 ? -44 : 44), ty = y + 10;
      hxs[i] = lerp(hxs[i], tx, 0.22);
      hys[i] = lerp(hys[i], ty, 0.22);
    }

    // ---- shooting
    boolean canShoot = !(type == 1 && skillT > 0);
    if (kFire && canShoot && fireCd <= 0) {
      shoot();
      fireCd = max(2, round(SHIP_DELAY[type] * (rapidT > 0 ? 0.6 : 1.0)));
    }
    if (type == 2 && wl >= 2 && kFire && canShoot) {
      mslCd--;
      if (mslCd <= 0) {
        launchMissiles();
        int[] cd = { 0, 0, 28, 22, 17, 13 };
        mslCd = cd[wl];
      }
    }

    // ---- skill
    if (skillReq && energy >= 100 && skillT <= 0 && novaT <= 0 && barrage <= 0) activateSkill();
    updateSkill();

    // ---- spiky armor hurts what it touches
    if (spikyActive()) {
      for (int i = 0; i < enemies.size(); i++) {
        Enemy e = enemies.get(i);
        if (!e.dead && !e.deco && dist2(x, y, e.x, e.y) < sq(56 + e.r)) e.damage(0.8);
      }
      for (int i = 0; i < asteroids.size(); i++) {
        Asteroid a = asteroids.get(i);
        if (!a.dead && dist2(x, y, a.x, a.y) < sq(56 + a.r)) a.damage(0.8);
      }
      if (boss != null && boss.alive() && boss.hits(x, y, 52)) boss.damage(0.55);
    }
    if (invincT > 0 && frameCount % 3 == 0) fxSpark(x + random(-22, 22), y + random(-22, 22), (int)random(6), 1);
  }

  void shoot() {
    int L = wl;
    switch (type) {
      case 0: {
        float[][] P = { { -8, 8 }, { -10, 0, 10 }, { -6, 6, -18, 18 }, { 0, -10, 10, -22, 22 }, { -6, 6, -16, 16, -26, 26 } };
        float[] a = P[L - 1];
        for (int i = 0; i < a.length; i++) pbAt(x + a[i], y - 16 + abs(a[i]) * 0.15, a[i] * 0.0045, 15, 1.0, 0, 0);
        break;
      }
      case 1: {
        int[] cnt = { 3, 5, 5, 7, 9 };
        float[] stp = { 0.13, 0.10, 0.12, 0.10, 0.09 };
        int n = cnt[L - 1];
        float dmg = (L >= 3) ? 1.15 : 1.0;
        for (int i = 0; i < n; i++) {
          float a = (i - (n - 1) / 2.0) * stp[L - 1];
          pbAt(x + a * 28, y - 14, a, 13.5, dmg, 1, 0);
        }
        break;
      }
      case 2: {
        int[] cnt = { 1, 2, 2, 3, 3 };
        int n = cnt[L - 1];
        for (int i = 0; i < n; i++) {
          float ox = (i - (n - 1) / 2.0) * 17;
          pbAt(x + ox, y - 18, 0, 14, 2.3, 2, 0);
        }
        break;
      }
      case 3: {
        int[] cnt = { 2, 2, 3, 3, 4 };
        int n = cnt[L - 1];
        for (int i = 0; i < n; i++) {
          float ox = (i - (n - 1) / 2.0) * (n > 2 ? 15 : 22);
          pbAt(x + ox, y - 16, ox * 0.003, 12, 1.5, 3, 0);
        }
        break;
      }
      default: {
        int[] cnt = { 1, 2, 3, 3, 5 };
        int n = cnt[L - 1];
        for (int i = 0; i < n; i++) {
          float c = i - (n - 1) / 2.0;
          float ox = c * ((L >= 4) ? 9 : 14);
          float a = (L >= 4) ? c * 0.07 : 0;
          pbAt(x + ox, y - 24, a, 17, 3.2, 4, 2);
        }
        break;
      }
    }
    int hc = helperCount();
    for (int i = 0; i < hc; i++) pbAt(hxs[i], hys[i] - 14, 0, 13, 0.9, 0, 0);
    shots++;
    if (shots % 3 == 0) sfx(SF_SHOOT);
  }

  void launchMissiles() {
    int pairs = (wl >= 4) ? 2 : 1;
    for (int p = 0; p < pairs; p++) {
      float a = 0.55 + p * 0.7;
      pbAt(x - 14, y - 4, -a, 6, 3.0, 0, 1);
      pbAt(x + 14, y - 4, a, 6, 3.0, 0, 1);
    }
  }

  // ------------------------------------------------------------- skills
  void activateSkill() {
    energy = 0;
    sfx(SF_SKILL);
    flashT = 8; flashCol = 0xFFFFFFFF;
    switch (type) {
      case 0: chainLightning(); inv = max(inv, 50); break;
      case 1: skillT = 150; inv = max(inv, 60); break;
      case 2: barrage = 16; inv = max(inv, 50); break;
      case 3: skillT = 300; break;
      default: novaT = 1; novaId = frameCount; inv = max(inv, 70); sfx(SF_NOVA); shake = 10; break;
    }
  }

  void chainLightning() {
    ArrayList<Object> used = new ArrayList<Object>();
    float cx = x, cy = y;
    for (int n = 0; n < 10; n++) {
      Object best = null;
      float bd = 1e12f;
      for (int i = 0; i < enemies.size(); i++) {
        Enemy e = enemies.get(i);
        if (e.dead || e.deco || e.y < 0 || used.contains(e)) continue;
        float d = dist2(cx, cy, e.x, e.y);
        if (d < bd) { bd = d; best = e; }
      }
      if (boss != null && boss.alive() && !used.contains(boss)) {
        float d = dist2(cx, cy, boss.x, boss.y);
        if (d < bd) { bd = d; best = boss; }
      }
      if (best == null) break;
      used.add(best);
      float tx = targetX(best), ty = targetY(best);
      fxBolt(cx, cy, tx, ty, 0);
      if (best instanceof Enemy) ((Enemy)best).damage(20);
      else ((Boss)best).damage(150);
      fxExplosion(tx, ty, 0.8);
      cx = tx; cy = ty;
    }
    if (used.size() == 0) fxBolt(x, y, x, 0, 0);
    shake = max(shake, 7);
  }

  void updateSkill() {
    // HYPER LASER (WIDE)
    if (type == 1 && skillT > 0) {
      skillT--;
      float half = 36;
      if (frameCount % 3 == 0) {
        for (int i = 0; i < enemies.size(); i++) {
          Enemy e = enemies.get(i);
          if (!e.dead && !e.deco && e.y < y && abs(e.x - x) < half + e.r) e.damage(9);
        }
        for (int i = 0; i < asteroids.size(); i++) {
          Asteroid a = asteroids.get(i);
          if (!a.dead && a.y < y && abs(a.x - x) < half + a.r) a.damage(9);
        }
        if (boss != null && boss.alive() && boss.y < y && abs(boss.x - x) < half + 60) boss.damage(9);
      }
      for (int i = 0; i < ebs.size(); i++) {
        EBullet b = ebs.get(i);
        if (!b.solid && !b.dead && b.y < y && abs(b.x - x) < half + b.r) { b.dead = true; fxSpark(b.x, b.y, 1, 1); addScore(5); }
      }
      if (frameCount % 2 == 0) fxSpark(x + random(-30, 30), random(0, y), 0, 1);
      shake = max(shake, 3);
    } else if (type == 3 && skillT > 0) {
      skillT--;
    }
    // MISSILE BARRAGE (ROCKET)
    if (type == 2 && barrage > 0) {
      if (frameCount % 3 == 0) {
        int side = (barrage % 2 == 0) ? -1 : 1;
        float a = side * (0.4 + random(0.9));
        pbAt(x + side * 16, y - 6, a, 5, 22, 0, 1);
        barrage--;
        sfx(SF_SHOOT);
      }
    }
    // GRAVITY NOVA (ORBIT)
    if (type == 4 && novaT > 0) {
      novaT++;
      float rad = novaT * 15;
      for (int i = 0; i < ebs.size(); i++) {
        EBullet b = ebs.get(i);
        if (!b.solid && !b.dead && dist2(b.x, b.y, x, y) < rad * rad) { b.dead = true; fxSpark(b.x, b.y, 3, 1); addScore(5); }
      }
      for (int i = 0; i < enemies.size(); i++) {
        Enemy e = enemies.get(i);
        if (!e.dead && !e.deco && e.novaMark != novaId && dist2(x, y, e.x, e.y) < sq(rad + e.r)) { e.novaMark = novaId; e.damage(28); }
      }
      for (int i = 0; i < asteroids.size(); i++) {
        Asteroid a = asteroids.get(i);
        if (!a.dead && a.novaMark != novaId && dist2(x, y, a.x, a.y) < sq(rad + a.r)) { a.novaMark = novaId; a.damage(30); }
      }
      if (boss != null && boss.alive() && boss.novaMark != novaId && dist2(x, y, boss.x, boss.y) < sq(rad + 50)) {
        boss.novaMark = novaId; boss.damage(200);
      }
      if (novaT > 45) novaT = 0;
    }
  }

  // ------------------------------------------------------------- damage
  boolean hurt() {
    if (!alive || inv > 0 || invincT > 0 || (type == 3 && skillT > 0)) return false;
    if (state == ST_CLEAR || state == ST_WIN || state == ST_OVER) return false;
    if (shieldHits > 0) {
      shieldHits--;
      inv = 80;
      fxRing(x, y, 70, C_BLUE, 16);
      fxSpark(x, y, 3, 8);
      sfx(SF_HURT);
      hitStop = 3;
      return true;
    }
    hp--;
    inv = 120; flash = 14;
    shake = max(shake, 9);
    flashT = 7; flashCol = 0xFFDF2540;
    combo = 0; comboT = 0;
    stageDamageTaken++;
    hitStop = 5;
    sfx(SF_HURT);
    fxSpark(x, y, 2, 10);
    if (hp <= 0) die();
    return true;
  }

  void die() {
    alive = false;
    fxExplosionBig(x, y);
    sfx(SF_BIGBOOM);
    shake = 18;
    clearBullets(false);
    wl = max(1, wl - 1);
    spikyT = 0; skillT = 0; helperT = 0; shieldHits = 0; rapidT = 0; barrage = 0; novaT = 0;
    energy = max(energy, 30);
    if (lives > 0) {
      lives--;
      respawnT = 100;
    } else {
      respawnT = 0;
      gameOver();
    }
  }

  void respawn() {
    alive = true;
    hp = hpMax;
    x = W / 2; y = H - 120;
    inv = 210;
    fxRing(x, y, 80, C_WHITE, 20);
  }

  // ------------------------------------------------------------- drawing
  void display() {
    if (!alive) return;
    boolean blink = (inv > 0 && (frameCount / 3) % 2 == 0);
    int hc = helperCount();
    for (int i = 0; i < hc; i++) {
      spr(imgHelper, hxs[i], hys[i] + sin(frameCount * 0.15 + i * 3) * 2);
    }
    if (!blink) {
      // engine flames
      float fl = 6 + random(10);
      fill(C_ORANGE); rect(round(x) - 12, round(y) + 18, 6, round(fl));
      rect(round(x) + 6, round(y) + 18, 6, round(fl));
      fill(C_YELLOW); rect(round(x) - 11, round(y) + 18, 4, round(fl * 0.6));
      rect(round(x) + 7, round(y) + 18, 4, round(fl * 0.6));
      spr(imgShip[type], x, y);
    }
    if (shieldHits > 0) {
      if (shieldHits > 1 || (frameCount / 5) % 2 == 0) spr(imgShield, x, y);
    }
    if (spikyActive()) {
      boolean ending = (type == 3 && skillT < 50 && skillT > 0) || (spikyT < 90 && spikyT > 0 && !(type == 3 && skillT > 0));
      if (!ending || (frameCount / 4) % 2 == 0) sprRot(imgSpiky, x, y, frameCount * 0.07);
    }
    if (invincT > 0 && (invincT > 90 || (frameCount / 4) % 2 == 0)) {
      noFill();
      stroke(C_YELLOW);
      strokeWeight(3);
      ellipse(round(x), round(y), 62 + sin(frameCount * 0.3) * 4, 62 + sin(frameCount * 0.3) * 4);
      noStroke();
    }
    if (kFocus || optHitbox) {
      sprRot(imgCross, x, y, frameCount * 0.04);
      rectC(x, y, 8, 8, C_RED);
      rectC(x, y, 4, 4, C_WHITE);
      drawGrazeRing(x, y, hitR);
    }
    // hyper laser beam
    if (type == 1 && skillT > 0) drawBeam();
    // gravity nova ring
    if (type == 4 && novaT > 0) {
      float rad = novaT * 15;
      noFill();
      stroke(C_BLUE); strokeWeight(10);
      ellipse(round(x), round(y), rad * 2, rad * 2);
      stroke(C_WHITE); strokeWeight(4);
      ellipse(round(x), round(y), rad * 2 - 12, rad * 2 - 12);
      stroke(C_PURPLE); strokeWeight(3);
      ellipse(round(x), round(y), rad * 2 + 18, rad * 2 + 18);
      noStroke();
    }
  }

  void drawBeam() {
    float w = (skillT > 130) ? (150 - skillT) * 2.2 : 36;
    if (skillT < 20) w = skillT * 1.8;
    w = max(6, w);
    fill(C_BLUE, 120);
    rect(round(x - w - 6), 0, round(w * 2 + 12), round(y - 10));
    int seg = 80;
    for (int yy = (int)y - 40, i = 0; yy > -seg; yy -= seg, i++) {
      PImage im = imgBeam[((frameCount / 2) + i) % 3];
      image(im, round(x), yy, round(w * 2), seg);
    }
    fill(C_WHITE);
    rect(round(x - w * 0.25), 0, round(w * 0.5), round(y - 10));
  }
}

// =============================================================================
//   COLLISIONS
// =============================================================================
void collideAll() {
  Player p = player;

  // ---- player bullets
  for (int i = pbs.size() - 1; i >= 0; i--) {
    PBullet b = pbs.get(i);
    if (b.dead) continue;
    for (int j = 0; j < asteroids.size() && !b.dead; j++) {
      Asteroid a = asteroids.get(j);
      if (a.dead || b.hasHit(a)) continue;
      if (dist2(b.x, b.y, a.x, a.y) < sq(a.r + b.r)) {
        a.damage(b.dmg);
        fxSpark(b.x, b.y, 0, 1);
        if (b.pierce) b.hit.add(a); else b.dead = true;
      }
    }
    for (int j = 0; j < enemies.size() && !b.dead; j++) {
      Enemy e = enemies.get(j);
      if (e.dead || e.deco || e.y < -10 || b.hasHit(e)) continue;
      if (dist2(b.x, b.y, e.x, e.y) < sq(e.r + b.r)) {
        if (e.ghost()) continue;
        e.damage(b.dmg);
        fxSpark(b.x, b.y, 0, 1);
        if (b.pierce) b.hit.add(e); else b.dead = true;
      }
    }
    if (!b.dead && boss != null && boss.haloBlock(b.x, b.y, b.r)) {
      b.dead = true;
      fxSpark(b.x, b.y, 5, 2);
    }
    if (!b.dead && boss != null && boss.alive() && !b.hasHit(boss) && boss.hits(b.x, b.y, b.r)) {
      boss.damage(b.dmg);
      fxSpark(b.x, b.y, 0, 1);
      if (b.pierce) b.hit.add(boss); else b.dead = true;
    }
  }

  if (!p.alive) return;

  // ---- enemy bullets
  boolean spiky = p.spikyActive();
  for (int i = 0; i < ebs.size(); i++) {
    EBullet b = ebs.get(i);
    if (b.dead) continue;
    float d2 = dist2(b.x, b.y, p.x, p.y);
    if (spiky && !b.solid && d2 < sq(56 + b.r)) {
      b.dead = true;
      fxSpark(b.x, b.y, 1, 1);
      addScore(5);
      continue;
    }
    if (d2 < sq(b.r + p.hitR)) {
      if (p.hurt() && !b.solid) b.dead = true;
    } else if (!b.grazed && p.canGraze() && grazeNear(b.x, b.y, b.vx, b.vy, b.r, p.x, p.y, p.hitR)) {
      b.grazed = true;
      graze();
      grazeFx(b.x, b.y);
    }
  }

  // ---- bodies
  for (int i = 0; i < enemies.size(); i++) {
    Enemy e = enemies.get(i);
    if (e.dead || e.deco || e.y < 0 || e.ghost()) continue;
    if (dist2(e.x, e.y, p.x, p.y) < sq(e.r * 0.8 + p.hitR + 3)) {
      if (p.hurt()) e.damage(6);
    }
  }
  for (int i = 0; i < asteroids.size(); i++) {
    Asteroid a = asteroids.get(i);
    if (a.dead) continue;
    if (dist2(a.x, a.y, p.x, p.y) < sq(a.r * 0.85 + p.hitR + 3)) {
      if (p.hurt()) a.damage(8);
    }
  }
  if (boss != null && boss.alive() && boss.touch(p.x, p.y, p.hitR)) p.hurt();
  for (int i = 0; i < hazards.size(); i++) {
    Hazard h = hazards.get(i);
    if (h.hits(p.x, p.y, p.hitR)) p.hurt();
  }

  // ---- pickups
  for (int i = 0; i < pickups.size(); i++) {
    Pickup k = pickups.get(i);
    if (!k.dead && k.age > 8 && dist2(k.x, k.y, p.x, p.y) < sq(k.r + 18)) k.collect();
  }
}

// =============================================================================
//   DIFFICULTY
// =============================================================================
float hpMul()   { return D_HP[diffSel] * (1 + 0.30 * loopNo) * (1 + 0.05 * theme); }
float fireMul() { return D_FIRE[diffSel] * (1 + 0.08 * min(loopNo, 5)) * (1 + 0.03 * theme); }
float bspd()    { return D_BSPD[diffSel] * (1 + 0.05 * min(loopNo, 4)); }
int   interval(float base) { return max(22, round(base / fireMul())); }

// =============================================================================
//   ENEMY BULLETS
// =============================================================================
class EBullet {
  float x, y, vx, vy, r, acc = 1, curve, spin;
  int kind, t, burstT = -1, burstN, life = 900;
  boolean dead, grazed, solid;

  EBullet(float x, float y, float ang, float spd, int kind) {
    this.x = x; this.y = y; this.kind = kind;
    vx = cos(ang) * spd;
    vy = sin(ang) * spd;
    r = ebRad[kind];
  }

  void update() {
    t++;
    if (curve != 0) {
      float c = cos(curve), s = sin(curve);
      float nx = vx * c - vy * s, ny = vx * s + vy * c;
      vx = nx; vy = ny;
    }
    if (acc != 1) { vx *= acc; vy *= acc; }
    x += vx; y += vy;
    life--;
    if (burstT > 0 && t >= burstT) {
      for (int i = 0; i < burstN; i++) {
        float a = TWO_PI * i / burstN + t * 0.1;
        EBullet b = new EBullet(x, y, a, 2.4 * bspd(), EB_BUBS);
        ebs.add(b);
      }
      fxSpark(x, y, 3, 6);
      dead = true;
    }
    if (x < -70 || x > W + 70 || y < -90 || y > H + 70 || life <= 0) dead = true;
  }

  void display() {
    PImage[] fr = ebImg[kind];
    int fi = 0;
    if (fr.length > 1) fi = (kind == EB_BUBS || kind == EB_BUBL) ? ((t / 7) % 3) : ((t / 4) % fr.length);
    if (kind == EB_AXE) {
      sprRot(fr[(t / 5) % 2], x, y, t * 0.22);
    } else if (ebRot[kind]) {
      sprRot(fr[0], x, y, atan2(vy, vx) + HALF_PI);
    } else {
      spr(fr[fi], x, y);
    }
  }
}

EBullet ebAng(float x, float y, float ang, float spd, int kind) {
  EBullet b = new EBullet(x, y, ang, spd * bspd(), kind);
  if (ebs.size() < 900) ebs.add(b);
  return b;
}

float aimAng(float x, float y) {
  float px = (player != null) ? player.x : W / 2;
  float py = (player != null) ? player.y : H - 100;
  return atan2(py - y, px - x);
}

EBullet ebAim(float x, float y, float spd, int kind, float off) {
  return ebAng(x, y, aimAng(x, y) + off, spd, kind);
}

void ebRing(float x, float y, int n, float spd, int kind, float rot) {
  for (int i = 0; i < n; i++) ebAng(x, y, rot + TWO_PI * i / n, spd, kind);
}

// fan of n bullets centred on `base`, `spread` radians wide in total
void ebFan(float x, float y, int n, float spread, float spd, int kind, float base) {
  for (int i = 0; i < n; i++) {
    float a = (n == 1) ? base : base - spread / 2 + spread * i / (n - 1);
    ebAng(x, y, a, spd, kind);
  }
}

// =============================================================================
//   ENEMIES
// =============================================================================
float[] EN_HP  = { 3, 5, 8, 6, 36, 10, 6, 7, 12, 16 };
int[]   EN_PTS = { 100, 150, 250, 300, 1500, 350, 200, 250, 300, 500 };
float[] EN_R   = { 17, 17, 19, 17, 28, 19, 17, 19, 19, 19 };

class Enemy {
  int type, mode, t, drop, flash, fireT, burst, cnt, st2, t2, novaMark;
  float x, y, x0, y0, a, b, ph, r, hp;
  boolean dead, deco;

  Enemy(int type, float x, float y, int mode, float a, float b, int drop) {
    this.type = type; this.x = x; this.y = y; this.x0 = x; this.y0 = y;
    this.mode = mode; this.a = a; this.b = b; this.drop = drop;
    hp = max(1, EN_HP[type] * hpMul());
    r = EN_R[type];
    fireT = interval(60 + random(60));
    ph = random(TWO_PI);
  }

  boolean ghost() { return type == EN_STEALTH && (t % 150) >= 95; }

  void update() {
    t++;
    if (flash > 0) flash--;
    switch (mode) {
      case 0: x += b; y += a; break;
      case 1: y += a; x = x0 + sin(t * 0.045 + ph) * b; break;
      case 2:
        if (st2 == 0) { y += 2.4; if (y >= a) { y = a; st2 = 1; t2 = 0; } }
        else if (st2 == 1) { t2++; x = x0 + sin(t * 0.03 + ph) * 28; if (t2 >= b) st2 = 2; }
        else { y -= 2.4; }
        break;
      case 3: x += a; y += b; break;
      case 4: {
        float ta = aimAng(x, y);
        if (player == null || !player.alive) ta = HALF_PI;
        if (t2 == 0) { t2 = 1; st2 = 0; a = max(a, 0.5); ph = HALF_PI; }
        float d = ta - ph;
        while (d > PI) d -= TWO_PI;
        while (d < -PI) d += TWO_PI;
        ph += constrain(d, -b, b);
        x += cos(ph) * a; y += sin(ph) * a;
        break;
      }
      case 5:
        y0 += a;
        x = x0 + cos(t * 0.06 + ph) * b;
        y = y0 + sin(t * 0.06 + ph) * b * 0.8;
        break;
      default: break;
    }

    if (!deco && type == EN_STEALTH && mode == 0 && player != null && player.alive && !ghost()) {
      x += constrain((player.x - x) * 0.012, -1.2, 1.2);       // slowly drifts toward the player
    }

    if (!deco) {
      fireT--;
      if (fireT <= 0 && y > 25 && y < H - 90 && !(mode == 2 && st2 == 2)) fire();
    }
    if (y > H + 60 || x < -90 || x > W + 90 || y < -260 || (mode == 2 && st2 == 2 && y < -60)) dead = true;
  }

  void fire() {
    switch (type) {
      case EN_ANT:
        if (loopNo > 0 || diffSel == 2) ebAim(x, y + 10, 2.8, EB_RR, 0);
        fireT = interval(170);
        break;
      case EN_GLIDER:
        ebAim(x, y + 10, 3.3, EB_RR, 0);
        fireT = interval(120);
        break;
      case EN_SAT:
        ebFan(x, y + 12, 3, 0.55, 2.8, EB_RY, HALF_PI);
        fireT = interval(100);
        break;
      case EN_STEALTH:
        if (!ghost()) { ebAim(x, y + 8, 3.6, EB_DB, -0.12); ebAim(x, y + 8, 3.6, EB_DB, 0.12); }
        fireT = interval(95);
        break;
      case EN_CRUISER:
        cnt++;
        if (cnt % 3 != 0) {
          for (int i = 0; i < 3; i++) ebAim(x, y + 20, 4.2 + i * 0.5, EB_PR, 0);
          fireT = interval(32);
        } else {
          ebRing(x, y + 10, 14, 2.6, EB_RY, t * 0.05);
          fireT = interval(75);
        }
        break;
      case EN_UFO:
        ebRing(x, y + 8, 8, 2.5, EB_DY, t * 0.07);
        fireT = interval(105);
        break;
      case EN_WASP:
        ebAim(x, y + 8, 3.7, EB_DR, -0.08);
        ebAim(x, y + 8, 3.7, EB_DR, 0.08);
        fireT = interval(85);
        break;
      case EN_SQUID:
        ebAng(x - 8, y + 12, HALF_PI - 0.2, 3.0, EB_RB);
        ebAng(x + 8, y + 12, HALF_PI + 0.2, 3.0, EB_RB);
        fireT = interval(72);
        break;
      case EN_OCTO:
        burst++;
        for (int arm = 0; arm < 3; arm++) ebAng(x, y + 8, burst * 0.42 + arm * TWO_PI / 3, 2.6, EB_RG);
        if (burst % 10 == 0) fireT = interval(90); else fireT = interval(7);
        break;
      default:
        fireT = 9999;
        break;
    }
  }

  void damage(float d) {
    if (dead || ghost()) return;
    hp -= d;
    flash = 3;
    if (hp <= 0) kill(); else sfx(SF_HIT);
  }

  void kill() {
    dead = true;
    if (deco) return;
    scoreKill(EN_PTS[type]);
    boolean big = (type == EN_CRUISER);
    fxExplosion(x, y, big ? 1.8 : 1.0);
    sfx(big ? SF_BIGBOOM : SF_BOOM);
    if (player != null) player.gainEnergy(2.5 + EN_HP[type] * 0.25);
    if (big) { shake = max(shake, 8); hitStop = 3; for (int i = 0; i < 4; i++) pickups.add(new Pickup(x, y, P_ORE, 0)); }
    if (drop >= 0) pickups.add(new Pickup(x, y, drop, 0));
    else if (random(1) < 0.30) dropCoin(x, y);
    if (type == EN_SUCKER) ebRing(x, y, 6, 2.3, EB_RR, random(TWO_PI));
    fxText(x, y - 20, "+" + (EN_PTS[type] * mult()), C_WHITE);
  }

  void display() {
    int nf = enFrames[type];
    int fi = (nf > 1) ? (t / 10) % nf : 0;
    if (ghost()) { spr(enGhost[type][0], x, y); return; }
    PImage im = enImg[type][fi];
    if (flash > 0 || (drop >= 0 && (frameCount / 7) % 2 == 0)) im = enFlash[type][fi];
    spr(im, x, y);
  }
}

void dropCoin(float x, float y) {
  float r = random(1);
  int t = (r < 0.70) ? P_COIN_B : (r < 0.93 ? P_COIN_S : P_COIN_G);
  pickups.add(new Pickup(x, y, t, 0));
}

// =============================================================================
//   STAGE SCRIPT
// =============================================================================
class Spawn {
  int t, type, mode, drop;
  float x, y, a, b, c;
  Spawn(int t, int type, int mode, float x, float y, float a, float b, float c) {
    this.t = t; this.type = type; this.mode = mode; this.x = x; this.y = y;
    this.a = a; this.b = b; this.c = c; this.drop = -1;
  }
}

void addSpawn(int t, int type, int mode, float x, float y, float a, float b, float c) {
  spawns.add(new Spawn(t, type, mode, x, y, a, b, c));
}

void patRow(int t, int type, int n, int mode, float a, float b) {
  for (int i = 0; i < n; i++) addSpawn(t, type, mode, lerp(70, W - 70, (i + 0.5) / n), -30, a, b, i * 0.4);
}
void patColumn(int t, int type, int n, float x, int mode, float a, float b) {
  for (int i = 0; i < n; i++) addSpawn(t + i * 16, type, mode, x, -30, a, b, 0);
}
void patVee(int t, int type, int n, float a) {
  float cx = random(150, W - 150);
  addSpawn(t, type, 0, cx, -30, a, 0, 0);
  for (int k = 1; k <= (n - 1) / 2 + 1 && k * 2 <= n; k++) {
    addSpawn(t, type, 0, cx - k * 50, -30 - k * 36, a, 0, 0);
    addSpawn(t, type, 0, cx + k * 50, -30 - k * 36, a, 0, 0);
  }
}
void patSide(int t, int type, int n, boolean fromLeft, float vx, float vy) {
  float yy = random(70, 220);
  for (int i = 0; i < n; i++)
    addSpawn(t + i * 18, type, 3, fromLeft ? -30 : W + 30, yy, fromLeft ? vx : -vx, vy, 0);
}
void patHover(int t, int type, int n, float hold) {
  for (int i = 0; i < n; i++)
    addSpawn(t + i * 10, type, 2, lerp(110, W - 110, (i + 0.5) / n), -30, 120 + (i % 2) * 55, hold, i);
}
void patChase(int t, int type, int n, float spd) {
  for (int i = 0; i < n; i++) addSpawn(t + i * 24, type, 4, random(60, W - 60), -30, spd, 0.035, 0);
}
void patLoop(int t, int type, int n) {
  float cx = random(150, W - 150);
  for (int i = 0; i < n; i++) addSpawn(t + i * 20, type, 5, cx, -90, 1.3, 70, 0);
}

int chooseDrop() {
  int[] ty = { P_WEAPON, P_HEART, P_SHIELD, P_HELPER, P_ENERGY, P_RAPID, P_SPIKY, P_INVINC, P_LIFE };
  int[] wt = { 30, 13, 13, 12, 14, 10, 5, 3, 2 };
  int tot = 0;
  for (int i = 0; i < wt.length; i++) tot += wt[i];
  int r = (int)random(tot);
  for (int i = 0; i < wt.length; i++) { r -= wt[i]; if (r < 0) return ty[i]; }
  return P_ENERGY;
}

void markCarrier(int start, int drop) {
  if (start >= spawns.size()) return;
  int i = start + (int)random(spawns.size() - start);
  spawns.get(i).drop = drop;
}

void makeGroup(int t, int type, float prog) {
  int n = 3 + (int)(prog * 3) + min(loopNo, 2);
  switch (type) {
    case EN_ANT: {
      int f = (int)random(3);
      if (f == 0) patRow(t, type, n + 1, 1, 2.0, 36);
      else if (f == 1) patColumn(t, type, n + 2, random(110, W - 110), 1, 2.3, (random(1) < 0.5 ? 1 : -1) * 70);
      else patVee(t, type, n + 1, 2.5);
      break;
    }
    case EN_GLIDER:
      if (random(1) < 0.5) patVee(t, type, n, 3.4); else patSide(t, type, n, random(1) < 0.5, 3.2, 1.7);
      break;
    case EN_SAT:     patHover(t, type, 2 + (int)(prog * 1.6), 420); break;
    case EN_STEALTH:
      if (random(1) < 0.5) patRow(t, type, min(n, 5), 0, 1.7, 0); else patSide(t, type, n, random(1) < 0.5, 2.6, 1.3);
      break;
    case EN_CRUISER: addSpawn(t, type, 2, random(160, W - 160), -40, 140, 600, 0); break;
    case EN_UFO:     patHover(t, type, 2 + (int)(prog * 1.6), 460); break;
    case EN_WASP: {
      int f = (int)random(3);
      if (f == 0) patLoop(t, type, n);
      else if (f == 1) patSide(t, type, n, random(1) < 0.5, 3.4, 1.9);
      else patColumn(t, type, n + 1, random(130, W - 130), 1, 2.7, 85);
      break;
    }
    case EN_SUCKER:  patChase(t, type, n, 1.9); break;
    case EN_SQUID:
      if (random(1) < 0.5) patLoop(t, type, n); else patColumn(t, type, n, random(120, W - 120), 1, 2.0, 100);
      break;
    default:         patHover(t, type, 1 + (int)(prog * 1.5), 540); break;   // octopus
  }
}

void buildStage() {
  spawns.clear();
  int th = (stage - 1) % 5;
  int[][] pal = {
    { EN_ANT, EN_ANT, EN_GLIDER },
    { EN_UFO, EN_SAT, EN_STEALTH, EN_GLIDER },
    { EN_WASP, EN_SUCKER, EN_ANT, EN_WASP },
    { EN_SQUID, EN_OCTO, EN_SUCKER, EN_SQUID },
    { EN_STEALTH, EN_UFO, EN_OCTO, EN_WASP, EN_SQUID, EN_GLIDER }
  };
  int len = 3300 + loopNo * 200;
  int gap = max(70, 140 - th * 7 - loopNo * 10);
  int t = 90;
  boolean first = true;
  while (t < len) {
    int type = pal[th][(int)random(pal[th].length)];
    int start = spawns.size();
    makeGroup(t, type, t / (float)len);
    if (first) { markCarrier(start, P_WEAPON); first = false; }
    else if (random(1) < 0.26) markCarrier(start, chooseDrop());
    t += gap + (int)random(-20, 40);
  }
  // elites around 40% and 72% of the stage
  for (int e = 0; e < 2; e++) {
    int et = (int)(len * (e == 0 ? 0.40 : 0.72));
    int guaranteed = (e == 0) ? P_WEAPON : chooseDrop();
    int start = spawns.size();
    if (th == 0) patHover(et, EN_SAT, 2, 520);
    else addSpawn(et, EN_CRUISER, 2, W / 2 + (e == 0 ? -80 : 80), -40, 140, 640, 0);
    markCarrier(start, guaranteed);
  }
  Collections.sort(spawns, new Comparator<Spawn>() {
    public int compare(Spawn p, Spawn q) { return p.t - q.t; }
  });
}

void runSpawner() {
  while (spawnIdx < spawns.size() && spawns.get(spawnIdx).t <= stageTime) {
    Spawn s = spawns.get(spawnIdx);
    Enemy e = new Enemy(s.type, s.x, s.y, s.mode, s.a, s.b, s.drop);
    e.ph = s.c;
    enemies.add(e);
    spawnIdx++;
  }
  // drifting asteroids (storms in some stages)
  asteroidT--;
  if (asteroidT <= 0) {
    int[] base = { 80, 260, 210, 280, 190 };
    boolean storm = (theme == 0 && stageTime > 1500 && stageTime < 1950)
                 || (theme == 2 && stageTime > 1200 && stageTime < 1500)
                 || (theme == 4 && stageTime > 2000 && stageTime < 2300);
    if (storm && stormT == 0) { stormT = 1; fxText(W / 2, 140, tr("fx_storm"), C_ORANGE); sfx(SF_WARN); }
    spawnAsteroid(random(30, W - 30), -70, (int)random(3) == 0 ? 0 : (int)random(1, 3));
    asteroidT = storm ? 18 : (int)(base[theme] * random(0.7, 1.3));
  }
}

// =============================================================================
//   ASTEROIDS
// =============================================================================
class Asteroid {
  float x, y, vx, vy, r, rot, spin, hp;
  int size, flash, novaMark;
  boolean dead, grey;

  Asteroid(float x, float y, int size, float vx, float vy, boolean grey) {
    this.x = x; this.y = y; this.size = size; this.vx = vx; this.vy = vy; this.grey = grey;
    float[] rr = { 38, 19, 13 };
    float[] hh = { 14, 5, 2 };
    r = rr[size];
    hp = hh[size] * max(0.8, D_HP[diffSel]);
    spin = random(-0.05, 0.05);
    rot = random(TWO_PI);
  }

  void update() {
    x += vx; y += vy; rot += spin;
    if (flash > 0) flash--;
    if (y > H + 90 || x < -110 || x > W + 110 || y < -200) dead = true;
  }

  void damage(float d) {
    if (dead) return;
    hp -= d;
    flash = 3;
    if (hp <= 0) kill(); else sfx(SF_HIT);
  }

  void kill() {
    dead = true;
    addScore(size == 0 ? 150 : (size == 1 ? 60 : 30));
    fxExplosion(x, y, size == 0 ? 1.5 : (size == 1 ? 1.0 : 0.7));
    sfx(SF_BOOM);
    if (size < 2) {
      for (int i = 0; i < 2; i++) {
        float a = random(TWO_PI);
        asteroids.add(new Asteroid(x + cos(a) * 8, y + sin(a) * 8, size + 1, vx + cos(a) * 1.4, vy + sin(a) * 1.4 + 0.3, grey));
      }
    }
    if (random(1) < 0.14) pickups.add(new Pickup(x, y, P_ORE, 0));
    else if (random(1) < 0.25) dropCoin(x, y);
    if (player != null) player.gainEnergy(size == 0 ? 3 : 1);
  }

  void display() {
    PImage im = (flash > 0) ? (grey ? astGreyF[size] : astBrownF[size]) : (grey ? astGrey[size] : astBrown[size]);
    sprRot(im, x, y, rot);
  }
}

void spawnAsteroid(float x, float y, int size) {
  asteroids.add(new Asteroid(x, y, size, random(-0.8, 0.8), size == 0 ? random(0.9, 1.6) : random(1.4, 2.6), random(1) < 0.5));
}

// =============================================================================
//   PICKUPS
// =============================================================================
class Pickup {
  float x, y, vx, vy, r;
  int type, sub, age;
  boolean dead;

  Pickup(float x, float y, int type, int sub) {
    this.x = x; this.y = y; this.type = type;
    this.sub = (type == P_JEWEL || type == P_ORE) ? (int)random(6) : sub;
    vx = random(-1.0, 1.0);
    vy = -random(1.8, 3.2);
    r = (type <= P_COIN_G || type == P_JEWEL || type == P_ORE) ? 12 : 17;
  }

  boolean isItem() { return type >= P_WEAPON && type <= P_LIFE; }

  void update() {
    age++;
    if (collecting && state == ST_CLEAR && player != null && player.alive) {      // fly into the ship
      float d = sqrt(dist2(x, y, player.x, player.y)) + 0.001;
      float sp = 7 + collectT * 1.1;
      if (d < sp + 10) { collect(); return; }
      x += (player.x - x) / d * sp; y += (player.y - y) / d * sp;
      return;
    }
    vy = min(vy + 0.07, isItem() ? 1.5 : 1.8);
    vx *= 0.985;
    x += vx; y += vy;
    if (x < 16 || x > W - 16) vx = -vx;
    if (player != null && player.alive) {
      float mr = isItem() ? 46 : (player.type == 4 ? 150 : 92);
      float d2 = dist2(x, y, player.x, player.y);
      if (d2 < mr * mr && age > 14) {
        float d = sqrt(d2) + 0.001;
        float pull = 6.5;
        x += (player.x - x) / d * pull;
        y += (player.y - y) / d * pull;
      }
    }
    if (state == ST_CLEAR) { if (y < 450) y += 3; if (y > H - 18) { y = H - 18; vy = 0; } }   // boss down: drops wait to be collected
    else if (y > H + 40) dead = true;
  }

  void collect() {
    dead = true;
    Player p = player;
    int fxc = 0;
    switch (type) {
      case P_COIN_B: coins++; addScore(50);  sfx(SF_COIN); break;
      case P_COIN_S: coins++; addScore(100); sfx(SF_COIN); break;
      case P_COIN_G: coins++; addScore(250); sfx(SF_COIN); break;
      case P_JEWEL:  addScore(1000); sfx(SF_COIN); fxText(x, y - 14, "+1000", C_PINK); break;
      case P_ORE:    addScore(300);  sfx(SF_COIN); fxText(x, y - 14, "+300", C_BLUE); break;
      case P_WEAPON:
        if (p.wl < 5) { p.wl++; fxText(x, y - 20, tr("fx_weapon") + p.wl, C_YELLOW); }
        else { addScore(2000); p.gainEnergy(25); fxText(x, y - 20, tr("fx_max"), C_YELLOW); }
        sfx(SF_POWER); break;
      case P_HEART:
        if (p.hp < p.hpMax) { p.hp++; fxText(x, y - 20, tr("fx_hull"), C_PINK); }
        else { addScore(1000); fxText(x, y - 20, "+1000", C_PINK); }
        sfx(SF_POWER); break;
      case P_SHIELD: p.shieldHits = min(3, p.shieldHits + 2); fxText(x, y - 20, tr("fx_shield"), C_BLUE); sfx(SF_POWER); break;
      case P_SPIKY:  p.spikyT = 660; fxText(x, y - 20, tr("fx_spiky"), C_RED); sfx(SF_POWER); break;
      case P_HELPER: p.helperT = 1800; fxText(x, y - 20, tr("fx_wing"), C_GRAY); sfx(SF_POWER); break;
      case P_ENERGY: p.gainEnergy(50); fxText(x, y - 20, tr("fx_energy"), C_PURPLE); sfx(SF_POWER); break;
      case P_RAPID:  p.rapidT = 900; fxText(x, y - 20, tr("fx_rapid"), C_ORANGE); sfx(SF_POWER); break;
      case P_INVINC: p.invincT = 420; fxText(x, y - 20, tr("fx_invinc"), C_YELLOW); sfx(SF_POWER); break;
      case P_LIFE:   p.lives = min(9, p.lives + 1); fxText(x, y - 20, "1UP!", C_GREEN); sfx(SF_POWER); break;
    }
    if (type <= P_COIN_G) comboT = max(comboT, 80);
    fxSpark(x, y, (type == P_WEAPON) ? 0 : 1, 4);
  }

  void display() {
    PImage[] fr = pkImg[type];
    PImage im;
    if (type == P_JEWEL || type == P_ORE) im = fr[sub];
    else im = fr[(fr.length > 1) ? (age / 6) % fr.length : 0];
    float by = isItem() ? sin(age * 0.1) * 3 : 0;
    if (isItem() && (frameCount / 8) % 2 == 0) {
      noFill(); stroke(255, 255, 255, 120); strokeWeight(2);
      rect(round(x) - 20, round(y + by) - 20, 40, 40);
      noStroke();
    }
    spr(im, x, y + by);
  }
}

// =============================================================================
//   HAZARDS  (lightning columns)
// =============================================================================
class Hazard {
  float x, w = 34;
  int t, warn, dur;
  boolean dead;
  Hazard(float x, int warn, int dur) { this.x = x; this.warn = warn; this.dur = dur; }
  boolean active() { return t > warn; }
  void update() { t++; if (t > warn + dur) dead = true; }
  boolean hits(float px, float py, float r) { return active() && abs(px - x) < w / 2 + r; }
  void display() {
    if (!active()) {
      if ((t / 3) % 2 == 0) { fill(255, 90, 90, 170); rect(round(x) - 2, 0, 4, H); }
      return;
    }
    fill(C_BLUE, 90);
    rect(round(x - w / 2), 0, round(w), H);
    for (int yy = 24, i = 0; yy < H + 48; yy += 48, i++)
      spr(imgLight[(frameCount / 3 + i) % 3 == 0 ? 2 : 0][(frameCount / 2 + i) % 3], x, yy);
  }
}

// =============================================================================
//   BOSSES
// =============================================================================
float[] BOSS_HP = { 1300, 1600, 1900, 2200, 2700 };

class Boss {
  int type, t, pt, phase, shieldT, flash, dying, novaMark;
  float x = W / 2, y = -130, hp, maxHp, baseY;
  boolean entered;
  // generic state
  int dashS, dashT;
  float dashX, spA;
  // mothership glove
  int gS;
  float gx, gy, gAng, gLen;
  // goddess halos
  float hA;

  Boss(int type) {
    this.type = type;
    maxHp = BOSS_HP[type] * hpMul();
    hp = maxHp;
    baseY = (type == 4) ? 190 : 170;
    shieldT = 999;
    sfx(SF_WARN);
  }

  boolean alive() { return hp > 0 && dying == 0; }

  boolean hits(float px, float py, float r) {
    float rx = 64 + r, ry = 56 + r;
    float dx = (px - x) / rx, dy = (py - y) / ry;
    return dx * dx + dy * dy < 1;
  }

  boolean touch(float px, float py, float r) {
    if (!alive() || !entered) return false;
    if (hits(px, py, r)) return true;
    if (type == 1 && gS != 0 && dist2(px, py, gx, gy) < sq(24 + r)) return true;
    if (type == 4) {
      int n = haloCount();
      for (int i = 0; i < n; i++) {
        float a = hA + TWO_PI * i / n;
        if (dist2(px, py, x + cos(a) * 108, y + sin(a) * 100) < sq(17 + r)) return true;
      }
    }
    return false;
  }

  int haloCount() { return 4 + phase * 2; }

  boolean haloBlock(float px, float py, float r) {
    if (type != 4 || !entered || dying > 0) return false;
    int n = haloCount();
    for (int i = 0; i < n; i++) {
      float a = hA + TWO_PI * i / n;
      if (dist2(px, py, x + cos(a) * 108, y + sin(a) * 100) < sq(18 + r)) return true;
    }
    return false;
  }

  void damage(float d) {
    if (!alive() || shieldT > 0 || !entered) return;
    hp -= d;
    flash = 2;
    if (player != null) player.gainEnergy(d * 0.012);
    if (hp <= 0) { startDying(); return; }
    int np = (hp > maxHp * 0.66) ? 0 : (hp > maxHp * 0.33 ? 1 : 2);
    if (np > phase) {
      phase = np;
      pt = 0; dashS = 0; gS = 0;
      shieldT = 80;
      clearBullets(true);
      hazards.clear();
      shake = 10; flashT = 6; flashCol = 0xFFFFFFFF;
      fxRing(x, y, 160, C_WHITE, 24);
      sfx(SF_BIGBOOM);
      fxText(x, y + 80, tr("fx_phase") + " " + (phase + 1), C_ORANGE);
    }
    if (frameCount % 4 == 0) sfx(SF_HIT);
  }

  void startDying() {
    hp = 0; dying = 1;
    clearBullets(true);
    hazards.clear();
    sfx(SF_BIGBOOM);
    hitStop = 8; shake = 14; flashT = 8; flashCol = 0xFFFFFFFF;
    for (int i = enemies.size() - 1; i >= 0; i--) { Enemy e = enemies.get(i); if (!e.deco) e.damage(999); }
  }

  void update() {
    t++;
    if (flash > 0) flash--;
    if (dying > 0) { updateDying(); return; }
    if (!entered) {
      y += 2.2;
      if (y >= baseY) { y = baseY; entered = true; shieldT = 45; }
      return;
    }
    if (shieldT > 0) shieldT--;
    pt++;
    boolean atk = shieldT <= 0 && player != null && player.alive;
    switch (type) {
      case 0: updGlider(atk); break;
      case 1: updMother(atk); break;
      case 2: updWasp(atk); break;
      case 3: updKraken(atk); break;
      default: updGoddess(atk); break;
    }
  }

  void updateDying() {
    dying++;
    shake = max(shake, 5);
    if (dying % 5 == 0) {
      fxExplosion(x + random(-70, 70), y + random(-60, 60), 1.4);
      sfx(SF_BOOM);
    }
    if (dying >= 130) finish();
  }

  void finish() {
    for (int i = 0; i < 4; i++) fxExplosionBig(x + random(-50, 50), y + random(-40, 40));
    for (int i = 0; i < 10; i++) pickups.add(new Pickup(x + random(-40, 40), y + random(-30, 30), P_JEWEL, 0));
    for (int i = 0; i < 12; i++) dropCoin(x + random(-50, 50), y + random(-30, 30));
    pickups.add(new Pickup(x, y, P_HEART, 0));
    pickups.add(new Pickup(x + 20, y, P_ENERGY, 0));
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
  void dashLogic(int every, int minPhase, int ringN) {
    if (dashS == 0) {
      if (phase >= minPhase && pt > 60 && pt % every == 0) { dashS = 1; dashT = 0; }
      return;
    }
    dashT++;
    if (dashS == 1) {
      if (dashT == 1) dashX = (player != null) ? player.x : W / 2;
      x += (dashX - x) * 0.1;
      if (dashT > 42) { dashS = 2; dashT = 0; }
    } else if (dashS == 2) {
      y += 17;
      if (y >= 520) {
        y = 520;
        ebRing(x, y, ringN, 3.0, EB_DR, 0);
        ebRing(x, y, ringN, 2.0, EB_RY, PI / ringN);
        shake = 7;
        dashS = 3; dashT = 0;
      }
    } else {
      y -= 6;
      if (y <= baseY) { y = baseY; dashS = 0; }
    }
  }

  float drift(float tx, float ty) {
    if (dashS == 0) {
      x += (tx - x) * 0.05;
      y += (ty - y) * 0.08;
    }
    return 0;
  }

  // ------------------------------------------------------------- 0 GLIDER
  void throwAxes(int n) {
    for (int i = 0; i < n; i++) {
      float side = (i % 2 == 0) ? -1 : 1;
      EBullet a = ebAng(x + side * 30, y + 30, HALF_PI, 1, EB_AXE);
      float sp = bspd();
      a.vx = side * (3.2 + i * 0.5) * sp;
      a.vy = (2.2 + i * 0.2) * sp;
      a.curve = -side * 0.013;
      a.solid = true;
      a.life = 420;
    }
  }

  void updGlider(boolean atk) {
    drift(W / 2 + sin(t * 0.017) * (phase == 2 ? 140 : 170), baseY + sin(t * 0.03) * 14);
    if (!atk) return;
    if (phase == 0) {
      if (pt % 55 == 0) { for (int i = -1; i <= 1; i++) ebAim(x, y + 40, 3.4, EB_RR, i * 0.2); }
      if (pt % 170 == 90) throwAxes(2);
    } else if (phase == 1) {
      if (pt % 75 == 0) ebFan(x, y + 40, 7, 1.5, 3.0, EB_DR, HALF_PI);
      if (pt % 70 == 35) { for (int i = -1; i <= 1; i++) ebAim(x, y + 40, 3.8, EB_RR, i * 0.14); }
      if (pt % 140 == 100) throwAxes(2);
    } else {
      if (pt % 50 == 0) ebFan(x, y + 40, 5, 1.2, 3.3, EB_DR, aimAng(x, y));
      if (pt % 120 == 60) throwAxes(3);
      dashLogic(230, 2, 12);
    }
  }

  // ------------------------------------------------------------ 1 MOTHERSHIP
  void updMother(boolean atk) {
    drift(W / 2 + sin(t * 0.014) * 150, baseY + sin(t * 0.035) * 10);
    // glove state machine
    if (gS == 0) { gx = x; gy = y + 58; }
    else if (gS == 1) {
      gLen += 11;
      gx = x + cos(gAng) * gLen; gy = y + 58 + sin(gAng) * gLen;
      if (gLen > 430 || gx < 0 || gx > W || gy > H) gS = 2;
    } else {
      gLen -= 8;
      gx = x + cos(gAng) * gLen; gy = y + 58 + sin(gAng) * gLen;
      if (gLen <= 0) { gS = 0; gLen = 0; }
    }
    if (!atk) return;
    int every = (phase == 0) ? 210 : (phase == 1 ? 165 : 125);
    if (gS == 0 && pt % every == 80) { gS = 1; gLen = 0; gAng = aimAng(x, y + 58); }
    if (phase == 0) {
      if (pt % 90 == 0) ebRing(x, y + 30, 12, 2.5, EB_DY, pt * 0.03);
    } else if (phase == 1) {
      if (pt % 110 == 0) ebRing(x, y + 30, 14, 2.5, EB_DY, pt * 0.03);
      if (pt % 240 < 110 && pt % 5 == 0) {
        spA += 0.38;
        ebAng(x, y + 30, spA, 2.7, EB_RR);
        ebAng(x, y + 30, spA + PI, 2.7, EB_RR);
      }
    } else {
      if (pt % 100 == 0) ebRing(x, y + 30, 16, 2.6, EB_DY, pt * 0.03);
      if (pt % 200 < 100 && pt % 5 == 0) {
        spA += 0.31;
        for (int i = 0; i < 3; i++) ebAng(x, y + 30, spA + i * TWO_PI / 3, 2.8, EB_RR);
      }
      if (pt % 60 == 30) ebAim(x, y + 40, 4.2, EB_PR, 0);
    }
  }

  // --------------------------------------------------------------- 2 WASP
  void summonWasps() {
    enemies.add(new Enemy(EN_WASP, -30, 150, 3, 3.2, 1.6, -1));
    enemies.add(new Enemy(EN_WASP, W + 30, 190, 3, -3.2, 1.6, -1));
  }

  void updWasp(boolean atk) {
    drift(W / 2 + sin(t * 0.022) * 190, baseY + sin(t * 0.05) * 18);
    if (!atk) return;
    if (phase == 0) {
      if (pt % 55 == 0) { for (int i = -1; i <= 1; i++) ebAim(x, y + 40, 5.0, EB_STING, i * 0.13); }
      if (pt % 280 == 200) summonWasps();
    } else if (phase == 1) {
      if (pt % 60 == 0) { for (int i = -1; i <= 1; i++) ebAim(x, y + 40, 5.2, EB_STING, i * 0.13); }
      if (pt % 100 == 50) ebFan(x, y + 40, 5, 1.4, 3.2, EB_DR, HALF_PI);
      if (pt % 230 == 160) summonWasps();
      dashLogic(320, 1, 12);
    } else {
      if (pt % 42 == 0) ebFan(x, y + 40, 5, 0.9, 5.2, EB_STING, aimAng(x, y));
      if (pt % 95 == 40) ebRing(x, y + 30, 14, 2.7, EB_DR, pt * 0.05);
      if (pt % 200 == 140) summonWasps();
      dashLogic(220, 2, 14);
    }
  }

  // ------------------------------------------------------------- 3 KRAKEN
  void bubbles(int n, float spread, int burstN) {
    for (int i = 0; i < n; i++) {
      float a = HALF_PI - spread / 2 + (n == 1 ? spread / 2 : spread * i / (n - 1));
      EBullet b = ebAng(x, y + 40, a, 1.5, EB_BUBL);
      b.burstT = 70 + (int)random(35);
      b.burstN = burstN;
    }
  }

  void updKraken(boolean atk) {
    drift(W / 2 + sin(t * 0.013) * 170, baseY + sin(t * 0.026) * 28);
    if (!atk) return;
    if (phase == 0) {
      if (pt % 80 == 0) bubbles(3, 0.9, 8);
      if (pt % 220 >= 120 && pt % 220 < 160 && pt % 5 == 0) ebAim(x, y + 40, 3.5, EB_RB, random(-0.1, 0.1));
    } else if (phase == 1) {
      if (pt % 65 == 0) bubbles(4, 1.2, 10);
      if (pt % 180 >= 90 && pt % 180 < 140 && pt % 4 == 0) ebAim(x, y + 40, 3.7, EB_RB, random(-0.14, 0.14));
    } else {
      if (pt % 58 == 0) bubbles(5, 1.5, 12);
      if (pt % 6 == 0 && pt % 240 < 120) {
        spA += 0.33;
        ebAng(x, y + 40, spA, 2.9, EB_RB);
        ebAng(x, y + 40, spA + PI, 2.9, EB_RB);
      }
      if (pt % 90 == 45) ebAim(x, y + 40, 4.0, EB_PB, 0);
    }
  }

  // ----------------------------------------------------------- 4 GODDESS
  void columns(int n, boolean aimed) {
    for (int i = 0; i < n; i++) {
      float cx = (aimed && i == 0 && player != null) ? player.x : random(40, W - 40);
      hazards.add(new Hazard(cx, 55, 32));
    }
  }

  void updGoddess(boolean atk) {
    hA += (phase == 0) ? 0.022 : (phase == 1 ? 0.034 : 0.047);
    drift(W / 2 + sin(t * 0.012) * 150, baseY + sin(t * 0.03) * 14);
    if (!atk) return;
    int n = haloCount();
    if (pt % 120 == 60) {
      for (int i = 0; i < n; i += 2) {
        float a = hA + TWO_PI * i / n;
        ebAim(x + cos(a) * 108, y + sin(a) * 100, 3.2, EB_RY, 0);
      }
    }
    if (phase == 0) {
      if (pt % 240 < 130 && pt % 6 == 0) { spA += 0.36; ebAng(x, y + 30, spA, 2.7, EB_RW); ebAng(x, y + 30, spA + PI, 2.7, EB_RW); }
      if (pt % 110 == 0) ebRing(x, y + 30, 14, 2.4, EB_DY, pt * 0.04);
      if (pt % 260 == 100) columns(2, true);
    } else if (phase == 1) {
      if (pt % 200 < 120 && pt % 5 == 0) { spA += 0.33; for (int i = 0; i < 3; i++) ebAng(x, y + 30, spA + i * TWO_PI / 3, 2.8, EB_RW); }
      if (pt % 90 == 0) ebRing(x, y + 30, 18, 2.5, EB_DY, pt * 0.04);
      if (pt % 200 == 90) columns(3, true);
    } else {
      if (pt % 180 < 100 && pt % 5 == 0) { spA += 0.27; for (int i = 0; i < 4; i++) ebAng(x, y + 30, spA + i * HALF_PI, 2.9, EB_RW); }
      if (pt % 85 == 0) ebRing(x, y + 30, 20, 2.6, EB_DY, pt * 0.04);
      if (pt % 70 == 35) ebFan(x, y + 30, 5, 0.8, 4.0, EB_PR, aimAng(x, y));
      if (pt % 170 == 80) columns(4, true);
    }
  }

  // ------------------------------------------------------------- drawing
  void display() {
    float dx = (dying > 0) ? random(-4, 4) : 0;
    int fi = (bossFrames[type] > 1) ? (t / 10) % bossFrames[type] : 0;
    // mothership chain + glove behind the body
    if (type == 1) {
      float ax = x, ay = y + 58;
      float gx2 = (gS == 0) ? x : gx, gy2 = (gS == 0) ? y + 58 : gy;
      float d = dist(ax, ay, gx2, gy2);
      int links = (int)(d / 22);
      for (int i = 1; i < links; i++) spr(imgChain, lerp(ax, gx2, i / (float)links), lerp(ay, gy2, i / (float)links));
      spr(imgGlove, gx2, gy2);
    }
    PImage im = bossImg[type][fi];
    if ((flash > 0 && t % 2 == 0) || (dying > 0 && (dying / 3) % 2 == 0)) im = bossFlash[type][fi];
    if (type == 4 && entered && dying == 0) {
      // soft halo glow behind the goddess
      noFill(); stroke(255, 205, 76, 60); strokeWeight(6);
      ellipse(round(x), round(y), 190 + sin(t * 0.1) * 6, 190 + sin(t * 0.1) * 6);
      noStroke();
    }
    if (dashS == 1 && (t / 3) % 2 == 0) im = bossFlash[type][fi];
    spr(im, x + dx, y);
    if (type == 4 && dying == 0) {
      int n = haloCount();
      for (int i = 0; i < n; i++) {
        float a = hA + TWO_PI * i / n;
        spr(imgHalo, x + cos(a) * 108, y + sin(a) * 100);
      }
    }
    if (shieldT > 0 && dying == 0 && (shieldT > 30 || (t / 3) % 2 == 0)) spr(imgBossShield, x, y);
  }
}

// =============================================================================
//   EFFECTS
// =============================================================================
int[] SPARK_COL = { 0xFFFFCD4C, 0xFFFFFFFF, 0xFFDF2540, 0xFF4EA8E8, 0xFF79B359, 0xFF9366CD };

class FX {
  int kind, t, life, col, ci;
  float x, y, vx, vy, grav, r1, sz, x2, y2;
  String s;
  PImage[] fr;
  float[] bx, by;
  boolean dead;

  void update() {
    t++;
    if (t >= life) { dead = true; return; }
    x += vx; y += vy;
    vy += grav;
  }

  void display() {
    float k = t / (float)life;
    switch (kind) {
      case 0: {
        int fi = min(fr.length - 1, (int)(k * fr.length));
        spr(fr[fi], x, y);
        break;
      }
      case 1: {
        fill((col & 0xFFFFFF) | ((int)(255 * (1 - k)) << 24));
        int z = (k < 0.6) ? (int)sz : max(3, (int)sz - 3);
        rect(round(x), round(y), z, z);
        break;
      }
      case 2: {
        int a = (int)(255 * constrain(2 - k * 2, 0, 1));
        textFont(fnt); textSize(15); textAlign(CENTER, CENTER);
        fill(0, 0, 0, a * 0.7); text(s, round(x) + 1, round(y) + 1);
        fill((col & 0xFFFFFF) | (a << 24)); text(s, round(x), round(y));
        break;
      }
      case 3: {
        float rr = r1 * (0.25 + 0.75 * sqrt(k));
        noFill();
        stroke((col & 0xFFFFFF) | ((int)(230 * (1 - k)) << 24));
        strokeWeight(6 * (1 - k) + 2);
        ellipse(round(x), round(y), rr * 2, rr * 2);
        noStroke();
        break;
      }
      case 4: {
        noFill();
        int c = SPARK_COL[ci == 0 ? 3 : ci];
        float al = 255 * (1 - k);
        for (int pass = 0; pass < 2; pass++) {
          stroke(pass == 0 ? ((c & 0xFFFFFF) | (((int)al) << 24)) : (0xFFFFFF | (((int)al) << 24)));
          strokeWeight(pass == 0 ? 9 : 3);
          beginShape();
          for (int i = 0; i < bx.length; i++) vertex(round(bx[i]), round(by[i]));
          endShape();
        }
        noStroke();
        break;
      }
      default: {
        int fi = min(fr.length - 1, (int)(k * fr.length));
        spr(fr[fi], x, y);
        break;
      }
    }
  }
}

void addFX(FX f) { if (fxs.size() < 450) fxs.add(f); }

void fxExplosion(float x, float y, float sc) {
  FX f = new FX();
  f.kind = 0; f.x = x; f.y = y; f.life = 22;
  f.fr = (sc >= 1.3) ? imgExpBig : imgExp;
  addFX(f);
  fxSpark(x, y, (int)random(3) == 0 ? 2 : 0, (int)(4 + sc * 3));
  if (sc >= 1.0 && random(1) < 0.5) fxSmoke(x + random(-8, 8), y + random(-8, 8));
}

void fxExplosionBig(float x, float y) {
  for (int i = 0; i < 5; i++) {
    FX f = new FX();
    f.kind = 0; f.x = x + random(-30, 30); f.y = y + random(-30, 30);
    f.life = 20 + i * 4; f.fr = imgExpBig;
    addFX(f);
  }
  fxRing(x, y, 120, C_ORANGE, 26);
  fxSpark(x, y, 0, 18);
  fxSpark(x, y, 2, 10);
}

void fxSpark(float x, float y, int ci, int n) {
  if (optLowFx) n = (n + 1) / 2;
  for (int i = 0; i < n; i++) {
    FX f = new FX();
    f.kind = 1; f.x = x; f.y = y;
    float a = random(TWO_PI), sp = random(0.8, 4.6);
    f.vx = cos(a) * sp; f.vy = sin(a) * sp;
    f.grav = 0.04;
    f.life = 14 + (int)random(14);
    f.col = SPARK_COL[ci % 6];
    f.sz = (random(1) < 0.4) ? 6 : 3;
    addFX(f);
  }
}

void fxText(float x, float y, String s, int c) {
  FX f = new FX();
  f.kind = 2; f.x = constrain(x, 60, W - 60); f.y = y; f.vy = -0.7; f.life = 55; f.s = s; f.col = c;
  addFX(f);
}

void fxRing(float x, float y, float r1, int c, int life) {
  FX f = new FX();
  f.kind = 3; f.x = x; f.y = y; f.r1 = r1; f.col = c; f.life = life;
  addFX(f);
}

void fxSmoke(float x, float y) {
  if (optLowFx) return;
  FX f = new FX();
  f.kind = 5; f.x = x; f.y = y; f.vy = 0.3; f.life = 14; f.fr = new PImage[] { imgSmoke[0], imgSmoke[1] };
  addFX(f);
}

void fxBolt(float x1, float y1, float x2, float y2, int ci) {
  FX f = new FX();
  f.kind = 4; f.life = 16; f.ci = ci;
  int n = 9;
  f.bx = new float[n + 1]; f.by = new float[n + 1];
  for (int i = 0; i <= n; i++) {
    float k = i / (float)n;
    float off = (i == 0 || i == n) ? 0 : random(-16, 16);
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
  float x, y, s;
  int layer, ci;
  Star(boolean init) {
    x = random(W);
    y = init ? random(H) : -10;
    layer = (int)random(3);
    s = new float[] { 0.7, 1.5, 2.9 }[layer] * random(0.85, 1.2);
    ci = (int)random(4);
  }
  void update() {
    float f = (state == ST_INTRO || state == ST_CLEAR || state == ST_WIN) ? 6 : 1;
    y += s * f;
    if (y > H + 12) { y = -12 - random(30); x = random(W); }
  }
  void display() {
    float f = (state == ST_INTRO || state == ST_CLEAR || state == ST_WIN) ? 6 : 1;
    int[] cs = { 0xFFABB9C3, 0xFF4EA8E8, 0xFFFFFFFF, 0xFFFFCD4C };
    if (layer == 0) { fill(cs[ci], 110); rect(round(x), round(y), 3, 3); }
    else if (layer == 1) { fill(cs[ci], 190); rect(round(x), round(y), 3, (int)(3 + s * (f - 1) * 1.4)); }
    else {
      if (f > 1) { fill(255, 255, 255, 150); rect(round(x), round(y), 3, (int)(s * f * 1.6)); }
      else spr((ci % 2 == 0) ? imgStarDot0 : imgStarDot1, x, y);
    }
  }
}

// =============================================================================
//   RENDER
// =============================================================================
void render() {
  drawBg();
  for (int i = 0; i < stars.size(); i++) stars.get(i).display();

  pushMatrix();
  if (shake > 0 && optShake) translate(random(-shake, shake), random(-shake, shake));
  if (state == ST_TITLE) {
    for (int i = 0; i < enemies.size(); i++) enemies.get(i).display();
  } else {
    for (int i = 0; i < asteroids.size(); i++) asteroids.get(i).display();
    for (int i = 0; i < pickups.size(); i++) pickups.get(i).display();
    for (int i = 0; i < hazards.size(); i++) hazards.get(i).display();
    for (int i = 0; i < enemies.size(); i++) enemies.get(i).display();
    if (boss != null) boss.display();
    for (int i = 0; i < pbs.size(); i++) pbs.get(i).display();
    if (player != null) player.display();
    for (int i = 0; i < ebs.size(); i++) ebs.get(i).display();
  }
  for (int i = 0; i < fxs.size(); i++) fxs.get(i).display();
  popMatrix();

  if (flashT > 0 && optFlash) { fill((flashCol & 0xFFFFFF) | (min(255, flashT * 28) << 24)); rect(0, 0, W, H); }

  if (state == ST_TITLE) { if (!inSettings) drawTitle(); }
  else {
    drawHUD(); drawOverlays();
  }
  if (inSettings && state == ST_TITLE) drawSettings();
}

void pushM() { pushMatrix(); }
void popM() { popMatrix(); }
int livePickups() { int n = 0; for (int i = 0; i < pickups.size(); i++) if (!pickups.get(i).dead) n++; return n; }

// =============================================================================
//   LANGUAGE  (EN / ID)      each entry is  key|English|Indonesia
// =============================================================================
String[] LANG_TABLE = {
  "stage|STAGE|TAHAP", "hi|HI|REKOR", "combo|COMBO|KOMBO", "skillready|SKILL READY|SKILL SIAP", "skillbtn|SKILL|SKILL",
  "start|START|MULAI", "settings|OPTIONS|OPSI", "highscore|HI-SCORE|REKOR", "selship|SELECT SHIP|PILIH KAPAL", "exit|EXIT|KELUAR",
  "lives|LIVES|NYAWA", "gunlv|GUN|SENJATA",
  "hint_move|move|gerak", "hint_fire|fire|tembak", "hint_skill|skill|skill", "hint_focus|slow + hitbox|pelan + hitbox", "hint_pause|pause|jeda", "foot_focus|precision|presisi",
  "set_keys|Controls|Kontrol", "controls|CONTROLS|KONTROL", "primary|PRIMARY|UTAMA", "secondary|SECONDARY|CADANGAN",
  "act0|MOVE UP|GERAK ATAS", "act1|MOVE DOWN|GERAK BAWAH", "act2|MOVE LEFT|GERAK KIRI", "act3|MOVE RIGHT|GERAK KANAN",
  "act4|FIRE|TEMBAK", "act5|SKILL|SKILL", "act6|PRECISION|PRESISI", "act7|PAUSE|JEDA",
  "reset|RESET TO DEFAULT|KEMBALIKAN BAWAAN", "presskey|PRESS KEY|TEKAN TOMBOL", "keyhint|ESC cancel - DEL clear|ESC batal - DEL hapus",
  "speed|SPEED|KECEPATAN", "hull|HULL|BADAN", "power|POWER|DAYA", "difficulty|DIFFICULTY|KESULITAN",
  "diff0|EASY|MUDAH", "diff1|NORMAL|NORMAL", "diff2|HARD|SULIT",
  "gun0|Twin rapid blasters|Dua senapan tembak cepat", "gun1|Wide fan cannon|Meriam sebar lebar",
  "gun2|Heavy shot + homing missiles|Tembakan berat + rudal pelacak", "gun3|Plasma cannons + drones|Meriam plasma + drone",
  "gun4|Piercing laser needles|Jarum laser tembus",
  "skill0|CHAIN LIGHTNING|PETIR BERANTAI", "skill1|HYPER LASER|LASER HIPER", "skill2|MISSILE BARRAGE|HUJAN RUDAL",
  "skill3|SPIKY SHIELD|PERISAI DURI", "skill4|GRAVITY NOVA|NOVA GRAVITASI",
  "stn0|ASTEROID BELT|SABUK ASTEROID", "stn1|ORBITAL BLOCKADE|BLOKADE ORBIT", "stn2|HIVE NEBULA|NEBULA SARANG",
  "stn3|ABYSSAL RIFT|CELAH JURANG", "stn4|CELESTIAL CORE|INTI LANGIT",
  "boss0|ARMORED GLIDER|PELUNCUR BAJA", "boss1|MOTHERSHIP|KAPAL INDUK", "boss2|QUEEN WASP|RATU TAWON",
  "boss3|COSMIC KRAKEN|KRAKEN KOSMIK", "boss4|STAR GODDESS|DEWI BINTANG",
  "stageclear|STAGE CLEAR|TAHAP SELESAI", "bossbonus|BOSS BONUS|BONUS BOS", "hullbonus|HULL BONUS|BONUS BADAN",
  "nodmg|NO DAMAGE BONUS|BONUS TANPA LUKA", "collect|COLLECT & CONTINUE|AMBIL & LANJUT",
  "warning|WARNING|PERINGATAN", "loop|LOOP|PUTARAN", "gameover|GAME OVER|GAME OVER", "score|SCORE|SKOR",
  "best|BEST|TERBAIK", "newhi|NEW HIGH SCORE!|REKOR BARU!", "coins|COINS|KOIN", "maxcombo|MAX COMBO|KOMBO MAKS",
  "graze|GRAZE|SENGGOL", "reached|REACHED STAGE|SAMPAI TAHAP",
  "cont_k|PRESS ENTER|TEKAN ENTER", "cont_t|TAP TO CONTINUE|KETUK UNTUK LANJUT",
  "win1|YOU SAVED|KAMU SELAMATKAN", "win2|THE GALAXY!|GALAKSI!", "finalscore|FINAL SCORE|SKOR AKHIR",
  "invasion|THE INVASION RETURNS STRONGER...|INVASI KEMBALI LEBIH KUAT...",
  "loop_k|PRESS ENTER FOR LOOP|TEKAN ENTER: PUTARAN", "loop_t|TAP FOR LOOP|KETUK: PUTARAN",
  "paused|PAUSED|JEDA", "resume|RESUME|LANJUT", "quit|QUIT TO TITLE|KE MENU UTAMA",
  "set_sfx|Sound|Suara", "set_vol|Volume|Volume", "set_shake|Screen shake|Getaran layar", "set_flash|Flash effects|Efek kilat",
  "set_fx|Particles|Partikel", "set_hit|Hitbox|Hitbox", "set_skill|Skill button|Tombol skill", "set_lang|Language|Bahasa",
  "left|LEFT|KIRI", "right|RIGHT|KANAN", "back|BACK|KEMBALI",
  "on|ON|NYALA", "off|OFF|MATI", "fxfull|FULL|PENUH", "fxlow|LOW|RENDAH",
  "hitfocus|SHIFT ONLY|HANYA SHIFT", "hitalways|ALWAYS|SELALU",
  "fx_weapon|WEAPON LV|SENJATA LV", "fx_max|MAX! +2000|MAKS! +2000", "fx_hull|HULL +1|BADAN +1",
  "fx_shield|SHIELD|PERISAI", "fx_spiky|SPIKY ARMOR|ZIRAH DURI", "fx_wing|WINGMEN|PENGAWAL",
  "fx_energy|ENERGY +50|ENERGI +50", "fx_rapid|RAPID FIRE|TEMBAK CEPAT", "fx_invinc|INVINCIBLE|KEBAL",
  "fx_storm|ASTEROID STORM!|BADAI ASTEROID!", "fx_phase|PHASE|FASE"
};

int lang = 0;                 // 0 = English, 1 = Indonesian

String tr(String k) {
  String pre = k + "|";
  for (int i = 0; i < LANG_TABLE.length; i++) {
    String e = LANG_TABLE[i];
    if (e.startsWith(pre)) {
      int a = e.indexOf("|") + 1;
      int b = e.indexOf("|", a);
      if (lang == 1) return e.substring(b + 1);
      return e.substring(a, b);
    }
  }
  return k;
}

String contLabel() { return tr(isTouch() ? "cont_t" : "cont_k"); }

// =============================================================================
//   SETTINGS  (kept between sessions)
// =============================================================================
boolean optShake = true;
boolean optFlash = true;
boolean optLowFx = false;
boolean optHitbox = false;
int volPct = 75;              // 0..100, drawn as a slider
int skillSide = 0;            // touch skill button: 0 = left, 1 = right
boolean inSettings = false;
boolean sliderDrag = false;
int setSel = 0;
int menuSel = 0;              // title menu: 0 START, 1 OPTIONS
boolean inSelect = false;     // ship + difficulty screen (after START)
int selRow = 0;               // 0 ship, 1 difficulty, 2 start, 3 back
float cfPos = 0.0;            // coverflow position (eased)
boolean collecting = false;   // stage clear: drops are flying to the ship
int collectT = 0;
final int CLEAR_REVEAL = 150;
int pauseSel = 0;             // pause menu: 0 RESUME, 1 SETTINGS, 2 QUIT
float lastHX = -1;
float lastHY = -1;
final int SET_N = 10;
final int KB_N = 16;
int[] KB_DEF = { 87, 38,  83, 40,  65, 37,  68, 39,  32, 90,  69, 75,  16, 67,  80, 27 };
// order: up, down, left, right, fire, skill, precision, pause - each with a primary and a secondary key
int[] keyBind = { 87, 38,  83, 40,  65, 37,  68, 39,  32, 90,  69, 75,  16, 67,  80, 27 };
boolean inKeys = false;
boolean keyWait = false;
int keyRow = 0;
int keyCol = 0;
int lastGrazeFx = -99;
final float GRAZE_RING = 2.0;      // graze ring = core hit radius x 2 (vibe-game.org/en/feel/graze-bonus)
final int SLIDER_X0 = 240;
final int SLIDER_W = 180;

String kbEncode() {
  String s = "";
  for (int i = 0; i < KB_N; i++) s += "kb" + i + "=" + keyBind[i] + ";";
  return s;
}

String settingsEncode() {
  return "snd=" + (soundOn ? 1 : 0) + ";vlm=" + volPct + ";shk=" + (optShake ? 1 : 0) + ";fls=" + (optFlash ? 1 : 0)
       + ";low=" + (optLowFx ? 1 : 0) + ";hit=" + (optHitbox ? 1 : 0) + ";sks=" + skillSide + ";lng=" + lang + ";" + kbEncode();
}

int kvGet(String s, String key, int def) {
  String pre = key + "=";
  int i = s.indexOf(pre);
  if (i < 0) return def;
  int j = s.indexOf(";", i);
  if (j < 0) j = slen(s);
  int v = int(s.substring(i + slen(pre), j));
  return (v >= 0 && v <= 1023) ? v : def;
}

void settingsDecode(String s) {
  soundOn = kvGet(s, "snd", 1) == 1;
  volPct = constrain(kvGet(s, "vlm", 75), 0, 100);
  optShake = kvGet(s, "shk", 1) == 1;
  optFlash = kvGet(s, "fls", 1) == 1;
  optLowFx = kvGet(s, "low", 0) == 1;
  optHitbox = kvGet(s, "hit", 0) == 1;
  skillSide = constrain(kvGet(s, "sks", 0), 0, 1);
  lang = constrain(kvGet(s, "lng", detectLang()), 0, 1);
  for (int i = 0; i < KB_N; i++) keyBind[i] = kvGet(s, "kb" + i, KB_DEF[i]);
}

void openSettings() { inSettings = true; setSel = 0; sliderDrag = false; sfx(SF_MENU); }
void closeSettings() { inKeys = false; inSettings = false; sliderDrag = false; saveSettings(); sfx(SF_MENU); }

void changeSetting(int r, int dir) {
  switch (r) {
    case 0: soundOn = !soundOn; break;
    case 1: volPct = constrain(volPct + dir * 5, 0, 100); applyVolume(); break;
    case 2: optShake = !optShake; break;
    case 3: optFlash = !optFlash; break;
    case 4: optLowFx = !optLowFx; break;
    case 5: optHitbox = !optHitbox; break;
    case 6: skillSide = 1 - skillSide; break;
    case 7: lang = 1 - lang; applyLanguage(); break;
    case 8: openKeys(); return;
  }
  saveSettings();
  sfx(SF_MENU);
}

// act: 0 up, 1 down, 2 left, 3 right, 4 confirm, 5 back
void settingsAct(int act) {
  if (act == 0) { do { setSel = (setSel + SET_N - 1) % SET_N; } while (!rowShown(setSel)); sfx(SF_MENU); }
  else if (act == 1) { do { setSel = (setSel + 1) % SET_N; } while (!rowShown(setSel)); sfx(SF_MENU); }
  else if (act == 2) { if (setSel < 8) changeSetting(setSel, -1); }
  else if (act == 3) { if (setSel < 8) changeSetting(setSel, 1); }
  else if (act == 4) { if (setSel == SET_N - 1) closeSettings(); else if (setSel != 1) changeSetting(setSel, 1); }
  else if (act == 5) closeSettings();
}

float topOff() { return (H - 720) * 0.3; }
// row 6 (skill button side) only exists on touch screens, row 8 (key bindings) only with a keyboard
boolean rowShown(int r) {
  if (r == 6) return isTouch();
  if (r == 8) return !isTouch();
  return true;
}
float setY(int r) {
  float y = 170 + topOff() + r * 44 + (r >= 2 ? 16 : 0) + (r >= 6 ? 16 : 0) + (r >= 8 ? 16 : 0) + (r >= 9 ? 16 : 0);
  if (r > 6 && !rowShown(6)) y -= 44;
  if (r > 8 && !rowShown(8)) y -= 44;
  return y;
}

void setSlider(float px) {
  volPct = constrain(round((px - SLIDER_X0) / 180.0 * 20) * 5, 0, 100);
  applyVolume();
}

void settingsPress(float px, float py) {
  for (int r = 0; r < SET_N; r++) {
    if (rowShown(r) && inRect(px, py, 30, setY(r) - 22, W - 60, 44)) {
      setSel = r;
      if (r == SET_N - 1) closeSettings();
      else if (r == 1) { if (px > SLIDER_X0 - 14) { sliderDrag = true; setSlider(px); } }
      else changeSetting(r, 1);
      return;
    }
  }
}

void settingsRelease() {
  if (sliderDrag) { sliderDrag = false; saveSettings(); sfx(SF_MENU); }
}

String settingValue(int r) {
  switch (r) {
    case 0: return soundOn ? tr("on") : tr("off");
    case 2: return optShake ? tr("on") : tr("off");
    case 3: return optFlash ? tr("on") : tr("off");
    case 4: return optLowFx ? tr("fxlow") : tr("fxfull");
    case 5: return isTouch() ? (optHitbox ? tr("on") : tr("off")) : (optHitbox ? tr("hitalways") : tr("hitfocus"));
    case 6: return skillSide == 0 ? tr("left") : tr("right");
    case 8: return ">";
  }
  return lang == 0 ? "ENGLISH" : "BAHASA INDONESIA";
}

boolean settingOn(int r) {
  switch (r) {
    case 0: return soundOn;
    case 2: return optShake;
    case 3: return optFlash;
    case 4: return !optLowFx;
    case 5: return optHitbox;
  }
  return true;
}

// =============================================================================
//   SMALL UI HELPERS  (flat style: text and thin bars straight over the game)
// =============================================================================
boolean inRect(float px, float py, float x, float y, float w, float h) {
  return px >= x && px <= x + w && py >= y && py <= y + h;
}

int idiv(int a, int b) { return floor(a / b); }

// true on the frames where the pointer actually moved (so hover never fights the keyboard)
boolean pointerMoved() {
  boolean m = (mx() != lastHX || my() != lastHY);
  lastHX = mx(); lastHY = my();
  return m && mouseMode;
}

void dimmer(int a) { fill(0, 0, 0, a); rect(0, 0, W, H); }

// horizontal strip that fades out towards both screen edges
void band(float y, float h, int a, int r, int g, int b) {
  int n = 14;
  float ew = W * 0.18;
  for (int i = 0; i < n; i++) {
    int x0 = round(ew * i / 14.0);
    int x1 = round(ew * (i + 1) / 14.0);
    fill(r, g, b, floor(a * (i + 1) / 14.0));
    rect(x0, round(y), x1 - x0, round(h));
    rect(W - x1, round(y), x1 - x0, round(h));
  }
  fill(r, g, b, a);
  rect(round(ew), round(y), W - 2 * round(ew), round(h));
}

void menuBar(float y, float h) { band(y - h / 2, h, 62, 255, 205, 76); }

// letter-spaced text on a monospaced grid
void spaced(String s, float cx, float y, float sz, int col, float sp) {
  float cw = sz * 0.6 + sp;
  int n = slen(s);
  float x0 = cx - (n * cw - sp) / 2.0 + sz * 0.3;
  for (int i = 0; i < n; i++) txt(s.substring(i, i + 1), x0 + i * cw, y, sz, col, CENTER);
}

void banner(float y, float h, int c, int a) {
  fill((c & 0xFFFFFF) | (a << 24));
  rect(0, round(y), W, round(h));
}

// =============================================================================
//   KEY BINDINGS  (primary + secondary key per action)
// =============================================================================
boolean held(int a) {
  int k0 = keyBind[a * 2];
  int k1 = keyBind[a * 2 + 1];
  return (k0 > 0 && kd[k0]) || (k1 > 0 && kd[k1]);
}
boolean isBound(int c, int a) { return c > 0 && (keyBind[a * 2] == c || keyBind[a * 2 + 1] == c); }
boolean anyBound(int c) {
  for (int i = 0; i < KB_N; i++) if (c > 0 && keyBind[i] == c) return true;
  return false;
}
boolean isMoveKey(int c) {
  for (int i = 0; i < 8; i++) if (c > 0 && keyBind[i] == c) return true;
  return false;
}
void readKeys() {
  kUp = held(0); kDown = held(1); kLeft = held(2); kRight = held(3);
  kFire = held(4) || mFire; kSkill = held(5); kFocus = held(6);
}

String keyName(int c) {
  if (c >= 65 && c <= 90) return "ABCDEFGHIJKLMNOPQRSTUVWXYZ".substring(c - 65, c - 64);
  if (c >= 48 && c <= 57) return "0123456789".substring(c - 48, c - 47);
  if (c >= 96 && c <= 105) return "NUM" + (c - 96);
  switch (c) {
    case 32: return "SPACE";
    case 16: return "SHIFT";
    case 17: return "CTRL";
    case 18: return "ALT";
    case 9: return "TAB";
    case 27: return "ESC";
    case 46: return "DEL";
    case 127: return "DEL";
    case 8: return "BKSP";
    case 13: return "ENTER";
    case 10: return "ENTER";
    case 37: return "LEFT";
    case 38: return "UP";
    case 39: return "RIGHT";
    case 40: return "DOWN";
    case 186: return ";";
    case 187: return "=";
    case 188: return ",";
    case 189: return "-";
    case 190: return ".";
    case 191: return "/";
    case 192: return "`";
    case 219: return "[";
    case 220: return "\\";
    case 221: return "]";
    case 222: return "'";
  }
  return c > 0 ? "KEY" + c : "-";
}

// "WASD" for letter keys, "UP/LEFT/DOWN/RIGHT" otherwise (primary keys)
String moveName() {
  String[] n = { keyName(keyBind[0]), keyName(keyBind[4]), keyName(keyBind[2]), keyName(keyBind[6]) };
  boolean one = slen(n[0]) == 1 && slen(n[1]) == 1 && slen(n[2]) == 1 && slen(n[3]) == 1;
  return one ? n[0] + n[1] + n[2] + n[3] : n[0] + "/" + n[1] + "/" + n[2] + "/" + n[3];
}

void resetKeys() { for (int i = 0; i < KB_N; i++) keyBind[i] = KB_DEF[i]; sfx(SF_MENU); }
void openKeys() { inKeys = true; keyWait = false; keyRow = 0; keyCol = 0; sfx(SF_MENU); }
void closeKeys() { inKeys = false; keyWait = false; saveSettings(); applyLanguage(); sfx(SF_MENU); }

// act: 0 up, 1 down, 2 left, 3 right, 4 confirm, 5 back
void keysAct(int act) {
  if (act == 0) { keyRow = (keyRow + 9) % 10; sfx(SF_MENU); }
  else if (act == 1) { keyRow = (keyRow + 1) % 10; sfx(SF_MENU); }
  else if ((act == 2 || act == 3) && keyRow < 8) { keyCol = 1 - keyCol; sfx(SF_MENU); }
  else if (act == 4) {
    if (keyRow < 8) { keyWait = true; sfx(SF_MENU); }
    else if (keyRow == 8) resetKeys();
    else closeKeys();
  }
  else if (act == 5) closeKeys();
}

// the next key press while waiting becomes the binding
void keyCapture(int c) {
  int idx = keyRow * 2 + keyCol;
  int old = keyBind[idx];
  if (c == 27) { keyWait = false; sfx(SF_MENU); return; }
  if (c == 77) return;                                          // M is always mute
  if (c == 46 || c == 127 || c == 8) {                          // Delete / Backspace: clear the slot (the other slot must stay)
    if (keyBind[keyRow * 2 + 1 - keyCol] > 0) { keyBind[idx] = 0; sfx(SF_MENU); }
    keyWait = false;
    return;
  }
  for (int i = 0; i < KB_N; i++) {                      // a key already used elsewhere: swap, but never leave an action without a key
    if (i != idx && keyBind[i] == c && old == 0 && keyBind[i ^ 1] == 0) return;
  }
  for (int i = 0; i < KB_N; i++) if (i != idx && keyBind[i] == c) keyBind[i] = old;
  keyBind[idx] = c;
  keyWait = false;
  sfx(SF_MENU);
}

float keyY(int r) { return 160 + topOff() + r * 42 + (r >= 8 ? 16 : 0); }
float keyX(int col) { return col == 0 ? 320.0 : 440.0; }

void keysPress(float px, float py) {
  if (keyWait) { keyWait = false; return; }
  for (int r = 0; r < 10; r++) {
    if (!inRect(px, py, 20, keyY(r) - 20, W - 40, 40)) continue;
    keyRow = r;
    if (r < 8) { keyCol = px < 380 ? 0 : 1; keyWait = true; sfx(SF_MENU); }
    else if (r == 8) resetKeys();
    else closeKeys();
    return;
  }
}

void drawKeys() {
  dimmer(215);
  float to = topOff();
  if (pointerMoved() && !keyWait) for (int r = 0; r < 10; r++) {
    if (inRect(mx(), my(), 20, keyY(r) - 20, W - 40, 40)) { keyRow = r; if (r < 8) keyCol = mx() < 380 ? 0 : 1; }
  }
  txt(tr("controls"), W / 2, 70 + to, 28, C_YELLOW, CENTER);
  txt(tr("primary"), keyX(0), 122 + to, 10, C_GRAY, CENTER);
  txt(tr("secondary"), keyX(1), 122 + to, 10, C_GRAY, CENTER);
  for (int r = 0; r < 8; r++) {
    float y = keyY(r);
    boolean sel = (keyRow == r);
    if (sel) menuBar(y, 36);
    txt(tr("act" + r), 40, y, 14, sel ? C_WHITE : C_GRAY, LEFT);
    for (int c = 0; c < 2; c++) {
      boolean on = sel && keyCol == c;
      float x = keyX(c);
      fill(0, 0, 0, 140); rect(x - 52, y - 15, 104, 30);
      if (on) { fill(C_YELLOW); rect(x - 52, y - 15, 104, 2); rect(x - 52, y + 13, 104, 2); rect(x - 52, y - 15, 2, 30); rect(x + 50, y - 15, 2, 30); }
      if (on && keyWait) { if (idiv(frameCount, 20) % 2 == 0) txt(tr("presskey"), x, y, 11, C_YELLOW, CENTER); }
      else txt(keyName(keyBind[r * 2 + c]), x, y, 13, on ? C_YELLOW : (keyBind[r * 2 + c] > 0 ? C_WHITE : C_DGRAY), CENTER);
    }
  }
  if (keyRow == 8) menuBar(keyY(8), 36);
  txt(tr("reset"), W / 2, keyY(8), 16, keyRow == 8 ? C_YELLOW : C_GRAY, CENTER);
  if (keyRow == 9) menuBar(keyY(9), 36);
  txt(tr("back"), W / 2, keyY(9), 20, keyRow == 9 ? C_YELLOW : C_GRAY, CENTER);
  if (keyWait) txt(tr("keyhint"), W / 2, H - 40, 11, C_GRAY, CENTER);
}

// =============================================================================
//   GRAZE  (bullets that pass through the outer ring without touching the core)
// =============================================================================
boolean grazeNear(float bx, float by, float bvx, float bvy, float br, float px, float py, float hr) {
  float ax = bx - bvx;                                   // look at the whole step the bullet just made, so fast bullets cannot skip the ring
  float ay = by - bvy;
  float l2 = bvx * bvx + bvy * bvy;
  float k = 1.0;
  if (l2 > 0.0001) k = constrain(((px - ax) * bvx + (py - ay) * bvy) / l2, 0.0, 1.0);
  float d2 = sq(px - (ax + bvx * k)) + sq(py - (ay + bvy * k));
  return d2 > sq(br + hr) && d2 < sq(br + hr * GRAZE_RING);
}

// gold sparks, a "+GRAZE" pop-up (not on every single bullet) and a crisp tick
void grazeFx(float bx, float by) {
  fxSpark(bx, by, 0, 5);
  sfx(SF_GRAZE);
  if (frameCount - lastGrazeFx > 16 && player != null) { fxText(player.x, player.y - 34, "+" + tr("graze"), C_YELLOW); lastGrazeFx = frameCount; }
}

void drawGrazeRing(float x, float y, float hr) {
  noFill(); stroke(255, 205, 76, 110); strokeWeight(1);
  ellipse(round(x), round(y), hr * GRAZE_RING * 2, hr * GRAZE_RING * 2);
  noStroke();
}

// =============================================================================
//   HUD
// =============================================================================
// on touch screens skill and pause are two circles of the same size, mirrored in the bottom corners
final int BTN_D = 64;
final int BTN_EDGE = 48;          // centre distance from the side and from the bottom
float skillBtnX() { return skillSide == 0 ? BTN_EDGE : W - BTN_EDGE; }
float skillBtnY() { return H - BTN_EDGE; }
float pauseBtnX() { return W - 54; }                               // desktop: left edge of the small button
float pauseCX() { return skillSide == 1 ? BTN_EDGE : W - BTN_EDGE; }  // touch: centre of the circle

boolean skillBtnHit(float px, float py) {
  return isTouch() && sq(px - skillBtnX()) + sq(py - skillBtnY()) < 48 * 48;
}

boolean hudClick(float px, float py) {
  if (state >= ST_INTRO && state <= ST_CLEAR && !paused) {
    boolean hit = isTouch() ? inRect(px, py, pauseCX() - 36, H - BTN_EDGE - 36, 72, 72) : inRect(px, py, pauseBtnX() - 6, H - 56, 56, 52);
    if (hit) { togglePause(); return true; }
  }
  return false;
}

void drawHUD() {
  Player p = player;
  if (p == null) return;

  // ---- top left: ship name x lives, hull hearts, skill key + energy, gun level
  txt(SHIP_NAME[p.type] + " \u00D7" + max(0, p.lives), 14, 16, 12, C_WHITE, LEFT);
  for (int i = 0; i < p.hpMax; i++) spr(i < p.hp ? imgHeart : imgHeartEmpty, 24 + i * 26, 38);
  boolean ready = p.energy >= 100;
  boolean blink = idiv(frameCount, 6) % 2 == 0;
  int barX = 14;
  int barW = 120;
  if (!isTouch()) {                                              // the key that fires the skill
    String kn = keyName(keyBind[10]);
    int kw = 10 + slen(kn) * 7;
    fill(0, 0, 0, 120); rect(14, 52, kw, 17);
    txt(kn, 14 + kw / 2.0, 61, 12, ready ? (blink ? C_YELLOW : C_WHITE) : C_GRAY, CENTER);
    barX = 14 + kw + 6;
    barW = 120 - kw - 6;
  }
  fill(0, 0, 0, 120); rect(barX, 56, barW + 4, 9);
  fill(ready ? (blink ? C_YELLOW : C_WHITE) : C_BLUE); rect(barX + 2, 58, round(barW * constrain(p.energy, 0, 100) / 100.0), 5);
  String gl = tr("gunlv");
  int gx = 14 + slen(gl) * 7 + 6;
  txt(gl, 14, 84, 11, C_GRAY, LEFT);
  for (int i = 0; i < 5; i++) { fill(i < p.wl ? C_YELLOW : C_DGRAY); rect(gx + i * 14, 81, 10, 5); }

  // ---- top right: stage, score, coins and combo
  txt(tr("stage") + " " + stage, W - 14, 16, 12, C_YELLOW, RIGHT);
  txt(nf(score, 8), W - 14, 40, 26, C_WHITE, RIGHT);
  txt(tr("hi") + " " + nf(max(hiScore, score), 8), W - 14, 62, 11, C_GRAY, RIGHT);
  String cs = "\u00D7" + coins;
  txt(cs, W - 14, 80, 12, C_YELLOW, RIGHT);
  spr(imgCoinIcon, W - 14 - slen(cs) * 7 - 16, 80);
  if (combo > 1) {
    int m = mult();
    txt(tr("combo") + " " + combo + "  \u00D7" + m, W - 14, 98, 12, m >= 8 ? C_ORANGE : (m >= 4 ? C_YELLOW : C_WHITE), RIGHT);
    fill(0, 0, 0, 120); rect(W - 144, 106, 130, 5);
    fill(C_ORANGE); rect(W - 143, 107, round(128 * comboT / 150.0), 3);
  }

  // ---- boss bar
  if (boss != null && boss.entered && boss.dying == 0) {
    float k = constrain(boss.hp / boss.maxHp, 0, 1);
    txt(tr("boss" + boss.type), W / 2, 112, 12, C_WHITE, CENTER);
    fill(0, 0, 0, 150); rect(W / 2 - 180, 121, 360, 10);
    fill(boss.shieldT > 0 ? C_BLUE : C_RED); rect(W / 2 - 178, 123, round(356 * k), 6);
    fill(C_WHITE, 170); rect(W / 2 - 178 + round(356 * 0.33), 121, 2, 10); rect(W / 2 - 178 + round(356 * 0.66), 121, 2, 10);
  }

  // ---- bottom: power-up timers in the middle
  int n = (p.shieldHits > 0 ? 1 : 0) + (p.spikyT > 0 ? 1 : 0) + (p.rapidT > 0 ? 1 : 0) + (p.helperT > 0 ? 1 : 0) + (p.invincT > 0 ? 1 : 0);
  if (n > 0) {
    int sx = W / 2 - n * 19 + 19;
    sx = statusIcon(sx, P_SHIELD, p.shieldHits > 0 ? 1.0 : 0, p.shieldHits > 1 ? "\u00D7" + p.shieldHits : "");
    sx = statusIcon(sx, P_SPIKY, p.spikyT / 660.0, "");
    sx = statusIcon(sx, P_RAPID, p.rapidT / 900.0, "");
    sx = statusIcon(sx, P_HELPER, p.helperT / 1800.0, "");
    sx = statusIcon(sx, P_INVINC, p.invincT / 420.0, "");
  }

  // ---- bottom: pause button, and on touch screens the skill button (the thumb that is not steering)
  if (!isTouch()) {
    float px = pauseBtnX();
    fill(0, 0, 0, 110); rect(px, H - 50, 44, 40, 8);
    fill(C_WHITE, 220); rect(px + 14, H - 40, 5, 20); rect(px + 25, H - 40, 5, 20);
  } else {
    float sx = skillBtnX();
    float cy = skillBtnY();
    float qx = pauseCX();
    float e = constrain(p.energy, 0, 100) / 100.0;
    fill(0, 0, 0, 130); ellipse(sx, cy, BTN_D, BTN_D); ellipse(qx, cy, BTN_D, BTN_D);
    fill(C_WHITE, 220); rect(qx - 9, cy - 11, 6, 22); rect(qx + 3, cy - 11, 6, 22);
    // two identical rings; the skill one fills up with energy
    noFill(); strokeWeight(4);
    stroke(255, 255, 255, 45); ellipse(qx, cy, BTN_D - 6, BTN_D - 6); ellipse(sx, cy, BTN_D - 6, BTN_D - 6);
    if (ready) {
      stroke(255, 205, 76, blink ? 255 : 150); ellipse(sx, cy, BTN_D - 6, BTN_D - 6);
    } else if (e > 0.01) {
      stroke(78, 168, 232, 255); arc(sx, cy, BTN_D - 6, BTN_D - 6, -HALF_PI, -HALF_PI + TWO_PI * e);
    }
    noStroke();
    txt(tr("skillbtn"), sx, cy, 11, ready ? (blink ? C_YELLOW : C_WHITE) : C_GRAY, CENTER);
  }
}

int statusIcon(int sx, int type, float frac, String label) {
  if (frac <= 0) return sx;
  spr(pkImg[type][0], sx, H - 40);
  if (slen(label) > 0) txt(label, sx + 10, H - 54, 11, C_WHITE, LEFT);
  fill(0, 0, 0, 120); rect(sx - 15, H - 20, 30, 5);
  fill(C_GREEN); rect(sx - 14, H - 19, round(28 * min(1, frac)), 3);
  return sx + 38;
}

// =============================================================================
//   OVERLAYS
// =============================================================================
void drawOverlays() {
  switch (state) {
    case ST_INTRO: {
      float k = stateT / 150.0;
      int a = floor(255 * constrain(min(k * 6, (1 - k) * 6), 0, 1));
      float slide = (1 - constrain(k * 6, 0, 1)) * 120;
      band(H / 2 - 100, 96, floor(a * 0.7), 0, 0, 0);
      txt(tr("stage") + " " + stage, W / 2 - slide, H / 2 - 70, 14, C_YELLOW, CENTER);
      txt(tr("stn" + theme), W / 2 + slide, H / 2 - 36, 28, C_WHITE, CENTER);
      if (loopNo > 0) txt(tr("loop") + " " + (loopNo + 1), W / 2, H / 2 - 12, 12, C_GRAY, CENTER);
      break;
    }
    case ST_WARN: {
      boolean on = idiv(stateT, 10) % 2 == 0;
      int a = on ? 150 : 40;
      banner(150, 30, C_RED, a); banner(H - 230, 30, C_RED, a);
      band(H / 2 - 70, 130, 150, 0, 0, 0);
      if (on) txt(tr("warning"), W / 2, H / 2 - 30, 50, C_RED, CENTER);
      txt(tr("boss" + theme), W / 2, H / 2 + 28, 20, C_WHITE, CENTER);
      break;
    }
    case ST_CLEAR: {
      band(170, 260, 205, 0, 0, 0);
      txt(tr("stageclear"), W / 2, 206, 34, C_YELLOW, CENTER);
      if (stateT > 40)  clearLine(262, tr("bossbonus"), bossBonus);
      if (stateT > 70)  clearLine(290, tr("hullbonus"), hpBonus);
      if (stateT > 100) clearLine(318, tr("nodmg"), clearBonus);
      if (stateT > 130) clearLine(354, tr("score"), score);
      if (stateT > CLEAR_REVEAL && !collecting) txt(tr("collect"), W / 2, 404, 18, idiv(stateT, 20) % 2 == 0 ? C_YELLOW : C_WHITE, CENTER);
      break;
    }
    case ST_OVER: {
      float k = constrain(stateT / 40.0, 0, 1);
      dimmer(floor(170 * k));
      float cy = H / 2;
      if (stateT > 15) {
        band(cy - 150, 320, 140, 0, 0, 0);
        txt(tr("gameover"), W / 2, cy - 110, 46, C_RED, CENTER);
        txt(tr("score"), W / 2, cy - 56, 12, C_GRAY, CENTER);
        txt(nf(score, 8), W / 2, cy - 30, 30, C_WHITE, CENTER);
        txt(tr("best") + "  " + nf(hiScore, 8), W / 2, cy + 8, 15, C_YELLOW, CENTER);
        if (newHi && idiv(stateT, 10) % 2 == 0) txt(tr("newhi"), W / 2, cy + 36, 18, C_YELLOW, CENTER);
        txt(tr("coins") + " " + coins + "   " + tr("maxcombo") + " " + maxCombo + "   " + tr("graze") + " " + grazeCount, W / 2, cy + 72, 12, C_GRAY, CENTER);
        txt(tr("reached") + " " + stage + "  -  " + SHIP_NAME[shipSel] + " / " + tr("diff" + diffSel), W / 2, cy + 94, 12, C_GRAY, CENTER);
        if (stateT > 70) txt(contLabel(), W / 2, cy + 134, 16, idiv(stateT, 20) % 2 == 0 ? C_YELLOW : C_WHITE, CENTER);
      }
      break;
    }
    case ST_WIN: {
      dimmer(130);
      float cy = H / 2;
      band(cy - 190, 380, 150, 0, 0, 0);
      txt(tr("win1"), W / 2, cy - 140, 34, C_YELLOW, CENTER);
      txt(tr("win2"), W / 2, cy - 98, 34, C_YELLOW, CENTER);
      txt(tr("finalscore"), W / 2, cy - 40, 12, C_GRAY, CENTER);
      txt(nf(score, 8), W / 2, cy - 14, 30, C_WHITE, CENTER);
      txt(tr("coins") + " " + coins + "   " + tr("maxcombo") + " " + maxCombo + "   " + tr("graze") + " " + grazeCount, W / 2, cy + 28, 12, C_GRAY, CENTER);
      txt(tr("invasion"), W / 2, cy + 66, 13, C_GRAY, CENTER);
      if (stateT > 100) txt(tr(isTouch() ? "loop_t" : "loop_k") + " " + (loopNo + 2), W / 2, cy + 130, 16, idiv(stateT, 20) % 2 == 0 ? C_YELLOW : C_WHITE, CENTER);
      break;
    }
  }
}

// click / F / Space / Enter on the result panel: first press shows every line, the next one collects
void clearConfirm() {
  if (stateT < 25 || collecting) return;
  if (stateT <= CLEAR_REVEAL) { stateT = CLEAR_REVEAL + 1; sfx(SF_MENU); return; }
  collecting = true; collectT = 0; sfx(SF_MENU);
}

// every frame of the clear screen: once the drops reached the ship, move on
void clearTick() {
  if (!collecting) return;
  collectT++;
  if (collectT > 10 && (livePickups() == 0 || collectT > 80)) nextStage();
}

void clearLine(float y, String label, int v) {
  txt(label, 90, y, 14, C_GRAY, LEFT);
  txt(nf(v, 0), W - 90, y, 14, C_WHITE, RIGHT);
}

// ---- pause menu
float pauseY(int i) { return H / 2 - 20 + i * 56; }

void drawPauseOverlay() {
  dimmer(160);
  if (pointerMoved()) for (int i = 0; i < 3; i++) if (inRect(mx(), my(), 0, pauseY(i) - 26, W, 52)) pauseSel = i;
  txt(tr("paused"), W / 2, H / 2 - 110, 40, C_YELLOW, CENTER);
  if (!isTouch()) txt(moveName() + " " + tr("hint_move") + " - " + keyName(keyBind[8]) + " " + tr("hint_fire") + " - " + keyName(keyBind[10]) + " " + tr("hint_skill") + " - " + keyName(keyBind[12]) + " " + tr("hint_focus"), W / 2, H - 40, 11, C_GRAY, CENTER);
  String[] lab = { tr("resume"), tr("settings"), tr("quit") };
  for (int i = 0; i < 3; i++) {
    if (pauseSel == i) menuBar(pauseY(i), 46);
    txt(lab[i], W / 2, pauseY(i), 22, pauseSel == i ? C_YELLOW : C_GRAY, CENTER);
  }
}

// act: 0 up, 1 down, 4 confirm
void pauseAct(int act) {
  if (act == 0) { pauseSel = (pauseSel + 2) % 3; sfx(SF_MENU); }
  else if (act == 1) { pauseSel = (pauseSel + 1) % 3; sfx(SF_MENU); }
  else if (act == 4) {
    if (pauseSel == 0) togglePause();
    else if (pauseSel == 1) openSettings();
    else { paused = false; toTitle(); }
  }
}

void pauseClick(float px, float py) {
  for (int i = 0; i < 3; i++) if (inRect(px, py, 0, pauseY(i) - 26, W, 52)) { pauseSel = i; pauseAct(4); return; }
}

// =============================================================================
//   SETTINGS SCREEN
// =============================================================================
void drawSettings() {
  if (inKeys) { drawKeys(); return; }
  dimmer(200);
  if (pointerMoved() && !sliderDrag) for (int r = 0; r < SET_N; r++) if (rowShown(r) && inRect(mx(), my(), 30, setY(r) - 22, W - 60, 44)) setSel = r;
  txt(tr("settings"), W / 2, 90 + topOff(), 30, C_YELLOW, CENTER);
  String[] lab = { tr("set_sfx"), tr("set_vol"), tr("set_shake"), tr("set_flash"), tr("set_fx"), tr("set_hit"), tr("set_skill"), tr("set_lang"), tr("set_keys") };
  for (int r = 0; r < SET_N - 1; r++) {
    if (!rowShown(r)) continue;
    float y = setY(r);
    boolean sel = (setSel == r);
    if (sel) menuBar(y, 40);
    txt(lab[r], 60, y, 15, sel ? C_WHITE : C_GRAY, LEFT);
    if (r == 1) {
      int kx = SLIDER_X0 + round(SLIDER_W * volPct / 100.0);
      fill(0, 0, 0, 150); rect(SLIDER_X0, y - 3, SLIDER_W, 6);
      fill(soundOn ? C_YELLOW : C_DGRAY); rect(SLIDER_X0, y - 3, kx - SLIDER_X0, 6);
      fill(sel || sliderDrag ? C_WHITE : C_GRAY); rect(kx - 4, y - 10, 8, 20);
      txt(volPct + "%", W - 60, y, 14, soundOn ? C_YELLOW : C_DGRAY, RIGHT);
    } else if (r == 8) {                                       // opens a screen: one arrow only
      txt(">", W - 60, y, 14, sel ? C_YELLOW : C_GRAY, RIGHT);
    } else {
      txt((sel ? "< " : "") + settingValue(r) + (sel ? " >" : ""), W - 60, y, 14, settingOn(r) ? C_YELLOW : C_GRAY, RIGHT);
    }
  }
  if (setSel == SET_N - 1) menuBar(setY(SET_N - 1), 40);
  txt(tr("back"), W / 2, setY(SET_N - 1), 20, setSel == SET_N - 1 ? C_YELLOW : C_GRAY, CENTER);
}

// =============================================================================
//   TITLE  and  SHIP SELECT
// =============================================================================
int menuN() { return canExit() ? 3 : 2; }
float rowY(int i) { return H - 170 - (menuN() - 2) * 40 + i * 60; }

void openSelect() { inSelect = true; selRow = 0; cfPos = shipSel; sfx(SF_MENU); }

// act: 0 up, 1 down, 4 confirm
void titleAct(int act) {
  if (act == 0) { menuSel = (menuSel + menuN() - 1) % menuN(); sfx(SF_MENU); }
  else if (act == 1) { menuSel = (menuSel + 1) % menuN(); sfx(SF_MENU); }
  else if (act == 4) { if (menuSel == 0) openSelect(); else if (menuSel == 1) openSettings(); else quitGame(); }
}

void titleClick(float px, float py) {
  if (inSelect) { selectClick(px, py); return; }
  for (int i = 0; i < menuN(); i++) {
    if (inRect(px, py, 0, rowY(i) - 28, W, 56)) { menuSel = i; titleAct(4); return; }
  }
}

void drawTitle() {
  if (inSelect) { drawSelect(); return; }
  dimmer(110);                                                  // calm the scrolling space behind the menu
  float to = topOff();
  if (pointerMoved()) for (int i = 0; i < menuN(); i++) if (inRect(mx(), my(), 0, rowY(i) - 28, W, 56)) menuSel = i;

  // ---- wordmark: plain white, one gold accent
  spaced("HYPERION", W / 2, 130 + to, 54, C_WHITE, 4);
  fill(C_YELLOW); rect(W / 2 - 110, 164 + to, 220, 3);
  spaced("STRIKE", W / 2, 196 + to, 26, C_YELLOW, 16);

  // ---- the ship you flew last
  float by = H / 2 + 20 + sin(frameCount * 0.06) * 5;
  spr(imgShipBig[shipSel], W / 2, by);
  float fl = 8 + random(12);
  fill(C_ORANGE); rect(W / 2 - 20, round(by) + 44, 10, round(fl)); rect(W / 2 + 10, round(by) + 44, 10, round(fl));
  fill(C_YELLOW); rect(W / 2 - 18, round(by) + 44, 6, round(fl * 0.6)); rect(W / 2 + 12, round(by) + 44, 6, round(fl * 0.6));

  // ---- menu
  if (menuSel == 0) menuBar(rowY(0), 52);
  txt(tr("start"), W / 2, rowY(0), 28, menuSel == 0 ? C_YELLOW : C_WHITE, CENTER);
  if (menuSel == 1) menuBar(rowY(1), 52);
  txt(tr("settings"), W / 2, rowY(1), 28, menuSel == 1 ? C_YELLOW : C_WHITE, CENTER);
  if (canExit()) {
    if (menuSel == 2) menuBar(rowY(2), 52);
    txt(tr("exit"), W / 2, rowY(2), 28, menuSel == 2 ? C_YELLOW : C_WHITE, CENTER);
  }
}

// ---- ship select: coverflow of ship cards, then difficulty, then start
float selCY() { return 300 + topOff(); }
float selRowY(int r) { return H - 185 + (r - 1) * 50; }       // r = 1 difficulty, 2 start, 3 back

float cfOff(int i) {
  float o = i - cfPos;
  if (o >= 2.5) o -= 5.0;
  if (o < -2.5) o += 5.0;
  return o;
}
float cfX(float o) {
  float a = abs(o);
  float d = a <= 1.0 ? a * 150.0 : 150.0 + (a - 1.0) * 85.0;
  return W / 2 + (o < 0 ? -d : d);
}
float cfScale(float o) {
  float a = abs(o);
  return a <= 1.0 ? 1.0 - 0.22 * a : 0.78 - (a - 1.0) * 0.18;
}

void drawCard(int i, float cx, float cy, float sc, boolean front, int dim) {
  pushM();
  translate(cx, cy);
  scale(sc);
  fill(8, 12, 30, 225); rect(-108, -160, 216, 320);
  fill(front ? (selRow == 0 ? C_YELLOW : C_WHITE) : C_DGRAY);
  rect(-108, -160, 216, 2); rect(-108, 158, 216, 2); rect(-108, -160, 2, 320); rect(106, -160, 2, 320);
  spr(imgShipBig[i], 0, -78 + (front ? sin(frameCount * 0.06) * 4 : 0));
  txt(SHIP_NAME[i], 0, 10, 22, C_WHITE, CENTER);
  txt(tr("gun" + i), 0, 36, 10, C_GRAY, CENTER);
  txt(tr("skill" + i), 0, 60, 12, C_BLUE, CENTER);
  String[] lab = { tr("speed"), tr("hull"), tr("power") };
  for (int r = 0; r < 3; r++) {
    txt(lab[r], -92, 96 + r * 22, 11, C_GRAY, LEFT);
    for (int j = 0; j < 5; j++) { fill(j < SHIP_RATE[i][r] ? C_YELLOW : C_DGRAY); rect(-8 + j * 20, 92 + r * 22, 16, 8); }
  }
  if (dim > 0) { fill(0, 0, 0, dim); rect(-108, -160, 216, 320); }
  popM();
}

void selectAct(int act) {
  if (act == 0) { selRow = (selRow + 3) % 4; sfx(SF_MENU); }
  else if (act == 1) { selRow = (selRow + 1) % 4; sfx(SF_MENU); }
  else if (act == 2 || act == 3) {
    int d = (act == 2) ? -1 : 1;
    if (selRow == 1) diffSel = (diffSel + 3 + d) % 3; else shipSel = (shipSel + 5 + d) % 5;
    sfx(SF_MENU);
  }
  else if (act == 4) {
    if (selRow == 0) { selRow = 1; sfx(SF_MENU); }
    else if (selRow == 1) { selRow = 2; sfx(SF_MENU); }
    else if (selRow == 2) { inSelect = false; startGame(); }
    else { inSelect = false; sfx(SF_MENU); }
  }
  else if (act == 5) { inSelect = false; sfx(SF_MENU); }
}

void selectClick(float px, float py) {
  for (int r = 1; r < 4; r++) {
    if (inRect(px, py, 0, selRowY(r) - 24, W, 48)) {
      selRow = r;
      if (r == 1) { diffSel = (diffSel + 3 + (px < W / 2 ? -1 : 1)) % 3; sfx(SF_MENU); }
      else selectAct(4);
      return;
    }
  }
  for (int layer = 0; layer < 4; layer++) {            // front cards first
    for (int i = 0; i < 5; i++) {
      float o = cfOff(i);
      if (floor(abs(o) + 0.5) != layer) continue;
      float sc = cfScale(o);
      if (inRect(px, py, cfX(o) - 108 * sc, selCY() - 160 * sc, 216 * sc, 320 * sc)) {
        if (i == shipSel) { selRow = 0; selectAct(4); } else { shipSel = i; selRow = 0; sfx(SF_MENU); }
        return;
      }
    }
  }
}

void drawSelect() {
  dimmer(165);
  float to = topOff();
  if (pointerMoved()) {
    for (int r = 1; r < 4; r++) if (inRect(mx(), my(), 0, selRowY(r) - 24, W, 48)) selRow = r;
    if (inRect(mx(), my(), 0, selCY() - 165, W, 330)) selRow = 0;
  }
  float d = shipSel - cfPos;
  if (d > 2.5) d -= 5.0;
  if (d < -2.5) d += 5.0;
  cfPos += d * 0.22;
  if (cfPos < 0) cfPos += 5.0;
  if (cfPos >= 5.0) cfPos -= 5.0;

  spaced(tr("selship"), W / 2, 56 + to, 22, C_WHITE, 4);
  txt(tr("highscore") + "  " + nf(hiScore, 8), W / 2, 84 + to, 11, C_GRAY, CENTER);

  for (int layer = 3; layer >= 0; layer--) {          // back to front
    for (int i = 0; i < 5; i++) {
      float o = cfOff(i);
      if (floor(abs(o) + 0.5) != layer) continue;
      drawCard(i, cfX(o), selCY(), cfScale(o), layer == 0, floor(min(200.0, abs(o) * 170.0)));
    }
  }
  if (selRow == 0 && idiv(frameCount, 20) % 2 == 0) {
    txt("<", 22, selCY(), 30, C_YELLOW, CENTER);
    txt(">", W - 22, selCY(), 30, C_YELLOW, CENTER);
  }
  for (int i = 0; i < 5; i++) { fill(i == shipSel ? C_YELLOW : C_DGRAY); rect(W / 2 - 50 + i * 20, selCY() + 186, 12, 5); }

  if (selRow == 1) menuBar(selRowY(1), 44);
  txt(tr("difficulty") + "   < " + tr("diff" + diffSel) + " >", W / 2, selRowY(1), 20, selRow == 1 ? C_YELLOW : C_GRAY, CENTER);
  if (selRow == 2) menuBar(selRowY(2), 48);
  txt(tr("start"), W / 2, selRowY(2), 28, selRow == 2 ? C_YELLOW : C_WHITE, CENTER);
  if (selRow == 3) menuBar(selRowY(3), 40);
  txt(tr("back"), W / 2, selRowY(3), 18, selRow == 3 ? C_YELLOW : C_GRAY, CENTER);
}

// =============================================================================
//   TITLE
// =============================================================================
void waveText(String s, float cx, float y, float sz, int[] cols) {
  textFont(fnt); textSize(sz);
  float tw = textWidth(s);
  float x = cx - tw / 2;
  textAlign(LEFT, CENTER);
  for (int i = 0; i < s.length(); i++) {
    String ch = s.substring(i, i + 1);
    float yy = y + sin(frameCount * 0.07 + i * 0.6) * 5;
    fill(0, 0, 0, 200); text(ch, round(x) + 4, round(yy) + 4);
    fill(cols[(i + frameCount / 8) % cols.length]); text(ch, round(x), round(yy));
    x += textWidth(ch);
  }
}

