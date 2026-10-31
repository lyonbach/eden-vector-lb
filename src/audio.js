export class AudioBus {
  constructor() { this.enabled = true; this.context = null; this.step = 0; this.timer = null; this.mode = 'menu'; }
  init() {
    if (!this.enabled) return;
    try {
      if (!this.context) {
        this.context = new (window.AudioContext || window.webkitAudioContext)();
        this.master = this.context.createGain();
        this.master.gain.value = .19;
        this.master.connect(this.context.destination);
        this.noise = this.context.createBuffer(1, this.context.sampleRate * .16, this.context.sampleRate);
        const values = this.noise.getChannelData(0);
        for (let i = 0; i < values.length; i++) values[i] = Math.random() * 2 - 1;
        this.timer = setInterval(() => this.music(), 170);
      }
      if (this.context.state === 'suspended') this.context.resume().catch(() => {});
    } catch { this.enabled = false; }
  }
  toggle() {
    this.enabled = !this.enabled;
    if (this.enabled) this.init();
    if (this.master) this.master.gain.setTargetAtTime(this.enabled ? .19 : 0, this.context.currentTime, .08);
    return this.enabled;
  }
  tone(freq, duration, type = 'sine', volume = .15, end = freq, delay = 0) {
    if (!this.enabled || !this.context || this.context.state !== 'running') return;
    const c = this.context, t = c.currentTime + delay;
    const oscillator = c.createOscillator(), gain = c.createGain();
    oscillator.type = type;
    oscillator.frequency.setValueAtTime(Math.max(20, freq), t);
    oscillator.frequency.exponentialRampToValueAtTime(Math.max(20, end), t + duration);
    gain.gain.setValueAtTime(.0001, t);
    gain.gain.exponentialRampToValueAtTime(Math.max(.0002, volume), t + .008);
    gain.gain.exponentialRampToValueAtTime(.0001, t + duration);
    oscillator.connect(gain); gain.connect(this.master);
    oscillator.start(t); oscillator.stop(t + duration + .02);
  }
  hiss(volume = .2, duration = .16, cutoff = 800) {
    if (!this.enabled || !this.context || this.context.state !== 'running') return;
    const c = this.context, source = c.createBufferSource(), gain = c.createGain(), filter = c.createBiquadFilter();
    source.buffer = this.noise; filter.type = 'lowpass'; filter.frequency.value = cutoff;
    gain.gain.setValueAtTime(volume, c.currentTime); gain.gain.exponentialRampToValueAtTime(.001, c.currentTime + duration);
    source.connect(filter); filter.connect(gain); gain.connect(this.master); source.start(); source.stop(c.currentTime + duration);
  }
  effect(name) {
    if (name === 'pulse') this.tone(440, .07, 'triangle', .055, 150);
    if (name === 'laser') {
      // One descending "ciuv" per volley, synchronized with the moving light bolts.
      this.tone(1900, .23, 'triangle', .2, 210);
      this.tone(760, .18, 'sawtooth', .045, 105);
    }
    if (name === 'ore') this.tone(820 + (this.step % 4) * 110, .08, 'sine', .12, 1200);
    if (name === 'hit') { this.hiss(.4, .13, 600); this.tone(95, .15, 'triangle', .3, 35); }
    if (name === 'explode') { this.hiss(.4, .16, 1300); this.tone(100, .15, 'sine', .3, 30); }
    if (name === 'upgrade') [330, 440, 660, 880].forEach((f, i) => this.tone(f, .22, 'triangle', .22, f, i * .08));
    if (name === 'nova') { this.hiss(.7, .16, 3000); this.tone(45, 1.3, 'sawtooth', .5, 150); this.tone(880, .9, 'sine', .2, 110); }
    if (name === 'warning') { this.tone(220, .2, 'square', .07); this.tone(220, .2, 'square', .07, 220, .35); }
    if (name === 'click') this.tone(550, .04, 'sine', .1, 700);
    if (name === 'repair') { this.tone(180, .4, 'triangle', .2, 600); this.tone(360, .4, 'sine', .2, 1200); }
  }
  music() {
    if (!this.enabled || !this.context || this.mode === 'paused' || document.hidden) return;
    const active = this.mode === 'playing', boss = this.mode === 'boss';
    const roots = [55, 55, 65.406, 49], root = roots[Math.floor(this.step / 32) % roots.length];
    if (this.step % 4 === 0) this.tone(root, .55, 'triangle', .12, root);
    if (this.step % 8 === 0) { this.tone(115, .13, 'sine', active || boss ? .36 : .12, 30); }
    if (this.step % 4 === 2 && (active || boss)) this.hiss(.075, .045, 6500);
    const notes = [0, 7, 12, 15, 19, 12, 7, 10];
    if (this.step % (active || boss ? 1 : 2) === 0) {
      const note = root * 4 * 2 ** (notes[this.step % notes.length] / 12);
      this.tone(note, .32, 'sine', .035, note);
    }
    if (boss && this.step % 2 === 0) this.tone(root * 2, .1, 'sawtooth', .035, root);
    this.step++;
  }
}
