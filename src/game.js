import { SHIPS, ROMAN, SAVE_VERSION, LEG_DURATION, BOSS_AT, Random, clamp, createRun, restoreRun, weaponCost, upgradeWeapon, switchWeapon, repairCost, repairHull, shieldCost, upgradeShield, buyKit, useKit, canAfford, damage, collect } from './core.js';
import { MINERALS } from './resources.js';
import { LASER_INTERVAL, createLaserVolley, advanceLaser, registerLaserHit } from './combat.js';
import { AudioBus } from './audio.js';
import { SpaceArt, drawShip, drawAsteroid, drawDrone, drawBoss, drawMineral, drawHostileShot, shipSVG, glow, ORE_COLORS } from './visuals.js';

const $ = id => document.getElementById(id);
const canvas = $('space'), ctx = canvas.getContext('2d', { alpha: false });
const audio = new AudioBus(), art = new SpaceArt(), rng = new Random(), fxRng = new Random(7813);
const keys = new Set(), reducedMotion = matchMedia('(prefers-reduced-motion: reduce)').matches;
const SAVE_KEY = 'eden-vector-save-v1', CHECKPOINT_KEY = 'eden-vector-checkpoint-v1';
const legacyStorageKeys = {
  [SAVE_KEY]: 'galaxy-miner-save-v1',
  [CHECKPOINT_KEY]: 'galaxy-miner-checkpoint-v1',
};
const resourceNodes = [...document.querySelectorAll('[data-resource]')];
let scene = 'menu', selectedShip = 'kestrel', run = null;
let W = 1600, H = 900, pixelScale = 1, clock = 0, lastFrame = 0, uiTimer = 0, saveTimer = 0;
let player = { x: 285, y: 450, invulnerable: 0, bank: 0 }, pointer = null;
let world, shotTimer = 0, spawnTimer = 1, droneTimer = 22, shieldDelay = 0, nextTargetId = 1;
let particles = [], floaters = [], shockwave = null, screenShake = 0, flash = 0;
let toastTimeout, bannerTimeout, bossIntroduced = false, oreAudioTime = 0, memorySave = null, memoryCheckpoint = null;
const blankWorld = () => ({ asteroids: [], drones: [], bullets: [], lasers: [], hostile: [], minerals: [], boss: null });
world = blankWorld();

const guideLegend = document.createElement('div');
guideLegend.className = 'resource-guide';
guideLegend.setAttribute('aria-label', 'Maden türleri');
guideLegend.innerHTML = Object.entries(MINERALS).map(([key, mineral]) => `<span><i class="ore-icon ${key}" aria-hidden="true"></i>${mineral.symbol} / ${mineral.name.toLocaleUpperCase('tr-TR')}</span>`).join('');
const guideResourceNote = document.createElement('p');
guideResourceNote.className = 'resource-guide-note';
guideResourceNote.textContent = 'Halkalı, iri maden parçalarını topla. Kırmızı iz bırakan küçük düşman atışlarından kaçın.';
const guideNote = document.querySelector('.guide-note');
guideNote.before(guideLegend, guideResourceNote);

function resize() {
  const ratio = window.innerHeight / window.innerWidth;
  const oldH = H;
  H = W * ratio;
  const dpr = Math.min(window.devicePixelRatio || 1, 2);
  canvas.width = Math.round(window.innerWidth * dpr);
  canvas.height = Math.round(window.innerHeight * dpr);
  pixelScale = canvas.width / W;
  player.y = clamp(player.y * H / oldH, 140, H - 140);
  if (world) {
    for (const group of ['asteroids', 'drones', 'bullets', 'lasers', 'hostile', 'minerals']) for (const entity of world[group]) {
      entity.y *= H / oldH;
      if (Number.isFinite(entity.baseY)) entity.baseY *= H / oldH;
      if (Number.isFinite(entity.previousY)) entity.previousY *= H / oldH;
    }
    if (world.boss) world.boss.y *= H / oldH;
  }
  if (scene === 'playing' && window.innerWidth < 700 && window.innerHeight > window.innerWidth) pauseGame();
}
window.addEventListener('resize', resize);
resize();

function toast(message) {
  $('toast').textContent = message; $('toast').classList.add('visible');
  clearTimeout(toastTimeout); toastTimeout = setTimeout(() => $('toast').classList.remove('visible'), 2800);
}
function banner(kicker, title, subtitle) {
  $('banner-kicker').textContent = kicker; $('banner-title').textContent = title; $('banner-subtitle').textContent = subtitle;
  $('stage-banner').classList.add('visible'); clearTimeout(bannerTimeout);
  bannerTimeout = setTimeout(() => $('stage-banner').classList.remove('visible'), 3500);
}
function showScene(next) {
  scene = next;
  keys.clear(); pointer = null;
  document.body.classList.toggle('playing', next !== 'menu');
  $('menu').hidden = next !== 'menu'; $('header').hidden = next !== 'menu'; $('hud').hidden = next === 'menu';
  $('hangar').hidden = next !== 'hangar'; $('pause').hidden = next !== 'paused';
  $('result').hidden = !['victory', 'defeat'].includes(next);
  if (next !== 'playing') $('stage-banner').classList.remove('visible');
  audio.mode = next === 'playing' ? (world.boss ? 'boss' : 'playing') : next === 'paused' ? 'paused' : 'menu';
  if (next === 'menu') updateContinue();
  updateHUD();
}
function writeStorage(key, value) {
  if (key === SAVE_KEY) memorySave = value; else memoryCheckpoint = value;
  try { localStorage.setItem(key, JSON.stringify(value)); return true; }
  catch { $('storage-warning').hidden = false; return false; }
}
function readStorage(key) {
  const memory = key === SAVE_KEY ? memorySave : memoryCheckpoint;
  try {
    const raw = localStorage.getItem(key);
    if (raw !== null) return JSON.parse(raw);
    const legacyKey = legacyStorageKeys[key];
    const previous = localStorage.getItem(legacyKey);
    if (previous === null) return memory;
    const data = JSON.parse(previous);
    if (writeStorage(key, data)) localStorage.removeItem(legacyKey);
    return data;
  } catch { return key === SAVE_KEY ? memorySave : memoryCheckpoint; }
}
function snapshot() {
  return { version: SAVE_VERSION, run: structuredClone(run), scene: scene === 'paused' ? 'playing' : scene,
    player: { x: player.x, y: player.y, invulnerable: player.invulnerable }, world: structuredClone(world),
    seed: rng.seed, shotTimer, spawnTimer, droneTimer, shieldDelay, nextTargetId, bossIntroduced, height: H };
}
function saveGame(checkpoint = false) {
  if (!run || scene === 'menu') return;
  const data = snapshot(); writeStorage(SAVE_KEY, data);
  if (checkpoint) writeStorage(CHECKPOINT_KEY, data);
}
function validSave(data) { return data?.version === SAVE_VERSION && restoreRun(data.run) && ['playing', 'hangar', 'victory', 'defeat'].includes(data.scene); }
function updateContinue() {
  const data = readStorage(SAVE_KEY);
  $('continue-button').hidden = !validSave(data);
  $('launch-button').firstChild.textContent = validSave(data) ? 'YENİ SEFER ' : 'SEFERE BAŞLA ';
}
function restoreSnapshot(data) {
  if (!validSave(data)) return false;
  run = restoreRun(data.run);
  const number = (n, fallback) => Number.isFinite(n) ? n : fallback;
  const yScale = H / number(data.height, H);
  player = { x: clamp(number(data.player?.x, 285), 90, W - 170), y: clamp(number(data.player?.y, H / 2) * yScale, 140, H - 130), invulnerable: clamp(number(data.player?.invulnerable, 1), 0, 2), bank: 0 };
  const list = (name, fields) => Array.isArray(data.world?.[name]) ? data.world[name].slice(0, 350).filter(e => e && fields.every(f => Number.isFinite(e[f]))).map(e => ({ ...e, y: e.y * yScale })) : [];
  world = blankWorld();
  world.asteroids = list('asteroids', ['x', 'y', 'r', 'hp', 'angle', 'rotation', 'vx', 'vy', 'hit']).filter(e => e.r > 0 && Array.isArray(e.shape) && e.shape.length >= 5 && e.shape.every(Number.isFinite)).map(e => ({ ...e, ore: Object.hasOwn(ORE_COLORS, e.ore) ? e.ore : 'ferrite' }));
  world.drones = list('drones', ['x', 'y', 'baseY', 'hp', 'phase', 'age', 'cooldown', 'r']).map(e => ({ ...e, baseY: e.baseY * yScale }));
  world.bullets = list('bullets', ['x', 'y', 'vx', 'vy', 'damage', 'ttl']);
  world.lasers = list('lasers', ['x', 'y', 'previousX', 'previousY', 'vx', 'vy', 'damage', 'ttl', 'length', 'width', 'traveled', 'previousTravel'])
    .filter(bolt => Math.hypot(bolt.vx, bolt.vy) > 0 && bolt.length > 0 && bolt.width > 0 && bolt.traveled >= 0 && bolt.previousTravel >= 0)
    .map(bolt => ({ ...bolt, previousY: bolt.previousY * yScale, hitIds: Array.isArray(bolt.hitIds) ? bolt.hitIds.filter(Number.isSafeInteger).slice(0, 150) : [] }));
  world.hostile = list('hostile', ['x', 'y', 'vx', 'vy', 'r', 'ttl']);
  world.minerals = list('minerals', ['x', 'y', 'vx', 'vy', 'value', 'age', 'spin']).filter(e => Object.hasOwn(ORE_COLORS, e.type));
  const b = data.world?.boss;
  if (b && ['x', 'y', 'hp', 'maxHp', 'age', 'cooldown', 'hit', 'r'].every(k => Number.isFinite(b[k]))) world.boss = { ...b, y: b.y * yScale };
  const targets = [...world.asteroids, ...world.drones, ...(world.boss ? [world.boss] : [])];
  nextTargetId = Math.max(1, ...targets.map(target => Number.isSafeInteger(target.id) ? target.id + 1 : 1), Math.floor(number(data.nextTargetId, 1)));
  for (const target of targets) if (!Number.isSafeInteger(target.id)) target.id = nextTargetId++;
  rng.seed = number(data.seed, 142813) >>> 0;
  shotTimer = number(data.shotTimer, 0); spawnTimer = number(data.spawnTimer, 1); droneTimer = number(data.droneTimer, 7);
  shieldDelay = number(data.shieldDelay, 0); bossIntroduced = !!data.bossIntroduced;
  particles = []; floaters = []; shockwave = null; flash = 0; screenShake = 0;
  selectedShip = run.shipId;
  showScene(data.scene);
  if (scene === 'playing') { showScene('paused'); $('pause-title').textContent = 'SEFERİN DEVAM EDİYOR.'; }
  if (scene === 'hangar') updateHangar();
  if (scene === 'victory' || scene === 'defeat') renderResult(scene === 'victory');
  return true;
}

function renderShipCards() {
  $('ship-cards').innerHTML = Object.entries(SHIPS).map(([id, ship], i) => `<button class="ship-card" data-ship="${id}" aria-pressed="${id === selectedShip}" aria-label="${ship.name}, ${ship.role} gemisini seç">${shipSVG(id)}<div><small>${ship.code} / ${ship.role}</small><h3>${ship.name}<span>${['ÇEVİK & HAFİF', 'GÜÇLÜ & DAYANIKLI', 'YÜKSEK ATEŞ GÜCÜ'][i]}</span></h3><div class="ship-stats">${['HIZ', 'KALKAN', 'SİLAH'].map((label, j) => `<span class="stat-mini">${label}<span class="mini-pips">${Array.from({length:5}, (_, k) => `<i class="${k < ship.stats[j] ? 'filled' : ''}"></i>`).join('')}</span></span>`).join('')}</div></div>${id === selectedShip ? '<span class="selection-check">✓</span>' : ''}</button>`).join('');
  $('hero-ship-code').textContent = `${SHIPS[selectedShip].code} / ${SHIPS[selectedShip].name}`;
}
$('ship-cards').addEventListener('click', e => { const card = e.target.closest('[data-ship]'); if (!card) return; selectedShip = card.dataset.ship; audio.init(); audio.effect('click'); renderShipCards(); });

function startRun() {
  audio.init(); run = createRun(selectedShip); world = blankWorld(); rng.seed = 17813;
  player = { x: 285, y: H / 2, invulnerable: 2, bank: 0 };
  particles = []; floaters = []; shockwave = null; bossIntroduced = false;
  nextTargetId = 1;
  shotTimer = 0; spawnTimer = 1; droneTimer = 23; shieldDelay = 0; saveTimer = 0;
  for (let i = 0; i < 5; i++) spawnAsteroid(900 + i * 200);
  showScene('playing'); saveGame(true);
  banner('İLK SEFER / 01', 'ÖLÜ YÖRÜNGE', 'Asteroidlerden maden topla. Yankı İstasyonu’na ulaş.');
  setTimeout(() => { if (scene === 'playing' && run?.leg === 0) toast('WASD / OKLAR: hareket · N: Nova · R: tamir'); }, 4500);
}
function pauseGame() {
  if (scene !== 'playing') return;
  $('pause-title').textContent = 'UÇUŞ DURAKLATILDI.';
  showScene('paused'); saveGame();
}
function resumeGame() { if (scene === 'paused') { audio.init(); player.invulnerable = Math.max(player.invulnerable, 1); showScene('playing'); } }
function enterHangar() {
  // Bank everything left onscreen before clearing the flight field.
  for (const mineral of world.minerals) collect(run, mineral.type, mineral.value);
  world = blankWorld(); particles = []; floaters = []; run.leg = 1; run.legTime = 0;
  run.shield = run.maxShield; player.x = 285; player.y = H / 2;
  showScene('hangar'); updateHangar(); saveGame(true); audio.effect('upgrade');
}
function depart() {
  player.invulnerable = 3; player.x = 285; player.y = H / 2; spawnTimer = 1; droneTimer = 5;
  showScene('playing'); saveGame(); banner('İLK SEFER / 02', 'MUHAFIZ GEÇİDİ', 'Yolu aç. Keşif filosuna güvenli geçiş sağla.');
}
const costText = cost => Object.entries(cost).filter(([, n]) => n > 0).map(([k,n]) => `${n} ${MINERALS[k].symbol}`).join(' + ');
function configurePurchase(id, cost, label) {
  const button = $(id); button.firstChild.textContent = `${label} `;
  button.querySelector('span').textContent = cost ? costText(cost) || 'TAM' : 'TAMAMLANDI';
  button.disabled = !cost || !canAfford(run, cost);
}
function updateHangar() {
  if (!run) return;
  updateHUD();
  $('hangar-weapon').textContent = `${run.weapon.toUpperCase()} · SEVİYE ${ROMAN[run.level]}`;
  $('weapon-description').textContent = run.weapon === 'pulse' ? 'Hızlı enerji mermileri. Her seviyede çoğalan, daha geniş bir ateş düzeni.' : 'Uzun ışın darbeleriyle ateş eder ve hedefleri deler. Seviye III’te üçlü ışın atışı.';
  configurePurchase('upgrade-weapon', weaponCost(run), 'GELİŞTİR');
  configurePurchase('upgrade-shield', shieldCost(run), 'GELİŞTİR');
  $('shield-description').textContent = `Kapasite: ${Math.round(run.maxShield)}. Geliştirme ${run.shieldLevel}/2. Hasarsız geçen 5 saniyeden sonra yenilenir.`;
  configurePurchase('repair-hull', run.hull < run.maxHull ? repairCost(run) : null, 'TAM ONARIM');
  $('hull-description').textContent = `GÖVDE · ${Math.ceil(run.hull)} / ${run.maxHull}`;
  const refund = Object.entries(run.spent).reduce((sum,[,n]) => sum + Math.floor(n * .5), 0);
  $('switch-weapon').textContent = `${run.weapon === 'pulse' ? 'LASER' : 'PULSE'} TAK → SEVİYE I · ${refund ? `${refund} MADEN GERİ AL` : 'YATIRIMIN %50’Sİ GERİ ALINIR'}`;
  $('buy-kit').disabled = run.kits >= 4 || !canAfford(run, { ferrite: 12 });
  $('buy-kit').textContent = `TAMİR KİTİ HAZIRLA · 12 FE (${run.kits}/4)`;
}
function purchase(action, message) {
  if (scene !== 'hangar') return;
  if (!action(run)) return toast('Bu geliştirme için yeterli madenin yok.');
  audio.effect('upgrade'); toast(message); updateHangar(); saveGame(true);
}

function spawnAsteroid(x = W + 100, options = {}) {
  const r = options.r || rng.range(24, 68), oreRoll = rng.next();
  const ore = options.ore || (oreRoll < .52 ? 'ferrite' : oreRoll < .88 ? 'crystal' : 'iridium');
  world.asteroids.push({ id: nextTargetId++, x, y: options.y ?? rng.range(130 + r, Math.max(160 + r, H - 120 - r)), r,
    hp: r * (run.leg ? 1.2 : .9), angle: rng.range(0, 6.28), rotation: rng.range(-.5, .5),
    vx: -rng.range(115, 210) * (run.leg ? 1.18 : 1), vy: options.vy ?? rng.range(-12, 12), ore,
    shape: Array.from({ length: 10 }, () => rng.range(.78, 1.12)), hit: 0, split: options.split ?? false });
}
function spawnDrone() {
  const y = rng.range(155, H - 155);
  world.drones.push({ id: nextTargetId++, x: W + 65, y, baseY: y, hp: 48 + run.leg * 15, r: 28, phase: rng.range(0, Math.PI * 2), age: 0, cooldown: 2.1 });
}
function burst(x, y, color, count = 20, speed = 160) {
  const limit = reducedMotion ? Math.min(7, count) : count;
  for (let i = 0; i < limit && particles.length < 500; i++) {
    const a = fxRng.range(0, Math.PI * 2), v = fxRng.range(20, speed);
    particles.push({ x, y, vx: Math.cos(a) * v, vy: Math.sin(a) * v, life: fxRng.range(.2, .8), maxLife: .8, color, size: fxRng.range(1, 4) });
  }
}
function destroyAsteroid(a) {
  if (a.dead) return;
  a.dead = true; run.score += Math.round(a.r * 3); run.kills++;
  burst(a.x, a.y, ORE_COLORS[a.ore], 22, 210); audio.effect('explode');
  const count = a.r > 45 ? 4 : 2;
  for (let i = 0; i < count; i++) world.minerals.push({ x: a.x + rng.range(-20, 20), y: a.y + rng.range(-20, 20), vx: rng.range(-110, -35), vy: rng.range(-55, 55), type: a.ore, value: a.r > 45 ? 2 : 1, age: 0, spin: rng.range(0, 6) });
  if (a.r > 52 && !a.split && world.asteroids.length < 35) {
    for (const side of [-1, 1]) spawnAsteroid(a.x + 20, { r: a.r * .38, y: a.y + side * a.r * .5, vy: side * 50, ore: a.ore, split: true });
  }
  if (run.novas < 2 && rng.next() < .009) {
    run.novas++; toast('Nadir Nova çekirdeği bulundu. +1 NOVA'); audio.effect('upgrade');
  }
}
function destroyDrone(d) {
  if (d.dead) return;
  d.dead = true; run.score += 220; run.kills++;
  burst(d.x, d.y, '#eeb078', 30, 240); audio.effect('explode');
  for (let i = 0; i < 3; i++) world.minerals.push({ x: d.x, y: d.y, vx: rng.range(-100,-50), vy: rng.range(-40,40), type: i === 0 ? 'iridium' : 'ferrite', value: 2, age: 0, spin: i });
}
function hitTarget(target, amount, kind) {
  if (target.dead || target.hp <= 0) return;
  target.hp -= amount; target.hit = .18;
  if (target.hp > 0) return;
  if (kind === 'asteroid') destroyAsteroid(target);
  if (kind === 'drone') destroyDrone(target);
  if (kind === 'boss') finishRun(true);
}
function hitPlayer(amount) {
  if (player.invulnerable > 0 || scene !== 'playing') return;
  const result = damage(run, amount); shieldDelay = 5; player.invulnerable = .8;
  screenShake = reducedMotion ? 0 : 9; flash = .13;
  burst(player.x, player.y, result.hullDamage > 0 ? '#f3a97a' : '#79edcb', 12, 150); audio.effect('hit');
  if (result.destroyed) finishRun(false);
}
function fire() {
  const angles = run.level === 1 ? [0] : run.level === 2 ? [-.045, .045] : [-.12, 0, .12];
  for (const a of angles) world.bullets.push({ x: player.x + 44, y: player.y, vx: Math.cos(a) * 1300, vy: Math.sin(a) * 1300, damage: 9 + run.level * 3, ttl: 1.5 });
  audio.effect('pulse');
}
function fireLaser() {
  world.lasers.push(...createLaserVolley(player.x + 44, player.y, run.level));
  audio.effect('laser');
}
function useNova() {
  if (scene !== 'playing' || run.novas <= 0) return;
  run.novas--; shockwave = { x: player.x, y: player.y, age: 0 }; flash = .25; screenShake = reducedMotion ? 0 : 14;
  for (const a of world.asteroids) { a.split = true; destroyAsteroid(a); }
  for (const d of world.drones) destroyDrone(d);
  world.hostile = [];
  if (world.boss) hitTarget(world.boss, world.boss.maxHp * .24, 'boss');
  audio.effect('nova'); toast('NOVA ATEŞLENDİ · KORİDOR TEMİZ');
  updateHUD(); saveGame();
}
function repairInFlight() {
  if (scene !== 'playing') return;
  const hullBefore = run.hull;
  if (!useKit(run)) { toast(run.kits ? 'Gövde zaten sağlam.' : 'Tamir kitin kalmadı.'); return; }
  audio.effect('repair'); burst(player.x, player.y, '#79edcb', 25, 90); toast(`TAMİR TAMAMLANDI · +${Math.round(run.hull - hullBefore)} GÖVDE`); updateHUD(); saveGame();
}

function update(dt) {
  run.time += dt; run.legTime += dt;
  player.invulnerable = Math.max(0, player.invulnerable - dt);
  shieldDelay = Math.max(0, shieldDelay - dt);
  if (shieldDelay === 0) run.shield = Math.min(run.maxShield, run.shield + dt * 7);
  const speed = SHIPS[run.shipId].speed;
  let dx = (keys.has('ArrowRight') || keys.has('KeyD') ? 1 : 0) - (keys.has('ArrowLeft') || keys.has('KeyA') ? 1 : 0);
  let dy = (keys.has('ArrowDown') || keys.has('KeyS') ? 1 : 0) - (keys.has('ArrowUp') || keys.has('KeyW') ? 1 : 0);
  if (pointer) {
    const tx = pointer.originX + (pointer.x - pointer.startX) * W / window.innerWidth * 1.35;
    const ty = pointer.originY + (pointer.y - pointer.startY) * H / window.innerHeight * 1.35;
    dx = clamp((tx - player.x) / 30, -1, 1); dy = clamp((ty - player.y) / 30, -1, 1);
  }
  const length = Math.max(1, Math.hypot(dx, dy));
  player.x = clamp(player.x + dx / length * speed * dt, 95, W - 170);
  player.y = clamp(player.y + dy / length * speed * dt, 140, H - 130);
  player.bank += (dy * .1 - player.bank) * Math.min(1, dt * 8);
  shotTimer -= dt;
  if (shotTimer <= 0) {
    if (run.weapon === 'pulse') { fire(); shotTimer += .18; }
    else { fireLaser(); shotTimer += LASER_INTERVAL; }
  }
  if (scene !== 'playing') return;

  spawnTimer -= dt; droneTimer -= dt;
  if (spawnTimer <= 0 && !world.boss) { spawnAsteroid(); spawnTimer = Math.max(.57, 1.12 - run.legTime * .005 - run.leg * .12); }
  if (droneTimer <= 0 && !world.boss) { spawnDrone(); droneTimer = run.leg ? 6.8 : 10; }

  for (const a of world.asteroids) {
    a.x += a.vx * dt; a.y += a.vy * dt; a.angle += a.rotation * dt; a.hit = Math.max(0, a.hit - dt);
    if (!a.dead && Math.hypot(a.x - player.x, a.y - player.y) < a.r * .84 + 17) { hitPlayer(a.r > 45 ? 25 : 16); a.dead = true; burst(a.x, a.y, '#a6b5b6', 15, 120); }
  }
  for (const d of world.drones) {
    d.age += dt; d.x -= (run.leg ? 135 : 110) * dt; d.y = d.baseY + Math.sin(d.age * 1.7 + d.phase) * 48; d.cooldown -= dt;
    if (!d.dead && d.cooldown <= 0 && d.x > player.x + 80 && d.x < W - 20) {
      const angle = Math.atan2(player.y - d.y, player.x - d.x);
      world.hostile.push({ x: d.x - 25, y: d.y, vx: Math.cos(angle) * 300, vy: Math.sin(angle) * 300, r: 6, ttl: 8 }); d.cooldown = 2;
    }
    if (!d.dead && Math.hypot(d.x - player.x, d.y - player.y) < 42) { hitPlayer(24); destroyDrone(d); }
  }
  for (const b of world.bullets) {
    b.x += b.vx * dt; b.y += b.vy * dt; b.ttl -= dt;
    if (b.ttl <= 0) continue;
    for (const a of world.asteroids) if (!a.dead && Math.hypot(b.x - a.x, b.y - a.y) < a.r) { hitTarget(a, b.damage, 'asteroid'); b.ttl = 0; break; }
    if (b.ttl <= 0) continue;
    for (const d of world.drones) if (!d.dead && Math.hypot(b.x - d.x, b.y - d.y) < d.r) { hitTarget(d, b.damage, 'drone'); b.ttl = 0; break; }
    if (b.ttl > 0 && world.boss && Math.hypot(b.x - world.boss.x, b.y - world.boss.y) < world.boss.r) { hitTarget(world.boss, b.damage, 'boss'); b.ttl = 0; }
    if (scene !== 'playing') return;
  }
  for (const bolt of world.lasers) {
    advanceLaser(bolt, dt);
    if (bolt.ttl <= 0) continue;
    const targets = [...world.asteroids.map(target => [target, 'asteroid']), ...world.drones.map(target => [target, 'drone'])];
    if (world.boss) targets.push([world.boss, 'boss']);
    for (const [target, kind] of targets) {
      if (registerLaserHit(bolt, target)) hitTarget(target, bolt.damage, kind);
      if (scene !== 'playing') return;
    }
  }
  for (const m of world.minerals) {
    m.age += dt; m.spin += dt * .5;
    const distance = Math.hypot(m.x - player.x, m.y - player.y);
    if (distance < SHIPS[run.shipId].magnet) { const a = Math.atan2(player.y - m.y, player.x - m.x); m.vx += Math.cos(a) * 1450 * dt; m.vy += Math.sin(a) * 1450 * dt; }
    m.x += m.vx * dt; m.y += m.vy * dt; m.vy *= Math.max(0, 1 - dt * .5);
    if (distance < 35) {
      collect(run, m.type, m.value); m.dead = true;
      floaters.push({ x: m.x, y: m.y, text: `+${m.value} ${MINERALS[m.type].symbol}`, color: ORE_COLORS[m.type], life: .8 });
      burst(m.x, m.y, ORE_COLORS[m.type], 4, 55);
      if (clock - oreAudioTime > .075) { audio.effect('ore'); oreAudioTime = clock; }
    }
  }
  const boss = world.boss;
  if (boss) {
    boss.age += dt; boss.x += (W - 230 - boss.x) * dt * 1.6; boss.y = H / 2 + Math.sin(boss.age * .7) * Math.min(125, H * .14);
    boss.cooldown -= dt; boss.hit = Math.max(0, boss.hit - dt);
    if (boss.cooldown <= 0) {
      const aim = Math.atan2(player.y - boss.y, player.x - boss.x);
      for (let i = -3; i <= 3; i++) { const a = aim + i * .19; world.hostile.push({ x: boss.x - 95, y: boss.y, vx: Math.cos(a) * 245, vy: Math.sin(a) * 245, r: 7, ttl: 9 }); }
      boss.cooldown = 1.9;
    }
    if (Math.hypot(player.x - boss.x, player.y - boss.y) < 125) hitPlayer(30);
  }
  for (const b of world.hostile) {
    b.x += b.vx * dt; b.y += b.vy * dt; b.ttl -= dt;
    if (Math.hypot(b.x - player.x, b.y - player.y) < b.r + 15) { hitPlayer(14); b.ttl = 0; }
  }
  world.asteroids = world.asteroids.filter(a => !a.dead && a.x > -150 && a.y > -100 && a.y < H + 100);
  world.drones = world.drones.filter(d => !d.dead && d.x > -100);
  world.bullets = world.bullets.filter(b => b.ttl > 0 && b.x < W + 50 && b.y > -30 && b.y < H + 30);
  world.lasers = world.lasers.filter(bolt => bolt.ttl > 0 && bolt.x - bolt.length < W + 50 && bolt.y > -bolt.length && bolt.y < H + bolt.length);
  world.hostile = world.hostile.filter(b => b.ttl > 0 && b.x > -30 && b.x < W + 40 && b.y > -30 && b.y < H + 30);
  world.minerals = world.minerals.filter(m => !m.dead && m.age < 16 && m.x > -80);
  if (scene !== 'playing') return;
  if (run.leg === 0 && run.legTime >= LEG_DURATION) { enterHangar(); return; }
  if (run.leg === 1 && run.legTime >= BOSS_AT && !bossIntroduced) {
    bossIntroduced = true; world.asteroids = []; world.drones = []; world.hostile = [];
    world.boss = { id: nextTargetId++, x: W + 170, y: H / 2, r: 108, hp: 2400, maxHp: 2400, age: 0, cooldown: 4.5, hit: 0 };
    audio.mode = 'boss'; audio.effect('warning'); banner('BÜYÜK TEHDİT TESPİT EDİLDİ', 'MADENCİLİK MUHAFIZI', 'Saldırıların arasındaki boşlukları kullan. Geçidi aç.'); saveGame();
  }
  saveTimer += dt; if (saveTimer > 5) { saveTimer = 0; saveGame(); }
}

function renderResult(won) {
  $('result-eyebrow').textContent = won ? 'GEÇİT GÜVENCE ALTINDA / İLK SEFER TAMAMLANDI' : 'BAĞLANTI KESİLDİ / GEMİ KAYBEDİLDİ';
  $('result-title').textContent = won ? 'BİR YOL AÇTIN.' : 'UMUT HÂLÂ VAR.';
  $('result-description').textContent = won ? 'Keşif filosu sinyalini aldı. Karanlığın ötesine giden ilk koridor artık güvenli. Bu, insanlığın uzun yolculuğunun başlangıcı.' : 'Gövde kritik hasar aldı. Son güvenli kayıttan yeniden başlayabilirsin. İstasyonda yaptığın geliştirmeler korunur.';
  $('result-stats').innerHTML = `<div><small>SEFER PUANI</small><b>${String(run.score).padStart(6, '0')}</b></div><div><small>TOPLANAN MADEN</small><b>${run.mined}</b></div><div><small>UÇUŞ SÜRESİ</small><b>${Math.floor(run.time / 60)}:${String(Math.floor(run.time % 60)).padStart(2,'0')}</b></div>`;
  $('retry-button').innerHTML = won ? 'YENİ SEFER <span>→</span>' : 'SON GÜVENLİ KAYITTAN DÖN <span>→</span>';
}
function finishRun(won) {
  if (scene !== 'playing') return;
  if (won) { run.score += 3000; run.kills++; burst(world.boss?.x || W - 250, world.boss?.y || H / 2, '#eec18a', 100, 400); audio.effect('upgrade'); }
  else audio.effect('explode');
  showScene(won ? 'victory' : 'defeat'); renderResult(won); saveGame();
}
function updateHUD() {
  if (!run) return;
  resourceNodes.forEach(el => { el.textContent = run.cargo[el.dataset.resource]; });
  $('shield-fill').style.width = `${run.shield / run.maxShield * 100}%`;
  $('hull-fill').style.width = `${run.hull / run.maxHull * 100}%`;
  $('shield-value').textContent = Math.ceil(run.shield); $('hull-value').textContent = Math.ceil(run.hull);
  $('weapon-label').innerHTML = `${run.weapon.toUpperCase()} <span>${ROMAN[run.level]}</span>`;
  $('weapon-pips').innerHTML = Array.from({length:3}, (_,i) => `<i class="${i < run.level ? 'active' : ''}"></i>`).join('');
  $('kit-count').textContent = run.kits; $('nova-count').textContent = run.novas;
  $('repair-button').disabled = run.kits === 0 || run.hull >= run.maxHull; $('nova-button').disabled = run.novas === 0;
  $('score-label').textContent = String(run.score).padStart(6, '0');
  $('sector-label').textContent = run.leg ? '02 / MUHAFIZ GEÇİDİ' : '01 / ÖLÜ YÖRÜNGE';
  $('mission-label').textContent = run.leg ? (world.boss ? 'MUHAFIZI ETKİSİZ HÂLE GETİR' : 'GEÇİDİN DERİNLİKLERİNE İLERLE') : 'YANKI İSTASYONU’NA ULAŞ';
  $('boss-hud').hidden = !world.boss;
  if (world.boss) $('boss-fill').style.width = `${Math.max(0, world.boss.hp / world.boss.maxHp * 100)}%`;
  const progress = world.boss ? clamp(1 - world.boss.hp / world.boss.maxHp,0,1) : clamp(run.legTime / (run.leg ? BOSS_AT : LEG_DURATION), 0, 1);
  $('route-label').textContent = world.boss ? 'MUHAFIZ ETKİSİZLEŞTİRİLİYOR' : run.leg ? 'MUHAFIZ GEÇİDİNE İLERLENİYOR' : 'GÜVENLİ DURAĞA İLERLENİYOR';
  $('route-percent').textContent = `${Math.floor(progress * 100)}%`; $('route-fill').style.width = `${progress * 100}%`;
}

function render(dt) {
  ctx.setTransform(pixelScale, 0, 0, pixelScale, 0, 0);
  const active = scene !== 'menu';
  art.background(ctx, W, H, clock, active, run?.leg || 0);
  if (scene === 'menu') {
    const shipScale = Math.min(2.6, H / 335);
    glow(ctx, W * .735, H * .48, 280, SHIPS[selectedShip].color, .055);
    drawShip(ctx, W * .745, H * .475 + Math.sin(clock * .65) * (reducedMotion ? 0 : 7), shipScale, selectedShip, clock, -.13);
  } else {
    ctx.save();
    if (screenShake > 0 && !reducedMotion) ctx.translate(Math.sin(clock * 155) * screenShake, Math.cos(clock * 183) * screenShake * .6);
    for (const a of world.asteroids) drawAsteroid(ctx, a, clock);
    for (const mineral of world.minerals) drawMineral(ctx, mineral);
    for (const d of world.drones) drawDrone(ctx,d,clock);
    if (world.boss) drawBoss(ctx,world.boss,clock);
    ctx.save(); ctx.shadowBlur = 15; ctx.shadowColor = '#75fbd3';
    for (const b of world.bullets) { ctx.strokeStyle = '#9ffff0'; ctx.lineWidth = 3 + run.level * .6; ctx.beginPath(); ctx.moveTo(b.x - 18,b.y - b.vy / 80); ctx.lineTo(b.x + 7,b.y); ctx.stroke(); }
    ctx.restore();
    for (const shot of world.hostile) drawHostileShot(ctx, shot);
    for (const bolt of world.lasers) {
      const length = Math.min(bolt.length, bolt.traveled);
      ctx.save(); ctx.translate(bolt.x, bolt.y); ctx.rotate(Math.atan2(bolt.vy, bolt.vx));
      ctx.lineCap = 'round'; ctx.shadowColor = '#81ddff'; ctx.shadowBlur = 16;
      const light = ctx.createLinearGradient(-length, 0, 0, 0);
      light.addColorStop(0, '#58b8ff20'); light.addColorStop(.18, '#7ed9ff'); light.addColorStop(1, '#e4faff');
      ctx.strokeStyle = light; ctx.globalAlpha = .2; ctx.lineWidth = bolt.width * 4;
      ctx.beginPath(); ctx.moveTo(-length, 0); ctx.lineTo(0, 0); ctx.stroke();
      ctx.globalAlpha = .95; ctx.lineWidth = bolt.width; ctx.stroke();
      ctx.strokeStyle = '#f1feff'; ctx.lineWidth = 1.5; ctx.shadowBlur = 5; ctx.stroke();
      glow(ctx, 0, 0, 10, '#c0f6ff', .7); ctx.restore();
    }
    if (scene !== 'defeat') { ctx.globalAlpha = player.invulnerable > 0 && Math.sin(clock * 32) > 0 ? .55 : 1; drawShip(ctx,player.x,player.y,.43,run.shipId,clock,player.bank,shieldDelay > 4.5 && run.shield > 0);ctx.globalAlpha=1; }
    for (const p of particles) {
      ctx.globalAlpha = Math.min(1,p.life/p.maxLife);ctx.fillStyle=p.color;ctx.fillRect(p.x,p.y,p.size,p.size);
    }
    ctx.globalAlpha=1;
    for (const f of floaters) {ctx.globalAlpha=Math.min(1,f.life*2);ctx.font='16px monospace';ctx.fillStyle=f.color;ctx.fillText(f.text,f.x,f.y);}
    ctx.globalAlpha=1;
    if (shockwave) { ctx.strokeStyle='#a1ffdc';ctx.lineWidth=5*(1-shockwave.age/1.5);ctx.globalAlpha=Math.max(0,1-shockwave.age/1.5);ctx.beginPath();ctx.arc(shockwave.x,shockwave.y,shockwave.age*1450,0,Math.PI*2);ctx.stroke();ctx.globalAlpha=1; }
    ctx.restore();
    if (flash > 0) { ctx.fillStyle=`rgba(125,240,210,${Math.min(.22,flash)})`;ctx.fillRect(0,0,W,H); }
  }
  if (scene !== 'paused' && scene !== 'hangar') {
    for (const p of particles) {p.x+=p.vx*dt;p.y+=p.vy*dt;p.life-=dt;}
    particles=particles.filter(p=>p.life>0);
    for (const f of floaters) {f.y-=35*dt;f.life-=dt;}floaters=floaters.filter(f=>f.life>0);
    if(shockwave) {shockwave.age+=dt;if(shockwave.age>1.5)shockwave=null;}
    screenShake=Math.max(0,screenShake-dt*35);flash=Math.max(0,flash-dt);
  }
}
function frame(ms) {
  const dt = Math.min(.033, (ms - lastFrame) / 1000 || .016); lastFrame = ms;
  if (!document.hidden) { clock += dt; if(scene==='playing')update(dt);render(dt);uiTimer+=dt;if(uiTimer>.1){uiTimer=0;if(scene==='playing')updateHUD();} }
  requestAnimationFrame(frame);
}

$('launch-button').addEventListener('click', startRun);
$('continue-button').addEventListener('click', () => {audio.init();if(!restoreSnapshot(readStorage(SAVE_KEY)))toast('Kayıt okunamadı. Yeni bir sefer başlatabilirsin.');});
$('pause-button').addEventListener('click', pauseGame);
$('resume-button').addEventListener('click', resumeGame);
$('menu-button').addEventListener('click', () => {saveGame();showScene('menu');renderShipCards();});
$('depart-button').addEventListener('click', depart);
$('nova-button').addEventListener('click', useNova);
$('repair-button').addEventListener('click', repairInFlight);
$('upgrade-weapon').addEventListener('click', () => purchase(upgradeWeapon,'ANA SİLAH GELİŞTİRİLDİ'));
$('upgrade-shield').addEventListener('click', () => purchase(upgradeShield,'KALKAN KAPASİTESİ ARTIRILDI'));
$('repair-hull').addEventListener('click', () => purchase(repairHull,'GÖVDE TAMAMEN ONARILDI'));
$('buy-kit').addEventListener('click', () => purchase(buyKit,'TAMİR KİTİ HAZIR'));
$('switch-weapon').addEventListener('click', () => {if(scene!=='hangar')return;switchWeapon(run);audio.effect('upgrade');toast(`${run.weapon.toUpperCase()} TAKILDI · SEVİYE I · YATIRIMIN %50’Sİ GERİ ALINDI`);updateHangar();saveGame(true);});
$('retry-button').addEventListener('click', () => {audio.init();if(scene==='victory')startRun();else if(!restoreSnapshot(readStorage(CHECKPOINT_KEY)))startRun();else {if(scene==='paused')resumeGame();saveGame();}});
$('result-menu-button').addEventListener('click', () => {showScene('menu');renderShipCards();});
$('sound-button').addEventListener('click', () => {const on=audio.toggle();$('sound-button').setAttribute('aria-pressed',String(on));$('sound-button').setAttribute('aria-label',on?'Sesi kapat':'Sesi aç');});
function closeGuide() {$('guide').hidden=true;$('guide-button').focus();}
$('guide-button').addEventListener('click',()=>{audio.init();$('guide').hidden=false;$('close-guide').focus();});
$('close-guide').addEventListener('click',closeGuide);$('guide-ready').addEventListener('click',closeGuide);
window.addEventListener('keydown',e=>{
  if(['ArrowUp','ArrowDown','ArrowLeft','ArrowRight','Space'].includes(e.code))e.preventDefault();
  if(e.code==='Escape'&&!$('guide').hidden){closeGuide();return;}
  if(e.code==='Escape'||e.code==='KeyP'){if(!e.repeat){if(scene==='playing')pauseGame();else if(scene==='paused')resumeGame();}return;}
  if(scene!=='playing')return;keys.add(e.code);
  if(!e.repeat&&(e.code==='KeyN'||e.code==='Space'))useNova();
  if(!e.repeat&&e.code==='KeyR')repairInFlight();
});
window.addEventListener('keyup',e=>keys.delete(e.code));window.addEventListener('blur',()=>keys.clear());
canvas.addEventListener('pointerdown',e=>{
  if(scene!=='playing'||e.clientX>window.innerWidth*.75)return;
  pointer={id:e.pointerId,startX:e.clientX,startY:e.clientY,x:e.clientX,y:e.clientY,originX:player.x,originY:player.y};
  canvas.setPointerCapture(e.pointerId);audio.init();
});
canvas.addEventListener('pointermove',e=>{if(pointer?.id===e.pointerId){pointer.x=e.clientX;pointer.y=e.clientY;}});
const release=e=>{if(pointer?.id===e.pointerId)pointer=null;};canvas.addEventListener('pointerup',release);canvas.addEventListener('pointercancel',release);canvas.addEventListener('lostpointercapture',()=>pointer=null);
document.addEventListener('visibilitychange',()=>{if(document.hidden){keys.clear();pointer=null;if(scene==='playing')pauseGame();else if(run&&scene!=='menu')saveGame();}});
window.addEventListener('pagehide',()=>{if(run&&scene!=='menu')saveGame();});
renderShipCards();updateContinue();requestAnimationFrame(frame);
