// Toasty Stash site: theme switch, clips, and the Rail and Stage scene (the app's
// menus are the controls; the desktop and phone captures answer together).
// Every part is optional: without this file each page still shows all its
// captures as stills with their names.
(function () {
  var root = document.documentElement;
  var mq = window.matchMedia ? window.matchMedia("(prefers-reduced-motion: reduce)") : null;
  function calm() { return !!(mq && mq.matches); }
  function small() { return !!(window.matchMedia && window.matchMedia("(max-width: 719px)").matches); }
  root.classList.add("js");
  if (!calm()) root.classList.add("motion");

  // Phones: keep the page clear of the bottom navigation bar, whatever its height
  var bar = document.querySelector(".nav");
  function room() {
    if (!bar) return;
    var fixed = getComputedStyle(bar).position === "fixed";
    document.body.style.setProperty("--navh", fixed ? Math.ceil(bar.getBoundingClientRect().height) + "px" : "0px");
  }
  // Phones: the capture's height is what is left once the words row and the foot (device switch,
  // buttons, short lines) are measured, so the foot is never behind the bar, at any text size.
  function below() {
    [].forEach.call(document.querySelectorAll(".rs.has-fact"), function (rs) {
      var w = rs.querySelector(".words"), f = rs.querySelector(".fact");
      if (!w || !f || !small()) { rs.style.removeProperty("--below"); return; }
      rs.style.setProperty("--below", Math.ceil(w.getBoundingClientRect().height + f.getBoundingClientRect().height + 10) + "px");
    });
  }
  function roomAndBelow() { room(); below(); }
  room();
  below();
  window.addEventListener("resize", roomAndBelow);
  window.addEventListener("load", below);
  if (document.fonts && document.fonts.ready) document.fonts.ready.then(below);
  [].forEach.call(document.querySelectorAll(".rs.has-fact .words, .rs.has-fact .fact"), function (el) {
    if ("ResizeObserver" in window) new ResizeObserver(below).observe(el);
  });
  window.addEventListener("resize", room);
  if (bar && "ResizeObserver" in window) new ResizeObserver(room).observe(bar);
  if (document.fonts && document.fonts.ready) document.fonts.ready.then(room);

  // Light and dark switch (the page follows the system until it is used)
  var sw = document.querySelector("[data-theme-switch]");
  function current() {
    if (root.dataset.theme) return root.dataset.theme;
    return window.matchMedia && window.matchMedia("(prefers-color-scheme: light)").matches ? "light" : "dark";
  }
  if (sw) {
    sw.hidden = false;
    sw.setAttribute("aria-label", "Switch to the " + (current() === "light" ? "dark" : "light") + " look");
    sw.addEventListener("click", function () {
      var next = current() === "light" ? "dark" : "light";
      root.dataset.theme = next;
      try { localStorage.setItem("ts-theme", next); } catch (e) {}
      sw.setAttribute("aria-label", "Switch to the " + (next === "light" ? "dark" : "light") + " look");
      settle();
    });
  }

  // Clips: muted, play only while on screen and shown, never under reduced motion
  var clips = [].slice.call(document.querySelectorAll("video[data-clip]"));
  function shown(v) { return v.offsetParent !== null && getComputedStyle(v).visibility !== "hidden"; }
  function play(v) {
    v.muted = true;
    var p = v.play();
    if (p && p.catch) p.catch(function () {});
  }
  function hold(v) { if (!v.paused) { v.dataset.auto = "1"; v.pause(); } }
  // Loading ahead (round 3g). The HTML says preload="none" (no script: nothing loads). With script and
  // motion, the first shown clip loads at once and the other shown clips follow one at a time after the
  // page's load event, in page order, so the first clip is never starved. A clip that is wanted before
  // it can play through keeps showing its poster (settle() does not start it) and starts from 0 once it
  // can, or after 2.5 s at the latest if the browser never says "canplaythrough".
  function ready(v) { return v.readyState >= 4 || (v.readyState >= 3 && !!v.dataset.force); }
  // [live demo] On wide windows the live demo takes the frames over, so the recorded clips are not loaded for it; they
  // are what plays when the demo's script does not come up.
  var waitDemo = !!document.querySelector("[data-live-demo]") && !small() && !!window.PointerEvent;
  if (waitDemo) setTimeout(function () { if (document.querySelector(".desk-in.live")) return; waitDemo = false; preloadAll(); settle(); }, 5000);
  function demoHas() { return waitDemo && !small(); }
  // [/live demo]
  function fetchClip(v) {
    if (demoHas() || v.dataset.fetch || v.preload === "auto") return;
    v.dataset.fetch = "1";
    v.preload = "auto";
    try { v.load(); } catch (e) {}
  }
  var lowData = !!(navigator.connection && navigator.connection.saveData);
  var queueOn = false;
  function preloadAll() {
    if (queueOn || calm() || lowData || demoHas()) return;
    queueOn = true;
    var q = clips.filter(shown);
    function next() {
      var v = q.shift();
      if (!v) return;
      if (ready(v)) { next(); return; }
      var done = false;
      function fin() {
        if (done) return; done = true; clearTimeout(t); v.removeEventListener("canplaythrough", fin); v.removeEventListener("error", fin);
        next();
      }
      var t = setTimeout(fin, 8000);
      v.addEventListener("canplaythrough", fin);
      v.addEventListener("error", fin);
      fetchClip(v);
    }
    next();
  }
  function want(v) {
    fetchClip(v);
    if (v.dataset.wanted) return;
    v.dataset.wanted = "1";
    v.addEventListener("canplaythrough", function () { later(); });
    v.addEventListener("canplay", function () { if (v.dataset.force) later(); });
    setTimeout(function () { v.dataset.force = "1"; later(); }, 2500);
  }
  if (!calm() && !lowData) { var firstClip = clips.filter(shown)[0]; if (firstClip) fetchClip(firstClip); }
  if (document.readyState === "complete") setTimeout(function () { preloadAll(); }, 0);
  else window.addEventListener("load", function () { setTimeout(preloadAll, 0); });
  // One policy per device container: at most one clip plays in each device box (desktop and phone
  // can play in sync). Among the clips that are shown, on screen (at least 35% visible) and allowed,
  // the one with the largest visible area plays (ties go to the one nearest the window center).
  var chosenMap = [];
  function view(v) {
    var r = v.getBoundingClientRect();
    var w = Math.min(r.right, window.innerWidth) - Math.max(r.left, 0);
    var h = Math.min(r.bottom, window.innerHeight) - Math.max(r.top, 0);
    var area = w > 0 && h > 0 ? w * h : 0;
    var full = r.width * r.height;
    var dx = (r.left + r.right) / 2 - window.innerWidth / 2, dy = (r.top + r.bottom) / 2 - window.innerHeight / 2;
    return { area: area, ratio: full > 0 ? area / full : 0, dist: Math.sqrt(dx * dx + dy * dy) };
  }
  function settleGroup(groupClips, gi) {
    var best = null, bv = null, user = null, chosen = chosenMap[gi] || null;
    groupClips.forEach(function (v) {
      if (v.dataset.user && (v.paused || v.ended || !shown(v) || v.dataset.waiting)) delete v.dataset.user;
      if (v.dataset.user && !user) user = v;
    });
    if (!user) {
      groupClips.forEach(function (v) {
        if (v.dataset.userPaused || v.dataset.waiting || calm() || !shown(v)) return;
        var m = view(v);
        if (m.ratio < 0.35 || m.area <= 0) return;
        if (!ready(v)) { want(v); return; }   // not loaded enough: its poster stays until it can play through
        // keep the current one unless another is clearly larger (no flicker at equal sizes)
        if (!best || m.area > bv.area + 1 || (Math.abs(m.area - bv.area) <= 1 && m.dist < bv.dist - 1) ||
            (Math.abs(m.area - bv.area) <= 1 && Math.abs(m.dist - bv.dist) <= 1 && v === chosen)) { best = v; bv = m; }
      });
    }
    var pick = user || best;
    chosenMap[gi] = pick;
    groupClips.forEach(function (v) { if (v !== pick) hold(v); });
    if (pick && pick.paused) play(pick);
  }
  function settle() {
    var boxes = [], groups = [];
    clips.forEach(function (v) {
      var b = v.closest("[data-desk], [data-phone]") || document.body;
      var idx = boxes.indexOf(b);
      if (idx < 0) { idx = boxes.length; boxes.push(b); groups.push([]); }
      groups[idx].push(v);
    });
    groups.forEach(settleGroup);
  }
  var queued = 0;
  function later() { if (!queued) queued = requestAnimationFrame(function () { queued = 0; settle(); }); }
  clips.forEach(function (v) {
    v.addEventListener("pause", function () {
      if (v.dataset.auto) { delete v.dataset.auto; return; }
      if (!v.ended) v.dataset.userPaused = "1";
      delete v.dataset.user;
    });
    v.addEventListener("ended", later);
    // reduced motion: nothing starts by itself, but a click, Enter or Space on a clip plays or stops it
    function toggle() {
      if (v.paused) { delete v.dataset.userPaused; v.dataset.user = "1"; play(v); settle(); } else { v.pause(); }
    }
    if (calm()) v.tabIndex = 0;
    v.addEventListener("click", function () { if (calm()) toggle(); });
    v.addEventListener("keydown", function (e) {
      if (calm() && (e.key === "Enter" || e.key === " ")) { e.preventDefault(); toggle(); }
    });
  });
  if ("IntersectionObserver" in window) {
    var seen = new IntersectionObserver(function () { settle(); }, { threshold: [0, 0.35, 0.5, 0.75, 1] });
    clips.forEach(function (v) { seen.observe(v); });
  }
  window.addEventListener("scroll", later, { passive: true });
  window.addEventListener("resize", function () { settle(); });
  if (mq && mq.addEventListener) mq.addEventListener("change", function () {
    root.classList.toggle("motion", !calm());
    clips.forEach(function (v) { if (calm()) v.tabIndex = 0; else v.removeAttribute("tabindex"); });
    if (!calm()) preloadAll();
    settle();
  });

  // Rail and Stage. The rail's words are the app's menus (Home, Reels, Feed). A word shows one or more
  // screens in turn: Home is the For you grid, then the watch page, named by two small part names.
  // Hover, click, arrow keys, the hot areas over the app's own navigation in the captures, a swipe on
  // phones, and a slow advance of its own (until the visitor picks; never under reduced motion) move
  // the selection. One amber line travels from word to word and fills as the word's clips play.
  var STILL_MS = 6000;
  [].forEach.call(document.querySelectorAll("[data-rs]"), function (box) {
    function qa(s) { return [].slice.call(box.querySelectorAll(s)); }
    var tabs = qa("[data-tab]"), figs = qa("[data-fig]"), pfigs = qa("[data-pfig]");
    var parts = qa("[data-part]"), hots = qa("[data-hot]");
    var phone = box.querySelector("[data-phone]"), desk = box.querySelector("[data-desk]");
    var list = box.querySelector("[data-tablist]");
    var n = figs.length;
    if (tabs.length < 2 || !list) return;
    var groups = tabs.map(function (t) { return t.getAttribute("data-screens").split(" ").map(Number); });
    var tabOf = [];
    groups.forEach(function (g, t) { g.forEach(function (i) { tabOf[i] = t; }); });

    var mark = document.createElement("span"), fill = document.createElement("i");
    mark.className = "mark still";
    mark.setAttribute("data-mark", "");
    mark.setAttribute("aria-hidden", "true");
    mark.appendChild(fill);
    list.appendChild(mark);

    var at = -1, tabAt = -1, auto = true, stopped = false, held = false, elapsed = 0, lastT = 0, outTimer = 0, restartUntil = 0;
    var autoBtn = box.querySelector("[data-auto-toggle]");
    // [live demo] The app and the plugin in the frames (demo/demo.js) follow the rail through box.tsRail.demos and move it
    // through go(). While the visitor is in one (hold) or has used one (stay), nothing else changes the screen by itself.
    var stay = false, inFrame = false, LIVE_MS = [8050, 8000, 7000, 7000];   // each screen as long as its recorded clip
    var bridge = box.tsRail = {
      demos: [],
      at: function () { return at; },
      go: function (i, from, id) { if (i !== at) pick(i, true, false, from, id); },
      use: function () { stay = true; auto = stopped = false; clearTimeout(hoverT); syncAutoBtn(); },
      still: function () { return stopped; },
      changed: function () { syncAutoBtn(); },   // something in a frame began or stopped playing: the button shows it
      hold: function (on) { held = inFrame = on; }
    };
    // Phones show the pictures side by side in one push, so none may arrive late
    function pictures() { if (small()) pfigs.forEach(function (f) { var m = f.querySelector("img"); if (m) m.loading = "eager"; }); }
    pictures();
    window.addEventListener("resize", pictures);
    function live() { return bridge.demos.length > 0 && !small(); }
    function playing() { return bridge.demos.some(function (d) { return d.on(); }); }
    // [/live demo]
    // "Resume" is shown after a pause, or when a pick ended the advance and no clip is on show (stills)
    function idle() { return stopped || (!auto && !(live() ? playing() : at >= 0 && vid(at))); }
    function syncAutoBtn() {
      if (!autoBtn) return;
      autoBtn.setAttribute("aria-pressed", idle() ? "true" : "false");
      autoBtn.setAttribute("aria-label", idle() ? "Resume demo" : "Pause demo");
    }
    function vid(i) {
      var vs = [].slice.call(figs[i].querySelectorAll("video"));
      for (var k = 0; k < vs.length; k++) if (shown(vs[k])) return vs[k];
      return null;
    }
    function hook(t) { return tabs[t].parentNode.querySelector("[data-tab-progress]"); }
    // Layout offsets, not painted boxes, so the load motion does not move the line's target
    function placeMark(animate) {
      if (tabAt < 0) return;
      var t = tabs[tabAt], row = t.parentNode, x, y, w;
      if (small()) { x = t.offsetLeft; y = t.offsetTop + t.offsetHeight - 5; w = t.offsetWidth; }
      else { x = 0; y = row.offsetTop + row.offsetHeight - 2; w = list.clientWidth; }
      mark.classList.toggle("still", !animate);
      mark.style.transform = "translate(" + x + "px," + y + "px)";
      mark.style.width = w + "px";
      if (!animate) { void mark.offsetWidth; mark.classList.remove("still"); }
    }
    function showProgress(p) {
      var w = auto && !calm() ? 6 + 94 * Math.max(0, Math.min(1, p)) : 100;
      var h = hook(tabAt);
      if (h) h.style.width = w + "%";
      if (performance.now() >= restartUntil) fill.style.width = w + "%";
    }
    // The phone's push: the outgoing and the incoming screen travel as one strip. Both are animated
    // from the same start (the incoming screen's leading edge on the outgoing screen's trailing edge,
    // one screen length apart, in the box's own size) over the same time with the same easing, also when
    // a new pick interrupts a push that is still running (it continues from where the screen is).
    function screenOffset(f) {
      var m = /matrix\(([^)]+)\)/.exec(getComputedStyle(f).transform || "");
      if (!m) return 0;
      var a = m[1].split(",");
      return small() ? parseFloat(a[4]) / (f.offsetWidth || 1) : parseFloat(a[5]) / (f.offsetHeight || 1);
    }
    function pushScreens(out, inc, o, d) {
      var cs = getComputedStyle(root);
      var dur = parseFloat(cs.getPropertyValue("--ts-dur-push")) || 420;
      var ease = cs.getPropertyValue("--ts-ease-emphasized").trim() || "cubic-bezier(0.2, 0, 0, 1)";
      var tr = function (v) { return small() ? "translate(" + v * 100 + "%, 0%)" : "translate(0%, " + v * 100 + "%)"; };
      var opt = { duration: dur, easing: ease };
      out.animate([{ transform: tr(o) }, { transform: tr(-d) }], opt);
      inc.animate([{ transform: tr(o + d) }, { transform: tr(0) }], opt);
    }
    function pick(i, user, focus, from, id) {   // from, id: [live demo] which frame asked, and for which video
      i = ((i % n) + n) % n;
      if (user) { auto = false; clearTimeout(hoverT); }
      var prev = at, prevTab = tabAt;
      at = i;
      tabAt = tabOf[i];
      elapsed = 0;
      box.setAttribute("data-at", String(at));
      box.setAttribute("data-tab-at", String(tabAt));
      tabs.forEach(function (t, k) {
        var on = k === tabAt;
        t.setAttribute("aria-selected", on ? "true" : "false");
        t.tabIndex = on ? 0 : -1;
        if (!on) { var h = hook(k); if (h) h.style.width = "0"; }
      });
      parts.forEach(function (p) { p.setAttribute("aria-pressed", Number(p.getAttribute("data-part")) === at ? "true" : "false"); });
      figs.forEach(function (f, k) {
        var on = k === at;
        f.classList.toggle("on", on);
        f.setAttribute("data-active", on ? "true" : "false");
        f.querySelectorAll("video").forEach(function (v) {
          if (!on) { hold(v); v.dataset.waiting = "1"; } else { delete v.dataset.waiting; if (stopped) v.dataset.userPaused = "1"; else delete v.dataset.userPaused; }
        });
      });
      if (phone && pfigs.length === n && prev !== at) {
        clearTimeout(outTimer);
        // Where the screen on show is right now (a push may still be running), along the push axis, in screens
        var o0 = prev >= 0 ? screenOffset(pfigs[prev]) : 0;
        pfigs.forEach(function (p) { p.getAnimations().forEach(function (a) { a.cancel(); }); });
        pfigs.forEach(function (p) { p.classList.remove("out"); });
        phone.classList.toggle("rev", prev > at);
        void phone.offsetWidth;   // the waiting pictures take their start side before anything moves
        if (prev >= 0) { pfigs[prev].classList.remove("on"); pfigs[prev].classList.add("out"); }
        pfigs[at].classList.add("on");
        pfigs.forEach(function (p, k) { p.setAttribute("data-active", k === at ? "true" : "false"); });
        if (prev >= 0 && !calm() && !bridge.demos.length && pfigs[at].animate) pushScreens(pfigs[prev], pfigs[at], o0, prev > at ? -1 : 1);
        outTimer = setTimeout(function () { pfigs.forEach(function (p) { p.classList.remove("out"); }); }, 700);
      }
      hots.forEach(function (h) {
        var on = (" " + h.getAttribute("data-on") + " ").indexOf(" " + at + " ") >= 0;
        h.hidden = !on || Number(h.getAttribute("data-go")) === at;
      });
      if (tabAt !== prevTab) {
        // the line travels to the new word and its fill starts again
        mark.classList.add("restart");
        fill.style.width = auto && !calm() ? "6%" : "100%";
        restartUntil = performance.now() + 260;
        setTimeout(function () { mark.classList.remove("restart"); }, 280);
        placeMark(prevTab >= 0);
      }
      var v = vid(at);
      if (v && prev !== at) { v.classList.remove("dip"); try { v.currentTime = 0; } catch (e) {} }
      if (focus) tabs[tabAt].focus();
      bridge.from = from || null;   // [live demo]
      if (prev !== at) bridge.demos.forEach(function (d) { if (d !== from) id = d.show(at, id) || id; });
      syncAutoBtn();
      settle();
    }
    function onScreen() {
      var r = box.getBoundingClientRect();
      return !document.hidden && r.bottom > 0 && r.top < window.innerHeight;
    }
    function tick(ts) {
      var dt = lastT ? Math.min(100, ts - lastT) : 0;
      lastT = ts;
      var g = groups[tabAt], k = g.indexOf(at), v = vid(at), part = 0;
      if (v) part = v.duration ? v.currentTime / v.duration : 0;
      else if (auto && !calm()) {
        if (!held && onScreen()) elapsed += dt;
        var time = live() ? LIVE_MS[at] : STILL_MS;   // [live demo]
        part = Math.min(1, elapsed / time);
        if (elapsed >= time) { pick(at + 1); requestAnimationFrame(tick); return; }
      }
      showProgress((k + part) / g.length);
      requestAnimationFrame(tick);
    }
    figs.forEach(function (f, i) {
      f.querySelectorAll("video").forEach(function (v) {
        v.loop = false;
        // the clip's first frame behind it, so playing again can fade through it
        if (v.poster) f.style.backgroundImage = 'url("' + v.poster + '")';
        v.addEventListener("ended", function () {
          if (i !== at || calm()) return;
          var g = groups[tabAt], k = g.indexOf(at);
          if (auto && !held) { pick(at + 1); return; }
          if (g.length > 1 && !stay && !inFrame) { pick(g[(k + 1) % g.length]); return; }   // Home keeps going round its two parts
          // staying on a one-clip word: fade through the first frame, then play again
          v.dataset.waiting = "1";
          v.classList.add("dip");
          setTimeout(function () {
            if (i !== at) { v.classList.remove("dip"); return; }
            try { v.currentTime = 0; } catch (e) {}
            delete v.dataset.waiting;
            settle();
            setTimeout(function () { v.classList.remove("dip"); }, 90);
          }, 250);
        });
      });
    });

    var hoverT = 0, lastX = -1, lastY = -1;
    tabs.forEach(function (t, k) {
      t.addEventListener("click", function () { pick(groups[k][0], true); });
      // resting the pointer on a word shows its screen (not on touch layouts)
      // Only a pointer that really moved counts: when the words move under a resting pointer the browser
      // still reports enter/move events at the same screen position, and those must not undo a keyboard or click choice.
      t.addEventListener("mousemove", function (e) {
        if (e.screenX === lastX && e.screenY === lastY) return;
        lastX = e.screenX; lastY = e.screenY;
        if (small() || k === tabAt || stay) return;
        clearTimeout(hoverT);
        hoverT = setTimeout(function () { if (k !== tabAt) pick(groups[k][0]); }, 110);
      });
      t.addEventListener("mouseleave", function () { clearTimeout(hoverT); });
      t.addEventListener("keydown", function (e) {
        var d = { ArrowRight: 1, ArrowDown: 1, ArrowLeft: -1, ArrowUp: -1 }[e.key];
        var m = tabs.length;
        if (d) { e.preventDefault(); pick(groups[(tabAt + d + m) % m][0], true, true); }
        if (e.key === "Home") { e.preventDefault(); pick(groups[0][0], true, true); }
        if (e.key === "End") { e.preventDefault(); pick(groups[m - 1][0], true, true); }
      });
    });
    parts.forEach(function (p) {
      p.addEventListener("click", function () { pick(Number(p.getAttribute("data-part")), true); });
    });
    hots.forEach(function (h) {
      h.addEventListener("click", function () { pick(Number(h.getAttribute("data-go")), true); });
    });
    // the advance waits while the pointer or the keyboard focus is on the controls
    [list].concat(hots).forEach(function (el) {
      el.addEventListener("mouseenter", function () { held = true; });
      el.addEventListener("mouseleave", function () { held = false; });
      el.addEventListener("focusin", function () { held = true; });
      el.addEventListener("focusout", function () { held = false; });
    });
    // Phones: a sideways swipe on the capture goes to the next or the previous screen
    if (phone) {
      var sx = 0, sy = 0, down = false;
      phone.addEventListener("touchstart", function (e) {
        if (e.touches.length !== 1) { down = false; return; }
        down = true; sx = e.touches[0].clientX; sy = e.touches[0].clientY;
      }, { passive: true });
      phone.addEventListener("touchend", function (e) {
        if (!down || !small()) return;
        down = false;
        var t = e.changedTouches[0], dx = t.clientX - sx, dy = t.clientY - sy;
        if (Math.abs(dx) > 40 && Math.abs(dx) > Math.abs(dy) * 1.5) {
          var to = at + (dx < 0 ? 1 : -1);
          if (to >= 0 && to < n) pick(to, true);
        }
      }, { passive: true });
    }
    // Phones: two icon buttons swap the phone capture for the desktop plugin in place
    var picks = qa("[data-device-pick]");
    picks.forEach(function (b) {
      b.addEventListener("click", function () {
        var d = b.getAttribute("data-device-pick");
        box.setAttribute("data-device", d);
        picks.forEach(function (o) { o.setAttribute("aria-pressed", o === b ? "true" : "false"); });
        if (desk) desk.scrollLeft = 0;
        syncAutoBtn();
        settle();
      });
    });
    box.setAttribute("data-device", "phone");

    function replace() { placeMark(false); syncAutoBtn(); }
    window.addEventListener("resize", replace);
    if ("ResizeObserver" in window) new ResizeObserver(replace).observe(list);
    if (document.fonts && document.fonts.ready) document.fonts.ready.then(replace);
    if (sw) sw.addEventListener("click", syncAutoBtn);
    if (autoBtn) {
      if (!calm()) autoBtn.hidden = false;
      syncAutoBtn();
      autoBtn.addEventListener("click", function () {
        var resume = idle();
        stopped = !resume;
        auto = resume;
        figs[at].querySelectorAll("video").forEach(function (v) {
          if (resume) delete v.dataset.userPaused; else { v.dataset.userPaused = "1"; v.pause(); }
        });
        if (resume) { stay = false; settle(); }
        bridge.demos.forEach(function (d) { d.quiet(stopped); });   // [live demo]
        syncAutoBtn();
      });
    }
    pick(0);
    requestAnimationFrame(tick);
  });
})();
