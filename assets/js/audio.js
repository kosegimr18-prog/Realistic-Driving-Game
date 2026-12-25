/* سكلمى — Lightweight Web Audio API Sound Effects (Zero audio downloads!) */
(function (window) {
  let ctx = null;

  function ensureCtx() {
    if (window.SakalmaStore && window.SakalmaStore.load().muted) return null;
    if (!ctx) {
      const AC = window.AudioContext || window.webkitAudioContext;
      if (!AC) return null;
      ctx = new AC();
    }
    if (ctx.state === 'suspended') {
      ctx.resume().catch(() => {});
    }
    return ctx;
  }

  function tone(freq, duration, type = 'sine', gainVal = 0.08, endFreq = null) {
    const c = ensureCtx();
    if (!c) return;
    const now = c.currentTime;
    const osc = c.createOscillator();
    const g = c.createGain();
    osc.type = type;
    osc.frequency.setValueAtTime(freq, now);
    if (endFreq) osc.frequency.exponentialRampToValueAtTime(endFreq, now + duration);
    g.gain.setValueAtTime(0.0001, now);
    g.gain.linearRampToValueAtTime(gainVal, now + 0.015);
    g.gain.exponentialRampToValueAtTime(0.0001, now + duration);
    osc.connect(g);
    g.connect(c.destination);
    osc.start(now);
    osc.stop(now + duration + 0.02);
  }

  window.SakalmaAudio = {
    tap: () => tone(520, 0.07, 'triangle', 0.06, 620),
    coin: () => {
      tone(740, 0.09, 'sine', 0.08, 980);
      setTimeout(() => tone(1040, 0.14, 'sine', 0.08, 1280), 65);
    },
    win: () => {
      [523, 659, 784, 1046].forEach((f, idx) => {
        setTimeout(() => tone(f, 0.16, 'triangle', 0.09), idx * 80);
      });
    },
    wrong: () => {
      tone(240, 0.16, 'sawtooth', 0.055, 160);
    },
    crash: () => {
      tone(150, 0.28, 'sawtooth', 0.09, 48);
    },
    boost: () => {
      tone(340, 0.22, 'triangle', 0.08, 860);
    }
  };
})(window);
