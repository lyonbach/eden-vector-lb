import { SHIPS, Random } from './core.js';
import { MINERALS } from './resources.js';

export const ORE_COLORS = Object.freeze(Object.fromEntries(Object.entries(MINERALS).map(([key, mineral]) => [key, mineral.color])));
export function polygon(ctx, points, fill, stroke = null, width = 1) {
  ctx.beginPath(); points.forEach(([x, y], i) => i ? ctx.lineTo(x, y) : ctx.moveTo(x, y)); ctx.closePath();
  if (fill) { ctx.fillStyle = fill; ctx.fill(); }
  if (stroke) { ctx.strokeStyle = stroke; ctx.lineWidth = width; ctx.stroke(); }
}
export function glow(ctx, x, y, radius, color, opacity = 1) {
  ctx.save(); ctx.globalAlpha *= opacity;
  const g = ctx.createRadialGradient(x, y, 0, x, y, radius);
  g.addColorStop(0, color); g.addColorStop(1, 'transparent');
  ctx.fillStyle = g; ctx.fillRect(x - radius, y - radius, radius * 2, radius * 2); ctx.restore();
}

export function drawMineral(ctx, mineral) {
  const definition = MINERALS[mineral.type], color = definition.color;
  const size = 12 + Math.min(3, mineral.value) * 2;
  const bob = Math.sin(mineral.age * 2.4 + mineral.spin) * 2;
  ctx.save(); ctx.translate(mineral.x, mineral.y + bob);
  glow(ctx, 0, 0, size * 2.5, color, .2);
  // A quiet, open collection ring belongs only to pickups, never to enemy shots.
  ctx.strokeStyle = color; ctx.lineWidth = 1; ctx.globalAlpha = .52;
  const angle = mineral.age * .45;
  for (let i = 0; i < 3; i++) {
    const a = angle + i * Math.PI * 2 / 3;
    ctx.beginPath(); ctx.arc(0, 0, size + 7, a, a + .9); ctx.stroke();
  }
  ctx.globalAlpha = 1;
  ctx.save(); ctx.rotate(Math.sin(mineral.spin) * .12);
  const metal = ctx.createLinearGradient(-size, -size, size, size);
  metal.addColorStop(0, '#f5fff1'); metal.addColorStop(.25, color); metal.addColorStop(1, '#182b42');
  if (definition.shape === 'cluster') {
    polygon(ctx, [[-size, -size * .32], [-size * .5, -size * .85], [size * .55, -size * .65], [size, 0], [size * .35, size * .72], [-size * .55, size * .6]], metal, '#fff3cf', 1.2);
    polygon(ctx, [[-size * .5, -size * .85], [-size * .12, -.8], [size * .55, -size * .65]], '#fff1c8a0');
    polygon(ctx, [[-size * .12, -.8], [size, 0], [size * .35, size * .72]], '#8b5a2e88');
    ctx.strokeStyle = '#694b3699'; ctx.lineWidth = 1.4; ctx.beginPath(); ctx.moveTo(-size * .12, 0); ctx.lineTo(-size * .55, size * .6); ctx.stroke();
  } else if (definition.shape === 'shards') {
    polygon(ctx, [[-size * .9, -size * .18], [-size * .45, -size * .8], [0, size * .63], [-size * .55, size * .8]], '#53ac9b', '#b7ffde', 1);
    polygon(ctx, [[size * .2, -size * 1.05], [size * .7, -size * .4], [size * .35, size * .9], [-size * .3, size * .4]], metal, '#d4fff1', 1.2);
    polygon(ctx, [[size * .2, -size * 1.05], [size * .12, size * .38], [-size * .3, size * .4]], '#c0ffe8a0');
    polygon(ctx, [[size * .6, -size * .25], [size * 1.05, .5], [size * .7, size * .7], [size * .35, size * .9]], '#398a83', '#a8f4db', .8);
  } else {
    polygon(ctx, [[0, -size], [size * .85, -size * .5], [size * .85, size * .5], [0, size], [-size * .85, size * .5], [-size * .85, -size * .5]], metal, '#ece3ff', 1.2);
    polygon(ctx, [[0, -size * .57], [size * .48, 0], [0, size * .57], [-size * .48, 0]], '#302b62', '#e2ceff', 1.2);
    polygon(ctx, [[0, -size * .57], [size * .48, 0], [0, 0]], '#e0d4ffa0');
  }
  ctx.restore();
  // Fixed orientation and a short material label make resources readable in motion.
  ctx.fillStyle = '#06131be8'; ctx.fillRect(-14, size + 9, 28, 15);
  ctx.fillStyle = color; ctx.font = 'bold 10px monospace'; ctx.textAlign = 'center'; ctx.fillText(definition.symbol, 0, size + 20);
  ctx.restore();
}

export function drawHostileShot(ctx, shot) {
  const angle = Math.atan2(shot.vy, shot.vx);
  ctx.save(); ctx.translate(shot.x, shot.y); ctx.rotate(angle);
  glow(ctx, 0, 0, shot.r * 2.8, '#ff5068', .32);
  const trail = ctx.createLinearGradient(-32, 0, 5, 0);
  trail.addColorStop(0, 'transparent'); trail.addColorStop(1, '#ff5976');
  ctx.fillStyle = trail; ctx.fillRect(-32, -2, 29, 4);
  polygon(ctx, [[shot.r + 3, 0], [-shot.r * .65, -shot.r * .7], [-shot.r, 0], [-shot.r * .65, shot.r * .7]], '#ff657c', '#250d20', 1.5);
  ctx.fillStyle = '#fff2e5'; ctx.beginPath(); ctx.arc(1, 0, 2, 0, Math.PI * 2); ctx.fill();
  ctx.restore();
}
export function drawShip(ctx, x, y, scale, shipId, time = 0, banking = 0, shield = false) {
  const color = SHIPS[shipId].color;
  ctx.save(); ctx.translate(x, y); ctx.rotate(banking); ctx.scale(scale, scale);
  // Engine light is below the hull so the silhouette stays sharp.
  for (const side of [-1, 1]) {
    const y0 = side * (shipId === 'aegis' ? 36 : 27);
    glow(ctx, -100, y0, 52, color, .35);
    const flame = 35 + Math.sin(time * 33 + side) * 9;
    const exhaust = ctx.createLinearGradient(-85, 0, -150, 0);
    exhaust.addColorStop(0, '#e1fff6'); exhaust.addColorStop(.2, color); exhaust.addColorStop(1, 'transparent');
    polygon(ctx, [[-83, y0 - 7], [-108 - flame, y0], [-83, y0 + 7]], exhaust);
    polygon(ctx, [[-87, y0 - 3], [-113, y0], [-87, y0 + 3]], '#dcfff7');
  }
  const metal = ctx.createLinearGradient(0, -70, 20, 65);
  metal.addColorStop(0, '#b7ced1'); metal.addColorStop(.27, '#728b98'); metal.addColorStop(.5, '#354f5b'); metal.addColorStop(.72, '#90a8ad'); metal.addColorStop(1, '#263b48');
  const dark = ctx.createLinearGradient(0, -30, 0, 40); dark.addColorStop(0, '#4e6979'); dark.addColorStop(1, '#152b39');
  for (const side of [-1, 1]) {
    ctx.save(); ctx.scale(1, side);
    const wing = shipId === 'aegis'
      ? [[-95, 23], [-72, 72], [-23, 78], [45, 39], [68, 23]]
      : shipId === 'ravager'
      ? [[-83, 19], [-74, 65], [46, 46], [97, 24], [-8, 30]]
      : [[-85, 18], [-73, 68], [-32, 57], [20, 25], [58, 18]];
    polygon(ctx, wing, dark, '#9ab6bd65', .8);
    polygon(ctx, [[-77, 25], [-61, 56], [-34, 48], [6, 27]], metal, '#bdd4d044', .6);
    polygon(ctx, [[-58, 49], [-49, 55], [-29, 45], [-37, 43]], color);
    polygon(ctx, [[-91, 15], [-92, 40], [-38, 40], [-26, 29], [-44, 15]], metal, '#c2d3ce55', .8);
    polygon(ctx, [[-88, 22], [-88, 33], [-72, 33], [-72, 22]], '#152f3a');
    ctx.strokeStyle = '#1d3541'; ctx.lineWidth = 2;
    for (let i = 0; i < 5; i++) { ctx.beginPath(); ctx.moveTo(-65 + i * 6, 20); ctx.lineTo(-67 + i * 6, 33); ctx.stroke(); }
    polygon(ctx, [[-20, 28], [48, 19], [60, 22], [-10, 34]], '#9ab4bd');
    polygon(ctx, [[-6, 28], [53, 21], [54, 24], [-4, 31]], '#203f4d');
    polygon(ctx, [[49, 20], [72, 19], [72, 23], [49, 24]], '#ccd9d0');
    if (shipId === 'aegis') {
      polygon(ctx, [[-52, 55], [-27, 65], [14, 43], [-2, 37]], '#48636c', '#a5c2c555', .7);
      glow(ctx, -24, 49, 12, color, .7);
    }
    ctx.restore();
  }
  polygon(ctx, [[-81, -20], [-20, -28], [39, -17], [115, -2], [127, 3], [39, 21], [-28, 28], [-81, 18]], metal, '#c2d7d48c', 1);
  polygon(ctx, [[-72, -14], [-22, -23], [36, -13], [113, 1], [30, 9], [-54, 14]], '#3c5968');
  polygon(ctx, [[-47, -15], [-8, -23], [39, -10], [68, 0], [26, 3], [-33, -2]], '#162d3b', '#b2d4ce99', .7);
  const glass = ctx.createLinearGradient(-25, -19, 25, 6); glass.addColorStop(0, '#95f7e2'); glass.addColorStop(.4, '#347e83'); glass.addColorStop(1, '#102f42');
  polygon(ctx, [[-31, -15], [-7, -19], [29, -10], [47, -3], [12, -1], [-24, -5]], glass, '#bafce070', .7);
  ctx.strokeStyle = '#d2e2d399'; ctx.lineWidth = .65;
  ctx.beginPath(); ctx.moveTo(2, -13); ctx.lineTo(-2, -2); ctx.moveTo(-73, 2); ctx.lineTo(-39, 0); ctx.moveTo(57, 9); ctx.lineTo(94, 3); ctx.stroke();
  polygon(ctx, [[-73, -5], [-52, -7], [-52, 0], [-73, 3]], '#233c48');
  polygon(ctx, [[-36, 14], [-15, 11], [-8, 15], [-30, 19]], color);
  if (shipId === 'ravager') {
    polygon(ctx, [[36, -13], [122, -10], [139, -5], [60, -7]], '#718b97', '#d0dbcc55');
    polygon(ctx, [[36, 14], [121, 12], [137, 7], [62, 8]], '#a8bab8');
  }
  if (shield) {
    ctx.strokeStyle = color; ctx.globalAlpha = .45; ctx.lineWidth = 2 / scale;
    ctx.beginPath(); ctx.ellipse(0, 0, 145, 90, 0, -.8, .8); ctx.stroke();
    ctx.globalAlpha = .08; ctx.fillStyle = color; ctx.beginPath(); ctx.ellipse(0, 0, 145, 90, 0, 0, Math.PI * 2); ctx.fill();
  }
  ctx.restore();
}

export function shipSVG(id) {
  const c = SHIPS[id].color;
  const wing = id === 'aegis' ? '18,30 23,4 43,6 68,26 100,32 68,38 43,58 23,60' : id === 'ravager' ? '15,32 20,8 77,17 100,26 65,30 100,38 77,47 20,56' : '18,32 20,7 38,12 61,27 102,32 61,37 38,52 20,57';
  return `<svg viewBox="0 0 120 64" aria-hidden="true"><defs><linearGradient id="metal-${id}" x2=".2" y2="1"><stop stop-color="#aabfc5"/><stop offset=".5" stop-color="#3f5969"/><stop offset="1" stop-color="#7f959d"/></linearGradient></defs><path d="M19 22 0 25 19 28M19 38 0 41 19 44" stroke="${c}" stroke-width="3" opacity=".7"/><polygon points="${wing}" fill="#385361" stroke="#78949d" stroke-width=".5"/><path d="m17 24 26-8 63 16-63 16-26-8z" fill="url(#metal-${id})" stroke="#b2c7cc" stroke-width=".5"/><path d="m41 24 17-2 23 10-23 3-17-3z" fill="${c}" opacity=".8"/><path d="m24 14 11 5-3 7-10-4zm0 36 11-5-3-7-10 4z" fill="${c}"/></svg>`;
}

export class SpaceArt {
  constructor() {
    const r = new Random(17813);
    this.stars = Array.from({ length: 220 }, () => ({ x: r.next(), y: r.next(), s: r.range(.4, 1.8), a: r.range(.15, .8), depth: r.range(.15, 1) }));
  }
  background(ctx, w, h, time, active = false, leg = 0) {
    ctx.fillStyle = '#060d16'; ctx.fillRect(0, 0, w, h);
    const mist = ctx.createRadialGradient(w * .72, h * .49, 0, w * .72, h * .49, w * .6);
    mist.addColorStop(0, leg ? '#37263040' : '#17414b65'); mist.addColorStop(.45, '#1027353b'); mist.addColorStop(1, 'transparent');
    ctx.fillStyle = mist; ctx.fillRect(0, 0, w, h);
    glow(ctx, w * .48, h * .83, w * .37, '#20394d', .16);
    const speed = active ? .014 : .0014;
    for (const star of this.stars) {
      const x = ((star.x - time * speed * star.depth) % 1 + 1) % 1 * w;
      const y = star.y * h;
      ctx.globalAlpha = star.a * (.85 + Math.sin(time * .6 + star.x * 100) * .15);
      ctx.fillStyle = star.s > 1.3 ? '#b0e2dc' : '#8bafc4';
      ctx.fillRect(x, y, active ? star.s + star.depth * 1.5 : star.s, star.s);
    }
    ctx.globalAlpha = 1;
    const px = w * .84, py = h * .32, pr = Math.min(w * .18, h * .31);
    glow(ctx, px, py, pr * 1.21, leg ? '#927568' : '#398c9b', .13);
    ctx.save(); ctx.beginPath(); ctx.arc(px, py, pr, 0, Math.PI * 2); ctx.clip();
    const planet = ctx.createRadialGradient(px - pr * .8, py - pr * .7, 0, px - pr * .1, py, pr * 1.8);
    planet.addColorStop(0, leg ? '#77838a' : '#7b999b'); planet.addColorStop(.17, '#344e5a'); planet.addColorStop(.38, '#102433'); planet.addColorStop(.62, '#080f1c'); planet.addColorStop(1, '#060c15');
    ctx.fillStyle = planet; ctx.fillRect(px - pr, py - pr, pr * 2, pr * 2);
    ctx.globalAlpha = .15;
    for (let i = 0; i < 28; i++) {
      const yy = py - pr + (i / 28) * pr * 2;
      ctx.strokeStyle = i % 3 === 0 ? '#89b7af' : '#172938'; ctx.lineWidth = 1 + i % 5;
      ctx.beginPath(); ctx.ellipse(px - 15 * Math.sin(i), yy, pr * 1.2, 8 + i % 8, -.23, 0, Math.PI * 2); ctx.stroke();
    }
    ctx.restore();
    ctx.strokeStyle = '#85b8b515'; ctx.lineWidth = .75;
    ctx.beginPath(); ctx.ellipse(w * .79, h * .46, w * .25, h * .37, -.45, 0, Math.PI * 2); ctx.stroke();
    ctx.setLineDash([2, 13]); ctx.beginPath(); ctx.ellipse(w * .78, h * .46, w * .29, h * .43, -.45, 0, Math.PI * 2); ctx.stroke(); ctx.setLineDash([]);
    if (!active) {
      const shade = ctx.createLinearGradient(0, 0, w * .7, 0); shade.addColorStop(0, '#060d14f0'); shade.addColorStop(.55, '#060d1480'); shade.addColorStop(1, 'transparent');
      ctx.fillStyle = shade; ctx.fillRect(0, 0, w, h);
      ctx.strokeStyle = '#80aaad16';
      for (const [x, y] of [[.6, .28], [.95, .63], [.56, .65]]) { ctx.beginPath(); ctx.moveTo(w * x - 6, h * y); ctx.lineTo(w * x + 6, h * y); ctx.moveTo(w * x, h * y - 6); ctx.lineTo(w * x, h * y + 6); ctx.stroke(); }
    }
    const vignette = ctx.createRadialGradient(w / 2, h / 2, h * .15, w / 2, h / 2, w * .72);
    vignette.addColorStop(0, 'transparent'); vignette.addColorStop(1, '#02060c88'); ctx.fillStyle = vignette; ctx.fillRect(0, 0, w, h);
  }
}

export function drawAsteroid(ctx, a, time) {
  ctx.save(); ctx.translate(a.x, a.y); ctx.rotate(a.angle);
  const color = ORE_COLORS[a.ore];
  const points = a.shape.map((n, i) => [Math.cos(i / a.shape.length * Math.PI * 2) * a.r * n, Math.sin(i / a.shape.length * Math.PI * 2) * a.r * n]);
  const g = ctx.createLinearGradient(-a.r, -a.r, a.r, a.r); g.addColorStop(0, '#89918e'); g.addColorStop(.18, '#5e6c70'); g.addColorStop(.53, '#33424b'); g.addColorStop(1, '#16232d');
  polygon(ctx, points, g, '#a0b5b75a', 1);
  ctx.save(); ctx.beginPath(); points.forEach(([x,y], i) => i ? ctx.lineTo(x,y) : ctx.moveTo(x,y)); ctx.closePath(); ctx.clip();
  for (let i = 0; i < 5; i++) {
    const x = Math.sin(i * 7.3 + a.shape[0]) * a.r * .6, y = Math.cos(i * 9.7) * a.r * .6;
    const r = a.r * (.1 + (i % 3) * .045);
    ctx.fillStyle = '#101f2b66'; ctx.beginPath(); ctx.arc(x, y, r, 0, Math.PI * 2); ctx.fill();
    ctx.strokeStyle = '#a1b4b32a'; ctx.beginPath(); ctx.arc(x, y + 2, r, 0, Math.PI); ctx.stroke();
  }
  ctx.strokeStyle = color; ctx.lineWidth = Math.max(1, a.r / 22); ctx.shadowColor = color; ctx.shadowBlur = a.hit > 0 ? 16 : 5; ctx.globalAlpha = .6;
  ctx.beginPath(); ctx.moveTo(-a.r * .5, -a.r * .4); ctx.lineTo(-a.r * .1, -a.r * .12); ctx.lineTo(a.r * .18, -a.r * .3); ctx.lineTo(a.r * .4, a.r * .2); ctx.moveTo(-a.r * .1, -a.r * .12); ctx.lineTo(-a.r * .2, a.r * .45); ctx.stroke();
  ctx.restore();
  if (a.hit > 0) { ctx.globalAlpha = a.hit * 2; polygon(ctx, points, '#dcfff7'); }
  ctx.restore();
}
export function drawDrone(ctx, d, time) {
  ctx.save(); ctx.translate(d.x, d.y);
  glow(ctx, 12, 0, 35, '#ed9d70', .25);
  polygon(ctx, [[-34, 0], [-9, -16], [22, -12], [31, 0], [22, 12], [-9, 16]], '#52616c', '#a7b2aa', 1);
  for (const s of [-1, 1]) polygon(ctx, [[-2, s * 10], [6, s * 31], [25, s * 25], [17, s * 6]], '#213440', '#70838d', 1);
  ctx.fillStyle = '#f4ae7f'; ctx.shadowColor = '#f4ae7f'; ctx.shadowBlur = 14; ctx.fillRect(-23, -3, 19, 6);
  ctx.restore();
}
export function drawBoss(ctx, boss, time) {
  const x = boss.x, y = boss.y;
  ctx.save(); ctx.translate(x, y);
  glow(ctx, 0, 0, 230, '#ee9d69', .14);
  ctx.rotate(Math.sin(time * .3) * .08);
  for (let i = 0; i < 8; i++) {
    ctx.save(); ctx.rotate(i * Math.PI / 4);
    polygon(ctx, [[-21, -86], [-28, -142], [-12, -157], [20, -147], [26, -89]], '#263c4c', '#8fa2a655', 2);
    ctx.fillStyle = i % 2 ? '#5d787b' : '#ba9275'; ctx.fillRect(-10, -136, 20, 8); ctx.restore();
  }
  ctx.fillStyle = '#0d202d'; ctx.strokeStyle = '#667d87'; ctx.lineWidth = 13; ctx.beginPath(); ctx.arc(0, 0, 96, 0, Math.PI * 2); ctx.fill(); ctx.stroke();
  ctx.strokeStyle = '#dca36f'; ctx.lineWidth = 3; ctx.setLineDash([24, 16]); ctx.beginPath(); ctx.arc(0, 0, 78, time * .3, time * .3 + Math.PI * 2); ctx.stroke(); ctx.setLineDash([]);
  for (let i = 0; i < 3; i++) {
    const a = i * Math.PI * 2 / 3 + time * .35;
    const xx = Math.cos(a) * 52, yy = Math.sin(a) * 52;
    glow(ctx, xx, yy, 24, '#ffc080', .7);
    ctx.fillStyle = '#f3b277'; ctx.beginPath(); ctx.arc(xx, yy, 7, 0, Math.PI * 2); ctx.fill();
  }
  ctx.fillStyle = '#d5e9dd'; ctx.beginPath(); ctx.arc(0, 0, 14, 0, Math.PI * 2); ctx.fill();
  if (boss.hit > 0) { ctx.globalAlpha = boss.hit; ctx.fillStyle = '#fefbd5'; ctx.beginPath(); ctx.arc(0, 0, 93, 0, Math.PI * 2); ctx.fill(); }
  ctx.restore();
}
