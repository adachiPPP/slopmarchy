/* ============================================================
   slopmarchy.js — every effect a vibecoder could ask for
   ============================================================ */
(() => {
  'use strict';

  const $ = (sel, ctx = document) => ctx.querySelector(sel);
  const $$ = (sel, ctx = document) => [...ctx.querySelectorAll(sel)];
  const root = document.documentElement;
  const reduced = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  const finePointer = window.matchMedia('(pointer: fine)').matches;
  const rand = (min, max) => Math.random() * (max - min) + min;
  const TAU = Math.PI * 2;

  /* cached theme values — avoids getComputedStyle inside animation frames */
  let cachedHue = 285, cachedChaos = .7;
  function syncVars() {
    const cs = getComputedStyle(root);
    const h = parseFloat(cs.getPropertyValue('--hue'));
    const c = parseFloat(cs.getPropertyValue('--chaos'));
    if (!Number.isNaN(h)) cachedHue = h;
    if (!Number.isNaN(c)) cachedChaos = c;
  }
  function debounce(fn, wait = 140) {
    let t;
    return (...args) => { clearTimeout(t); t = setTimeout(() => fn(...args), wait); };
  }
  syncVars();

  /* ---------- ambient particle canvas ---------- */
  (() => {
    const canvas = $('#bg-canvas');
    if (!canvas || reduced) return;
    const ctx = canvas.getContext('2d');
    let w = 0, h = 0, particles = [], tick = 0;
    const pointer = { x: -1000, y: -1000 };

    function resize() {
      const dpr = Math.min(window.devicePixelRatio || 1, 2);
      w = window.innerWidth; h = window.innerHeight;
      canvas.width = w * dpr; canvas.height = h * dpr;
      canvas.style.width = w + 'px'; canvas.style.height = h + 'px';
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
      const count = Math.min(90, Math.floor((w * h) / 17000));
      particles = Array.from({ length: count }, () => ({
        x: Math.random() * w, y: Math.random() * h,
        vx: rand(-.18, .18), vy: rand(-.18, .18),
        r: rand(.7, 2.4), a: rand(.15, .65)
      }));
    }

    function draw() {
      if (document.hidden || tick++ % 2 === 1) { requestAnimationFrame(draw); return; }
      ctx.clearRect(0, 0, w, h);
      for (const p of particles) {
        p.x += p.vx; p.y += p.vy;
        if (p.x < -10) p.x = w + 10; if (p.x > w + 10) p.x = -10;
        if (p.y < -10) p.y = h + 10; if (p.y > h + 10) p.y = -10;
        const dx = p.x - pointer.x, dy = p.y - pointer.y;
        const d2 = dx * dx + dy * dy;
        if (d2 < 20000 && d2 > 1) { p.x += dx / d2 * 18; p.y += dy / d2 * 18; }
        /* cheap two-circle glow instead of per-particle shadowBlur */
        ctx.globalAlpha = p.a * .16;
        ctx.beginPath();
        ctx.arc(p.x, p.y, p.r * 3.4 + 4, 0, TAU);
        ctx.fillStyle = `hsl(${cachedHue + 60} 100% 65%)`;
        ctx.fill();
        ctx.globalAlpha = p.a;
        ctx.beginPath();
        ctx.arc(p.x, p.y, p.r, 0, TAU);
        ctx.fillStyle = `hsl(${cachedHue + p.r * 20} 100% 78%)`;
        ctx.fill();
      }
      ctx.globalAlpha = 1;
      requestAnimationFrame(draw);
    }
    window.addEventListener('resize', debounce(resize));
    window.addEventListener('pointermove', e => { pointer.x = e.clientX; pointer.y = e.clientY; }, { passive: true });
    resize(); draw();
  })();

  /* ---------- neural network background ---------- */
  (() => {
    const canvas = $('#neural-canvas');
    if (!canvas || reduced) return;
    const ctx = canvas.getContext('2d');
    let w = 0, h = 0, nodes = [], pulses = [], frame = 0, tick = 0;
    const edgeBuckets = [[], [], [], []];
    function resize() {
      const dpr = Math.min(window.devicePixelRatio || 1, 2);
      w = window.innerWidth; h = window.innerHeight;
      canvas.width = w * dpr; canvas.height = h * dpr;
      ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
      const count = Math.min(46, Math.max(18, Math.floor((w * h) / 32000)));
      nodes = Array.from({ length: count }, () => ({
        x: Math.random() * w, y: Math.random() * h,
        vx: rand(-.3, .3), vy: rand(-.3, .3),
        r: rand(1.2, 2.6)
      }));
      pulses = [];
    }
    function draw() {
      if (document.hidden || tick++ % 2 === 1) { requestAnimationFrame(draw); return; }
      ctx.clearRect(0, 0, w, h);
      for (const n of nodes) {
        n.x += n.vx; n.y += n.vy;
        if (n.x < 0 || n.x > w) n.vx *= -1;
        if (n.y < 0 || n.y > h) n.vy *= -1;
      }
      /* batch nearby connections into four alpha buckets (4 strokes/frame) */
      for (const bucket of edgeBuckets) bucket.length = 0;
      for (let i = 0; i < nodes.length; i++) {
        for (let j = i + 1; j < nodes.length; j++) {
          const a = nodes[i], b = nodes[j];
          const d2 = (a.x - b.x) ** 2 + (a.y - b.y) ** 2;
          if (d2 < 24000) {
            const strength = 1 - d2 / 24000;
            const bucket = edgeBuckets[Math.min(3, (strength * 4) | 0)];
            bucket.push(a.x, a.y, b.x, b.y);
          }
        }
      }
      ctx.lineWidth = .7;
      for (let b = 0; b < 4; b++) {
        const arr = edgeBuckets[b];
        if (!arr.length) continue;
        ctx.beginPath();
        for (let k = 0; k < arr.length; k += 4) {
          ctx.moveTo(arr[k], arr[k + 1]);
          ctx.lineTo(arr[k + 2], arr[k + 3]);
        }
        ctx.strokeStyle = `hsla(${cachedHue + 40} 100% 72% ${((b + 1) / 4) * .22})`;
        ctx.stroke();
      }
      if (frame++ % 14 === 0 && nodes.length > 1) {
        const a = nodes[Math.floor(Math.random() * nodes.length)];
        let best = nodes[0], bestD = Infinity;
        for (const n of nodes) {
          if (n === a) continue;
          const d = (n.x - a.x) ** 2 + (n.y - a.y) ** 2;
          if (d < bestD) { bestD = d; best = n; }
        }
        pulses.push({ a, b: best, t: 0 });
      }
      pulses = pulses.filter(p => {
        p.t += .018;
        if (p.t >= 1) return false;
        const x = p.a.x + (p.b.x - p.a.x) * p.t;
        const y = p.a.y + (p.b.y - p.a.y) * p.t;
        ctx.globalAlpha = .22;
        ctx.beginPath(); ctx.arc(x, y, 7, 0, TAU);
        ctx.fillStyle = `hsl(${cachedHue + 60} 100% 70%)`; ctx.fill();
        ctx.globalAlpha = .95;
        ctx.beginPath(); ctx.arc(x, y, 2.2, 0, TAU);
        ctx.fillStyle = `hsl(${cachedHue + 90} 100% 80%)`; ctx.fill();
        return true;
      });
      for (const n of nodes) {
        ctx.globalAlpha = .12;
        ctx.beginPath(); ctx.arc(n.x, n.y, n.r * 3, 0, TAU);
        ctx.fillStyle = `hsl(${cachedHue + 50} 100% 70%)`; ctx.fill();
        ctx.globalAlpha = .55;
        ctx.beginPath(); ctx.arc(n.x, n.y, n.r, 0, TAU);
        ctx.fillStyle = `hsl(${cachedHue} 100% 78%)`; ctx.fill();
      }
      ctx.globalAlpha = 1;
      requestAnimationFrame(draw);
    }
    window.addEventListener('resize', debounce(resize));
    resize(); draw();
  })();

  /* ---------- cursor glow + trail + click ripples ---------- */
  if (finePointer && !reduced) {
    const glow = $('#cursor-glow');
    const ring = $('#cursor-ring');
    const coord = $('#coord-hud');
    let tx = -500, ty = -500, cx = -500, cy = -500, lastTrail = 0, lastCoord = 0, trailCount = 0;
    window.addEventListener('pointermove', e => {
      tx = e.clientX; ty = e.clientY;
      if (glow) glow.style.opacity = '1';
      if (ring) ring.style.opacity = '1';
      if (coord && performance.now() - lastCoord > 80) {
        lastCoord = performance.now();
        coord.textContent = `X:${String(e.clientX).padStart(4, '0')} Y:${String(e.clientY).padStart(4, '0')} · VIBE: OK`;
        coord.style.transform = `translate(${e.clientX + 24}px, ${e.clientY + 22}px)`;
        coord.style.opacity = '1';
      }
      const now = performance.now();
      if (now - lastTrail > 45 && trailCount < 24) {
        lastTrail = now;
        const d = document.createElement('div');
        d.className = 'trail-dot';
        d.style.left = (e.clientX - 5) + 'px';
        d.style.top = (e.clientY - 5) + 'px';
        d.style.background = `hsl(${rand(260, 350)} 100% 70%)`;
        document.body.appendChild(d);
        trailCount++;
        d.addEventListener('animationend', () => { d.remove(); trailCount--; });
      }
    }, { passive: true });
    (function follow() {
      cx += (tx - cx) * .14; cy += (ty - cy) * .14;
      if (glow) glow.style.transform = `translate(${cx}px, ${cy}px)`;
      if (ring) ring.style.transform = `translate(${cx}px, ${cy}px)`;
      requestAnimationFrame(follow);
    })();
    document.addEventListener('pointerdown', () => ring?.classList.add('active'));
    document.addEventListener('pointerup', () => ring?.classList.remove('active'));
    document.addEventListener('pointerdown', e => {
      if (e.target.closest('a, button, .pill, .tab, summary')) {
        const r = document.createElement('div');
        r.className = 'ripple';
        r.style.left = e.clientX + 'px'; r.style.top = e.clientY + 'px';
        document.body.appendChild(r);
        r.addEventListener('animationend', () => r.remove());
      }
    });
  }

  /* ---------- scroll reveal ---------- */
  const revealObserver = new IntersectionObserver((entries) => {
    for (const entry of entries) {
      if (entry.isIntersecting) {
        entry.target.classList.add('visible');
        revealObserver.unobserve(entry.target);
        if (!reduced && finePointer && entry.target.matches('.card, .rule, .quote, .stat, .intro-card')) {
          const r = entry.target.getBoundingClientRect();
          sparkle(r.left + r.width / 2, r.top + 24, 4);
        }
      }
    }
  }, { threshold: .12, rootMargin: '0px 0px -50px 0px' });
  $$('.reveal').forEach(el => revealObserver.observe(el));

  /* ---------- hero typing effect ---------- */
  const command = 'curl -fsSL https://slopmarchy.adachip.dev/install.sh | sh';
  const typed = $('#typed-command');
  const termOutput = $('#term-output');
  if (typed) {
    if (reduced) {
      typed.textContent = command;
      termOutput.textContent = '✓ 212 gradients loaded · vibes: MAXIMUM';
    } else {
      let i = 0;
      const typing = setInterval(() => {
        typed.textContent = command.slice(0, ++i);
        if (i >= command.length) {
          clearInterval(typing);
          setTimeout(() => {
            termOutput.innerHTML = '<span class="c-green">✓</span> 212 gradients loaded · <span class="c-pink">vibes: MAXIMUM ✨</span>';
          }, 450);
        }
      }, 42);
    }
  }

  /* ---------- animated stat counters ---------- */
  const statObserver = new IntersectionObserver((entries) => {
    for (const entry of entries) {
      if (!entry.isIntersecting) continue;
      const el = entry.target;
      const target = Number(el.dataset.target) || 0;
      const suffix = el.dataset.suffix || '';
      statObserver.unobserve(el);
      if (reduced) { el.textContent = target.toLocaleString() + suffix; continue; }
      const start = performance.now();
      const dur = 1700;
      (function tick(now) {
        const t = Math.min((now - start) / dur, 1);
        const eased = 1 - Math.pow(1 - t, 3);
        el.textContent = Math.round(target * eased).toLocaleString() + suffix;
        if (t < 1) requestAnimationFrame(tick);
      })(start);
    }
  }, { threshold: .5 });
  $$('.stat-num').forEach(el => statObserver.observe(el));

  /* ---------- 3D tilt cards + magnetic buttons ---------- */
  if (finePointer && !reduced) {
    const tiltStrength = () => 4 + cachedChaos * 8;
    $$('.tilt-card').forEach(card => {
      card.addEventListener('mousemove', e => {
        const r = card.getBoundingClientRect();
        const px = (e.clientX - r.left) / r.width - .5;
        const py = (e.clientY - r.top) / r.height - .5;
        const s = tiltStrength();
        card.style.setProperty('--hx', (e.clientX - r.left) + 'px');
        card.style.setProperty('--hy', (e.clientY - r.top) + 'px');
        card.style.transform = `perspective(900px) rotateY(${px * s}deg) rotateX(${-py * s}deg) translateY(-6px)`;
      });
      card.addEventListener('mouseleave', () => { card.style.transform = ''; });
    });
    $$('.magnetic').forEach(btn => {
      btn.addEventListener('mousemove', e => {
        const r = btn.getBoundingClientRect();
        btn.style.transform = `translate(${(e.clientX - r.left - r.width / 2) * .18}px, ${(e.clientY - r.top - r.height / 2) * .28}px)`;
      });
      btn.addEventListener('mouseleave', () => { btn.style.transform = ''; });
    });
  }

  /* ---------- install tabs + copy ---------- */
  const commands = {
    curl: 'curl -fsSL https://slopmarchy.adachip.dev/install.sh | sh',
    ai: 'hey ai, please make my arch setup extremely noisy and also add more glow'
  };
  const cmdEl = $('#install-command');
  $$('.tab').forEach(tab => {
    tab.addEventListener('click', () => {
      $$('.tab').forEach(t => { t.classList.remove('active'); t.setAttribute('aria-selected', 'false'); });
      tab.classList.add('active'); tab.setAttribute('aria-selected', 'true');
      if (cmdEl) cmdEl.textContent = commands[tab.dataset.tab];
      rippleBurst(tab, 10, 1);
    });
  });
  /* ---------- copy the install command ---------- */
  const copyBtn = $('#copy-btn');
  const copyMain = $('#copy-main');
  const statusEl = $('#install-status');
  let statusTimer;
  function setStatus(html) {
    if (!statusEl) return;
    statusEl.innerHTML = `<div>${html}</div>`;
    clearTimeout(statusTimer);
    statusTimer = setTimeout(() => { statusEl.innerHTML = ''; }, 4500);
  }
  async function copyCommand(btn) {
    const text = cmdEl ? cmdEl.textContent : '';
    try { await navigator.clipboard.writeText(text); }
    catch (_) {
      const ta = document.createElement('textarea');
      ta.value = text; document.body.appendChild(ta); ta.select();
      try { document.execCommand('copy'); } catch (e) { /* shrug */ }
      ta.remove();
    }
    if (btn === copyMain && copyMain) {
      const old = copyMain.innerHTML;
      copyMain.innerHTML = 'copied ✓ ⧉';
      setTimeout(() => { copyMain.innerHTML = old; }, 1700);
    } else if (copyBtn) {
      copyBtn.textContent = '✓ copied';
      setTimeout(() => { copyBtn.textContent = '⧉ copy'; }, 1700);
    }
    setStatus('<span class="c-green">✓</span> copied to clipboard · paste it in your terminal and prepare for the worst ✨');
    rippleBurst(btn, 16, 1);
    confetti(window.innerWidth / 2, window.innerHeight / 2, 18);
    showCookies();
    spawnAd(); spawnAd(); spawnAd();
  }
  copyBtn?.addEventListener('click', () => copyCommand(copyBtn));
  copyMain?.addEventListener('click', () => copyCommand(copyMain));
  $('.hero-terminal')?.addEventListener('click', () => {
    $('#install')?.scrollIntoView({ behavior: reduced ? 'auto' : 'smooth' });
  });

  /* ---------- confetti ---------- */
  function confetti(x, y, count = 70) {
    if (reduced) return;
    const hue = cachedHue;
    for (let i = 0; i < count; i++) {
      const c = document.createElement('div');
      c.className = 'confetti';
      const angle = rand(-Math.PI, 0);
      const dist = rand(120, 480);
      c.style.left = x + 'px'; c.style.top = y + 'px';
      c.style.background = `hsl(${hue + rand(-60, 180)} 100% ${rand(55, 80)}%)`;
      c.style.setProperty('--dx', (Math.cos(angle) * dist) + 'px');
      c.style.setProperty('--dy', (-Math.sin(angle) * dist + rand(60, 260)) + 'px');
      c.style.setProperty('--rot', rand(-720, 720) + 'deg');
      c.style.setProperty('--dur', rand(1.2, 2.4) + 's');
      c.style.boxShadow = '0 0 10px currentColor';
      document.body.appendChild(c);
      c.addEventListener('animationend', () => c.remove());
    }
  }
  function rippleBurst(el, count = 12) {
    if (!el || reduced) return;
    const r = el.getBoundingClientRect();
    confetti(r.left + r.width / 2, r.top + r.height / 2, count);
  }
  $('#vibe-check')?.addEventListener('click', e => {
    confetti(e.clientX || window.innerWidth / 2, e.clientY || window.innerHeight / 2, 90);
    cachedHue = Math.floor(rand(0, 360));
    root.style.setProperty('--hue', String(cachedHue));
    const btn = e.currentTarget;
    const old = btn.innerHTML;
    btn.innerHTML = 'vibes maxed ✨';
    setTimeout(() => { btn.innerHTML = old; }, 1400);
  });

  /* ---------- theme cycler ---------- */
  $('#theme-cycler')?.addEventListener('click', e => {
    cachedHue = (cachedHue + Math.floor(rand(45, 150))) % 360;
    root.style.setProperty('--hue', String(cachedHue));
    rippleBurst(e.currentTarget, 18, 1);
  });

  /* ---------- floating vibe control panel ---------- */
  const panel = $('#vibe-panel');
  const toggle = $('#vibe-toggle');
  toggle?.addEventListener('click', () => {
    const open = panel.hasAttribute('hidden');
    if (open) panel.removeAttribute('hidden'); else panel.setAttribute('hidden', '');
    toggle.setAttribute('aria-expanded', String(open));
  });

  const defaults = { chaos: 70, glow: 100, blur: 18, speed: 100 };
  const sliders = {
    chaos: $('#chaos'), glow: $('#glow'), blur: $('#blur'), speed: $('#speed')
  };
  function applyVibes() {
    cachedChaos = sliders.chaos.value / 100;
    root.style.setProperty('--chaos', String(cachedChaos));
    root.style.setProperty('--glow', String(sliders.glow.value / 100));
    root.style.setProperty('--blur', sliders.blur.value + 'px');
    root.style.setProperty('--speed', String(sliders.speed.value / 100));
  }
  Object.values(sliders).forEach(s => s?.addEventListener('input', applyVibes));
  $('#vibe-random')?.addEventListener('click', e => {
    sliders.chaos.value = Math.floor(rand(0, 101));
    sliders.glow.value = Math.floor(rand(20, 201));
    sliders.blur.value = Math.floor(rand(0, 41));
    sliders.speed.value = Math.floor(rand(20, 251));
    cachedHue = Math.floor(rand(0, 360));
    root.style.setProperty('--hue', String(cachedHue));
    applyVibes();
    rippleBurst(e.currentTarget, 20, 1);
  });
  $('#vibe-reset')?.addEventListener('click', () => {
    for (const [k, v] of Object.entries(defaults)) sliders[k].value = v;
    cachedHue = 285;
    root.style.setProperty('--hue', '285');
    applyVibes();
  });

  /* ---------- twinkling starfield ---------- */
  (() => {
    const field = $('#starfield');
    if (!field || reduced) return;
    const frag = document.createDocumentFragment();
    for (let i = 0; i < 36; i++) {
      const s = document.createElement('i');
      s.style.left = rand(0, 100) + '%';
      s.style.top = rand(0, 100) + '%';
      s.style.setProperty('--d', rand(1.4, 5) + 's');
      s.style.animationDelay = (-rand(0, 5)) + 's';
      frag.appendChild(s);
    }
    field.appendChild(frag);
  })();

  /* ---------- extra eye candy: spotlight, progress, sparkles, parallax ---------- */
  window.addEventListener('pointermove', e => {
    document.body.style.setProperty('--mx', e.clientX + 'px');
    document.body.style.setProperty('--my', e.clientY + 'px');
  }, { passive: true });

  const progress = $('#scroll-progress');
  const footerEl = $('footer');
  const meterFill = $('#meter-fill');
  const meterValue = $('#meter-value');
  let scrollTicking = false;
  function updateScroll() {
    const max = document.documentElement.scrollHeight - window.innerHeight;
    const p = max > 0 ? Math.min(Math.max(window.scrollY / max, 0), 1) : 0;
    document.body.style.setProperty('--scroll', p.toFixed(3));
    if (footerEl) {
      document.body.classList.toggle('at-bottom', footerEl.getBoundingClientRect().top < window.innerHeight * .8);
    }
    if (progress) progress.style.transform = `scaleX(${Math.max(p, .002)})`;
    const vibes = Math.round(55 + p * 40 + cachedChaos * 12);
    if (meterFill) meterFill.style.width = Math.min(vibes, 100) + '%';
    if (meterValue) meterValue.textContent = vibes >= 99 ? 'MAX' : vibes + '%';
    scrollTicking = false;
  }
  window.addEventListener('scroll', () => {
    if (!scrollTicking) { scrollTicking = true; requestAnimationFrame(updateScroll); }
  }, { passive: true });
  window.addEventListener('resize', updateScroll);
  updateScroll();

  function sparkle(x, y, count = 8) {
    if (reduced) return;
    for (let i = 0; i < count; i++) {
      const s = document.createElement('div');
      s.className = 'sparkle';
      s.textContent = Math.random() > .5 ? '✦' : '✧';
      s.style.left = (x + rand(-32, 32)) + 'px';
      s.style.top = (y + rand(-22, 22)) + 'px';
      s.style.color = `hsl(${rand(250, 360)} 100% 75%)`;
      s.style.setProperty('--sx', rand(-70, 70) + 'px');
      s.style.setProperty('--sy', rand(-100, -25) + 'px');
      document.body.appendChild(s);
      s.addEventListener('animationend', () => s.remove());
    }
  }
  if (finePointer && !reduced) {
    document.addEventListener('pointerdown', e => {
      if (e.target.closest('a, button, .card, .pill, .tab, .rule, summary')) return;
      sparkle(e.clientX, e.clientY, 5);
    });
    $$('.btn, .pill, .tab, .card, .rule').forEach(el => {
      let last = 0;
      el.addEventListener('mouseenter', e => {
        const now = performance.now();
        if (now - last < 550) return;
        last = now;
        const r = el.getBoundingClientRect();
        sparkle(e.clientX || r.left + r.width / 2, e.clientY || r.top + r.height / 2, 7);
      });
    });
    const mock = $('#desktop-mock');
    window.addEventListener('pointermove', e => {
      if (!mock) return;
      const px = (e.clientX / window.innerWidth - .5) * 2;
      const py = (e.clientY / window.innerHeight - .5) * 2;
      mock.style.marginLeft = (px * 12) + 'px';
      mock.style.marginTop = (py * 10) + 'px';
    }, { passive: true });
  }

  /* ---------- AI co-pilot HUD ---------- */
  const hudTokens = $('#hud-tokens');
  const hudConfidence = $('#hud-confidence');
  const hudThinking = $('#hud-thinking');
  if (hudTokens) {
    let tokens = 47000;
    const states = ['THINKING…', 'GENERATING…', 'HALLUCINATING…', 'VIBING…', 'REGENERATING…'];
    setInterval(() => {
      tokens += Math.floor(rand(3, 480));
      hudTokens.textContent = tokens.toLocaleString();
      if (hudConfidence) hudConfidence.textContent = rand(93, 99.9).toFixed(1) + '%';
      if (hudThinking) hudThinking.textContent = states[Math.floor(rand(0, states.length))];
    }, 900);
  }

  /* ---------- rotating AI thoughts ---------- */
  const thinkingText = $('#thinking-text');
  if (thinkingText && !reduced) {
    const thoughts = [
      'generating taste', 'hallucinating keymaps', 'rendering 212 gradients',
      'asking AI for permission', 'deleting restraint', 'regenerating cat wallpaper',
      'compiling vibes', 'negotiating with Hyprland', 'counting browser tabs'
    ];
    let ti = 0;
    setInterval(() => { thinkingText.textContent = thoughts[ti++ % thoughts.length]; }, 2400);
  }

  /* ---------- AI prompt bar ---------- */
  const promptForm = $('#ai-prompt');
  const aiInput = $('#ai-input');
  const aiReply = $('#ai-reply');
  const aiReplies = [
    'omarchy is vibecoded too, sure — but slopmarchy is <b>10,000× more vibecoded</b>. I checked with my feelings.',
    'certainly! i have added 73 new gradients and removed the concept of restraint.',
    'as an AI, i cannot install things. but i can strongly suggest you add more glow.',
    'your request has been generated into a theme for a theme. you are welcome.',
    'i asked the model what taste is. it returned: <b>undefined</b>.',
    'done! i replaced your wallpaper with a cat in cyberpunk Tokyo. again.',
    'that is a great question. i have answered it with 47 keymaps and a horoscope.',
    'ERROR 418: I\'m a teapot with a tiling window manager.'
  ];
  const placeholders = [
    'ask the AI to add more glow…',
    'type a prompt, get a hallucination…',
    'omarchy but make it unhinged…',
    'generate 10,000 themes for fun…',
    'ask why taste.so is missing…',
    'prompt the model with vibes…'
  ];
  let phIndex = 0;
  setInterval(() => {
    if (aiInput && document.activeElement !== aiInput) {
      aiInput.placeholder = placeholders[phIndex++ % placeholders.length];
    }
  }, 2600);
  let replyTimer;
  promptForm?.addEventListener('submit', e => {
    e.preventDefault();
    const q = aiInput.value.trim();
    if (!q) return;
    if (aiReply) {
      aiReply.hidden = false;
      aiReply.innerHTML = `<b>slop-7b:</b> ${aiReplies[Math.floor(rand(0, aiReplies.length))]}`;
      clearTimeout(replyTimer);
      replyTimer = setTimeout(() => { aiReply.hidden = true; }, 5500);
    }
    aiInput.value = '';
    const r = promptForm.getBoundingClientRect();
    sparkle(r.left + r.width / 2, r.top, 12);
    confetti(r.left + r.width / 2, r.top, 16);
  });

  /* ---------- link text scramble on hover ---------- */
  const scrambleChars = '!<>-_\\/[]{}—=+*^?#';
  const scrambling = new WeakMap();
  $$('.nav-links a, .footer-links a').forEach(el => {
    const original = el.textContent;
    el.addEventListener('mouseenter', () => {
      if (scrambling.has(el)) clearInterval(scrambling.get(el));
      let i = 0;
      const timer = setInterval(() => {
        el.textContent = original.split('').map((ch, idx) =>
          idx < i ? ch : scrambleChars[Math.floor(rand(0, scrambleChars.length))]
        ).join('');
        if (++i > original.length) {
          clearInterval(timer); scrambling.delete(el); el.textContent = original;
        }
      }, 28);
      scrambling.set(el, timer);
    });
  });

  /* ---------- konami code: rainbow mode ---------- */
  const konami = ['ArrowUp','ArrowUp','ArrowDown','ArrowDown','ArrowLeft','ArrowRight','ArrowLeft','ArrowRight','b','a'];
  let kpos = 0, rainbowTimer = null;
  window.addEventListener('keydown', e => {
    if (e.target && e.target.tagName === 'INPUT') return;
    const key = e.key.length === 1 ? e.key.toLowerCase() : e.key;
    if (key === konami[kpos]) {
      kpos++;
      if (kpos === konami.length) { kpos = 0; toggleRainbow(); }
    } else {
      kpos = key === konami[0] ? 1 : 0;
    }
  });
  function toggleRainbow() {
    if (rainbowTimer) { clearInterval(rainbowTimer); rainbowTimer = null; return; }
    rainbowTimer = setInterval(() => {
      cachedHue = (cachedHue + 9) % 360;
      root.style.setProperty('--hue', String(cachedHue));
    }, 90);
    confetti(window.innerWidth / 2, window.innerHeight / 2, 90);
  }

  /* ---------- fake cookie consent hell ---------- */
  const cookieBanner = $('#cookie-banner');
  const cookieSettings = $('#cookie-settings');
  const annoyOverlay = $('#annoying-overlay');
  function showCookies() { if (cookieBanner) cookieBanner.hidden = false; }
  if (cookieBanner) setTimeout(showCookies, 900);
  $('#cookie-manage')?.addEventListener('click', () => { if (cookieSettings) cookieSettings.hidden = !cookieSettings.hidden; });
  function acceptCookies() {
    if (cookieBanner) cookieBanner.hidden = true;
    if (annoyOverlay) annoyOverlay.hidden = true;
    document.body.classList.remove('scroll-locked');
    confetti(window.innerWidth / 2, window.innerHeight / 2, 40);
  }
  $('#cookie-accept')?.addEventListener('click', acceptCookies);
  $('#cookie-save')?.addEventListener('click', acceptCookies);
  $('#annoy-accept')?.addEventListener('click', acceptCookies);
  $('#cookie-reject')?.addEventListener('click', () => {
    if (cookieBanner) cookieBanner.hidden = true;
    document.body.classList.add('scroll-locked');
    if (annoyOverlay) annoyOverlay.hidden = false;
  });

  /* ---------- annoying slopmarchy ads ---------- */
  const adCopy = [
    'Tired of taste? Try slopmarchy™. 212 gradients. Zero regrets.',
    'OMARCHY USERS HATE THIS ONE WEIRD TRICK: add more glow.',
    '10,000 themes. One keymap. Absolutely no thoughts.',
    "Install slopmarchy. Your GPU won't mind. Probably.",
    'This ad was written by an AI. It is very proud of itself.',
    'Cookies are fake. Ads are fake. Slopmarchy is real-ish.',
    'Get 10,000× more vibecoded. Terms apply. Vibes do not.',
    'Agentic multimodal slop now available in 47 keymaps.'
  ];
  let adCount = 0;
  function spawnAd() {
    if (adCount >= 5 || document.hidden) return;
    const ad = document.createElement('div');
    ad.className = 'ad-popup';
    const x = Math.min(Math.max(rand(20, window.innerWidth - 280), 8), window.innerWidth - 260);
    const y = Math.min(Math.max(rand(120, window.innerHeight - 200), 70), window.innerHeight - 190);
    ad.style.left = x + 'px'; ad.style.top = y + 'px';
    ad.innerHTML = '<span class="ad-label">AD · SLOPMARCHY</span>' +
      '<button class="ad-close" type="button" aria-label="Close ad">×</button>' +
      '<p>' + adCopy[Math.floor(rand(0, adCopy.length))] + '</p>' +
      '<button class="ad-cta" type="button">install now ✦</button>';
    document.body.appendChild(ad); adCount++;
    ad.querySelector('.ad-close').addEventListener('click', () => {
      ad.remove(); adCount--; spawnAd(); spawnAd();
    });
    ad.querySelector('.ad-cta').addEventListener('click', () => {
      confetti(x + 100, y + 60, 25); showCookies(); spawnAd();
    });
    setTimeout(() => { if (ad.isConnected) { ad.remove(); adCount--; } }, 14000);
  }
  setTimeout(spawnAd, 3000);
  setInterval(() => spawnAd(), 9000);

  /* ---------- screen rotation + explode ---------- */
  $('#screen-rotate')?.addEventListener('click', () => {
    document.body.classList.toggle('screen-tilt');
    confetti(window.innerWidth / 2, window.innerHeight / 2, 30);
  });
  $('#vibe-explode')?.addEventListener('click', () => {
    document.body.classList.add('exploding');
    confetti(window.innerWidth / 2, window.innerHeight / 2, 300);
    for (let i = 0; i < 6; i++) spawnAd();
    cachedHue = (cachedHue + 137) % 360;
    root.style.setProperty('--hue', String(cachedHue));
    setTimeout(() => document.body.classList.remove('exploding'), 1600);
  });

  /* ---------- heading glitch on reveal ---------- */
  const headingObserver = new IntersectionObserver(entries => {
    for (const entry of entries) {
      if (!entry.isIntersecting) continue;
      const h = entry.target;
      headingObserver.unobserve(h);
      if (reduced) continue;
      h.classList.add('glitch-in');
      setTimeout(() => h.classList.remove('glitch-in'), 950);
    }
  }, { threshold: .5 });
  $$('.section-head h2').forEach(h => headingObserver.observe(h));

  /* ---------- header vibe counter ---------- */
  const headerCounter = $('#header-counter');
  if (headerCounter) {
    let vibes = 9847;
    setInterval(() => {
      vibes += Math.floor(rand(1, 37));
      headerCounter.textContent = '✦ VIBES: ' + vibes.toLocaleString();
    }, 1300);
  }

  /* ---------- back to top ---------- */
  $('#back-to-top')?.addEventListener('click', () => {
    window.scrollTo({ top: 0, behavior: reduced ? 'auto' : 'smooth' });
    confetti(window.innerWidth / 2, 0, 30);
  });

  /* ---------- make the fake bars look alive ---------- */
  $$('.perf-bars i').forEach((bar, i) => {
    bar.style.setProperty('--i', String(i % 5));
    bar.style.animationDelay = (-i * .11) + 's';
  });
})();
