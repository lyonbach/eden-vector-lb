import { clamp } from './core.js';

export const LASER_INTERVAL = .4;

export function createLaserVolley(x, y, level) {
  const tier = clamp(Math.floor(level), 1, 3);
  const angles = tier === 3 ? [-.13, 0, .13] : [0];
  return angles.map(angle => ({
    x, y, previousX: x, previousY: y, vx: Math.cos(angle) * 2100, vy: Math.sin(angle) * 2100,
    length: 260 + tier * 40, width: 2 + tier, damage: (62 + tier * 23) * LASER_INTERVAL,
    traveled: 0, previousTravel: 0, ttl: 1.1, hitIds: [],
  }));
}

export function advanceLaser(bolt, dt) {
  bolt.previousX = bolt.x; bolt.previousY = bolt.y; bolt.previousTravel = bolt.traveled;
  bolt.x += bolt.vx * dt; bolt.y += bolt.vy * dt;
  bolt.traveled += Math.hypot(bolt.vx, bolt.vy) * dt;
  bolt.ttl -= dt;
}

export function segmentHitsCircle(ax, ay, bx, by, cx, cy, radius) {
  const dx = bx - ax, dy = by - ay, lengthSquared = dx * dx + dy * dy;
  const t = lengthSquared ? clamp(((cx - ax) * dx + (cy - ay) * dy) / lengthSquared, 0, 1) : 0;
  return (ax + t * dx - cx) ** 2 + (ay + t * dy - cy) ** 2 <= radius ** 2;
}

export function registerLaserHit(bolt, target) {
  if (target.dead || target.hp <= 0 || bolt.hitIds.includes(target.id)) return false;
  const speed = Math.hypot(bolt.vx, bolt.vy), tail = Math.min(bolt.length, bolt.previousTravel);
  const ax = bolt.previousX - bolt.vx / speed * tail;
  const ay = bolt.previousY - bolt.vy / speed * tail;
  // Sweep from the previous tail to the new head, so fast bolts cannot skip small targets.
  if (!segmentHitsCircle(ax, ay, bolt.x, bolt.y, target.x, target.y, target.r + bolt.width / 2)) return false;
  bolt.hitIds.push(target.id);
  return true;
}
