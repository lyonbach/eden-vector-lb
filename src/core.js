import { RESOURCE_KEYS, emptyInventory } from './resources.js';

export const SAVE_VERSION = 1;
export const LEG_DURATION = 62;
export const BOSS_AT = 48;
export const SHIPS = Object.freeze({
  kestrel: { name: 'KESTREL', code: 'GM–01', role: 'İZCİ', hull: 90, shield: 60, speed: 540, magnet: 190, level: 1, color: '#79edcb', stats: [5, 2, 3] },
  aegis: { name: 'AEGIS', code: 'GM–02', role: 'MUHAFIZ', hull: 145, shield: 125, speed: 390, magnet: 150, level: 1, color: '#a6c4f1', stats: [2, 5, 3] },
  ravager: { name: 'RAVAGER', code: 'GM–03', role: 'TAARRUZ', hull: 85, shield: 50, speed: 460, magnet: 155, level: 2, color: '#ecb284', stats: [3, 2, 5] },
});
export const WEAPONS = ['pulse', 'laser'];
export const ROMAN = ['', 'I', 'II', 'III'];
export const clamp = (v, lo, hi) => Math.min(hi, Math.max(lo, v));

export function createRun(shipId = 'kestrel') {
  const id = Object.hasOwn(SHIPS, shipId) ? shipId : 'kestrel';
  const ship = SHIPS[id];
  return { version: SAVE_VERSION, shipId: id, hull: ship.hull, shield: ship.shield, maxHull: ship.hull,
    maxShield: ship.shield, shieldLevel: 0, weapon: 'pulse', level: ship.level,
    cargo: { ...emptyInventory(), ferrite: 12, crystal: 5, iridium: 2 }, spent: emptyInventory(),
    kits: 2, novas: 1, leg: 0, time: 0, legTime: 0, score: 0, mined: 0, kills: 0 };
}

export function canAfford(run, cost) {
  return Object.entries(cost).every(([key, n]) => Number.isFinite(n) && n >= 0 && run.cargo[key] >= n);
}
function spend(run, cost) {
  if (!canAfford(run, cost)) return false;
  for (const [key, n] of Object.entries(cost)) run.cargo[key] -= n;
  return true;
}
export function weaponCost(run) {
  if (run.level >= 3) return null;
  return run.weapon === 'pulse'
    ? { ferrite: run.level * 11, crystal: run.level * 5, iridium: 0 }
    : { ferrite: run.level * 5, crystal: run.level * 7, iridium: run.level * 2 };
}
export function upgradeWeapon(run) {
  const cost = weaponCost(run);
  if (!cost || !spend(run, cost)) return false;
  for (const key of Object.keys(run.spent)) run.spent[key] += cost[key] || 0;
  run.level++;
  return true;
}
export function switchWeapon(run) {
  const refund = {};
  for (const key of Object.keys(run.spent)) {
    refund[key] = Math.floor(run.spent[key] * .5);
    run.cargo[key] += refund[key];
    run.spent[key] = 0;
  }
  run.weapon = run.weapon === 'pulse' ? 'laser' : 'pulse';
  run.level = 1;
  return refund;
}
export function repairCost(run) { return { ferrite: Math.ceil(Math.max(0, run.maxHull - run.hull) / 4) }; }
export function repairHull(run) {
  if (run.hull >= run.maxHull || !spend(run, repairCost(run))) return false;
  run.hull = run.maxHull;
  return true;
}
export function shieldCost(run) {
  return run.shieldLevel < 2 ? { ferrite: 8 + run.shieldLevel * 6, crystal: 9 + run.shieldLevel * 5 } : null;
}
export function upgradeShield(run) {
  const cost = shieldCost(run);
  if (!cost || !spend(run, cost)) return false;
  run.shieldLevel++;
  run.maxShield += 25;
  run.shield = run.maxShield;
  return true;
}
export function buyKit(run) {
  if (run.kits >= 4 || !spend(run, { ferrite: 12 })) return false;
  run.kits++;
  return true;
}
export function useKit(run) {
  if (run.kits < 1 || run.hull >= run.maxHull) return false;
  run.kits--;
  run.hull = Math.min(run.maxHull, run.hull + 45);
  return true;
}
export function damage(run, amount) {
  const hit = Math.max(0, amount);
  const absorbed = Math.min(run.shield, hit);
  run.shield -= absorbed;
  run.hull = Math.max(0, run.hull - (hit - absorbed));
  return { absorbed, hullDamage: hit - absorbed, destroyed: run.hull === 0 };
}
export function collect(run, type, amount) {
  if (!Object.hasOwn(run.cargo, type) || !Number.isFinite(amount) || amount <= 0) return false;
  const value = Math.floor(amount);
  run.cargo[type] += value;
  run.mined += value;
  run.score += value * 15;
  return true;
}
export function restoreRun(raw) {
  if (!raw || raw.version !== SAVE_VERSION || !Object.hasOwn(SHIPS, raw.shipId) || !WEAPONS.includes(raw.weapon)) return null;
  const run = createRun(raw.shipId);
  const number = (value, fallback, lo, hi) => Number.isFinite(value) ? clamp(value, lo, hi) : fallback;
  run.shieldLevel = Math.floor(number(raw.shieldLevel, 0, 0, 2));
  run.maxShield = SHIPS[run.shipId].shield + run.shieldLevel * 25;
  run.shield = number(raw.shield, run.maxShield, 0, run.maxShield);
  run.hull = number(raw.hull, run.maxHull, 0, run.maxHull);
  run.weapon = raw.weapon;
  for (const k of RESOURCE_KEYS) {
    run.cargo[k] = Math.floor(number(raw.cargo?.[k], 0, 0, 100000));
    run.spent[k] = Math.floor(number(raw.spent?.[k], 0, 0, 100000));
  }
  for (const [key, max] of [['level', 3], ['kits', 4], ['novas', 2], ['leg', 1], ['score', 1e8], ['mined', 1e6], ['kills', 1e6]]) {
    run[key] = Math.floor(number(raw[key], run[key], key === 'level' ? 1 : 0, max));
  }
  run.time = number(raw.time, 0, 0, 86400);
  run.legTime = number(raw.legTime, 0, 0, 86400);
  return run;
}

export class Random {
  constructor(seed = 142813) { this.seed = seed >>> 0; }
  next() { this.seed = (Math.imul(1664525, this.seed) + 1013904223) >>> 0; return this.seed / 4294967296; }
  range(a, b) { return a + (b - a) * this.next(); }
}
