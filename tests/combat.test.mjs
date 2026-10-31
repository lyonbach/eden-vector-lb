import test from 'node:test';
import assert from 'node:assert/strict';
import { LASER_INTERVAL, createLaserVolley, advanceLaser, registerLaserHit, segmentHitsCircle } from '../src/combat.js';

test('laser bolts have finite lengths and visible gaps between consecutive volleys', () => {
  for (const level of [1, 2, 3]) {
    const [bolt] = createLaserVolley(100, 200, level);
    assert.ok(Math.hypot(bolt.vx, bolt.vy) * LASER_INTERVAL > bolt.length * 1.5);
    assert.equal(bolt.traveled, 0);
    assert.equal(bolt.hitIds.length, 0);
  }
  assert.equal(createLaserVolley(0, 0, 3).length, 3);
});
test('a long laser bolt damages an overlapped target only once, then pierces a second target', () => {
  const [bolt] = createLaserVolley(0, 100, 1);
  const first = { id: 1, x: 140, y: 100, r: 18, hp: 100 };
  const second = { id: 2, x: 360, y: 100, r: 18, hp: 100 };
  advanceLaser(bolt, .1);
  assert.equal(registerLaserHit(bolt, first), true);
  assert.equal(registerLaserHit(bolt, first), false);
  assert.equal(registerLaserHit(bolt, second), false);
  advanceLaser(bolt, .1);
  assert.equal(registerLaserHit(bolt, first), false);
  assert.equal(registerLaserHit(bolt, second), true);
});
test('swept laser collision does not skip a small target at a low frame rate', () => {
  const [bolt] = createLaserVolley(0, 100, 1);
  const target = { id: 3, x: 25, y: 100, r: 3, hp: 10 };
  advanceLaser(bolt, .033);
  assert.ok(bolt.x > target.x + target.r);
  assert.equal(registerLaserHit(bolt, target), true);
  assert.equal(registerLaserHit(bolt, { ...target, id: 4, y: 120 }), false);
});
test('a serialized in-flight bolt remembers already damaged targets', () => {
  const [bolt] = createLaserVolley(0, 100, 2);
  const target = { id: 6, x: 120, y: 100, r: 25, hp: 100 };
  advanceLaser(bolt, .1); assert.equal(registerLaserHit(bolt, target), true);
  const restored = JSON.parse(JSON.stringify(bolt));
  advanceLaser(restored, .033);
  assert.equal(registerLaserHit(restored, target), false);
});
test('angled bolts use their actual flight path and ignore destroyed targets', () => {
  const [bolt] = createLaserVolley(0, 200, 3);
  advanceLaser(bolt, .2);
  const target = { id: 7, x: bolt.x - 40, y: bolt.y + Math.tan(.13) * 40, r: 5, hp: 30 };
  assert.equal(registerLaserHit(bolt, { ...target, dead: true }), false);
  assert.equal(registerLaserHit(bolt, { ...target, hp: 0 }), false);
  assert.equal(registerLaserHit(bolt, target), true);
  assert.equal(segmentHitsCircle(0, 0, 0, 0, 1, 0, 2), true);
});
