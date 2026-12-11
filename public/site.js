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
    if (!navigator.clipboard) { btn.textContent = "직접 선택하세요"; return; }
    navigator.clipboard.writeText(text).then(
      () => { btn.textContent = "복사됨"; setTimeout(() => (btn.textContent = label), 1400); },
      () => { btn.textContent = "직접 선택하세요"; }
    );
  }

  // Copy buttons on every code block in a lecture or page body.
  for (const pre of document.querySelectorAll(".prose pre")) {
    const wrap = document.createElement("div");
    wrap.className = "cb";
    pre.replaceWith(wrap);
    wrap.append(pre);
    const b = document.createElement("button");
    b.type = "button"; b.className = "copy"; b.textContent = "복사";
    b.addEventListener("click", () => copyText(pre.innerText, b, "복사"));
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
    ta.placeholder = "내 가설, 관찰, 다음에 해 볼 실험…";
    ta.setAttribute("aria-label", "연구 빈칸 메모");
    ta.value = store.get("note." + k, "");
    st.className = "saved";
    let t;
    ta.addEventListener("input", () => {
      clearTimeout(t);
      t = setTimeout(() => {
        st.textContent = store.set("note." + k, ta.value) ? "이 브라우저에 저장됨" : "저장이 막혀 있습니다. 내용을 따로 복사해 두세요.";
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
    if (done[el.dataset.doneFor]) { el.textContent = "마침"; el.classList.add("ready"); }
  }
  for (const el of document.querySelectorAll("[data-progress]")) {
    const ids = el.dataset.progress.split(",").filter(Boolean);
    const n = ids.filter((i) => done[i]).length;
    const bar = el.querySelector("i");
    if (bar) bar.style.width = ids.length ? (100 * n) / ids.length + "%" : "0";
    const label = document.querySelector(`[data-progress-label="${el.id}"]`);
    if (label) label.textContent = `${ids.length}개 중 ${n}개 마침`;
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
      ? items.map(({ l, v }) => `<div class="pan"><div class="kicker"><a href="${esc(l.href)}">${esc(l.week)}주차 · ${esc(l.title)}</a></div><p style="white-space:pre-wrap;margin:0">${esc(v)}</p></div>`).join("")
      : `<div class="pan"><p style="margin:0">아직 적은 노트가 없습니다. 강의 안의 점선 상자(연구 빈칸)에 적으면 여기에 모입니다.</p></div>`;
    const cp = document.getElementById("notes-copy");
    if (cp) cp.addEventListener("click", () => {
      const md = items.map(({ l, v }) => `## ${l.week}주차 ${l.title}\n\n${v}\n`).join("\n");
      copyText(md || "(노트 없음)", cp, "Markdown으로 복사");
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
        return `<label>${esc(m[0])} (${esc(m[1])})<input type="number" step="any" min="0" id="hw-${k}" value="${esc(hw[k])}"><span class="src">${esc(m[2])} · 기본값 ${esc(C.hwDefaults[k])}</span></label>`;
      }).join("")}</div>
      <div style="display:flex;gap:10px;margin-top:16px;flex-wrap:wrap;align-items:center"><button type="button" id="hw-reset">기본값으로</button><span class="small muted" id="hw-msg"></span></div>`;
      for (const k of Object.keys(C.hwMeta)) document.getElementById("hw-" + k).addEventListener("input", save);
      document.getElementById("hw-reset").addEventListener("click", () => { store.set("hw", null); draw(); fire(); });
    };
    const save = () => {
      const hw = {};
      for (const k of Object.keys(C.hwMeta)) {
        const v = parseFloat(document.getElementById("hw-" + k).value);
        hw[k] = v > 0 ? v : C.hwDefaults[k];
      }
      document.getElementById("hw-msg").textContent = store.set("hw", hw)
        ? "저장됨. 이 브라우저에만 저장됩니다."
        : "이 브라우저는 저장을 막고 있어, 페이지를 닫으면 값이 사라집니다.";
      fire();
    };
    draw();
  }

  // Calculators: any element with data-w="<name>" becomes the course's widget of that name.
  if (window.W && window.W.mountAll) window.W.mountAll(document);
}
