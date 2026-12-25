/* سكلمى — لعبة دليفري بالزحمة (Mobile-First Canvas Arcade) */
(function () {
  const canvas = document.getElementById('deliveryCanvas');
  const ctx = canvas.getContext('2d');
  const overlay = document.getElementById('deliveryOverlay');
  const overlayTitle = document.getElementById('overlayTitle');
  const overlayDesc = document.getElementById('overlayDesc');
  const overlayActions = document.getElementById('overlayActions');

  const hudScore = document.getElementById('hudScore');
  const hudOrders = document.getElementById('hudOrders');
  const hudLives = document.getElementById('hudLives');

  // Logical dimensions
  const W = 360;
  const H = 480;
  const ROAD_X = 48;
  const ROAD_W = W - ROAD_X * 2;
  const LANES = 3;
  const LANE_W = ROAD_W / LANES;
  const laneCenter = i => ROAD_X + LANE_W * i + LANE_W / 2;

  const CAR_COLORS = ['#e85d2a', '#0d6e6e', '#e6a817', '#3f6ca6', '#d64545', '#f3ede1'];

  const game = {
    running: false,
    lane: 1,
    x: laneCenter(1),
    y: H - 86,
    tilt: 0,
    score: 0,
    orders: 0,
    lives: 3,
    speed: 225,
    roadOffset: 0,
    spawnTimer: 0,
    pickupTimer: 0,
    shieldTimer: 0,
    invulnTimer: 0,
    shakeTimer: 0,
    entities: [],
    popups: [],
    particles: [],
    lastTime: 0,
    raf: null,
    combo: 0
  };

  function setupDpr() {
    const dpr = Math.min(window.devicePixelRatio || 1, 2);
    canvas.width = W * dpr;
    canvas.height = H * dpr;
    ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
  }
  setupDpr();

  function moveLane(delta) {
    if (!game.running) return;
    const next = Math.max(0, Math.min(LANES - 1, game.lane + delta));
    if (next !== game.lane) {
      game.lane = next;
      if (window.SakalmaAudio) window.SakalmaAudio.tap();
    }
  }

  function startGame() {
    if (window.SakalmaAudio) window.SakalmaAudio.boost();
    game.running = true;
    game.lane = 1;
    game.x = laneCenter(1);
    game.tilt = 0;
    game.score = 0;
    game.orders = 0;
    game.lives = 3;
    game.speed = 230;
    game.roadOffset = 0;
    game.spawnTimer = 0.5;
    game.pickupTimer = 1.6;
    game.shieldTimer = 0;
    game.invulnTimer = 0;
    game.shakeTimer = 0;
    game.entities = [];
    game.popups = [];
    game.particles = [];
    game.combo = 0;
    game.lastTime = performance.now();
    overlay.classList.add('hidden');
    syncHud();
    if (game.raf) cancelAnimationFrame(game.raf);
    game.raf = requestAnimationFrame(loop);
  }

  function syncHud() {
    hudScore.textContent = Math.floor(game.score).toLocaleString('en-US');
    hudOrders.textContent = game.orders.toLocaleString('en-US');
    hudLives.textContent = game.lives > 0 ? '❤️'.repeat(game.lives) : '💔';
  }

  function spawnObstacle() {
    // Choose 1 or 2 lanes, always leaving at least 1 lane clear!
    const lanes = [0, 1, 2];
    const blockedCount = Math.random() < 0.34 && game.score > 120 ? 2 : 1;
    for (let i = lanes.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));
      [lanes[i], lanes[j]] = [lanes[j], lanes[i]];
    }
    const chosen = lanes.slice(0, blockedCount);
    chosen.forEach((lane, idx) => {
      const r = Math.random();
      let kind = 'car';
      if (r < 0.22) kind = 'pothole';
      else if (r < 0.38) kind = 'cone';

      game.entities.push({
        type: 'obstacle',
        kind,
        lane,
        x: laneCenter(lane),
        y: -70 - idx * 42,
        w: kind === 'car' ? 48 : kind === 'pothole' ? 42 : 30,
        h: kind === 'car' ? 78 : kind === 'pothole' ? 28 : 30,
        color: CAR_COLORS[Math.floor(Math.random() * CAR_COLORS.length)],
        speedMul: kind === 'car' ? 0.55 + Math.random() * 0.25 : 1
      });
    });
  }

  function spawnPickup() {
    const lane = Math.floor(Math.random() * LANES);
    const isTea = Math.random() < 0.22;
    game.entities.push({
      type: 'pickup',
      kind: isTea ? 'tea' : 'order',
      lane,
      x: laneCenter(lane),
      y: -40,
      w: 36,
      h: 36,
      speedMul: 1
    });
  }

  function addPopup(x, y, text, color) {
    game.popups.push({ x, y, text, color, life: 0.9 });
  }

  function addBurst(x, y, color, count = 10) {
    for (let i = 0; i < count; i++) {
      const angle = (Math.PI * 2 * i) / count + Math.random() * 0.4;
      const spd = 60 + Math.random() * 110;
      game.particles.push({
        x, y,
        vx: Math.cos(angle) * spd,
        vy: Math.sin(angle) * spd,
        size: 3 + Math.random() * 4,
        color,
        life: 0.4 + Math.random() * 0.25
      });
    }
  }

  function update(dt) {
    const speedBoost = game.shieldTimer > 0 ? 1.38 : 1;
    const effectiveSpeed = game.speed * speedBoost;

    game.roadOffset = (game.roadOffset + effectiveSpeed * dt) % 80;
    game.score += dt * 12 * speedBoost;
    game.speed = Math.min(430, 230 + game.score * 0.14);

    if (game.shieldTimer > 0) game.shieldTimer = Math.max(0, game.shieldTimer - dt);
    if (game.invulnTimer > 0) game.invulnTimer = Math.max(0, game.invulnTimer - dt);
    if (game.shakeTimer > 0) game.shakeTimer = Math.max(0, game.shakeTimer - dt);

    // Smooth scooter steering
    const targetX = laneCenter(game.lane);
    const diff = targetX - game.x;
    game.x += diff * Math.min(1, dt * 15);
    game.tilt = Math.max(-0.26, Math.min(0.26, diff * 0.008));

    // Exhaust puffs
    if (Math.random() < dt * 14) {
      game.particles.push({
        x: game.x + (Math.random() - 0.5) * 10,
        y: game.y + 28,
        vx: (Math.random() - 0.5) * 18,
        vy: 50 + Math.random() * 35,
        size: 3 + Math.random() * 3,
        color: game.shieldTimer > 0 ? 'rgba(230,168,23,0.7)' : 'rgba(255,255,255,0.45)',
        life: 0.32
      });
    }

    // Spawners
    game.spawnTimer -= dt;
    if (game.spawnTimer <= 0) {
      spawnObstacle();
      const baseGap = Math.max(0.72, 1.45 - game.score * 0.00055);
      game.spawnTimer = baseGap + Math.random() * 0.35;
    }

    game.pickupTimer -= dt;
    if (game.pickupTimer <= 0) {
      spawnPickup();
      game.pickupTimer = 1.9 + Math.random() * 1.4;
    }

    // Entities & collisions
    const pw = 34;
    const ph = 54;
    for (let i = game.entities.length - 1; i >= 0; i--) {
      const e = game.entities[i];
      e.y += effectiveSpeed * e.speedMul * dt;

      if (e.y > H + 100) {
        game.entities.splice(i, 1);
        continue;
      }

      const hit =
        Math.abs(e.x - game.x) < (e.w + pw) * 0.42 &&
        Math.abs(e.y - game.y) < (e.h + ph) * 0.42;

      if (!hit) continue;

      if (e.type === 'pickup') {
        game.entities.splice(i, 1);
        if (e.kind === 'tea') {
          game.shieldTimer = 4.2;
          game.score += 40;
          addBurst(e.x, e.y, '#e6a817', 14);
          addPopup(e.x, e.y - 10, 'چاي توربو! ⚡', '#ffe082');
          if (window.SakalmaAudio) window.SakalmaAudio.boost();
        } else {
          game.orders += 1;
          game.combo += 1;
          const pts = 25 + Math.min(25, game.combo * 5);
          game.score += pts;
          addBurst(e.x, e.y, '#f5c242', 10);
          addPopup(e.x, e.y - 10, `+${pts} طلب!`, '#fff3c4');
          if (window.SakalmaAudio) window.SakalmaAudio.coin();
        }
      } else if (e.type === 'obstacle') {
        if (game.shieldTimer > 0) {
          // Smash through with tea shield!
          game.entities.splice(i, 1);
          game.score += 15;
          addBurst(e.x, e.y, '#e85d2a', 12);
          addPopup(e.x, e.y, '+15 طيّرتها!', '#ffd8a8');
          if (window.SakalmaAudio) window.SakalmaAudio.coin();
        } else if (game.invulnTimer <= 0) {
          game.entities.splice(i, 1);
          game.lives -= 1;
          game.combo = 0;
          game.invulnTimer = 1.4;
          game.shakeTimer = 0.3;
          addBurst(game.x, game.y, '#e85d2a', 16);
          addPopup(game.x, game.y - 20, e.kind === 'pothole' ? 'حفرة قوية! 💥' : 'آخ! اصطدام!', '#ff8a80');
          if (window.SakalmaAudio) window.SakalmaAudio.crash();
          if (game.lives <= 0) {
            endGame();
            return;
          }
        }
      }
    }

    // Popups & particles
    for (let i = game.popups.length - 1; i >= 0; i--) {
      const p = game.popups[i];
      p.y -= 48 * dt;
      p.life -= dt;
      if (p.life <= 0) game.popups.splice(i, 1);
    }

    for (let i = game.particles.length - 1; i >= 0; i--) {
      const p = game.particles[i];
      p.x += p.vx * dt;
      p.y += p.vy * dt;
      p.life -= dt;
      if (p.life <= 0) game.particles.splice(i, 1);
    }

    syncHud();
  }

  function endGame() {
    game.running = false;
    const finalScore = Math.floor(game.score);
    const earned = Math.max(15, Math.min(140, Math.round(finalScore / 8)));
    let isNewBest = false;

    if (window.SakalmaStore) {
      window.SakalmaStore.addPoints(earned, { incrementPlayed: true });
      window.SakalmaStore.update(s => {
        if (finalScore > s.deliveryHighScore) {
          s.deliveryHighScore = finalScore;
          isNewBest = true;
        }
        if (game.orders > s.deliveryBestOrders) s.deliveryBestOrders = game.orders;
      });
    }

    overlayTitle.textContent = isNewBest ? 'رقم قياسي جديد! 🏆' : 'انتهت الجولة!';
    overlayDesc.textContent = `سكورك: ${finalScore.toLocaleString('en-US')} · وصّلت ${game.orders} طلب · كسبت +${earned} نقطة سكلمى.`;
    overlayActions.innerHTML = `
      <button class="btn btn-primary" id="btnReplayDelivery" type="button">جولة جديدة 🛵</button>
      <button class="btn btn-whatsapp" id="btnWaDelivery" type="button">شارك سكورك</button>
    `;
    overlay.classList.remove('hidden');

    const shareTxt = `لعبت «دليفري بالزحمة» في سكلمى!\n🛵 السكور: ${finalScore}\n📦 الطلبات: ${game.orders}\nتقدر تكسر رقمي؟`;
    document.getElementById('btnReplayDelivery').addEventListener('click', startGame);
    document.getElementById('btnWaDelivery').addEventListener('click', () => window.SakalmaShare.shareWhatsApp(shareTxt));
  }

  function roundRect(x, y, w, h, r) {
    ctx.beginPath();
    ctx.moveTo(x + r, y);
    ctx.lineTo(x + w - r, y);
    ctx.quadraticCurveTo(x + w, y, x + w, y + r);
    ctx.lineTo(x + w, y + h - r);
    ctx.quadraticCurveTo(x + w, y + h, x + w - r, y + h);
    ctx.lineTo(x + r, y + h);
    ctx.quadraticCurveTo(x, y + h, x, y + h - r);
    ctx.lineTo(x, y + r);
    ctx.quadraticCurveTo(x, y, x + r, y);
    ctx.closePath();
  }

  function drawRoad() {
    // Warm sunlit sidewalks
    ctx.fillStyle = '#e8d8bd';
    ctx.fillRect(0, 0, ROAD_X, H);
    ctx.fillRect(W - ROAD_X, 0, ROAD_X, H);

    // Asphalt road
    ctx.fillStyle = '#383a40';
    ctx.fillRect(ROAD_X, 0, ROAD_W, H);

    // Curbs (alternating terracotta & cream)
    const seg = 40;
    for (let y = -seg; y < H + seg; y += seg) {
      const yy = y + (game.roadOffset % (seg * 2));
      const stripe = Math.floor((y + seg) / seg) % 2 === 0;
      ctx.fillStyle = stripe ? '#e85d2a' : '#fbf6ec';
      ctx.fillRect(ROAD_X - 7, yy, 7, seg);
      ctx.fillRect(W - ROAD_X, yy, 7, seg);
    }

    // Palm / bush decorative dots along sidewalks
    for (let y = -80; y < H + 80; y += 120) {
      const yy = y + ((game.roadOffset * 1.0) % 120);
      drawPalm(20, yy);
      drawPalm(W - 20, yy + 60);
    }

    // Dashed lane dividers
    ctx.fillStyle = 'rgba(255, 244, 214, 0.72)';
    for (let l = 1; l < LANES; l++) {
      const lx = ROAD_X + LANE_W * l - 2.5;
      for (let y = -60; y < H + 60; y += 60) {
        ctx.fillRect(lx, y + (game.roadOffset % 60), 5, 30);
      }
    }
  }

  function drawPalm(x, y) {
    ctx.save();
    ctx.translate(x, y);
    ctx.fillStyle = '#2d8a68';
    for (let a = 0; a < 5; a++) {
      ctx.save();
      ctx.rotate((a * Math.PI * 2) / 5);
      ctx.beginPath();
      ctx.ellipse(0, -10, 4.5, 11, 0, 0, Math.PI * 2);
      ctx.fill();
      ctx.restore();
    }
    ctx.fillStyle = '#8b5e3c';
    ctx.beginPath();
    ctx.arc(0, 0, 4, 0, Math.PI * 2);
    ctx.fill();
    ctx.restore();
  }

  function drawEntity(e) {
    ctx.save();
    ctx.translate(e.x, e.y);

    if (e.type === 'obstacle') {
      if (e.kind === 'car') {
        // Shadow
        ctx.fillStyle = 'rgba(0,0,0,0.32)';
        roundRect(-22, -35, 48, 78, 12);
        ctx.fill();
        // Body
        ctx.fillStyle = e.color;
        roundRect(-24, -39, 48, 78, 12);
        ctx.fill();
        // Roof / windshield
        ctx.fillStyle = '#1e2730';
        roundRect(-18, -22, 36, 44, 7);
        ctx.fill();
        ctx.fillStyle = e.color;
        roundRect(-15, -10, 30, 24, 5);
        ctx.fill();
        // Headlights / taillights
        ctx.fillStyle = '#fff5c2';
        ctx.fillRect(-19, 34, 10, 5);
        ctx.fillRect(9, 34, 10, 5);
        ctx.fillStyle = '#ff5252';
        ctx.fillRect(-19, -39, 9, 4);
        ctx.fillRect(10, -39, 9, 4);
      } else if (e.kind === 'pothole') {
        ctx.fillStyle = '#1e1f23';
        ctx.beginPath();
        ctx.ellipse(0, 0, 21, 13, 0.1, 0, Math.PI * 2);
        ctx.fill();
        ctx.strokeStyle = '#555860';
        ctx.lineWidth = 2;
        ctx.stroke();
      } else {
        // Traffic cone
        ctx.fillStyle = 'rgba(0,0,0,0.28)';
        ctx.beginPath();
        ctx.arc(2, 4, 13, 0, Math.PI * 2);
        ctx.fill();
        ctx.fillStyle = '#e85d2a';
        ctx.beginPath();
        ctx.arc(0, 0, 12, 0, Math.PI * 2);
        ctx.fill();
        ctx.fillStyle = '#ffffff';
        ctx.beginPath();
        ctx.arc(0, 0, 7, 0, Math.PI * 2);
        ctx.fill();
        ctx.fillStyle = '#e85d2a';
        ctx.beginPath();
        ctx.arc(0, 0, 3.5, 0, Math.PI * 2);
        ctx.fill();
      }
    } else if (e.type === 'pickup') {
      const bob = Math.sin(performance.now() * 0.008) * 3;
      ctx.translate(0, bob);
      if (e.kind === 'order') {
        ctx.fillStyle = 'rgba(230,168,23,0.35)';
        ctx.beginPath();
        ctx.arc(0, 0, 22, 0, Math.PI * 2);
        ctx.fill();
        ctx.fillStyle = '#f5b81d';
        roundRect(-14, -14, 28, 28, 6);
        ctx.fill();
        ctx.strokeStyle = '#8b5e00';
        ctx.lineWidth = 2.5;
        ctx.stroke();
        ctx.font = 'bold 17px sans-serif';
        ctx.textAlign = 'center';
        ctx.textBaseline = 'middle';
        ctx.fillText('📦', 0, 1);
      } else {
        ctx.fillStyle = 'rgba(13,110,110,0.45)';
        ctx.beginPath();
        ctx.arc(0, 0, 23, 0, Math.PI * 2);
        ctx.fill();
        ctx.font = '24px sans-serif';
        ctx.textAlign = 'center';
        ctx.textBaseline = 'middle';
        ctx.fillText('☕', 0, 1);
      }
    }

    ctx.restore();
  }

  function drawPlayer() {
    ctx.save();
    ctx.translate(game.x, game.y);
    ctx.rotate(game.tilt);

    if (game.invulnTimer > 0 && Math.floor(performance.now() / 80) % 2 === 0) {
      ctx.globalAlpha = 0.45;
    }

    // Shield glow when Tea Turbo active
    if (game.shieldTimer > 0) {
      ctx.strokeStyle = '#ffd54f';
      ctx.lineWidth = 4;
      ctx.beginPath();
      ctx.arc(0, 0, 34 + Math.sin(performance.now() * 0.02) * 3, 0, Math.PI * 2);
      ctx.stroke();
    }

    // Shadow
    ctx.fillStyle = 'rgba(0,0,0,0.34)';
    roundRect(-14, -22, 30, 56, 12);
    ctx.fill();

    // Scooter wheels
    ctx.fillStyle = '#181818';
    roundRect(-5, -28, 10, 14, 4);
    ctx.fill();
    roundRect(-5, 16, 10, 14, 4);
    ctx.fill();

    // Scooter body (teal)
    ctx.fillStyle = '#0d6e6e';
    roundRect(-13, -20, 26, 46, 11);
    ctx.fill();

    // Golden delivery box on back
    ctx.fillStyle = '#e6a817';
    roundRect(-14, 4, 28, 22, 5);
    ctx.fill();
    ctx.strokeStyle = '#7c5400';
    ctx.lineWidth = 1.5;
    ctx.stroke();

    // Rider shoulders & helmet (orange)
    ctx.fillStyle = '#e85d2a';
    roundRect(-11, -12, 22, 16, 8);
    ctx.fill();
    ctx.fillStyle = '#fff8ec';
    ctx.beginPath();
    ctx.arc(0, -11, 9.5, 0, Math.PI * 2);
    ctx.fill();
    ctx.fillStyle = '#e85d2a';
    ctx.beginPath();
    ctx.arc(0, -13, 8.5, Math.PI, Math.PI * 2);
    ctx.fill();

    ctx.restore();
  }

  function render() {
    ctx.save();
    if (game.shakeTimer > 0) {
      const mag = 7 * game.shakeTimer;
      ctx.translate((Math.random() - 0.5) * mag * 2, (Math.random() - 0.5) * mag * 2);
    }

    drawRoad();

    // Particles behind
    for (const p of game.particles) {
      ctx.globalAlpha = Math.max(0, p.life * 2);
      ctx.fillStyle = p.color;
      ctx.beginPath();
      ctx.arc(p.x, p.y, p.size, 0, Math.PI * 2);
      ctx.fill();
    }
    ctx.globalAlpha = 1;

    for (const e of game.entities) drawEntity(e);
    drawPlayer();

    // Floating popups
    for (const p of game.popups) {
      ctx.globalAlpha = Math.min(1, p.life * 1.4);
      ctx.font = 'bold 16px Cairo, Tajawal, sans-serif';
      ctx.textAlign = 'center';
      ctx.fillStyle = '#1e1a16';
      ctx.fillText(p.text, p.x + 1, p.y + 1);
      ctx.fillStyle = p.color;
      ctx.fillText(p.text, p.x, p.y);
    }
    ctx.globalAlpha = 1;

    // Turbo bar on canvas top
    if (game.shieldTimer > 0) {
      const ratio = game.shieldTimer / 4.2;
      ctx.fillStyle = 'rgba(0,0,0,0.45)';
      roundRect(ROAD_X + 16, 12, ROAD_W - 32, 10, 5);
      ctx.fill();
      ctx.fillStyle = '#ffd54f';
      roundRect(ROAD_X + 16, 12, (ROAD_W - 32) * ratio, 10, 5);
      ctx.fill();
    }

    ctx.restore();
  }

  function loop(now) {
    const dt = Math.min(0.05, (now - game.lastTime) / 1000);
    game.lastTime = now;
    if (game.running) {
      update(dt);
      render();
      if (game.running) game.raf = requestAnimationFrame(loop);
    }
  }

  // Initial static frame
  render();

  // Controls
  document.getElementById('btnStartDelivery').addEventListener('click', startGame);
  document.getElementById('btnMoveLeft').addEventListener('click', () => moveLane(-1));
  document.getElementById('btnMoveRight').addEventListener('click', () => moveLane(1));

  // Keyboard
  window.addEventListener('keydown', e => {
    if (e.key === 'ArrowLeft' || e.key === 'a' || e.key === 'A') {
      e.preventDefault();
      moveLane(-1);
    } else if (e.key === 'ArrowRight' || e.key === 'd' || e.key === 'D') {
      e.preventDefault();
      moveLane(1);
    } else if ((e.key === ' ' || e.key === 'Enter') && !game.running) {
      e.preventDefault();
      startGame();
    }
  });

  // Canvas swipe / tap controls
  let touchStartX = null;
  canvas.addEventListener('pointerdown', e => {
    touchStartX = e.clientX;
  });
  canvas.addEventListener('pointerup', e => {
    if (!game.running || touchStartX === null) return;
    const dx = e.clientX - touchStartX;
    if (Math.abs(dx) > 22) {
      moveLane(dx > 0 ? 1 : -1);
    } else {
      const rect = canvas.getBoundingClientRect();
      const relX = e.clientX - rect.left;
      moveLane(relX < rect.width / 2 ? -1 : 1);
    }
    touchStartX = null;
  });
})();
