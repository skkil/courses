/* Shared runtime for every course page.
   Loaded last on course pages, with data-course="<slug>". It does small things only:
   copy buttons on code, research-blank notes, "finished" checkboxes, progress marks,
   and (when a course ships them) the course's calculators and hardware form.
   Everything is saved in this browser only, under keys that start with the course slug. */
{
  const me = document.currentScript;
  const course = (me && me.dataset.course) || "site";
  const S = window.SITE || { get: (k, d) => d, set: () => false };
  const store = {
    get: (k, d) => S.get(course + "." + k, d),
    set: (k, v) => S.set(course + "." + k, v),
  };
  window.STORE = store;
  const esc = (s) => String(s).replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[c]);
  const fire = () => document.dispatchEvent(new Event("hwchange"));

  function copyText(text, btn, label) {
    if (!navigator.clipboard) { btn.textContent = "Select and copy"; return; }
    navigator.clipboard.writeText(text).then(
      () => { btn.textContent = "Copied"; setTimeout(() => (btn.textContent = label), 1400); },
      () => { btn.textContent = "Select and copy"; }
    );
  }

  // Copy buttons on every code block in a lecture or page body.
  for (const pre of document.querySelectorAll(".prose pre")) {
    const wrap = document.createElement("div");
    wrap.className = "cb";
    pre.replaceWith(wrap);
    wrap.append(pre);
    const b = document.createElement("button");
    b.type = "button"; b.className = "copy"; b.textContent = "Copy";
    b.addEventListener("click", () => copyText(pre.innerText, b, "Copy"));
    wrap.append(b);
  }

  // Research blanks: a dashed box with data-gap="<key>" gets a textarea that saves as you type.
  const lecture = document.body.querySelector("[data-lecture]");
  const lid = lecture ? lecture.dataset.lecture : null;
  const gaps = [...document.querySelectorAll(".gap[data-gap]")];
  if (lid) store.set("noteidx." + lid, gaps.map((g) => g.dataset.gap));
  for (const g of gaps) {
    const k = g.dataset.gap;
    const ta = document.createElement("textarea");
    const st = document.createElement("div");
    ta.placeholder = "Your hypothesis, what you observed, the next experiment…";
    ta.setAttribute("aria-label", "Notes on this open problem");
    ta.value = store.get("note." + k, "");
    st.className = "saved";
    let t;
    ta.addEventListener("input", () => {
      clearTimeout(t);
      t = setTimeout(() => {
        st.textContent = store.set("note." + k, ta.value) ? "Saved in this browser" : "This browser blocks saving. Copy your note somewhere else.";
      }, 400);
    });
    g.append(ta, st);
  }

  // "I finished this lecture" checkbox.
  const box = document.getElementById("donebox");
  if (box && lid) {
    box.checked = !!store.get("done", {})[lid];
    box.addEventListener("change", () => {
      const d = store.get("done", {});
      d[lid] = box.checked;
      store.set("done", d);
    });
  }

  // Progress marks on the syllabus, the lecture sidebar and the overview.
  const done = store.get("done", {});
  for (const el of document.querySelectorAll("[data-done-for]")) {
    if (done[el.dataset.doneFor]) { el.textContent = "Done"; el.classList.add("ready"); }
  }
  for (const el of document.querySelectorAll("[data-progress]")) {
    const ids = el.dataset.progress.split(",").filter(Boolean);
    const n = ids.filter((i) => done[i]).length;
    const bar = el.querySelector("i");
    if (bar) bar.style.width = ids.length ? (100 * n) / ids.length + "%" : "0";
    const label = document.querySelector(`[data-progress-label="${el.id}"]`);
    if (label) label.textContent = `${n} of ${ids.length} done`;
  }

  // Research notes page: gathers every blank you filled in, in lecture order.
  const notesRoot = document.getElementById("notes-root");
  if (notesRoot) {
    const index = JSON.parse(document.getElementById("lecture-index").textContent);
    const items = [];
    for (const l of index) {
      for (const k of store.get("noteidx." + l.id, [])) {
        const v = store.get("note." + k, "");
        if (v) items.push({ l, k, v });
      }
    }
    notesRoot.innerHTML = items.length
      ? items.map(({ l, v }) => `<div class="pan"><div class="kicker"><a href="${esc(l.href)}">Week ${esc(l.week)} · ${esc(l.title)}</a></div><p style="white-space:pre-wrap;margin:0">${esc(v)}</p></div>`).join("")
      : `<div class="pan"><p style="margin:0">No notes yet. Write in the open-problem boxes inside the lectures and they collect here.</p></div>`;
    const cp = document.getElementById("notes-copy");
    if (cp) cp.addEventListener("click", () => {
      const md = items.map(({ l, v }) => `## Week ${l.week}: ${l.title}\n\n${v}\n`).join("\n");
      copyText(md || "(no notes)", cp, "Copy as Markdown");
    });
  }

  // Hardware form (a course that ships data.js with hwDefaults/hwMeta can use it).
  const hwRoot = document.getElementById("hw-root");
  const C = window.COURSE;
  if (hwRoot && C && C.hwMeta) {
    const draw = () => {
      const hw = Object.assign({}, C.hwDefaults, store.get("hw", null) || {});
      hwRoot.innerHTML = `<div class="hwf">${Object.keys(C.hwMeta).map((k) => {
        const m = C.hwMeta[k];
        return `<label>${esc(m[0])} (${esc(m[1])})<input type="number" step="any" min="0" id="hw-${k}" value="${esc(hw[k])}"><span class="src">${esc(m[2])} · default ${esc(C.hwDefaults[k])}</span></label>`;
      }).join("")}</div>
      <div style="display:flex;gap:10px;margin-top:16px;flex-wrap:wrap;align-items:center">${(C.hwPresets || []).map((p, i) => `<button type="button" data-preset="${i}">${esc(p.name)}</button>`).join("")}<button type="button" id="hw-reset">Reset to defaults</button><span class="small muted" id="hw-msg"></span></div>`;
      for (const k of Object.keys(C.hwMeta)) document.getElementById("hw-" + k).addEventListener("input", save);
      hwRoot.querySelectorAll("[data-preset]").forEach((b) => b.addEventListener("click", () => {
        const p = C.hwPresets[+b.dataset.preset];
        for (const k of Object.keys(C.hwMeta)) if (p.values[k] != null) document.getElementById("hw-" + k).value = p.values[k];
        save();
      }));
      document.getElementById("hw-reset").addEventListener("click", () => { store.set("hw", null); draw(); fire(); });
    };
    const save = () => {
      const hw = {};
      for (const k of Object.keys(C.hwMeta)) {
        const v = parseFloat(document.getElementById("hw-" + k).value);
        hw[k] = v > 0 ? v : C.hwDefaults[k];
      }
      document.getElementById("hw-msg").textContent = store.set("hw", hw)
        ? "Saved. Values stay in this browser only."
        : "This browser blocks saving; values will be lost when you close the page.";
      fire();
    };
    draw();
  }

  // Calculators: any element with data-w="<name>" becomes the course's widget of that name.
  if (window.W && window.W.mountAll) window.W.mountAll(document);
}
