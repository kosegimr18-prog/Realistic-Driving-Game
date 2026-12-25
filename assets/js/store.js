/* سكلمى — Unified LocalStorage State Manager */
(function (window) {
  const KEY = 'sakalma_state_v1';

  const RANKS = [
    { min: 0, title: 'مبتدئ القهوة', emoji: '☕' },
    { min: 150, title: 'لاعب حريف', emoji: '🎯' },
    { min: 400, title: 'ذيب السوق', emoji: '🐺' },
    { min: 800, title: 'أسطورة دجلة', emoji: '🦁' },
    { min: 1500, title: 'زعيم سكلمى', emoji: '👑' }
  ];

  function todayStr() {
    const d = new Date();
    const y = d.getFullYear();
    const m = String(d.getMonth() + 1).padStart(2, '0');
    const day = String(d.getDate()).padStart(2, '0');
    return `${y}-${m}-${day}`;
  }

  function yesterdayStr() {
    const d = new Date(Date.now() - 86400000);
    const y = d.getFullYear();
    const m = String(d.getMonth() + 1).padStart(2, '0');
    const day = String(d.getDate()).padStart(2, '0');
    return `${y}-${m}-${day}`;
  }

  const defaultState = {
    points: 0,
    streak: 0,
    lastPlayDate: null,
    gamesPlayed: 0,
    muted: false,
    salaryBestDays: 0,
    salaryBestMoney: 0,
    deliveryHighScore: 0,
    deliveryBestOrders: 0,
    dialectWins: 0,
    dialectDailyDone: null,
    dialectDailyResult: null
  };

  function load() {
    try {
      const raw = localStorage.getItem(KEY);
      if (!raw) return { ...defaultState };
      return { ...defaultState, ...JSON.parse(raw) };
    } catch {
      return { ...defaultState };
    }
  }

  function save(state) {
    try {
      localStorage.setItem(KEY, JSON.stringify(state));
    } catch {
      // Ignore storage quota errors in restricted modes
    }
    syncHeader(state);
  }

  function touchStreak(state) {
    const today = todayStr();
    if (state.lastPlayDate === today) return state;
    if (state.lastPlayDate === yesterdayStr()) {
      state.streak += 1;
    } else {
      state.streak = 1;
    }
    state.lastPlayDate = today;
    return state;
  }

  function getRank(points) {
    let current = RANKS[0];
    for (const r of RANKS) {
      if (points >= r.min) current = r;
    }
    return current;
  }

  function addPoints(amount, opts = {}) {
    const state = load();
    touchStreak(state);
    state.points += Math.max(0, Math.round(amount));
    if (opts.incrementPlayed) state.gamesPlayed += 1;
    save(state);
    return state;
  }

  function update(patchFn) {
    const state = load();
    patchFn(state);
    save(state);
    return state;
  }

  function toggleMute() {
    const state = load();
    state.muted = !state.muted;
    save(state);
    return state.muted;
  }

  function syncHeader(state) {
    const s = state || load();
    document.querySelectorAll('[data-bind="points"]').forEach(el => {
      el.textContent = s.points.toLocaleString('ar-IQ');
    });
    document.querySelectorAll('[data-bind="streak"]').forEach(el => {
      el.textContent = s.streak.toLocaleString('ar-IQ');
    });
    document.querySelectorAll('[data-bind="gamesPlayed"]').forEach(el => {
      el.textContent = s.gamesPlayed.toLocaleString('ar-IQ');
    });
    document.querySelectorAll('[data-bind="rankTitle"]').forEach(el => {
      el.textContent = getRank(s.points).title;
    });
    document.querySelectorAll('[data-bind="rankEmoji"]').forEach(el => {
      el.textContent = getRank(s.points).emoji;
    });
    document.querySelectorAll('[data-bind="deliveryHighScore"]').forEach(el => {
      el.textContent = s.deliveryHighScore.toLocaleString('ar-IQ');
    });
    document.querySelectorAll('[data-bind="salaryBestDays"]').forEach(el => {
      el.textContent = `${s.salaryBestDays} يوم`;
    });
    document.querySelectorAll('[data-bind="dialectWins"]').forEach(el => {
      el.textContent = s.dialectWins.toLocaleString('ar-IQ');
    });
    document.querySelectorAll('[data-action="toggle-mute"]').forEach(btn => {
      btn.textContent = s.muted ? '🔇' : '🔊';
      btn.setAttribute('aria-label', s.muted ? 'تشغيل الصوت' : 'كتم الصوت');
      btn.title = s.muted ? 'تشغيل الصوت' : 'كتم الصوت';
    });
  }

  document.addEventListener('DOMContentLoaded', () => {
    syncHeader();
    document.querySelectorAll('[data-action="toggle-mute"]').forEach(btn => {
      btn.addEventListener('click', () => {
        const muted = toggleMute();
        if (!muted && window.SakalmaAudio) window.SakalmaAudio.tap();
      });
    });
  });

  window.SakalmaStore = {
    load,
    save,
    addPoints,
    update,
    getRank,
    todayStr,
    toggleMute,
    syncHeader
  };
})(window);
