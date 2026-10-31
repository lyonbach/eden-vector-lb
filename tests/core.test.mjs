import test from 'node:test';
import assert from 'node:assert/strict';
import { SHIPS, createRun, weaponCost, upgradeWeapon, switchWeapon, repairHull, repairCost, upgradeShield, buyKit, useKit, damage, collect, restoreRun, Random } from '../src/core.js';
import { RESOURCE_KEYS, PLANNED_MINERALS } from '../src/resources.js';

test('every ship starts with valid health and its intended specialization', () => {
  for (const id of Object.keys(SHIPS)) { const r = createRun(id); assert.equal(r.hull, SHIPS[id].hull); assert.equal(r.shield, SHIPS[id].shield); assert.deepEqual(restoreRun(r), r); }
  assert.ok(SHIPS.kestrel.speed > SHIPS.ravager.speed && SHIPS.ravager.speed > SHIPS.aegis.speed);
  assert.ok(SHIPS.aegis.shield > SHIPS.kestrel.shield);
  assert.equal(createRun('ravager').level, 2);
  assert.equal(createRun('__proto__').shipId, 'kestrel');
});
test('unaffordable purchases are atomic and cannot make balances negative', () => {
  const r = createRun(); r.cargo = { ferrite: 10, crystal: 0, iridium: 0 }; const before = structuredClone(r);
  assert.equal(upgradeWeapon(r), false); assert.deepEqual(r, before);
  assert.equal(upgradeShield(r), false); assert.deepEqual(r, before);
  assert.equal(buyKit(r), false); assert.deepEqual(r, before);
});
test('an upgrade charges exactly once, tracks investment, and respects the cap', () => {
  const r = createRun(); r.cargo = { ferrite: 100, crystal: 100, iridium: 100 };
  const cost = weaponCost(r); assert.equal(upgradeWeapon(r), true); assert.equal(r.level, 2);
  for (const k of Object.keys(cost)) { assert.equal(r.cargo[k], 100 - cost[k]); assert.equal(r.spent[k], cost[k]); }
  assert.equal(upgradeWeapon(r), true); const before = structuredClone(r);
  assert.equal(upgradeWeapon(r), false); assert.equal(weaponCost(r), null); assert.deepEqual(r, before);
});
test('switching resets levels and refunds only half of paid investment once', () => {
  const r = createRun(); upgradeWeapon(r); const paid = structuredClone(r.spent), before = structuredClone(r.cargo);
  const refund = switchWeapon(r); assert.equal(r.weapon, 'laser'); assert.equal(r.level, 1);
  for (const key of Object.keys(paid)) { assert.equal(refund[key], Math.floor(paid[key] / 2)); assert.equal(r.cargo[key], before[key] + refund[key]); }
  const balance = structuredClone(r.cargo); switchWeapon(r); switchWeapon(r); assert.deepEqual(r.cargo, balance);
});
test('the assault ship cannot recycle its free starting level into resources', () => {
  const r = createRun('ravager'), before = structuredClone(r.cargo); switchWeapon(r); assert.deepEqual(r.cargo, before);
});
test('shield absorbs damage before hull, health never goes below zero', () => {
  const r = createRun(); assert.deepEqual(damage(r, 70), { absorbed: 60, hullDamage: 10, destroyed: false });
  assert.equal(r.shield, 0); assert.equal(r.hull, 80); assert.equal(damage(r, 1000).destroyed, true); assert.equal(r.hull, 0);
});
test('repair kits neither overflow health nor consume a kit on a healthy ship', () => {
  const r = createRun(); assert.equal(useKit(r), false); assert.equal(r.kits, 2);
  r.hull = 80; assert.equal(useKit(r), true); assert.equal(r.hull, r.maxHull); assert.equal(r.kits, 1);
  r.kits = 0; r.hull = 10; assert.equal(useKit(r), false); assert.equal(r.hull, 10);
});
test('hangar hull repair pays for missing health and shield upgrades are capped', () => {
  const r = createRun(); r.hull = 43; assert.equal(repairCost(r).ferrite, 12); assert.equal(repairHull(r), true); assert.equal(r.hull, 90); assert.equal(r.cargo.ferrite, 0);
  r.cargo = { ferrite: 100, crystal: 100, iridium: 20 }; assert.equal(upgradeShield(r), true); assert.equal(upgradeShield(r), true);
  assert.equal(r.maxShield, 110); assert.equal(r.shield, 110); assert.equal(upgradeShield(r), false);
});
test('collected minerals survive a serialized save without duplication', () => {
  const r = createRun(); collect(r, 'ferrite', 4); collect(r, 'iridium', 2);
  const restored = restoreRun(JSON.parse(JSON.stringify(r))); assert.deepEqual(restored, r); assert.equal(restored.mined, 6);
  assert.equal(collect(r, '__proto__', 50), false); assert.equal(collect(r, 'ferrite', -20), false); assert.equal(collect(r, 'ferrite', NaN), false);
});
test('unsupported and corrupted saves are rejected or safely constrained', () => {
  assert.equal(restoreRun(null), null); assert.equal(restoreRun({version: 99}), null);
  const r = createRun(); r.shipId = '__proto__'; assert.equal(restoreRun(r), null);
  const damaged = createRun(); damaged.hull = -100; damaged.level = 400; damaged.shieldLevel = 100; damaged.cargo.ferrite = NaN;
  const restored = restoreRun(damaged); assert.equal(restored.hull, 0); assert.equal(restored.level, 3); assert.equal(restored.shieldLevel, 2); assert.equal(restored.cargo.ferrite, 0);
});
test('identical seeds and a restored generator produce identical future encounters', () => {
  const a = new Random(17813), b = new Random(17813);
  for(let i=0;i<200;i++) assert.equal(a.next(), b.next());
  const resumed = new Random(a.seed); for(let i=0;i<200;i++) assert.equal(a.next(), resumed.next());
});
test('older inventories gain missing registered resources at zero without losing balances', () => {
  const old = createRun(); old.cargo.ferrite = 57; delete old.cargo.iridium; delete old.spent.iridium;
  old.cargo.unknownResource = 100;
  const restored = restoreRun(old);
  assert.equal(restored.cargo.ferrite, 57); assert.equal(restored.cargo.iridium, 0);
  assert.deepEqual(Object.keys(restored.cargo), RESOURCE_KEYS);
  for (const key of Object.keys(PLANNED_MINERALS)) assert.equal(Object.hasOwn(restored.cargo, key), false);
});
