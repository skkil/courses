// Calculus course explorers (MATH 110). Each <div class="explorer" data-explorer="NAME">
// on a page gets an interactive figure: newton, rearrange, taylor, fourier.
// Every explorer has "Save PNG" and "Copy settings", the static stand-ins for the
// course workspace's "Save frame". No dependencies; runs in any modern browser.
(function () {
  "use strict";
  const C = { a: "#2f6fb2", b: "#d9822b", c: "#3a9a5b", ink: "#1d2430", mute: "#8a93a3", grid: "#e6e9ef", bad: "#c0392b" };

  function el(tag, attrs, kids) {
    const e = document.createElement(tag);
    for (const k in attrs || {}) {
      if (k === "text") e.textContent = attrs[k];
      else if (k.startsWith("on")) e.addEventListener(k.slice(2), attrs[k]);
      else e.setAttribute(k, attrs[k]);
    }
    (kids || []).forEach((c) => e.appendChild(c));
    return e;
  }

  // A canvas sized for crisp drawing at the device's pixel ratio. Logical size w x h.
  function makeCanvas(w, h) {
    const cv = el("canvas", { width: String(w * 2), height: String(h * 2), "aria-label": "figure" });
    const ctx = cv.getContext("2d");
    ctx.scale(2, 2);
    return { cv, ctx, w, h };
  }

  function slider(label, min, max, step, value, onInput, fmt) {
    const out = el("output", { text: (fmt || String)(value) });
    const inp = el("input", { type: "range", min: String(min), max: String(max), step: String(step), value: String(value) });
    inp.addEventListener("input", () => { out.textContent = (fmt || String)(+inp.value); onInput(+inp.value); });
    return { node: el("label", {}, [document.createTextNode(label), inp, out]), input: inp, out };
  }

  function select(label, options, value, onChange) {
    const s = el("select", {}, options.map(([v, t]) => { const o = el("option", { value: v, text: t }); if (v === value) o.selected = true; return o; }));
    s.addEventListener("change", () => onChange(s.value));
    return el("label", {}, [document.createTextNode(label), s]);
  }

  function saveButtons(name, canvases, settings) {
    const msg = el("span", { class: "small muted" });
    const png = el("button", { type: "button", text: "Save PNG", onclick: () => {
      const list = canvases();
      const H = Math.max(...list.map((c) => c.height)), W = list.reduce((s, c) => s + c.width, 0);
      const out = document.createElement("canvas"); out.width = W; out.height = H;
      const o = out.getContext("2d"); o.fillStyle = "#fff"; o.fillRect(0, 0, W, H);
      let x = 0; for (const c of list) { o.drawImage(c, x, 0); x += c.width; }
      const a = el("a", { href: out.toDataURL("image/png"), download: `${name}.png` }); document.body.appendChild(a); a.click(); a.remove();
    } });
    const copy = el("button", { type: "button", text: "Copy settings", onclick: async () => {
      const text = JSON.stringify({ explorer: name, ...settings() }, null, 2);
      try { await navigator.clipboard.writeText(text); msg.textContent = "Settings copied."; }
      catch { msg.textContent = text; }
    } });
    return [png, copy, msg];
  }

  function axes(ctx, w, h, X, Y, tx, ty) {
    // X, Y: [min, max]; draws grid lines at integers and the axes.
    ctx.fillStyle = "#fff"; ctx.fillRect(0, 0, w, h);
    ctx.lineWidth = 1; ctx.strokeStyle = C.grid;
    for (let i = Math.ceil(X[0]); i <= X[1]; i++) { ctx.beginPath(); ctx.moveTo(tx(i), 0); ctx.lineTo(tx(i), h); ctx.stroke(); }
    for (let j = Math.ceil(Y[0]); j <= Y[1]; j++) { ctx.beginPath(); ctx.moveTo(0, ty(j)); ctx.lineTo(w, ty(j)); ctx.stroke(); }
    ctx.strokeStyle = C.mute;
    if (Y[0] <= 0 && Y[1] >= 0) { ctx.beginPath(); ctx.moveTo(0, ty(0)); ctx.lineTo(w, ty(0)); ctx.stroke(); }
    if (X[0] <= 0 && X[1] >= 0) { ctx.beginPath(); ctx.moveTo(tx(0), 0); ctx.lineTo(tx(0), h); ctx.stroke(); }
  }
  const scaler = (a0, a1, b0, b1) => (v) => b0 + ((v - a0) / (a1 - a0)) * (b1 - b0);
  function label(ctx, text, x, y, color, align) { ctx.font = "13px system-ui, sans-serif"; ctx.fillStyle = color || C.ink; ctx.textAlign = align || "left"; ctx.fillText(text, x, y); }

  // ---------- V4: Newton's method for z^3 = 1 ----------
  function newton(root) {
    const s = { cx: 0, cy: 0, width: 4, iters: 40 };
    const { cv, ctx, w, h } = makeCanvas(640, 440);
    const roots = [[1, 0], [-0.5, Math.sqrt(3) / 2], [-0.5, -Math.sqrt(3) / 2]];
    const rgb = [[47, 111, 178], [217, 130, 43], [58, 154, 91]];
    function draw() {
      const W = w * 2, H = h * 2, img = ctx.createImageData(W, H), d = img.data;
      const sc = s.width / W, x0 = s.cx - s.width / 2, y1 = s.cy + (H * sc) / 2;
      for (let py = 0; py < H; py++) for (let px = 0; px < W; px++) {
        let x = x0 + px * sc, y = y1 - py * sc, k = 0, hit = -1;
        for (; k < s.iters; k++) {
          // N(z) = (2 z^3 + 1) / (3 z^2)
          const x2 = x * x - y * y, y2 = 2 * x * y;           // z^2
          const x3 = x2 * x - y2 * y, y3 = x2 * y + y2 * x;   // z^3
          const nr = 2 * x3 + 1, ni = 2 * y3, dr = 3 * x2, di = 3 * y2, dd = dr * dr + di * di;
          if (dd === 0) break;
          x = (nr * dr + ni * di) / dd; y = (ni * dr - nr * di) / dd;
          for (let r = 0; r < 3; r++) { const ex = x - roots[r][0], ey = y - roots[r][1]; if (ex * ex + ey * ey < 1e-6) { hit = r; break; } }
          if (hit >= 0) break;
        }
        const i = 4 * (py * W + px);
        if (hit < 0) { d[i] = d[i + 1] = d[i + 2] = 20; }
        else { const f = 0.35 + 0.65 * Math.pow(1 - k / s.iters, 3); d[i] = rgb[hit][0] * f + 255 * (1 - f) * 0.15; d[i + 1] = rgb[hit][1] * f + 255 * (1 - f) * 0.15; d[i + 2] = rgb[hit][2] * f + 255 * (1 - f) * 0.15; }
        d[i + 3] = 255;
      }
      ctx.setTransform(1, 0, 0, 1, 0, 0); ctx.putImageData(img, 0, 0); ctx.setTransform(2, 0, 0, 2, 0, 0);
      for (const r of roots) { const px = (r[0] - x0) / sc / 2, py = (y1 - r[1]) / sc / 2; ctx.fillStyle = "#fff"; ctx.beginPath(); ctx.arc(px, py, 4, 0, 7); ctx.fill(); ctx.strokeStyle = C.ink; ctx.stroke(); }
      info.textContent = `Centre ${s.cx.toFixed(5)} + ${s.cy.toFixed(5)}i, width ${s.width.toPrecision(3)}. Click to zoom in at a point, shift-click to zoom out.`;
    }
    cv.addEventListener("click", (e) => {
      const r = cv.getBoundingClientRect(), fx = (e.clientX - r.left) / r.width, fy = (e.clientY - r.top) / r.height;
      s.cx = s.cx + (fx - 0.5) * s.width; s.cy = s.cy - (fy - 0.5) * s.width * (h / w);
      s.width *= e.shiftKey ? 2 : 0.5; draw();
    });
    const info = el("p", { class: "small muted" });
    const it = slider("Iterations", 10, 120, 5, s.iters, (v) => { s.iters = v; draw(); });
    const reset = el("button", { type: "button", text: "Reset view", onclick: () => { Object.assign(s, { cx: 0, cy: 0, width: 4 }); draw(); } });
    root.append(el("p", { class: "small" , text: "Newton's method for z³ = 1. Colour: the root each starting point reaches; darker means more steps; black means no root within the step limit." }), cv,
      el("div", { class: "ctl" }, [it.node, reset, ...saveButtons("newton", () => [cv], () => ({ ...s }))]), info);
    draw();
  }

  // ---------- V8: rearranging the alternating harmonic series ----------
  function rearrange(root) {
    const s = { mode: "target", target: 1.5, p: 2, q: 1, terms: 400 };
    const { cv, ctx, w, h } = makeCanvas(640, 360);
    function sequence() {
      const out = []; let pos = 1, neg = 2, sum = 0;
      if (s.mode === "target") {
        while (out.length < s.terms) { if (sum <= s.target) { sum += 1 / pos; pos += 2; } else { sum -= 1 / neg; neg += 2; } out.push(sum); }
      } else {
        while (out.length < s.terms) {
          for (let i = 0; i < s.p && out.length < s.terms; i++) { sum += 1 / pos; pos += 2; out.push(sum); }
          for (let i = 0; i < s.q && out.length < s.terms; i++) { sum -= 1 / neg; neg += 2; out.push(sum); }
        }
      }
      return out;
    }
    function draw() {
      const seq = sequence(), orig = []; let t = 0; for (let n = 1; n <= s.terms; n++) { t += (n % 2 ? 1 : -1) / n; orig.push(t); }
      const all = seq.concat(orig, [s.mode === "target" ? s.target : 0]);
      const Y = [Math.min(0, Math.floor(Math.min(...all))), Math.ceil(Math.max(...all) + 0.2)], X = [0, s.terms];
      const tx = scaler(X[0], X[1], 40, w - 10), ty = scaler(Y[0], Y[1], h - 30, 14);
      axes(ctx, w, h, [0, 0], Y, tx, ty);
      for (let j = Math.ceil(Y[0]); j <= Y[1]; j++) label(ctx, String(j), 32, ty(j) + 4, C.mute, "right");
      label(ctx, `n = ${s.terms}`, w - 10, h - 10, C.mute, "right");
      const line = (arr, color, lw) => { ctx.strokeStyle = color; ctx.lineWidth = lw; ctx.beginPath(); arr.forEach((v, i) => (i ? ctx.lineTo(tx(i + 1), ty(v)) : ctx.moveTo(tx(1), ty(v)))); ctx.stroke(); };
      ctx.setLineDash([5, 4]); ctx.strokeStyle = C.mute; ctx.lineWidth = 1;
      ctx.beginPath(); ctx.moveTo(tx(0), ty(Math.LN2)); ctx.lineTo(tx(s.terms), ty(Math.LN2)); ctx.stroke();
      if (s.mode === "target") { ctx.strokeStyle = C.b; ctx.beginPath(); ctx.moveTo(tx(0), ty(s.target)); ctx.lineTo(tx(s.terms), ty(s.target)); ctx.stroke(); }
      ctx.setLineDash([]);
      line(orig, "#b9c0cc", 1.2); line(seq, C.a, 1.6);
      label(ctx, "original order → ln 2", 46, ty(Math.LN2) - 6, C.mute);
      const last = seq[seq.length - 1];
      info.textContent = `Partial sum after ${s.terms} terms: ${last.toFixed(5)}` + (s.mode === "pattern" ? `. Formula ln 2 + ½ ln(p/q) = ${(Math.LN2 + 0.5 * Math.log(s.p / s.q)).toFixed(5)}.` : `. Target ${s.target}.`);
    }
    const info = el("p", { class: "small muted" });
    const tg = slider("Target", -2, 3, 0.05, s.target, (v) => { s.target = v; draw(); }, (v) => v.toFixed(2));
    const pp = slider("p", 1, 6, 1, s.p, (v) => { s.p = v; draw(); });
    const qq = slider("q", 1, 6, 1, s.q, (v) => { s.q = v; draw(); });
    const nn = slider("Terms", 50, 3000, 50, s.terms, (v) => { s.terms = v; draw(); });
    const sync = () => { tg.node.style.display = s.mode === "target" ? "" : "none"; pp.node.style.display = qq.node.style.display = s.mode === "pattern" ? "" : "none"; };
    root.append(el("p", { class: "small", text: "Blue: partial sums of the rearranged series 1 − 1/2 + 1/3 − … . Grey: the original order. Target mode chases a number; pattern mode takes p positive terms, then q negative terms, repeatedly." }), cv,
      el("div", { class: "ctl" }, [select("Mode", [["target", "Hit a target"], ["pattern", "p positive, q negative"]], s.mode, (v) => { s.mode = v; sync(); draw(); }), tg.node, pp.node, qq.node, nn.node, ...saveButtons("rearrange", () => [cv], () => ({ ...s }))]), info);
    sync(); draw();
  }

  // ---------- V9: Taylor polynomials of 1/(1+x^2) and the complex disk ----------
  function taylor(root) {
    const s = { degree: 10, centre: 0 };
    const L = makeCanvas(420, 340), R = makeCanvas(300, 340);
    // Coefficient of (x-a)^k is -Im(1/(i-a)^(k+1)).
    function coeffs(a, n) {
      const out = []; const dr = -a, di = 1, m = dr * dr + di * di; // 1/(i-a) = conj/|.|^2
      let ur = dr / m, ui = -di / m, pr = ur, pi = ui;
      for (let k = 0; k <= n; k++) { out.push(-pi); const nr = pr * ur - pi * ui, ni = pr * ui + pi * ur; pr = nr; pi = ni; }
      return out;
    }
    function draw() {
      const { ctx, w, h } = L, X = [-3, 3], Y = [-1, 2], tx = scaler(X[0], X[1], 0, w), ty = scaler(Y[0], Y[1], h, 0);
      axes(ctx, w, h, X, Y, tx, ty);
      const rad = Math.sqrt(1 + s.centre * s.centre);
      ctx.fillStyle = "rgba(47,111,178,0.08)"; ctx.fillRect(tx(s.centre - rad), 0, tx(s.centre + rad) - tx(s.centre - rad), h);
      const plot = (f, color, lw) => { ctx.strokeStyle = color; ctx.lineWidth = lw; ctx.beginPath(); let pen = false;
        for (let px = 0; px <= w; px++) { const x = X[0] + (px / w) * (X[1] - X[0]), y = f(x); if (!isFinite(y) || y > 50 || y < -50) { pen = false; continue; } pen ? ctx.lineTo(px, ty(y)) : ctx.moveTo(px, ty(y)); pen = true; } ctx.stroke(); };
      plot((x) => 1 / (1 + x * x), C.ink, 2);
      const c = coeffs(s.centre, s.degree);
      plot((x) => { let v = 0; for (let k = c.length - 1; k >= 0; k--) v = v * (x - s.centre) + c[k]; return v; }, C.b, 1.8);
      ctx.fillStyle = C.b; ctx.beginPath(); ctx.arc(tx(s.centre), ty(1 / (1 + s.centre * s.centre)), 3.5, 0, 7); ctx.fill();
      label(ctx, "real line: f(x) = 1/(1+x²) and its Taylor polynomial", 8, 16, C.ink);
      const r = R, Z = [-3, 3], sx = scaler(Z[0], Z[1], 0, r.w);
      const syy = (v) => (r.h / 2) - (v / 3) * (r.w / 2);
      axes(r.ctx, r.w, r.h, Z, [-3.4, 3.4], sx, syy);
      r.ctx.fillStyle = "rgba(47,111,178,0.15)"; r.ctx.strokeStyle = C.a; r.ctx.lineWidth = 1.5;
      r.ctx.beginPath(); r.ctx.arc(sx(s.centre), syy(0), (rad / 3) * (r.w / 2), 0, 7); r.ctx.fill(); r.ctx.stroke();
      for (const y of [1, -1]) { r.ctx.strokeStyle = C.bad; r.ctx.lineWidth = 2; const px = sx(0), py = syy(y); r.ctx.beginPath(); r.ctx.moveTo(px - 5, py - 5); r.ctx.lineTo(px + 5, py + 5); r.ctx.moveTo(px - 5, py + 5); r.ctx.lineTo(px + 5, py - 5); r.ctx.stroke(); }
      label(r.ctx, "i", sx(0) + 8, syy(1) + 4, C.bad); label(r.ctx, "−i", sx(0) + 8, syy(-1) + 4, C.bad);
      r.ctx.fillStyle = C.b; r.ctx.beginPath(); r.ctx.arc(sx(s.centre), syy(0), 3.5, 0, 7); r.ctx.fill();
      label(r.ctx, "complex plane: poles and disk of convergence", 8, 16, C.ink);
      info.textContent = `Centre a = ${s.centre.toFixed(2)}, degree ${s.degree}. Radius of convergence √(1 + a²) = ${rad.toFixed(4)}: the distance from a to the poles ±i.`;
    }
    const info = el("p", { class: "small muted" });
    const dg = slider("Degree", 0, 40, 1, s.degree, (v) => { s.degree = v; draw(); });
    const ce = slider("Centre a", -2, 2, 0.05, s.centre, (v) => { s.centre = v; draw(); }, (v) => v.toFixed(2));
    const wrap = el("div", { style: "display:flex;gap:8px;flex-wrap:wrap" }, [
      el("div", { style: "flex:1 1 340px;min-width:0" }, [L.cv]), el("div", { style: "flex:1 1 240px;min-width:0" }, [R.cv])]);
    root.append(el("p", { class: "small", text: "Black: the function. Orange: its Taylor polynomial at the centre. Shaded: the interval and disk where the Taylor series converges." }), wrap,
      el("div", { class: "ctl" }, [dg.node, ce.node, ...saveButtons("taylor", () => [L.cv, R.cv], () => ({ ...s }))]), info);
    draw();
  }

  // ---------- V10: Fourier sums, the Gibbs overshoot, and epicycles ----------
  function fourier(root) {
    const s = { mode: "square", terms: 10, playing: true };
    const { cv, ctx, w, h } = makeCanvas(640, 380);
    // Epicycle target: the outline of a square, sampled at M points, then its DFT.
    const M = 256, pts = [];
    for (let j = 0; j < M; j++) { const u = (4 * j) / M, side = Math.floor(u), f = u - side;
      const p = [[-1 + 2 * f, -1], [1, -1 + 2 * f], [1 - 2 * f, 1], [-1, 1 - 2 * f]][side]; pts.push(p); }
    const coef = [];
    for (let k = -M / 2; k < M / 2; k++) { let re = 0, im = 0;
      for (let j = 0; j < M; j++) { const a = (-2 * Math.PI * k * j) / M; re += pts[j][0] * Math.cos(a) - pts[j][1] * Math.sin(a); im += pts[j][0] * Math.sin(a) + pts[j][1] * Math.cos(a); }
      coef.push({ k, re: re / M, im: im / M, r: Math.hypot(re, im) / M }); }
    coef.sort((p, q) => q.r - p.r);
    let t = 0, trail = [], raf = 0;
    function square() {
      const X = [-Math.PI, Math.PI], Y = [-1.5, 1.5], tx = scaler(X[0], X[1], 10, w - 10), ty = scaler(Y[0], Y[1], h - 20, 20);
      axes(ctx, w, h, [0, 0], [-1, 1], tx, ty);
      const S = (x) => { let v = 0; for (let k = 1; k <= s.terms; k++) { const n = 2 * k - 1; v += Math.sin(n * x) / n; } return (4 / Math.PI) * v; };
      ctx.strokeStyle = C.ink; ctx.lineWidth = 1.5; ctx.beginPath(); ctx.moveTo(tx(-Math.PI), ty(-1)); ctx.lineTo(tx(0), ty(-1)); ctx.moveTo(tx(0), ty(1)); ctx.lineTo(tx(Math.PI), ty(1)); ctx.stroke();
      ctx.strokeStyle = C.a; ctx.lineWidth = 1.6; ctx.beginPath();
      for (let px = 0; px <= w - 20; px++) { const x = X[0] + (px / (w - 20)) * (X[1] - X[0]); const y = S(x); px ? ctx.lineTo(tx(x), ty(y)) : ctx.moveTo(tx(x), ty(y)); } ctx.stroke();
      let mx = -Infinity, at = 0; for (let i = 1; i <= 4000; i++) { const x = (i / 4000) * (Math.PI / 2); const y = S(x); if (y > mx) { mx = y; at = x; } }
      ctx.setLineDash([4, 4]); ctx.strokeStyle = C.b; ctx.beginPath(); ctx.moveTo(tx(0), ty(mx)); ctx.lineTo(tx(Math.PI), ty(mx)); ctx.stroke(); ctx.setLineDash([]);
      label(ctx, `peak ${mx.toFixed(4)}`, tx(Math.PI) - 4, ty(mx) - 6, C.b, "right");
      info.textContent = `${s.terms} odd harmonics. Highest value ${mx.toFixed(4)} at x = ${at.toFixed(4)}: an overshoot of ${(mx - 1).toFixed(4)}, or ${(((mx - 1) / 2) * 100).toFixed(2)}% of the jump of 2.`;
    }
    function epicycles() {
      ctx.fillStyle = "#fff"; ctx.fillRect(0, 0, w, h);
      const sc = 120, ox = w / 2, oy = h / 2; let x = 0, y = 0;
      const used = coef.slice(0, s.terms);
      for (const c of used) { const a = c.k * t, nx = x + c.re * Math.cos(a) - c.im * Math.sin(a), ny = y + c.re * Math.sin(a) + c.im * Math.cos(a);
        ctx.strokeStyle = "rgba(29,36,48,0.18)"; ctx.lineWidth = 1; ctx.beginPath(); ctx.arc(ox + x * sc, oy - y * sc, c.r * sc, 0, 7); ctx.stroke();
        ctx.strokeStyle = "rgba(29,36,48,0.55)"; ctx.beginPath(); ctx.moveTo(ox + x * sc, oy - y * sc); ctx.lineTo(ox + nx * sc, oy - ny * sc); ctx.stroke(); x = nx; y = ny; }
      trail.push([x, y]); if (trail.length > 600) trail.shift();
      ctx.strokeStyle = "#cfd5df"; ctx.lineWidth = 1; ctx.strokeRect(ox - sc, oy - sc, 2 * sc, 2 * sc);
      ctx.strokeStyle = C.a; ctx.lineWidth = 2; ctx.beginPath(); trail.forEach((p, i) => (i ? ctx.lineTo(ox + p[0] * sc, oy - p[1] * sc) : ctx.moveTo(ox + p[0] * sc, oy - p[1] * sc))); ctx.stroke();
      info.textContent = `${s.terms} circles, the largest first. Grey square: the curve being drawn.`;
    }
    function frame() { if (s.mode !== "epicycles" || !s.playing) { raf = 0; return; } t += (2 * Math.PI) / 600; epicycles(); raf = requestAnimationFrame(frame); }
    function draw() { if (s.mode === "square") square(); else { trail = []; if (!raf && s.playing) raf = requestAnimationFrame(frame); else epicycles(); } }
    const info = el("p", { class: "small muted" });
    const nt = slider("Terms", 1, 120, 1, s.terms, (v) => { s.terms = v; draw(); });
    const play = el("button", { type: "button", text: "Pause", onclick: () => { s.playing = !s.playing; play.textContent = s.playing ? "Pause" : "Play"; if (s.playing) draw(); } });
    const sync = () => { play.style.display = s.mode === "epicycles" ? "" : "none"; };
    root.append(el("p", { class: "small", text: "Square wave mode: partial sums of the Fourier series of a square wave and the overshoot at the jump. Epicycle mode: a chain of rotating circles drawing a square." }), cv,
      el("div", { class: "ctl" }, [select("Mode", [["square", "Square wave"], ["epicycles", "Epicycles"]], s.mode, (v) => { s.mode = v; sync(); draw(); }), nt.node, play, ...saveButtons("fourier", () => [cv], () => ({ mode: s.mode, terms: s.terms }))]), info);
    sync(); draw();
  }

  const registry = { newton, rearrange, taylor, fourier };
  function mount() {
    document.querySelectorAll(".explorer[data-explorer]").forEach((node) => {
      if (node.dataset.mounted) return;
      const f = registry[node.dataset.explorer]; if (!f) return;
      node.dataset.mounted = "1";
      try { f(node); } catch (e) { node.textContent = "This explorer could not start in this browser."; console.error(e); }
    });
  }
  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", mount); else mount();
})();
