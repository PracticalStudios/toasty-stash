// The live app in the phone frame: Home (For you), the watch page with Up next and the mini player,
// Reels and Feed, rebuilt from the app's own sizes, colors, times and rules (named beside each part).
// The rail (main.js) and this file keep each other in step: a word moves the app, the app moves the word.
// Without this file the frames keep their pictures.
(function () {
  "use strict";
  var box = document.querySelector("[data-rs].has-fact"), phone = box && box.querySelector("[data-phone]");
  var rail = box && box.tsRail;
  if (!rail || !phone || !window.PointerEvent || !Element.prototype.animate) return;
  var inline = phone.querySelector(".phone-in");
  var base = (document.currentScript && document.currentScript.getAttribute("src") || "demo/demo.js").replace(/[^\/]*$/, "");
  var mqCalm = matchMedia("(prefers-reduced-motion: reduce)"), mqSmall = matchMedia("(max-width: 719px)");
  function calm() { return mqCalm.matches; }

  // ---------------------------------------------------------------- small tools
  function clamp(v, a, b) { return v < a ? a : v > b ? b : v; }
  function lerp(a, b, t) { return a + (b - a) * t; }
  function now() { return performance.now(); }
  function el(html) { var t = document.createElement("template"); t.innerHTML = html; return t.content.firstChild; }
  function esc(s) { return s.replace(/&/g, "&amp;").replace(/"/g, "&quot;"); }
  function bez(x1, y1, x2, y2) {
    return function (x) {
      if (x <= 0) return 0; if (x >= 1) return 1;
      var lo = 0, hi = 1, t = x;
      for (var i = 0; i < 22; i++) {
        t = (lo + hi) / 2;
        if (3 * x1 * t * (1 - t) * (1 - t) + 3 * x2 * t * t * (1 - t) + t * t * t < x) lo = t; else hi = t;
      }
      return 3 * y1 * t * (1 - t) * (1 - t) + 3 * y2 * t * t * (1 - t) + t * t * t;
    };
  }
  var SHEET = "cubic-bezier(.32,.72,0,1)", OPEN = "cubic-bezier(.2,.6,.1,1)";      // tokens.dart easeSheet, page_open_motion.dart
  var sheet = bez(.32, .72, 0, 1), decel = bez(0, 0, .2, 1);
  // One value over time. stop() keeps it where it is.
  function run(ms, fn, done) {
    var t0 = now(), id = 0, dead = false;
    if (calm() || ms <= 0) { fn(1); if (done) done(); return { stop: function () {} }; }
    (function f() {
      if (dead) return;
      var u = clamp((now() - t0) / ms, 0, 1);
      fn(u);
      if (dead) return;
      if (u < 1) id = requestAnimationFrame(f); else if (done) done();
    })();
    return { stop: function () { dead = true; cancelAnimationFrame(id); } };
  }
  function topIn(n, l) { var y = 0; while (n && n !== l) { y += n.offsetTop; n = n.offsetParent; } return y; }
  function clock(s) { s = Math.max(0, Math.floor(s + 1e-3)); return Math.floor(s / 60) + ":" + (s % 60 < 10 ? "0" : "") + s % 60; }

  // ---------------------------------------------------------------- icons (Material Icons and the app's own bar icons)
  var IC = {
    more: 'M12 8C13.1 8 14 7.1 14 6C14 4.9 13.1 4 12 4C10.9 4 10 4.9 10 6C10 7.1 10.9 8 12 8ZM12 10C10.9 10 10 10.9 10 12C10 13.1 10.9 14 12 14C13.1 14 14 13.1 14 12C14 10.9 13.1 10 12 10ZM12 16C10.9 16 10 16.9 10 18C10 19.1 10.9 20 12 20C13.1 20 14 19.1 14 18C14 16.9 13.1 16 12 16Z',
    sortR: 'M4 18H8C8.5 18 9 17.5 9 17C9 16.5 8.5 16 8 16H4C3.5 16 3 16.5 3 17C3 17.5 3.5 18 4 18ZM3 7C3 7.5 3.5 8 4 8H20C20.5 8 21 7.5 21 7C21 6.5 20.5 6 20 6H4C3.5 6 3 6.5 3 7ZM4 13H14C14.5 13 15 12.6 15 12C15 11.4 14.5 11 14 11H4C3.5 11 3 11.4 3 12C3 12.6 3.5 13 4 13Z',
    filter: 'M11 18H13C13.5 18 14 17.5 14 17C14 16.5 13.5 16 13 16H11C10.5 16 10 16.5 10 17C10 17.5 10.5 18 11 18ZM3 7C3 7.5 3.5 8 4 8H20C20.5 8 21 7.5 21 7C21 6.5 20.5 6 20 6H4C3.5 6 3 6.5 3 7ZM7 13H17C17.5 13 18 12.6 18 12C18 11.4 17.5 11 17 11H7C6.5 11 6 11.4 6 12C6 12.6 6.5 13 7 13Z',
    tuneR: 'M3 18C3 18.6 3.5 19 4 19H9V17H4C3.5 17 3 17.4 3 18ZM3 6C3 6.6 3.5 7 4 7H13V5H4C3.5 5 3 5.4 3 6ZM13 20V19H20C20.5 19 21 18.6 21 18C21 17.4 20.5 17 20 17H13V16C13 15.5 12.6 15 12 15C11.4 15 11 15.5 11 16V20C11 20.5 11.4 21 12 21C12.6 21 13 20.5 13 20ZM7 10V11H4C3.5 11 3 11.4 3 12C3 12.6 3.5 13 4 13H7V14C7 14.5 7.5 15 8 15C8.5 15 9 14.5 9 14V10C9 9.5 8.5 9 8 9C7.5 9 7 9.5 7 10ZM21 12C21 11.4 20.5 11 20 11H11V13H20C20.5 13 21 12.6 21 12ZM16 9C16.5 9 17 8.5 17 8V7H20C20.5 7 21 6.6 21 6C21 5.4 20.5 5 20 5H17V4C17 3.5 16.5 3 16 3C15.5 3 15 3.5 15 4V8C15 8.5 15.5 9 16 9Z',
    meh: 'M9.8 15.5H14.2C14.7 15.5 15 15.1 15 14.8C15 14.3 14.7 14 14.2 14H9.8C9.3 14 9 14.3 9 14.8C9 15.1 9.3 15.5 9.8 15.5ZM14 9.5C14 8.7 14.7 8 15.5 8C16.3 8 17 8.7 17 9.5C17 10.3 16.3 11 15.5 11C14.7 11 14 10.3 14 9.5ZM7 9.5C7 8.7 7.7 8 8.5 8C9.3 8 10 8.7 10 9.5C10 10.3 9.3 11 8.5 11C7.7 11 7 10.3 7 9.5ZM12 2C6.5 2 2 6.5 2 12C2 17.5 6.5 22 12 22C17.5 22 22 17.5 22 12C22 6.5 17.5 2 12 2ZM12 20C7.6 20 4 16.4 4 12C4 7.6 7.6 4 12 4C16.4 4 20 7.6 20 12C20 16.4 16.4 20 12 20Z',
    mehOn: 'M14 9.5C14 8.7 14.7 8 15.5 8C16.3 8 17 8.7 17 9.5C17 10.3 16.3 11 15.5 11C14.7 11 14 10.3 14 9.5ZM7 9.5C7 8.7 7.7 8 8.5 8C9.3 8 10 8.7 10 9.5C10 10.3 9.3 11 8.5 11C7.7 11 7 10.3 7 9.5ZM12 2C6.5 2 2 6.5 2 12C2 17.5 6.5 22 12 22C17.5 22 22 17.5 22 12C22 6.5 17.5 2 12 2ZM12 20C7.6 20 4 16.4 4 12C4 7.6 7.6 4 12 4C16.4 4 20 7.6 20 12C20 16.4 16.4 20 12 20ZM12 14C10.1 14 8.4 15 7.4 16.6C7.1 16.9 7.2 17.4 7.6 17.6C7.9 17.8 8.4 17.7 8.6 17.4C9.4 16.2 10.6 15.5 12 15.5C13.4 15.5 14.6 16.2 15.4 17.4C15.5 17.6 15.8 17.7 16 17.7C16.2 17.7 16.3 17.7 16.4 17.6C16.8 17.4 16.9 16.9 16.6 16.6C15.6 15 13.9 14 12 14Z',
    heartOn: 'M13.4 20.1C12.6 20.8 11.4 20.8 10.6 20.1L10.5 20C5.3 15.3 1.9 12.1 2 8.3C2.1 6.6 3 5 4.4 4C7 2.2 10.2 3 12 5.1C13.8 3 17 2.2 19.6 4C21 5 21.9 6.6 22 8.3C22.1 12.1 18.7 15.3 13.5 20.1L13.4 20.1Z',
    heart: 'M19.6 4C17 2.2 13.8 3 12 5.1C10.2 3 7 2.2 4.4 4C3 5 2.1 6.6 2 8.3C1.9 12.1 5.3 15.3 10.5 20.1L10.6 20.1C11.4 20.8 12.6 20.8 13.4 20.1L13.5 20C18.7 15.3 22.1 12.1 22 8.2C21.9 6.6 21 5 19.6 4ZM12.1 18.6 12 18.7 11.9 18.6C7.1 14.2 4 11.4 4 8.5C4 6.5 5.5 5 7.5 5C9 5 10.5 6 11.1 7.4H12.9C13.5 6 15 5 16.5 5C18.5 5 20 6.5 20 8.5C20 11.4 16.9 14.2 12.1 18.6Z',
    save: 'M13 10H3C2.4 10 2 10.5 2 11C2 11.5 2.4 12 3 12H13C13.5 12 14 11.5 14 11C14 10.5 13.5 10 13 10ZM13 6H3C2.4 6 2 6.5 2 7C2 7.5 2.4 8 3 8H13C13.5 8 14 7.5 14 7C14 6.5 13.5 6 13 6ZM18 14V11C18 10.5 17.5 10 17 10C16.5 10 16 10.5 16 11V14H13C12.5 14 12 14.4 12 15C12 15.6 12.5 16 13 16H16V19C16 19.5 16.5 20 17 20C17.5 20 18 19.5 18 19V16H21C21.6 16 22 15.6 22 15C22 14.4 21.6 14 21 14H18ZM3 16H9C9.6 16 10 15.6 10 15C10 14.4 9.6 14 9 14H3C2.4 14 2 14.4 2 15C2 15.6 2.4 16 3 16Z',
    saveOn: 'M13 10H3C2.4 10 2 10.5 2 11C2 11.5 2.4 12 3 12H13C13.5 12 14 11.5 14 11C14 10.5 13.5 10 13 10ZM13 6H3C2.4 6 2 6.5 2 7C2 7.5 2.4 8 3 8H13C13.5 8 14 7.5 14 7C14 6.5 13.5 6 13 6ZM3 16H9C9.6 16 10 15.6 10 15C10 14.4 9.6 14 9 14H3C2.4 14 2 14.4 2 15C2 15.6 2.4 16 3 16ZM22.2 12.2 22.3 12.3C22.7 12.7 22.7 13.3 22.3 13.7L16.7 19.3C16.3 19.7 15.7 19.7 15.3 19.3L12.2 16.2C11.8 15.8 11.8 15.2 12.2 14.8L12.3 14.7C12.7 14.3 13.3 14.3 13.7 14.7L16 17L20.8 12.2C21.2 11.8 21.8 11.8 22.2 12.2Z',
    volOff: 'M3.6 3.6C3.2 4 3.2 4.6 3.6 5.1L7.3 8.7L7 9H4C3.5 9 3 9.5 3 10V14C3 14.5 3.5 15 4 15H7L10.3 18.3C10.9 18.9 12 18.5 12 17.6V13.4L16.2 17.6C15.7 18 15.1 18.3 14.6 18.5C14.2 18.7 14 19 14 19.4C14 20.2 14.7 20.6 15.4 20.3C16.2 20 16.9 19.5 17.6 19L18.9 20.3C19.4 20.8 20 20.8 20.3 20.3C20.8 20 20.8 19.4 20.3 18.9L5.1 3.6C4.6 3.2 4 3.2 3.6 3.6ZM19 12C19 12.8 18.8 13.6 18.6 14.3L20.1 15.9C20.7 14.7 21 13.4 21 12C21 8.2 18.6 4.9 15.2 3.6C14.6 3.4 14 3.8 14 4.5V4.6C14 5 14.2 5.3 14.6 5.5C17.2 6.6 19 9 19 12ZM10.3 5.7 10.1 5.9 12 7.8V6.4C12 5.5 10.9 5.1 10.3 5.7ZM16.5 12C16.5 10.2 15.5 8.7 14 8V9.8L16.5 12.2C16.5 12.1 16.5 12.1 16.5 12Z',
    volUp: 'M3 10V14C3 14.5 3.5 15 4 15H7L10.3 18.3C10.9 18.9 12 18.5 12 17.6V6.4C12 5.5 10.9 5.1 10.3 5.7L7 9H4C3.5 9 3 9.5 3 10ZM16.5 12C16.5 10.2 15.5 8.7 14 8V16C15.5 15.3 16.5 13.8 16.5 12ZM14 4.5V4.6C14 5 14.2 5.3 14.6 5.5C17.2 6.5 19 9 19 12C19 15 17.2 17.5 14.6 18.5C14.2 18.7 14 19 14 19.4V19.5C14 20.2 14.6 20.6 15.2 20.4C18.6 19.1 21 15.8 21 12C21 8.2 18.6 4.9 15.2 3.6C14.6 3.4 14 3.8 14 4.5Z',
    play: 'M8 6.8V17.2C8 18 8.9 18.5 9.6 18L17.7 12.8C18.3 12.5 18.3 11.5 17.7 11.2L9.6 6C8.9 5.5 8 6 8 6.8Z',
    pause: 'M8 19C9.1 19 10 18.1 10 17V7C10 5.9 9.1 5 8 5C6.9 5 6 5.9 6 7V17C6 18.1 6.9 19 8 19ZM14 7V17C14 18.1 14.9 19 16 19C17.1 19 18 18.1 18 17V7C18 5.9 17.1 5 16 5C14.9 5 14 5.9 14 7Z',
    prev: 'M7 6C7.5 6 8 6.5 8 7V17C8 17.5 7.5 18 7 18C6.5 18 6 17.5 6 17V7C6 6.5 6.5 6 7 6ZM10.6 12.8 16.5 16.9C17.1 17.3 18 16.9 18 16.1V7.9C18 7.1 17.1 6.7 16.5 7.1L10.6 11.2C10.1 11.6 10.1 12.4 10.6 12.8Z',
    next: 'M7.6 16.9 13.4 12.8C13.9 12.4 13.9 11.6 13.4 11.2L7.6 7.1C6.9 6.7 6 7.1 6 7.9V16.1C6 16.9 6.9 17.3 7.6 16.9ZM16 7V17C16 17.5 16.5 18 17 18C17.5 18 18 17.5 18 17V7C18 6.5 17.5 6 17 6C16.5 6 16 6.5 16 7Z',
    full: 'M6 14C5.4 14 5 14.4 5 15V18C5 18.6 5.4 19 6 19H9C9.6 19 10 18.6 10 18C10 17.4 9.6 17 9 17H7V15C7 14.4 6.6 14 6 14ZM6 10C6.6 10 7 9.6 7 9V7H9C9.6 7 10 6.6 10 6C10 5.4 9.6 5 9 5H6C5.4 5 5 5.4 5 6V9C5 9.6 5.4 10 6 10ZM17 17H15C14.4 17 14 17.4 14 18C14 18.6 14.4 19 15 19H18C18.6 19 19 18.6 19 18V15C19 14.4 18.6 14 18 14C17.4 14 17 14.4 17 15V17ZM14 6C14 6.6 14.4 7 15 7H17V9C17 9.6 17.4 10 18 10C18.6 10 19 9.6 19 9V6C19 5.4 18.6 5 18 5H15C14.4 5 14 5.4 14 6Z',
    downR: 'M8.1 9.3 12 13.2 15.9 9.3C16.3 8.9 16.9 8.9 17.3 9.3C17.7 9.7 17.7 10.3 17.3 10.7L12.7 15.3C12.3 15.7 11.7 15.7 11.3 15.3L6.7 10.7C6.3 10.3 6.3 9.7 6.7 9.3C7.1 8.9 7.7 8.9 8.1 9.3Z',
    down: 'M7.4 8.6 12 13.2 16.6 8.6 18 10 12 16 6 10 7.4 8.6Z',
    up: 'M7.4 15.4 12 10.8 16.6 15.4 18 14 12 8 6 14 7.4 15.4Z',
    gear: 'M19.5 12C19.5 11.8 19.5 11.5 19.5 11.3L21.3 9.9C21.8 9.6 21.8 9 21.6 8.6L19.7 5.4C19.5 4.9 18.9 4.8 18.5 5L16.3 5.9C15.9 5.6 15.6 5.4 15.1 5.2L14.9 2.9C14.8 2.4 14.4 2 13.9 2H10.1C9.6 2 9.2 2.4 9.1 2.9L8.9 5.2C8.4 5.4 8.1 5.6 7.7 5.9L5.5 5C5.1 4.8 4.5 4.9 4.3 5.4L2.4 8.6C2.2 9 2.2 9.6 2.7 9.9L4.5 11.3C4.5 11.5 4.5 11.8 4.5 12C4.5 12.2 4.5 12.5 4.5 12.7L2.7 14.1C2.2 14.4 2.2 15 2.4 15.4L4.3 18.6C4.5 19.1 5.1 19.2 5.5 19L7.7 18.1C8.1 18.4 8.4 18.6 8.9 18.8L9.1 21.1C9.2 21.6 9.6 22 10.1 22H13.9C14.3 22 14.8 21.6 14.9 21.1L15.1 18.8C15.6 18.6 15.9 18.4 16.3 18.1L18.5 19C18.9 19.2 19.5 19.1 19.7 18.6L21.6 15.4C21.8 15 21.7 14.4 21.3 14.1L19.5 12.7C19.5 12.5 19.5 12.2 19.5 12ZM12 15.5C10.1 15.5 8.5 13.9 8.5 12C8.5 10.1 10.1 8.5 12 8.5C14 8.5 15.6 10.1 15.6 12C15.6 13.9 14 15.5 12 15.5Z',
    search: 'M15.5 14H14.7L14.4 13.7C15.6 12.3 16.3 10.4 15.9 8.4C15.4 5.6 13.1 3.4 10.3 3C6.1 2.5 2.5 6.1 3 10.3C3.4 13.1 5.6 15.4 8.4 15.9C10.4 16.3 12.3 15.6 13.7 14.4L14 14.7V15.5L18.2 19.7C18.7 20.2 19.3 20.2 19.7 19.7C20.2 19.4 20.2 18.7 19.7 18.3L15.5 14ZM9.5 14C7 14 5 12 5 9.5C5 7 7 5 9.5 5C12 5 14 7 14 9.5C14 12 12 14 9.5 14Z',
    sort: 'M3 18H9V16H3V18ZM3 6V8H21V6H3ZM3 13H15V11H3V13Z',
    tune: 'M3 17V19H9V17H3ZM3 5V7H13V5H3ZM13 21V19H21V17H13V15H11V21H13ZM7 9V11H3V13H7V15H9V9H7ZM21 13V11H11V13H21ZM15 9H17V7H21V5H17V3H15V9Z',
    photos: 'M20 4V16H8V4H20ZM20 2H8C6.9 2 6 2.9 6 4V16C6 17.1 6.9 18 8 18H20C21.1 18 22 17.1 22 16V4C22 2.9 21.1 2 20 2ZM11.5 11.7 13.2 13.9 15.7 10.8 19 15H9L11.5 11.7ZM2 6V20C2 21.1 2.9 22 4 22H18V20H4V6H2Z',
    replay: 'M12 5V2.2C12 1.8 11.4 1.5 11.2 1.9L7.4 5.7C7.2 5.9 7.2 6.1 7.4 6.4L11.2 10.2C11.4 10.5 12 10.2 12 9.8V7C15.8 7 18.7 10.4 17.9 14.3C17.4 16.5 15.6 18.4 13.3 18.8C9.7 19.6 6.6 17.2 6 13.8C6 13.4 5.6 13 5.1 13C4.5 13 4 13.5 4.1 14.1C4.7 18.5 8.9 21.8 13.6 20.9C16.7 20.2 19.2 17.7 19.8 14.6C20.9 9.5 16.9 5 12 5Z',
    moreH: 'M6 10C4.9 10 4 10.9 4 12C4 13.1 4.9 14 6 14C7.1 14 8 13.1 8 12C8 10.9 7.1 10 6 10ZM18 10C16.9 10 16 10.9 16 12C16 13.1 16.9 14 18 14C19.1 14 20 13.1 20 12C20 10.9 19.1 10 18 10ZM12 10C10.9 10 10 10.9 10 12C10 13.1 10.9 14 12 14C13.1 14 14 13.1 14 12C14 10.9 13.1 10 12 10Z',
    drop: 'M12 2C6.7 6.6 4 10.5 4 13.8C4 18.8 7.8 22 12 22C16.2 22 20 18.8 20 13.8C20 10.5 17.3 6.6 12 2ZM12 20C8.7 20 6 17.4 6 13.8C6 11.4 8 8.3 12 4.6C16 8.3 18 11.4 18 13.8C18 17.4 15.3 20 12 20ZM7.8 14C8.2 14 8.5 14.2 8.6 14.6C9 16.8 10.8 17.6 12.2 17.5C12.7 17.5 13 17.8 13 18.2C13 18.7 12.7 19 12.3 19C10.2 19.1 7.6 17.9 7.1 14.9C7 14.4 7.4 14 7.8 14Z'
  };
  // Bottom bar artwork, the app's own paths (lib/ui/icons/toast_icons.dart): outline, filled.
  var TOAST = 'M5 9C2.5 7.7 3 4 6.5 3.5C8.7 3.1 10.5 3.9 12 5C13.5 3.9 15.3 3.1 17.5 3.5C21 4 21.5 7.7 19 9V19.5Q19 21 17.5 21H6.5Q5 21 5 19.5Z';
  var SLICE = 'V7.4C4.5 6.9 4.6 3.9 6.6 3.9Q7.7 3.9 8.2 4.6Q8.7 3.9 9.8 3.9C11.8 3.9 11.9 6.9 10.8 7.4V';
  var SLICE2 = 'V7.4C12.5 6.9 12.6 3.9 14.6 3.9Q15.7 3.9 16.2 4.6Q16.7 3.9 17.8 3.9C19.8 3.9 19.9 6.9 18.8 7.4V';
  var FOUR = 'M4 7C3 6 3.5 4 5 4Q6 4 7 5Q8 4 9 4C10.5 4 11 6 10 7V10H4ZM14 7C13 6 13.5 4 15 4Q16 4 17 5Q18 4 19 4C20.5 4 21 6 20 7V10H14ZM4 17C3 16 3.5 14 5 14Q6 14 7 15Q8 14 9 14C10.5 14 11 16 10 17V20H4ZM14 17C13 16 13.5 14 15 14Q16 14 17 15Q18 14 19 14C20.5 14 21 16 20 17V20H14Z';
  var GEAR = 'M10 2.5H14L14.6 5.1 16.2 5.8 18.5 4.4 21.3 7.2 19.9 9.5 20.6 11.1 23 11.7V15.7L20.4 16.3 19.7 17.9 21.1 20.2 18.3 23 16 21.6 14.4 22.3 13.8 24.7H9.8L9.2 22.1 7.6 21.4 5.3 22.8 2.5 20 3.9 17.7 3.2 16.1 0.8 15.5V11.5L3.4 10.9 4.1 9.3 2.7 7 5.5 4.2 7.8 5.6 9.4 4.9Z';
  var GEARTOAST = 'M8 12C6.7 11.2 7.2 9.3 9 9.3Q10.5 9.3 11.8 10.3Q13.2 9.3 14.6 9.3C16.4 9.3 16.9 11.2 15.6 12V17.5H8Z';
  var NAV = {
    home: ['<path d="M5.6 10.5' + SLICE + '10.5M13.6 10.5' + SLICE2 + '10.5M16 15.2H18.5"/><rect x="3" y="10.5" width="18" height="9.5" rx="2.5"/>',
      '<path fill-rule="evenodd" d="M5.6 9.3' + SLICE + '9.3ZM13.6 9.3' + SLICE2 + '9.3ZM5.5 10.5H18.5Q21.5 10.5 21.5 13.5V17Q21.5 20.5 18.5 20.5H5.5Q2.5 20.5 2.5 17V13.5Q2.5 10.5 5.5 10.5ZM15.6 14.4H18.9V16H15.6Z"/>'],
    browse: ['<path d="' + FOUR + '"/>', '<path d="' + FOUR + '"/>'],
    reels: ['<path d="' + TOAST + 'M10 10V16L15.5 13Z"/>', '<path fill-rule="evenodd" d="' + TOAST + 'M10 10V16L15.5 13Z"/>'],
    feed: ['<path d="' + TOAST + 'M8.5 10H15.5M8.5 14H15.5M8.5 18H13"/>', '<path fill-rule="evenodd" d="' + TOAST + 'M8 9H16V11H8ZM8 13H16V15H8ZM8 17H13.5V19H8Z"/>'],
    settings: ['<g transform="translate(2 0) scale(.82)" stroke-width="2.13"><path d="' + GEAR + GEARTOAST + '"/></g>',
      '<g transform="translate(2 0) scale(.82)"><path fill-rule="evenodd" d="' + GEAR + GEARTOAST + '"/></g>']
  };

  // The app's mark in the Home header (lib/features/home/ui/toasty_mark.dart), as it is drawn there.
  var marks = 0;
  function logo() {
    var n = 'tm' + (++marks);
    var box = '<g mask="url(#' + n + 'm)"><path fill="#B48455" transform="translate(56 180) scale(2) translate(-180.90625 -335.34375)" d="M281.375 335.34375L197.0625 359.875 180.90625 380.3125 254.28125 405.90625 275.5625 380.09375 281.15625 382.46875 286.75 380.09375 308.90625 406.5625 381.625 380.75 364.625 358.59375ZM281.375 342.03125L340.34375 359.4375 281.375 376 221.78125 358.78125ZM286 393.21875L285.78125 471.09375 364.09375 439.03125 364.3125 395.375 305.59375 414.71875 288.375 393.21875ZM274.71875 393.4375L257.5 414.9375 198.78125 395.59375 199 439.25 277.3125 471.3125 277.09375 393.4375Z"/></g>';
    var slice = 'M6 60V-84C-2-91-3-104 5-112C14-121 27-121 37-112C49-122 62-121 72-112C81-102 82-89 73-84V60Z';
    function sl(x, y) { return '<path transform="translate(' + x + ' ' + y + ') skewY(16.4) scale(1.15 .82)" fill="#FFE1A3" stroke="#B48455" stroke-width="12" stroke-linejoin="round" d="' + slice + '"/>'; }
    return '<svg width="25.9" height="20" viewBox="56 142 402 310" aria-hidden="true"><defs>' +
      '<mask id="' + n + 'm" maskUnits="userSpaceOnUse" x="0" y="0" width="512" height="600"><rect width="512" height="600" fill="#fff"/><path d="M382 332V375" stroke="#000" stroke-width="9" stroke-linecap="round"/></mask>' +
      '<clipPath id="' + n + 't"><path d="M0 0H512V230.625H374.875L256.9375 264.3125 136.5625 229.875H0Z"/></clipPath>' +
      '<clipPath id="' + n + 'f"><path d="M0 226.875H136.5625L256.9375 261.3125 374.875 227.625H512V512H0Z"/></clipPath></defs>' +
      box +
      '<g clip-path="url(#' + n + 't)">' + sl(242, 240) + sl(182, 257) + '</g>' +
      '<g clip-path="url(#' + n + 'f)">' + box + '</g>' +
      '<path fill="#FFE1A3" d="M373 351L400 341V354L373 364Z"/></svg>';
  }  IC.expand = 'M21 8.6V4c0-.6-.5-1-1-1h-4.6c-.9 0-1.3 1.1-.7 1.7l1.6 1.6-10 10-1.6-1.6C4.1 15.1 3 15.5 3 16.4V20c0 .6.5 1 1 1h4.6c.9 0 1.3-1.1.7-1.7l-1.6-1.6 10-10 1.6 1.6c.6.6 1.7.2 1.7-.7z';
  IC.close = 'M18.3 5.7a1 1 0 0 0-1.4 0L12 10.6 7.1 5.7a1 1 0 0 0-1.4 1.4l4.9 4.9-4.9 4.9a1 1 0 1 0 1.4 1.4l4.9-4.9 4.9 4.9a1 1 0 0 0 1.4-1.4L13.4 12l4.9-4.9a1 1 0 0 0 0-1.4z';
  IC.fast = 'M5.6 16.9l5.8-4.1c.6-.4.6-1.2 0-1.6L5.6 7.1C4.9 6.7 4 7.1 4 7.9v8.2c0 .8.9 1.2 1.6.8zM13 7.9v8.2c0 .8.9 1.2 1.6.8l5.8-4.1c.6-.4.6-1.2 0-1.6l-5.8-4.1c-.7-.4-1.6 0-1.6.8z';
  IC.top = 'M13 19V7.8l4.9 4.9a1 1 0 0 0 1.4-1.4l-6.6-6.6a1 1 0 0 0-1.4 0l-6.6 6.6a1 1 0 1 0 1.4 1.4L11 7.8V19a1 1 0 0 0 2 0z';
  IC.info = 'M11 7h2v2h-2zm0 4h2v6h-2zm1-9a10 10 0 1 0 0 20 10 10 0 0 0 0-20zm0 18a8 8 0 1 1 0-16 8 8 0 0 1 0 16z';
  IC.list = 'M4 10.500c-.8 0-1.500.7-1.500 1.500s.7 1.500 1.500 1.500 1.500-.7 1.500-1.500-.7-1.500-1.500-1.500zm0-6c-.8 0-1.500.7-1.500 1.500S3.200 7.500 4 7.500 5.500 6.800 5.500 6 4.800 4.500 4 4.500zm0 12c-.8 0-1.500.7-1.500 1.500s.7 1.500 1.500 1.500 1.500-.7 1.500-1.500-.7-1.500-1.500-1.500zM8 19h12c.6 0 1-.4 1-1s-.4-1-1-1H8c-.6 0-1 .4-1 1s.4 1 1 1zm0-6h12c.6 0 1-.4 1-1s-.4-1-1-1H8c-.6 0-1 .4-1 1s.4 1 1 1zM7 6c0 .6.4 1 1 1h12c.6 0 1-.4 1-1s-.4-1-1-1H8c-.6 0-1 .4-1 1z';
  IC.gridv = 'M5.02 11.02H9C10.08 11.02 11.02 10.08 11.02 9V5.02C11.02 3.89 10.08 3 9 3H5.02C3.89 3 3 3.89 3 5.02V9C3 10.08 3.89 11.02 5.02 11.02ZM5.02 21H9C10.08 21 11.02 20.11 11.02 18.98V15C11.02 13.92 10.08 12.98 9 12.98H5.02C3.89 12.98 3 13.92 3 15V18.98C3 20.11 3.89 21 5.02 21ZM12.98 5.02V9C12.98 10.08 13.92 11.02 15 11.02H18.98C20.11 11.02 21 10.08 21 9V5.02C21 3.89 20.11 3 18.98 3H15C13.92 3 12.98 3.89 12.98 5.02ZM15 21H18.98C20.11 21 21 20.11 21 18.98V15C21 13.92 20.11 12.98 18.98 12.98H15C13.92 12.98 12.98 13.92 12.98 15V18.98C12.98 20.11 13.92 21 15 21Z';
  IC.backR = 'M18.98 11.02H7.83L12.7 6.14C13.08 5.72 13.08 5.11 12.7 4.69C12.33 4.31 11.67 4.31 11.3 4.69L4.69 11.3C4.31 11.67 4.31 12.33 4.69 12.7L11.3 19.31C11.67 19.69 12.33 19.69 12.7 19.31C13.08 18.89 13.08 18.28 12.7 17.86L7.83 12.98H18.98C19.55 12.98 20.02 12.56 20.02 12C20.02 11.44 19.55 11.02 18.98 11.02Z';
  IC.rot = 'M14.81 4.83 12.7 2.72C12.09 2.06 11.02 2.53 11.02 3.42V4.08C7.08 4.55 3.98 7.92 3.98 12C3.98 15.66 6.42 18.7 9.75 19.69C10.41 19.88 11.02 19.36 11.02 18.7C11.02 18.28 10.73 17.86 10.31 17.77C7.83 17.02 6 14.72 6 12C6 9.05 8.16 6.56 11.02 6.09V7.64C11.02 8.53 12.05 8.95 12.7 8.34L14.81 6.23C15.23 5.86 15.23 5.25 14.81 4.83ZM19.69 9.75C19.5 9.19 19.31 8.67 19.03 8.16C18.7 7.59 17.91 7.5 17.44 7.97C17.11 8.3 17.06 8.77 17.25 9.14C17.48 9.52 17.62 9.89 17.77 10.31C17.86 10.73 18.28 11.02 18.7 11.02C19.36 11.02 19.88 10.36 19.69 9.75ZM12.98 18.7C12.98 19.36 13.64 19.83 14.25 19.64C14.81 19.5 15.33 19.27 15.84 18.98C16.41 18.7 16.5 17.91 16.03 17.44C15.7 17.11 15.23 17.06 14.86 17.25C14.48 17.44 14.11 17.62 13.69 17.72C13.27 17.86 12.98 18.23 12.98 18.7ZM17.44 16.03C17.91 16.5 18.7 16.41 18.98 15.84C19.27 15.33 19.5 14.81 19.69 14.25C19.83 13.64 19.36 12.98 18.7 12.98C18.23 12.98 17.86 13.27 17.77 13.69C17.62 14.11 17.48 14.48 17.25 14.86C17.06 15.23 17.16 15.75 17.44 16.03Z';
  IC.slides = 'M9.98 9.05V14.95C9.98 15.38 10.5 15.61 10.83 15.33L14.53 12.38C14.77 12.19 14.77 11.81 14.53 11.62L10.83 8.67C10.5 8.39 9.98 8.62 9.98 9.05ZM18.98 3H5.02C3.89 3 3 3.89 3 5.02V18.98C3 20.11 3.89 21 5.02 21H18.98C20.11 21 21 20.11 21 18.98V5.02C21 3.89 20.11 3 18.98 3ZM18 18.98H6C5.44 18.98 5.02 18.56 5.02 18V6C5.02 5.44 5.44 5.02 6 5.02H18C18.56 5.02 18.98 5.44 18.98 6V18C18.98 18.56 18.56 18.98 18 18.98Z';
  IC.starR = 'M12 17.25 16.17 19.78C16.92 20.25 17.86 19.55 17.62 18.7L16.55 13.97L20.2 10.78C20.86 10.22 20.53 9.14 19.64 9.05L14.81 8.62L12.94 4.17C12.56 3.38 11.44 3.38 11.06 4.17L9.19 8.62L4.36 9.05C3.47 9.09 3.14 10.22 3.8 10.78L7.45 13.97L6.38 18.7C6.14 19.55 7.08 20.25 7.83 19.78L12 17.25Z';
  IC.starO = 'M19.64 9.05 14.81 8.62 12.94 4.17C12.56 3.38 11.44 3.38 11.06 4.17L9.19 8.62L4.36 9.05C3.47 9.09 3.14 10.22 3.8 10.78L7.45 13.97L6.38 18.7C6.14 19.55 7.08 20.25 7.83 19.78L12 17.25L16.17 19.78C16.92 20.25 17.86 19.55 17.62 18.7L16.55 13.97L20.2 10.78C20.86 10.22 20.53 9.09 19.64 9.05ZM12 15.42 8.25 17.67 9.23 13.41 5.91 10.5 10.31 10.12 12 6.09 13.69 10.12 18.09 10.5 14.77 13.41 15.75 17.67 12 15.42Z';
  IC.biz = 'M12 6.98V3H2.02V21H21.98V6.98H12ZM6 18.98H3.98V17.02H6V18.98ZM6 15H3.98V12.98H6V15ZM6 11.02H3.98V9H6V11.02ZM6 6.98H3.98V5.02H6V6.98ZM9.98 18.98H8.02V17.02H9.98V18.98ZM9.98 15H8.02V12.98H9.98V15ZM9.98 11.02H8.02V9H9.98V11.02ZM9.98 6.98H8.02V5.02H9.98V6.98ZM20.02 18.98H12V17.02H14.02V15H12V12.98H14.02V11.02H12V9H20.02V18.98ZM18 11.02H15.98V12.98H18V11.02ZM18 15H15.98V17.02H18V15Z';
  IC.closeR = 'M18.28 5.72C17.91 5.3 17.3 5.3 16.88 5.72L12 10.59L7.12 5.72C6.7 5.3 6.09 5.3 5.72 5.72C5.3 6.09 5.3 6.7 5.72 7.12L10.59 12L5.72 16.88C5.3 17.3 5.3 17.91 5.72 18.28C6.09 18.7 6.7 18.7 7.12 18.28L12 13.41L16.88 18.28C17.3 18.7 17.91 18.7 18.28 18.28C18.7 17.91 18.7 17.3 18.28 16.88L13.41 12L18.28 7.12C18.7 6.75 18.7 6.09 18.28 5.72Z';
  IC.chevL = 'M15.41 7.41L14 6l-6 6 6 6 1.41-1.41L10.83 12z';
  IC.chevR = 'M10 6L8.59 7.41 13.17 12l-4.58 4.59L10 18l6-6z';
  IC.photoLib = 'M22 16V4c0-1.1-.9-2-2-2H8c-1.1 0-2 .9-2 2v12c0 1.1.9 2 2 2h12c1.1 0 2-.9 2-2zm-11-4l2.03 2.71L16 11l4 5H8l3-4zM2 6v14c0 1.1.9 2 2 2h14v-2H4V6H2z';
  var SLICEFACE = '<svg width="40" height="40" viewBox="0 0 32 32"><rect x="7" y="7" width="18" height="19" rx="4.5" fill="#8A5A2B"/><rect x="9.5" y="9.5" width="13" height="14" rx="3" fill="#F0C778"/><circle cx="13.6" cy="15.5" r="1.3" fill="#3A2A1E"/><circle cx="18.6" cy="15.5" r="1.3" fill="#3A2A1E"/><path d="M13.6 19.4Q16.2 21.2 18.8 19.4" fill="none" stroke="#3A2A1E" stroke-width="1.4" stroke-linecap="round"/></svg>';
  function ic(name, size) {
    return '<svg class="i" width="' + size + '" height="' + size + '" viewBox="0 0 24 24" aria-hidden="true"><path d="' + IC[name] + '"/></svg>';
  }

  // ---------------------------------------------------------------- the toaster library (titles, people, studios, dates, tags as on the demo server)
  var PEOPLE = [, "Big Red", "Chromewell", "Miss Ivory", "Duo Slot", "The Graphite", "Rosie", "Old Faithful"];
  var S = "Slot Machine Productions", G = "Golden Hour Toastworks", C = "Crumb & Co. Pictures", E = "Element Test Films";
  var V = {}, GAL = {};
  [
    [1, "Pop Goes the Sourdough", [6], G, "Oct 4, 2024", 720, 8.767, 1, "reels sour vert"],
    [2, "Inside the Slot", [5], S, "Aug 3, 2024", 720, 8.7, 0, "slow close"],
    [3, "Deep in the Slot, Part II", [4, 5], S, "Aug 19, 2024", 1080, 11.167, 0, "close"],
    [4, "Morning Routine, Take 7", [3, 6], G, "Jul 20, 2024", 720, 8.5, 0, "gold docu"],
    [5, "Golden Brown, Take 41", [6], G, "Jul 14, 2024", 720, 9.9, 0, "gold"],
    [6, "Morning Routine, Take 8", [6], G, "Jul 21, 2024", 720, 10.167, 1, "gold docu"],
    [7, "The Pop, Frame by Frame", [1, 2], C, "Feb 11, 2024", 1080, 10, 0, "gold slow close"],
    [8, "Two Slices, One Lever", [3, 4], S, "May 28, 2024", 720, 9, 0, "close lever"],
    [9, "First Light: Element Test No. 3", [4], E, "Mar 2, 2024", 1080, 10, 0, "slow docu"],
    [10, "The Lowering Ceremony", [3], S, "Jun 10, 2024", 720, 8, 0, "slow lever"],
    [11, "Incident Report #212 (Unedited)", [1], E, "Apr 17, 2024", 1080, 13, 0, "burnt docu"],
    [12, "Restoration, Day 9", [2], C, "May 5, 2024", 720, 7.033, 0, "vint lever rest"],
    [13, "The Green Room Sessions", [1, 6], C, "Jun 30, 2024", 720, 12.767, 0, "lever docu"],
    [14, "Setting 4 vs. Setting 5", [2, 4], E, "Sep 25, 2024", 720, 15.833, 0, "gold docu"],
    [15, "Smile Protocol", [3], G, "Sep 15, 2024", 720, 25.367, 0, "close smiley"],
    [16, "Midnight Pop (Directors Cut)", [1, 5], E, "Sep 2, 2024", 720, 20.433, 1, "burnt reels vert"],
    [17, "Midnight Pop", [5], E, "Sep 1, 2024", 720, 21.8, 0, "burnt close"],
    [18, "A Slice Arrives", [7], C, "Oct 28, 2024", 720, 10, 1, "reels lever vert"],
    [19, "Side Profile Study", [2, 7], S, "Oct 20, 2024", 720, 10, 1, "reels vint vert"],
    [20, "Ivory, Unhurried", [3], S, "Oct 12, 2024", 720, 10, 1, "slow reels vert"]
  ].forEach(function (r) {
    V[r[0]] = { id: r[0], t: r[1], who: r[2], st: r[3], date: r[4], res: r[5] + "p", d: r[6], tall: !!r[7], tags: r[8].split(" "),
      names: r[2].map(function (p) { return PEOPLE[p]; }), len: clock(Math.round(r[6])), a: r[7] ? 9 / 16 : 16 / 9 };
  });
  // Markers of the library: a gap in every progress line (metadata_ribbon.dart 2, seek bars 3) and the name beside the time
  [[5, 6.5, "Perfect color"], [7, 4.2, "The pop"], [11, 5, "Smoke appears"], [12, 3.1, "Lever springs"], [15, 2, "The smile"]].forEach(function (m) { V[m[0]].mk = m[1]; V[m[0]].mn = m[2]; });
  function gap(n, id) { var v = V[id]; n.classList.toggle("gap", !!v.mk); if (v.mk) n.style.setProperty("--m", v.mk / v.d * 100 + "%"); }
  // Galleries; the Feed's collage cells are the app's own layout (feed_album_layout.dart) for a 328 wide card
  [
    [1, "The Breakfast Club", 3, [], "3 images", [384, [0, 0, 217, 163], [219, 0, 109, 163], [0, 165, 328, 219]]],
    [2, "Burnt Offerings", 3, [], "3 images", [410, [65, 0, 197, 144], [65, 145, 197, 132], [65, 278, 197, 132]]],
    [3, "Portraits of the Collection", 6, [1, 2, 3, 4, 5, 6], "", [304, [0, 0, 112, 143], [114, 0, 214, 143], [0, 145, 88, 159], [90, 145, 238, 159]]],
    [4, "Slot Studies", 3, [], "3 images", [287, [0, 0, 135, 196], [0, 198, 135, 89], [137, 0, 191, 287]]]
  ].forEach(function (r) { GAL[r[0]] = { id: r[0], t: r[1], n: r[2], who: r[3], sub: r[4], md: ["", "10-01", "08-15", "06-01", "09-10"][r[0]], h: r[5][0], cells: r[5].slice(1) }; });
  // Their pictures: title, date, rating of 100, height at 900 wide, size of the file, performer
  var SHOTS = {
    1: [["Toast on a plate", "Jan 10, 2024", 70, 675, 80866], ["Toasts for breakfast", "Feb 11, 2024", 77, 1350, 86720], ["Breakfast plate", "Mar 12, 2024", 84, 600, 67068]],
    2: [["Happy and sad, side by side", "Apr 13, 2024", 91, 659, 81846], ["The stack", "May 14, 2024", 98, 600, 58185], ["A slice, close up", "Jun 15, 2024", 74, 600, 90180]],
    3: [["Big Red, studio portrait", "Jul 16, 2024", 81, 1154, 57252, 1], ["Rosie among the appliances", "Aug 17, 2024", 88, 600, 71553, 6], ["The Graphite, monochrome", "Sep 18, 2024", 95, 1621, 92736, 5], ["Chromewell, three-quarter view", "Jan 10, 2024", 71, 600, 74076, 2], ["Duo Slot on the shelf", "Feb 11, 2024", 78, 1350, 94948, 4], ["Miss Ivory, window light", "Mar 12, 2024", 85, 1350, 65231, 3]],
    4: [["Mid-pop", "Apr 13, 2024", 92, 1322, 101661], ["Old Faithful, up close", "May 14, 2024", 99, 600, 24117, 7], ["Bread at rest", "Jun 15, 2024", 75, 1350, 54440]]
  };
  var HOME = [8, 11, 6, 14, "s", 15, 9, 3, 1, 17, 12, 20, 13, 5, 18], SPARE = [7, 10, 2, 16, 19, 4];
  var FEED = [12, 14, "g3", 5, 17, "g1", 15, 8, 2, "g4", 13, 11];
  var REELS = [20, 18, 1, 15, 6, 19, 16, 17];

  // What you like (and pass on) decides the order, like the app's For you: shared people, studio and tags.
  var liked = new Set(), saved = new Set(), meh = new Set(), played = [], drops = {};
  function rel(a, b) {
    var s = a.st === b.st ? 1.4 : 0;
    a.who.forEach(function (p) { if (b.who.indexOf(p) >= 0) s += 3; });
    a.tags.forEach(function (t) { if (b.tags.indexOf(t) >= 0) s += .7; });
    return s;
  }
  function info(k) { return V[k] || { st: C, who: GAL[k.slice(1)].who, tags: [] }; }
  function rank(ids, about) {
    return ids.map(function (id, i) {
      var v = V[id], s = -i * .12, p = played.lastIndexOf(id);
      if (about) s += rel(v, V[about]) * .1;
      liked.forEach(function (l) { if (l !== id) s += rel(v, info(l)) * 1.2; });
      meh.forEach(function (l) { s -= l === id ? 50 : rel(v, info(l)); });
      if (p >= 0) s -= 14 + p * .5;     // played already: the one played longest ago first
      return [s, id];
    }).sort(function (a, b) { return b[0] - a[0]; }).map(function (x) { return x[1]; });
  }

  // ---------------------------------------------------------------- markup
  function cover(id, eager) { return '<img ' + (eager ? "src" : "data-src") + '="' + base + "pic/v" + id + '.webp" alt="" decoding="async">'; }
  function face(p, cls) { return '<img class="' + (cls || "av") + '" src="' + base + "pic/p" + p + '.webp" alt="" decoding="async">'; }
  function line(v) { return '<div class="ln"><span>' + v.names.slice(0, 2).join(", ") + "</span>" + (v.names.length > 2 ? "<b>+" + (v.names.length - 2) + "</b>" : "") + "</div>"; }
  function stud(v) { return '<span class="ov stu">' + v.st.replace("&", "&amp;") + "</span>"; }
  function mark(kind, id, cls, name, size, wrap) {
    return '<button type="button" class="' + cls + " " + kind + ' pr-t" data-mark-' + kind + '="' + id + '" aria-pressed="false" aria-label="' + name + '">' + (wrap ? "<i>" : "") + ic(kind === "like" ? "heart" : kind, size) + (wrap ? "</i>" : "") + "</button>";
  }
  function card(id, next, eager) {
    var v = V[id];
    return '<div class="card pr-t" data-v="' + id + '"><div class="th wait">' + cover(id, eager) + stud(v) +
      '<span class="ov specs"><b>' + v.res + "</b>" + v.len + '</span><i class="rib" hidden><i></i></i></div>' +
      '<div class="meta"><span class="avt">' + face(v.who[0]) + '</span><div class="txt"><div class="ttl">' + v.t + "</div>" + line(v) + "</div>" +
      (next ? "" : '<span class="dots" data-off>' + ic("more", 16) + "</span>") + "</div>" +
      '<button type="button" class="hit" tabindex="-1" data-open="' + id + '" aria-label="' + esc(v.t) + ", " + v.len + '"></button></div>';
  }
  function shelf() {
    return '<div class="shelf hs" data-shelf role="group" aria-label="Photo sets">' + [3, 1, 4, 2].map(function (g) {
      var x = GAL[g];
      return '<div class="set pr-t" data-g="' + g + '"><img data-src="' + base + "pic/g" + g + "-" + (g === 1 ? 2 : g === 3 ? 5 : g === 4 ? 3 : 3) + '.webp" alt=""><span class="cnt">' + ic("photos", 16) + x.n + '</span><div class="ttl">' + x.t + '</div><div class="sl">' + (x.who.length ? face(x.who[0]) + "<b>" + PEOPLE[x.who[0]] + "</b>" : "") + "<span>" + x.md + '</span></div><button type="button" class="gset" data-gal aria-label="' + x.t + ", " + x.n + ' images"></button><span class="dots" data-off>' + ic("more", 16) + "</span></div>";
    }).join("") + "</div>";
  }
  // A picture of a collage, and the count that opens the grid
  function gpic(g, i, css) { return '<button type="button" class="gpic" tabindex="-1" data-gpic="' + i + '" aria-label="' + SHOTS[g][i][0] + '" style="' + css + '"><img data-src="' + base + "pic/g" + g + "-" + (i + 1) + '.webp" alt=""></button>'; }
  function gcount(g) { return '<button type="button" class="gcount pr-t" data-gal aria-label="' + g.n + ' images">' + ic("photos", 16) + g.n + "</button>"; }
  function fcard(e) {
    if (typeof e === "string") {
      var g = GAL[e.slice(1)];
      return '<div class="fcard" data-g="' + g.id + '"><div class="fhead o" data-gal>' + (g.who.length ? face(g.who[0]) : "") + '<div class="txt"' + (g.who.length ? "" : ' style="margin-left:0"') + '><div class="ttl">' + g.t + "</div>" +
        (g.who.length ? line({ names: g.who.map(function (p) { return PEOPLE[p]; }) }) : '<div class="ln"><span>' + g.sub + "</span></div>") + '</div><span class="dots" data-off>' + ic("more", 16) + "</span></div>" +
        '<div class="gal" data-gal style="aspect-ratio:328/' + g.h + '">' + g.cells.map(function (c, i) {
          return gpic(g.id, i, 'left:' + (c[0] / 3.28).toFixed(3) + "%;top:" + (c[1] / g.h * 100).toFixed(3) + "%;width:" + (c[2] / 3.28).toFixed(3) + "%;height:" + (c[3] / g.h * 100).toFixed(3) + "%");
        }).join("") + '<span class="ov stu">Crumb &amp; Co. Pictures</span></div>' +
        '<div class="ffoot">' + gcount(g) + mark("meh", "g" + g.id, "rx", "Not for me", 20) + mark("like", "g" + g.id, "rx", "Like", 20) + "</div></div>";
    }
    var v = V[e];
    return '<div class="fcard" data-v="' + e + '"><div class="fhead o" data-full="' + e + '">' + face(v.who[0]) + '<div class="txt"><div class="ttl">' + v.t + "</div>" + line(v) + '</div><span class="dots" data-off>' + ic("more", 16) + "</span></div>" +
      '<div class="th fmedia wait" data-full="' + e + '" role="button" tabindex="-1" aria-label="' + esc(v.t) + ", " + v.len + '">' + cover(e) + stud(v) + '<span class="ov specs"><b>' + v.res.toUpperCase() + "</b>" + v.len + "</span>" +
      '<div class="fplay"><span class="ov left"></span><button type="button" class="fmute" tabindex="-1" data-mute aria-label="Sound"><i>' + ic("volOff", 18) + '</i></button><i class="rib' + (v.mk ? ' gap" style="--mg:1px;--m:' + v.mk / v.d * 100 + '%' : "") + '"><i class="fill"></i></i></div></div>' +
      '<div class="ffoot">' + mark("meh", e, "rx", "Not for me", 20) + mark("save", e, "rx", "Save", 20) + mark("like", e, "rx", "Like", 20) + "</div></div>";
  }
  var SYS = '<span>9:41</span><svg style="right:62px" width="16" height="15" viewBox="0 0 24 21"><path d="M12 19.5L23.6 5C23.2 4.7 18.7 1 12 1S.8 4.7.4 5z"/></svg><svg style="right:47px" width="13" height="13" viewBox="0 0 20 20"><path d="M20 0V20H0z"/></svg><svg style="right:32px" width="9" height="13" viewBox="0 0 10 20"><path d="M8.7 2H7V0H3v2H1.3C.6 2 0 2.6 0 3.3v15.4c0 .7.6 1.3 1.3 1.3h7.4c.7 0 1.3-.6 1.3-1.3V3.3C10 2.6 9.400 2 8.700 2z"/></svg>';
  var TABS = [["home", "Home"], ["reels", "Reels"], ["feed", "Feed"], ["browse", "Browse"], ["settings", "Settings"]];
  function chev() { return '<svg width="29" height="15" viewBox="0 0 29 15"><path d="M2 2l6 5.500-6 5.500"/><path d="M11 2l6 5.500-6 5.500"/><path d="M20 2l6 5.500-6 5.500"/></svg>'; }
  function skips() { return '<div class="skp b"><span>&minus;10</span>' + chev().replace("<svg", '<svg style="transform:scaleX(-1)"') + '</div><div class="skp f"><span>+10</span>' + chev() + "</div>"; }
  var FAST = '<div class="fast" aria-hidden="true">' + ic("fast", 18) + "2&times;</div>";
  function controls(full) {
    return '<div class="ctl cinema" tabindex="0" role="group" aria-label="Video"><div class="ring"><svg viewBox="0 0 40 40"><circle cx="20" cy="20" r="18.500" fill="none" stroke="#E8B56A" stroke-width="3" stroke-linecap="round" stroke-dasharray="80 200"/></svg></div>' + skips() +
      '<div class="grp"><i class="dim"></i><div class="ctop"><button type="button" class="cb plain" data-c="close" aria-label="' + (full ? "Back" : "Minimize player") + '">' + ic("downR", 26.4) + "</button>" +
      (full ? '<div class="fst"><b></b><span></span></div>' : '<span class="sp"></span><button type="button" class="auto" role="switch" aria-checked="true" data-c="auto" aria-label="Autoplay"><i><b>' + ic("play", 12) + "</b></i></button>") +
      '<span class="cb plain" data-off>' + ic("gear", 26.4) + '</span></div><div class="cmid"><button type="button" class="cb c56 pr-t" data-c="prev" aria-label="Previous">' + ic("prev", 40) + '</button><button type="button" class="cb c72 pr-t" data-c="play" aria-label="Pause">' + ic("pause", 56) + '</button><button type="button" class="cb c56 pr-t" data-c="next" aria-label="Next">' + ic("next", 40) + "</button></div>" +
      '<div class="cbot"><button type="button" class="time" data-c="time" aria-label="Time"></button><span class="chap" data-off hidden></span><span class="sp"></span>' + (full ? "" : '<span class="cb plain cx" data-off>' + ic("full", 26.4) + "</span>") + "</div>" +
      (full ? '<div class="acts hs"><button type="button" data-drop aria-label="Count">' + ic("drop", 20) + '<b>0</b></button><span class="chs" data-off hidden>' + ic("list", 20) + 'Chapters</span><span data-off>' + ic("info", 20) + 'Details</span><button type="button" class="save" data-mark-save="0" aria-pressed="false" aria-label="Save">' + ic("save", 20) + '<i>Save</i></button><span data-off class="mo">' + ic("moreH", 20) + '</span><button type="button" class="like" data-mark-like="0" aria-pressed="false" aria-label="Like">' + ic("heart", 20) + "Like</button></div>" : "") + "</div>" +
      '<div class="edge" tabindex="0" role="slider" aria-label="Seek" aria-valuemin="0"><i class="srail"><i class="fill"></i></i><i class="knobx"><i class="knob"></i></i></div><div class="bub" hidden></div>' + FAST + "</div>";
  }
  var root = el('<div class="tp" data-demo="phone" role="group" aria-label="The app, live"></div>');
  var scr = el('<div class="tp-scr at-home"></div>');
  root.appendChild(scr);
  scr.innerHTML =
    '<section class="pane home on" data-pane="home"><div class="vs hlist" tabindex="0" role="group" aria-label="For you"></div><div class="htop"><div class="hhead"><button type="button" class="alogo" data-top aria-label="Scroll to top">' + logo() + '</button><span class="ibtn" data-off>' + ic("search", 20) + "</span></div>" +
    '<div class="chips hs"><button type="button" class="chip on" data-top aria-pressed="true">For you</button><i class="cdiv"></i>' + ["Recently released scenes", "Recently added studios", "Recently released groups", "Recently added performers", "Recently released galleries"].map(function (c) { return '<span class="chip" data-off>' + c + "</span>"; }).join("") + "</div></div></section>" +
    '<section class="pane reels" data-pane="reels"><div class="rpager" tabindex="0" role="group" aria-label="Reels"></div><i class="rtscrim"></i>' + skips() + '<div class="rtop"><button type="button" class="rpill rmute" data-mute aria-label="Sound">' + ic("volOff", 22) + '</button><span class="sp"></span><span class="rpill" data-off>' + ic("sort", 20) + "<b>Sort by</b>" + ic("down", 18) + '</span><span class="rpill" data-off>' + ic("tune", 20) + "<b>Filter</b>" + ic("down", 18) + "</span></div>" + FAST +
    '<div class="flash"></div><div class="rbot"><i class="rscrim"></i><i class="rscrim low"></i><div class="rinfo"><div class="rtxt" data-off><div class="rttl"><span></span>' + ic("up", 18) + '</div><div class="rmeta"></div></div>' + mark("save", 0, "rb", "Save", 24, 1) + mark("like", 0, "rb", "Like", 24, 1) + "</div>" +
    '<div class="rprog" tabindex="0" role="slider" aria-label="Seek" aria-valuemin="0"><span class="rtime"></span><i class="rtrack"><i class="fill"></i></i><i class="rknobx"><i class="rknob"></i></i><span class="rbub" hidden></span></div></div></section>' +
    '<section class="pane feed" data-pane="feed"><div class="vs flist" tabindex="0" role="group" aria-label="Feed"></div><div class="ftop"><div class="fstrip"><div class="seg" role="radiogroup" aria-label="Show">' + [["all", "All"], ["v", "Scenes"], ["g", "Galleries"]].map(function (m, i) { return '<button type="button" role="radio" class="pr-t" data-mode="' + m[0] + '" aria-checked="' + !i + '"><i>' + m[1] + "</i></button>"; }).join("") + "</div></div>" + ["sortR", "filter", "tuneR"].map(function (n) { return '<span class="ibtn" data-off>' + ic(n, 20) + "</span>"; }).join("") + "</div>" +
    '<button type="button" class="totop" data-top aria-label="Back to top" hidden><b>' + ic("top", 24) + "</b></button></section>" +
    '<div class="stat" aria-hidden="true">' + SYS + "</div>" +
    '<nav class="tabs" aria-label="App">' + TABS.map(function (t, i) {
      var off = i > 2, pic = function (k) { return '<svg width="22" height="22" viewBox="0 0 24 24" aria-hidden="true">' + NAV[t[0]][k] + "</svg>"; };
      return "<" + (off ? "span data-off" : 'button type="button" data-tabto="' + t[0] + '"') + ' class="tab' + (off ? "" : " pr-t") + '"><b>' + pic(0) + "</b>" + t[1] + "</" + (off ? "span" : "button") + ">";
    }).join("") + "</nav>" +
    '<div class="plr" hidden><div class="wpage cinema"><div class="wstat" aria-hidden="true">' + SYS + '</div><div class="wstage"></div><div class="vs wlist" tabindex="0" role="group" aria-label="About this video and Up next"><div class="abt"></div><div class="pills"></div><div class="next"></div></div></div>' +
    '<div class="fly cinema" role="group" aria-label="Mini player"><img alt=""><video muted playsinline preload="auto" tabindex="-1" aria-hidden="true"></video><div class="mctl"><button type="button" class="mx" data-m="open" aria-label="Expand player">' + ic("expand", 22) + '</button><button type="button" class="mc" data-m="close" aria-label="Close player">' + ic("close", 22) + '</button><button type="button" class="mp" data-m="play" aria-label="Pause">' + ic("pause", 39) + '</button></div><i class="mline"><i class="fill"></i></i></div>' + controls(false) + '<div class="lnd">' + controls(true) + "</div></div>" +
    '<div class="fs" hidden></div><i class="handle"></i>';
  function q(s, r) { return (r || scr).querySelector(s); }
  function qa(s, r) { return [].slice.call((r || scr).querySelectorAll(s)); }
  var panes = { home: q(".pane.home"), reels: q(".pane.reels"), feed: q(".pane.feed") };
  var hlist = q(".hlist"), flist = q(".flist"), wlist = q(".wlist"), bar = q(".tabs"), plr = q(".plr"), fly = q(".fly"), wpage = q(".wpage"), wstage = q(".wstage"), wctl = q(".plr > .ctl"), pv = q(".fly > video"), pimg = q(".fly > img"), nextBox = q(".next");
  hlist.innerHTML = HOME.map(function (x, i) { return x === "s" ? shelf() : card(x, false, i < 3); }).join("");
  flist.innerHTML = FEED.map(fcard).join("");
  // a picture shows once it is decoded; until then the app's plain fill
  scr.addEventListener("load", function (e) { var t = e.target; if (t.tagName === "IMG") { var th = t.closest(".th"); if (th) th.classList.remove("wait"); } }, true);

  // ---------------------------------------------------------------- state
  var W = 360, H = 800, K = 1, ST = 68, SB = 24, host = null, full = false, land = false;      // land: the whole window on a phone held sideways
  var tab = "home", used = false, quiet = false, visible = false, lastIdx = -1;
  var BAR = function () { return 56 + SB; };
  function pt(e) { var r = scr.getBoundingClientRect(); return { x: (e.clientX - r.left) / K, y: (e.clientY - r.top) / K }; }
  // The frame in use plays; the other one rests on its picture until it is used or a word is picked (one clip at a time, as before).
  var inUse = null;
  function use() { if (!used || quiet || inUse !== "phone") { inUse = "phone"; used = true; quiet = false; rest(); rail.use(); sync(); if (D) D.sync(); if (tab === "feed") F.scrolled(); else if (tab === "home") HP.soon(); } }
  // Until somebody touches it, each screen does what a hand would do on it, as the recorded clips did: Home previews a card and
  // scrolls a row, Reels goes to the next one, the Feed scrolls to the next post. The first touch ends that.
  var offT = [];
  function showOff(i) {
    offT.forEach(clearTimeout); offT = [];
    if (used || quiet || calm() || i < 0 || full || G.open || D && D.busy()) return;
    function at(ms, fn) { offT.push(setTimeout(function () { if (!used && visible && !document.hidden) fn(); }, ms)); }
    function move(l, to) { halt(l); var from = l.scrollTop; if (l !== wlist && l.parentNode.parentNode === scr) bars.begin(); l.fl = run(900, function (u) { l.scrollTop = lerp(from, to, sheet(u)); }, function () { l.fl = null; bars.end(); }); if (l.fl) l.fl.own = true; }
    if (i === 0) { if (D) D.peek(at, move); at(3200, function () { if (tab === "home" && P.mode !== "full") move(hlist, 256); }); at(6000, function () { if (tab === "home") move(hlist, 0); }); }
    if (i === 2) { at(3500, function () { if (R.page < R.last) { R.go(1); if (R.anim) R.anim.own = true; } if (D) D.step(); }); }
    if (i === 3) { flist.scrollTop = 0; if (D) D.feed(at, move); at(3200, function () { if (tab === "feed") move(flist, 333); }); }
  }
  // A list that moves by itself stops where it is. Only the visitor's own fling takes the tap that stops it with it.
  function halt(l) { if (!l || !l.fl) return; if (l.fl.hand) noClick = 1; l.fl.stop(); l.fl = null; }
  function rest() { showOff(-1); [hlist, flist].concat(D ? D.lists : []).forEach(function (l) { if (l.fl && l.fl.own) { halt(l); bars.end(); } }); }

  // ---------------------------------------------------------------- the auto-hiding bars (auto_hide_bars.dart: 10 px threshold,
  // 1:1 follow, fling 300 px/s decides, 200 ms settle on (0,0,.2,1), 60 % opacity for the heads, back at the list's ends)
  var D = null;       // the desktop frame's demo (below)
  var bars = { p: 0, anim: null, to: 0, on: false, acc: 0, dir: 0, pos: 0, smp: [], edge: false, wheelT: 0 };
  bars.set = function (p) {
    bars.p = p;
    bar.style.transform = p ? "translateY(" + p * BAR() + "px)" : ""; bar.style.opacity = p ? 1 - .4 * p : "";
    [[".htop", 96], [".ftop", 49]].forEach(function (h) { var n = bars[h[0]] || (bars[h[0]] = q(h[0])); n.style.transform = p ? "translateY(" + -p * h[1] + "px)" : ""; n.style.opacity = p ? 1 - .4 * p : ""; });
    R.bot.style.transform = p ? "translateY(" + p * 56 + "px)" : "";
    F.top.style.transform = p ? "translateY(" + p * BAR() + "px)" : "";
    if (P.mode === "mini" && !mini.drag && !mini.anim) mini.rest();
  };
  bars.settle = function (to) {
    if (bars.anim) bars.anim.stop();
    bars.anim = null; bars.to = to;
    var from = bars.p, d = Math.abs(to - from);
    if (d < .002) { bars.set(to); return; }
    bars.anim = run(200 * Math.max(.45, d), function (u) { bars.set(lerp(from, to, decel(u))); }, function () { bars.anim = null; });
  };
  bars.begin = function () { if (bars.anim) { bars.anim.stop(); bars.anim = null; } bars.on = true; bars.acc = bars.dir = 0; bars.smp = []; };
  bars.follow = function (delta, edge) {
    bars.edge = !!edge;
    if (edge) { if (bars.p > 0 && !(bars.anim && bars.to === 0)) bars.settle(0); return; }
    if (!bars.on || !delta) return;
    bars.pos += delta; bars.smp.push([now(), bars.pos]);
    while (bars.smp.length > 2 && now() - bars.smp[0][0] > 100) bars.smp.shift();
    var dir = delta > 0 ? 1 : -1;
    if (dir !== bars.dir) { bars.dir = dir; bars.acc = 0; }
    bars.acc += Math.abs(delta);
    if (bars.acc < 10) return;
    bars.set(calm() ? (dir > 0 ? 1 : 0) : clamp(bars.p + dir * Math.min(Math.abs(delta), bars.acc - 10) / BAR(), 0, 1));
  };
  bars.end = function () {
    if (!bars.on) return;
    bars.on = false;
    if (bars.edge) { bars.settle(0); return; }
    if (bars.p <= .001 || bars.p >= .999) return;
    var a = bars.smp[0], b = bars.smp[bars.smp.length - 1], v = a && b && b[0] > a[0] && now() - b[0] < 120 ? (b[1] - a[1]) / (b[0] - a[0]) * 1000 : 0;
    bars.settle(Math.abs(v) >= 300 ? (v > 0 ? 1 : 0) : bars.p >= .5 ? 1 : 0);
  };
  bars.wheel = function () { if (!bars.on) bars.begin(); clearTimeout(bars.wheelT); bars.wheelT = setTimeout(bars.end, 160); };

  // ---------------------------------------------------------------- lists: the browser's own scrolling for touch and wheel, and for
  // the mouse a drag with the phone's own fling (ClampingScrollSimulation)
  var noClick = 0;
  function atEnd(l, dir) { return dir < 0 ? l.scrollTop <= .5 : l.scrollTop >= l.scrollHeight - l.clientHeight - 1; }
  function warm(l) {           // pictures two screens ahead
    var vh = l.vh || H, from = l.scrollTop - vh * .5, to = l.scrollTop + vh * 2.4;
    if (l.warmTo && to < l.warmTo) return;
    l.warmTo = to + vh * .4;
    qa("[data-src]", l).forEach(function (i) {
      var c = i.closest(".card,.fcard,.shelf,.dcard,.dpost") || i, y = topIn(c, l);
      if (y < l.warmTo && y + c.offsetHeight > from) { i.src = i.getAttribute("data-src"); i.removeAttribute("data-src"); }
    });
  }
  function rewarm(l) { l.warmTo = 0; warm(l); }
  [hlist, flist, wlist].forEach(function (l) {
    l.last = 0;
    l.addEventListener("scroll", function () {
      var y = l.scrollTop, d = y - l.last;
      l.last = y;
      if (l !== wlist) bars.follow(d, y <= 0 || y >= l.scrollHeight - l.clientHeight - 2);
      warm(l);
      if (l === hlist) { seenHome(); HP.scrolled(d); } else if (l === flist) F.scrolled(); else P.scrolled();
    }, { passive: true });
    l.addEventListener("wheel", function (e) { if (e.deltaY && !atEnd(l, e.deltaY)) { use(); if (l !== wlist) bars.wheel(); } }, { passive: true });
    l.addEventListener("touchstart", function () { use(); if (l !== wlist) bars.begin(); }, { passive: true });
    ["touchend", "touchcancel"].forEach(function (n) { l.addEventListener(n, function (e) { if (!e.touches.length && l !== wlist) bars.end(); }, { passive: true }); });
  });
  function fling(l, prop, v, fin) {
    var s = Math.abs(v);
    if (s < 50 || calm()) { if (fin) fin(); return null; }
    var ms = Math.exp(Math.log(.35 * s / 778.35) / 1.358201) * 1000, dist = s * ms / 1000 / 3.065 * (v > 0 ? 1 : -1), from = l[prop];
    return run(ms, function (u) { l[prop] = from + dist * (1.2 * u * u * u - 3.27 * u * u + 3.065 * u); }, fin);
  }
  // A button let go outside the window never says so: the first move without a button ends whatever was being dragged.
  var mouseDown = false;
  window.addEventListener("pointerdown", function (e) { if (e.pointerType === "mouse") mouseDown = true; }, true);
  window.addEventListener("pointerup", function () { mouseDown = false; }, true);
  window.addEventListener("pointermove", function (e) {
    if (!mouseDown || e.pointerType !== "mouse" || e.buttons & 1) return;
    mouseDown = false;
    window.dispatchEvent(new PointerEvent("pointercancel", { pointerId: e.pointerId, pointerType: "mouse", clientX: e.clientX, clientY: e.clientY }));
  }, true);
  var md = null;     // the mouse drag in progress
  scr.addEventListener("pointerdown", function (e) {
    noClick = 0;
    if (e.button !== 0) return;
    var l = e.target.closest(".vs"), h = e.target.closest(".hs");
    halt(l); halt(h);
    if (e.pointerType === "touch" || !l && !h) return;
    md = { l: l, h: h, x: e.clientX, y: e.clientY, sl: l ? l.scrollTop : 0, sh: h ? h.scrollLeft : 0, axis: 0, smp: [], id: e.pointerId };
    if (l && l !== wlist) bars.begin();
  });
  window.addEventListener("pointermove", function (e) {
    if (!md || e.pointerId !== md.id) return;
    var dx = (e.clientX - md.x) / K, dy = (e.clientY - md.y) / K;
    if (!md.axis) {
      if (Math.max(Math.abs(dx), Math.abs(dy)) < 6) return;
      md.axis = md.h && (Math.abs(dx) > Math.abs(dy) || !md.l) ? 1 : 2;
      if (md.axis === 2 && !md.l) { md = null; return; }
      md.x = e.clientX; md.y = e.clientY; dx = dy = 0;
      noClick = 1; unpress(); use(); scr.classList.add("drag");
    }
    var d = md.axis === 1 ? dx : dy;
    if (md.axis === 1) md.h.scrollLeft = md.sh - dx; else md.l.scrollTop = md.sl - dy;
    md.smp.push([now(), d]);
    while (md.smp.length > 2 && now() - md.smp[0][0] > 90) md.smp.shift();
  });
  function endDrag(e) {
    if (!md || e && e.pointerId !== md.id) return;
    var m = md; md = null;
    scr.classList.remove("drag");
    if (m.l && m.l !== wlist) bars.end();
    if (!m.axis) return;
    var a = m.smp[0], b = m.smp[m.smp.length - 1], v = a && b[0] > a[0] && now() - b[0] < 60 ? -(b[1] - a[1]) / (b[0] - a[0]) * 1000 : 0, t = m.axis === 1 ? m.h : m.l;
    v = clamp(v, -8000, 8000);
    t.fl = fling(t, m.axis === 1 ? "scrollLeft" : "scrollTop", v, function () { t.fl = null; });
    if (t.fl) t.fl.hand = true;
  }
  window.addEventListener("pointerup", endDrag);
  window.addEventListener("pointercancel", endDrag);
  window.addEventListener("blur", function () { endDrag(); unpress(); });
  // A wheel over a part that is not a list (the bars, the video, the mini player) scrolls the list on show; at its end the page goes on.
  var pageWheel = 0;
  window.addEventListener("wheel", function (e) { if (!root.contains(e.target) && !(D && D.root.contains(e.target))) pageWheel = now(); }, { passive: true, capture: true });
  function dy(e) { return e.deltaMode === 1 ? e.deltaY * 33 : e.deltaMode === 2 ? e.deltaY * H * .8 : e.deltaY; }
  function glide(l, d) {
    var to = clamp((l.gl ? l.gl.to : l.scrollTop) + d, 0, l.scrollHeight - l.clientHeight), from = l.scrollTop;
    if (l.gl) l.gl.a.stop();
    l.gl = { to: to, a: run(160, function (u) { l.scrollTop = lerp(from, to, 1 - Math.pow(1 - u, 3)); if (u >= 1) l.gl = null; }) };
  }
  [bar, wctl, fly, q(".htop"), q(".ftop")].forEach(function (n) {
    n.addEventListener("wheel", function (e) {
      if (e.ctrlKey || !e.deltaY || now() - pageWheel < 250) { if (now() - pageWheel < 250) pageWheel = now(); return; }
      if (tab === "reels" && P.mode !== "full") { R.wheel(e); return; }
      var l = P.mode === "full" ? wlist : tab === "feed" ? flist : hlist;
      if (atEnd(l, e.deltaY)) return;
      e.preventDefault(); use();
      if (l !== wlist) bars.wheel();
      glide(l, dy(e));
    }, { passive: false });
  });
  function toTop(l) {
    halt(l);
    var from = l.scrollTop;
    if (from > 3 * H) from = l.scrollTop = H;
    l.fl = run(420, function (u) { l.scrollTop = from * (1 - sheet(u)); }, function () { l.fl = null; });
    bars.settle(0);
  }

  // Home plays the card nearest the middle, muted, once the list has been still for 350 ms (card_preview_scope.dart, card_previews.dart:
  // at least 60 % of it in view, paused above 1500 px/s, never while a player is there)
  var HP = { v: el('<video muted loop playsinline preload="auto" tabindex="-1" aria-hidden="true"></video>'), card: null, t: 0, at: 0 };
  HP.scrolled = function (d) {
    var n = now(), fast = Math.abs(d) / Math.max(8, n - HP.at) * 1000 > 1500;
    HP.at = n;
    if (HP.card && fast && !HP.v.paused) HP.v.pause();
    HP.soon();
  };
  HP.soon = function () { clearTimeout(HP.t); HP.t = setTimeout(HP.pass, 350); };
  HP.pass = function () {
    if (G.open) return;
    if (tab !== "home" || P.mode !== "off" || P.moving || land || !allowed()) { HP.stop(); return; }
    var top = hlist.scrollTop + ST + 96, end = hlist.scrollTop + H, mid = (top + end) / 2, best = null, bd = 1e9;
    qa("[data-v] > .th", hlist).forEach(function (th) {
      var y = topIn(th, hlist), h = th.offsetHeight, d = Math.abs(y + h / 2 - mid);
      if ((Math.min(y + h, end) - Math.max(y, top)) / h >= .6 && d < bd - .5) { bd = d; best = th; }
    });
    if (best === HP.card) { sync(); return; }
    HP.stop();
    if (!best) return;
    HP.card = best;
    best.insertBefore(HP.v, best.querySelector(".stu"));
    HP.v.style.visibility = "hidden";
    src(HP.v, +best.parentNode.getAttribute("data-v"));
    firstFrame(HP.v, function () { if (HP.card === best) HP.v.style.visibility = ""; });
    sync();
  };
  HP.stop = function () { clearTimeout(HP.t); if (!HP.card) return; HP.card = null; HP.v.remove(); drop(HP.v); };

  // ---------------------------------------------------------------- press, clicks, marks, the toast
  var pressed = null, pressAt = 0;
  function unpress() { if (pressed) { pressed.classList.remove("pr"); pressed = null; } }
  scr.addEventListener("pointerdown", function (e) {
    var t = e.target.closest("[data-off]") ? null : e.target.closest(".hit") ? e.target.closest(".card") : e.target.closest(".pr-t");
    unpress();
    if (t && !noClick) { pressed = t; pressAt = now(); t.classList.add("pr"); }
  });
  ["pointerup", "pointercancel"].forEach(function (n) { window.addEventListener(n, function () { var t = pressed; if (t) setTimeout(function () { if (pressed === t) unpress(); }, Math.max(0, 90 - (now() - pressAt))); }); });
  scr.addEventListener("dragstart", function (e) { e.preventDefault(); });
  scr.addEventListener("contextmenu", function (e) { if (e.pointerType === "touch") e.preventDefault(); });
  var toastEl = null, toastT = 0;
  function toast(text, where, act) {
    clearTimeout(toastT);
    where = where || scr;
    if (toastEl && toastEl.txt === text && toastEl.parentNode === where) { toastT = setTimeout(hideToast, act ? 5000 : 2800); return; }
    if (toastEl) toastEl.remove();
    toastEl = el('<div class="toast' + (act ? " act" : "") + '" role="status"><span>' + SLICEFACE + "</span><div>" + text + (act ? "<button type=button tabindex=-1 data-off>" + act + "</button>" : "") + "</div></div>");
    toastEl.txt = text;
    where.appendChild(toastEl);
    if (!calm()) {
      toastEl.animate([{ opacity: 0, translate: "0 -20px" }, { opacity: 1, translate: "0 0" }], { duration: 400, easing: SHEET });
      var s = toastEl.querySelector("svg"); s.style.transformOrigin = "50% 100%";
      s.animate([{ transform: "none" }, { transform: "translateY(-7px) rotate(-7deg)", offset: .24 }, { transform: "translateY(1px) rotate(3deg)", offset: .48 }, { transform: "none", offset: .7 }, { transform: "none" }], { duration: 1200, easing: "ease-out" });
    }
    toastT = setTimeout(hideToast, act ? 5000 : 2800);
  }
  function hideToast() {
    var t = toastEl; toastEl = null;
    if (!t) return;
    if (calm()) { t.remove(); return; }
    t.animate([{ opacity: 1, translate: "0 0" }, { opacity: 0, translate: "0 -24px" }], { duration: 240, easing: "cubic-bezier(.55,0,1,.45)" }).onfinish = function () { t.remove(); };
  }
  var SETS = { like: liked, save: saved, meh: meh }, ON = { like: "heartOn", save: "saveOn", meh: "mehOn" }, OFF = { like: "heart", save: "save", meh: "meh" };
  function paintMark(b, kind) {
    var on = SETS[kind].has(b.getAttribute("data-mark-" + kind)) || SETS[kind].has(+b.getAttribute("data-mark-" + kind));
    if ((b.getAttribute("aria-pressed") === "true") === on) return;
    b.setAttribute("aria-pressed", String(on));
    b.querySelector("svg.i path").setAttribute("d", IC[on ? ON[kind] : OFF[kind]]);
    if (kind === "save" && b.querySelector("i") && b.querySelector("i").lastChild.nodeType === 3) b.querySelector("i").lastChild.data = on ? "Saved" : "Save";
  }
  function paintMarks(r) { ["like", "save", "meh"].forEach(function (k) { qa("[data-mark-" + k + "]", r).forEach(function (b) { paintMark(b, k); }); }); }
  function both(sel) { return D ? qa(sel).concat(qa(sel, D.root)) : qa(sel); }
  function setMark(kind, id, on, where) {
    var set = SETS[kind];
    id = /^g/.test(id) ? id : +id;
    if (set.has(id) === on) return;
    if (on) set.add(id); else set.delete(id);
    both("[data-mark-" + kind + '="' + id + '"]').forEach(function (b) {
      paintMark(b, kind);
      var c = kind === "save" ? "swap" : "pop";
      if (on || kind === "save") { b.classList.remove("pop", "swap"); void b.offsetWidth; b.classList.add(c); setTimeout(function () { b.classList.remove(c); }, 260); }
    });
    if (kind === "save") { if (on) toast("Saved to Watch later", where, "Change"); return; }
    if (typeof id === "number") reorder();
  }
  // Likes change what comes next: Up next at once, the cards of Home and Feed that have not been on screen yet.
  var homeSeen = 2;
  function seenHome() {
    var c = hlist.children, b = hlist.scrollTop + H - BAR();
    while (homeSeen + 1 < c.length && c[homeSeen + 1].offsetTop < b) homeSeen++;
  }
  var ALL = HOME.filter(function (x) { return x !== "s"; }).concat(SPARE), spare = {};
  function homeCard(id) { var c = spare[id] || el(card(id)); delete spare[id]; return c; }
  function reorder() {
    var rest = qa("[data-v]", hlist).filter(function (c) { return [].indexOf.call(hlist.children, c) > homeSeen; });
    if (rest.length) {
      var slots = rest.map(function (c) { spare[c.getAttribute("data-v")] = c; var m = document.createComment(""); hlist.replaceChild(m, c); return m; }), on = qa("[data-v]", hlist).map(function (c) { return +c.getAttribute("data-v"); });
      rank(ALL.filter(function (id) { return on.indexOf(id) < 0; })).slice(0, slots.length).forEach(function (id, i) { hlist.replaceChild(homeCard(id), slots[i]); });
      rewarm(hlist); rove(hlist);
    }
    F.reorder();
    if (D) D.reorder();
    if (P.mode === "full" && !P.moving) P.renderNext(true); else if (P.mode !== "off") P.stale = true;
  }
  // A new For you order from the top (the app: a tap on Home or For you while at the top)
  function refreshHome() {
    var sh = q(".shelf", hlist), first = +q("[data-v]", hlist).getAttribute("data-v"), order = rank(ALL);
    if (order[0] === first) order.push(order.shift());
    var fill = function () {
      HP.stop(); HP.soon();
      qa("[data-v]", hlist).forEach(function (c) { spare[c.getAttribute("data-v")] = c; c.remove(); });
      order.slice(0, HOME.length - 1).forEach(function (id, i) { hlist.appendChild(homeCard(id)); if (i === 3 && sh) hlist.appendChild(sh); });
      homeSeen = 2; hlist.scrollTop = 0; seenHome(); rewarm(hlist); rove(hlist);
    };
    if (calm()) { fill(); return; }
    hlist.animate([{ opacity: 1 }, { opacity: 0 }], { duration: 110, easing: "ease-in", fill: "forwards" }).onfinish = function (e) {
      fill();
      hlist.animate([{ opacity: 0 }, { opacity: 1 }], { duration: 260, easing: "cubic-bezier(0,0,.2,1)" });
      e.target.cancel();
    };
  }
  // One card at a time is in the Tab order; the arrow keys move on from it.
  function rove(l, at) {
    var hits = qa(".hit,.fmedia,.gpic", l);
    if (!at) { var top = l.scrollTop; at = hits.filter(function (h) { var c = h.closest("[data-v],[data-g]"); return topIn(c, l) + c.offsetHeight / 2 > top; })[0] || hits[0]; }
    hits.forEach(function (h) { h.tabIndex = h === at ? 0 : -1; });
    return at;
  }

  // ---------------------------------------------------------------- one clip at a time, only while the frame is in view
  var target = null, ticking = false;
  function src(v, id) { if (v.cid !== id) { v.cid = id; v.src = base + "clip/v" + id + ".webm"; } }
  function firstFrame(v, fn) {
    var id = v.cid, done = false;
    function go() { if (!done && v.cid === id) { done = true; fn(); } }
    if (v.requestVideoFrameCallback) v.requestVideoFrameCallback(go);
    v.addEventListener("playing", function p() { v.removeEventListener("playing", p); setTimeout(go, v.requestVideoFrameCallback ? 400 : 60); });
  }
  function drop(v) { v.pause(); v.cid = 0; v.removeAttribute("src"); v.load(); }
  function play(v) { v.muted = true; var p = v.play(); if (p) p.catch(function () {}); }
  function allowed() { return visible && inUse !== "desk" && !document.hidden && !quiet && (used || !calm()); }
  function sync() {
    var t = null;
    if (allowed() && !(G.open && P.mode === "off")) {          // under an open gallery the page's own clip waits
      if (X.open) t = X.paused ? null : X.v;
      else if (P.mode !== "off") t = P.paused || P.ended ? null : pv;
      else if (tab === "reels") t = R.paused || R.scrub ? null : R.vid();
      else if (tab === "feed") t = F.cur ? F.cur.v : null;
      else t = HP.card ? HP.v : null;
    }
    qa("video").forEach(function (v) { if (v !== t && !v.paused) v.pause(); });
    target = t;
    if (t && t.cid) { if (t.paused) play(t); if (!ticking) { ticking = true; requestAnimationFrame(tick); } }
    rail.changed();
  }
  // What the page's Pause button goes by: the frame plays, or would as soon as there is something to play
  function on() { return !quiet && inUse !== "desk" && !(X.open ? X.paused : P.mode !== "off" ? P.paused || P.ended : tab === "reels" && R.paused); }
  function tick() {
    if (!target) { ticking = false; return; }
    if (target === pv) P.tick(); else if (target === HP.v) {} else if (X.open) X.tick(); else if (tab === "reels") R.tick(); else F.tick();
    requestAnimationFrame(tick);
  }

  // ---------------------------------------------------------------- the controls over a video (player_stage_controls.dart, player_gestures.dart)
  function Controls(c, o) {
    var t = this, edge = q(".edge", c), fill = q(".edge .fill", c), knob = q(".knobx", c), bub = q(".bub", c), time = q(".time", c), pp = q("[data-c=play]", c), ring = q(".ring", c), fast = q(".fast", c);
    var hideT = 0, g = null, tapT = 0, tapSide = 0, tapN = 0, skT = 0, holdT = 0, oneT = 0, remain = false, shownTime = "", ico = "pause", chap = q(".chap", c);
    t.el = c; t.on = false; t.scrub = null;
    t.show = function (on, stay) {
      clearTimeout(hideT);
      t.on = on; c.classList.toggle("on", on);
      if (on) { t.paint(); if (!stay) t.keep(); }
    };
    t.keep = function () { clearTimeout(hideT); hideT = setTimeout(function () { if (o.playing()) t.show(false); }, 3000); };
    t.paint = function () {
      var v = o.video(), d = o.length(), at = t.scrub != null ? t.scrub * d : Math.min(v.currentTime, d), p = d ? clamp(at / d, 0, 1) : 0;
      fill.style.transform = "scaleX(" + p + ")";
      if (t.on || t.scrub != null) {
        knob.style.transform = "translateX(" + p * 100 + "%)";
        var s = (remain ? "-" + clock(d - at) : clock(at)) + " / " + clock(Math.round(d));
        if (s !== shownTime) { time.textContent = shownTime = s; var m = V[o.id()] || {}; chap.hidden = !(m.mk && at >= m.mk); if (!chap.hidden) chap.textContent = "\u00b7 " + m.mn + " \u203a"; }
      }
      var s2 = String(Math.floor(at)); if (edge.getAttribute("aria-valuenow") !== s2) { edge.setAttribute("aria-valuenow", s2); edge.setAttribute("aria-valuetext", clock(at) + " / " + clock(Math.round(d))); }
    };
    t.icon = function () {
      var n = o.ended() ? "replay" : o.playing() ? "pause" : "play";
      if (n === ico) return;
      ico = n; pp.querySelector("path").setAttribute("d", IC[n]);
      pp.setAttribute("aria-label", n === "pause" ? "Pause" : n === "play" ? "Play" : "Play again");
    };
    t.wait = function (on) { ring.classList.toggle("on", on); pp.style.visibility = on ? "hidden" : ""; };
    t.reset = function () { clearTimeout(oneT); shownTime = ""; if (V[o.id()]) gap(q(".srail", c), o.id()); t.show(false); t.scrub = null; c.classList.remove("scrub"); bub.hidden = true; edge.setAttribute("aria-valuemax", String(Math.round(o.length()))); t.icon(); };
    function seekTo(s) {
      var v = o.video(), d = o.length();
      if (s >= d - .05 && o.skipEnd && o.skipEnd()) return;
      if (o.ended()) o.unend();
      v.currentTime = clamp(s, 0, Math.max(0, d - .05));
      t.paint();
    }
    t.seekBy = function (n) {
      var s = q(n > 0 ? ".skp.f" : ".skp.b", c);
      tapN += 10;
      s.querySelector("span").textContent = (n > 0 ? "+" : "\u2212") + tapN;
      qa(".skp", c).forEach(function (x) { if (x !== s) x.classList.remove("on"); });
      s.classList.remove("on"); void s.offsetWidth; s.classList.add("on");
      clearTimeout(skT); skT = setTimeout(function () { s.classList.remove("on"); tapN = 0; tapSide = 0; }, 800);
      seekTo(o.video().currentTime + n);
    };
    function x01(e) { var r = edge.getBoundingClientRect(); return clamp((e.clientX - r.left) / r.width, 0, 1); }
    function scrubAt(p) {
      t.scrub = p; c.classList.add("scrub");
      bub.hidden = false; bub.textContent = clock(p * o.length());
      var r = edge.offsetLeft + p * edge.offsetWidth, w = bub.offsetWidth;
      bub.style.transform = "translateX(" + clamp(r - w / 2, 4, c.offsetWidth - w - 4) + "px)";
      t.paint();
    }
    function scrubEnd() { var p = t.scrub; t.scrub = null; bub.hidden = true; c.classList.remove("scrub"); if (p != null) seekTo(p * o.length()); if (t.on) t.keep(); sync(); }
    function tap(x) {
      var side = x < c.offsetWidth / 2 ? -1 : 1, n = now();
      clearTimeout(oneT);
      if (tapSide === side && n - tapT < (tapN ? 800 : 300)) { tapT = n; t.seekBy(side * 10); return; }
      tapSide = side; tapT = n; tapN = 0;
      oneT = setTimeout(function () { t.show(!t.on); }, 300);        // a single tap waits for a second one, as in the app
    }
    c.addEventListener("pointerdown", function (e) {
      if (g || e.button > 0 || o.busy && o.busy()) return;
      var r = c.getBoundingClientRect(), y = (e.clientY - r.top) / K, zone = edge.offsetTop + (e.target.closest("button") ? 1e4 : 0);
      g = { id: e.pointerId, x: e.clientX, y: e.clientY, px: (e.clientX - r.left) / K, btn: !!e.target.closest("button,[data-off]"), edge: e.target.closest(".edge") || y >= zone && !o.full, kind: 0, smp: [[now(), 0]] };
      if (!g.btn && o.playing()) holdT = setTimeout(function () { if (g && !g.kind) { g.kind = 4; o.video().playbackRate = 2; fast.classList.add("on"); } }, 500);
    });
    window.addEventListener("pointermove", function (e) {
      if (!g || e.pointerId !== g.id) return;
      var dx = (e.clientX - g.x) / K, d = (e.clientY - g.y) / K;
      if (!g.kind) {
        if (Math.max(Math.abs(dx), Math.abs(d)) < 8) return;
        clearTimeout(holdT); noClick = 1; unpress(); use();
        g.kind = g.edge && Math.abs(dx) > Math.abs(d) ? 1 : o.pull && (d > 0 || o.pager) && Math.abs(d) > Math.abs(dx) ? 2 : 3;
        if (g.kind === 2) { g.y = e.clientY; d = 0; clearTimeout(oneT); o.pull.start(); }
      }
      if (g.kind === 1) scrubAt(x01(e));
      if (g.kind === 2) { g.smp.push([now(), d]); while (g.smp.length > 2 && now() - g.smp[0][0] > 90) g.smp.shift(); o.pull.move(d); }
    });
    function up(e, off) {
      if (!g || e && e.pointerId !== g.id) return;
      var m = g, d = e ? (e.clientY - m.y) / K : 0; g = null;
      clearTimeout(holdT);
      if (m.kind === 4) { o.video().playbackRate = 1; fast.classList.remove("on"); noClick = 1; return; }
      if (m.kind === 1) { scrubEnd(); return; }
      if (m.kind === 2) { var a = m.smp[0], b = m.smp[m.smp.length - 1]; o.pull.end(d, off ? 0 : b[0] > a[0] && now() - b[0] < 60 ? (b[1] - a[1]) / (b[0] - a[0]) * 1000 : 0); return; }
      if (off || m.kind || m.btn) return;
      if (m.edge && t.on) { scrubAt(x01(e)); scrubEnd(); return; }
      tap(m.px);
    }
    window.addEventListener("pointerup", function (e) { up(e); });
    window.addEventListener("pointercancel", function (e) { up(e, true); });
    window.addEventListener("blur", function () { up(null, true); });
    c.addEventListener("click", function (e) {
      var b = e.target.closest("[data-c]"); if (!b || noClick) return;
      var a = b.getAttribute("data-c");
      if (a === "time") { remain = !remain; shownTime = ""; t.paint(); t.keep(); }
      else if (a === "auto") { P.auto = !P.auto; b.setAttribute("aria-checked", String(P.auto)); b.querySelector("path").setAttribute("d", IC[P.auto ? "play" : "pause"]); t.keep(); }
      else { o[a](); if (t.on) t.keep(); }
    });
    c.addEventListener("keydown", function (e) {
      var k = e.key;
      if ((k === " " || k === "Enter") && !e.target.closest("button")) { e.preventDefault(); o.play(); t.show(true); }
      else if (k === "ArrowLeft" || k === "ArrowRight") { e.preventDefault(); var by = e.target === edge ? 1 : 10; if (by === 1) { seekTo(o.video().currentTime + (k === "ArrowRight" ? 1 : -1)); } else { tapN = 0; t.seekBy(k === "ArrowRight" ? 10 : -10); } }
    });
    edge.addEventListener("focus", function () { if (edge.matches(":focus-visible")) t.show(true); });
  }

  // ---------------------------------------------------------------- the player: watch page, dock, mini player
  var P = { mode: "off", id: 0, hist: [], auto: true, paused: false, ended: false, moving: false, fit: 0, order: [], stale: false, seq: 0 };
  var wctls = [wctl, q(".lnd > .ctl")], ctls = wctls.map(function (c, big) { return new Controls(c, {
    full: !!big,
    id: function () { return P.id; }, video: function () { return pv; }, length: function () { return pv.duration || V[P.id || 8].d; },
    playing: function () { return !P.paused && !P.ended; }, ended: function () { return P.ended; }, unend: function () { P.ended = false; ctl.icon(); mini.icon(); sync(); },
    busy: function () { return P.moving; },
    play: function () { P.toggle(); }, prev: function () { P.prev(); }, next: function () { P.next(); }, close: function () { P.dock(); },
    skipEnd: function () { if (P.auto && P.order.length) { P.next(); return true; } return false; },
    pull: { start: function () { dock.pull(); }, move: function (d) { dock.follow(d); }, end: function (d, v) { dock.release(d, v); } }
  }); }), ctl = ctls[0];
  wctls[1].hidden = true;
  P.low = function () { return W * 9 / 16; };
  P.want = function (id) { return clamp(W / V[id].a, P.low(), Math.max(P.low(), H * .75)); };   // player_video_fit.dart
  P.stage = function () { return land ? H : Math.max(P.low(), P.fit - wlist.scrollTop); };
  P.rest = function () { var s = P.stage(), a = V[P.id].a, h = Math.min(W / a, s), w = h * a; return { x: (W - w) / 2, y: ST + (s - h) / 2, w: w, h: h }; };
  function flyTo(r) { fly.style.width = r.w + "px"; fly.style.height = r.h + "px"; fly.style.transform = "translate(" + r.x + "px," + r.y + "px)"; }
  P.place = function () {
    var s = P.stage();
    wstage.style.height = s + "px"; wctl.style.top = ST + "px"; wctl.style.height = s + "px";
    if (P.mode === "full" && !dock.live) flyTo(P.rest());
  };
  P.setFit = function (h) { P.fit = h; wlist.style.paddingTop = h + "px"; };
  P.scrolled = function () { if (P.mode === "full" && !dock.live && P.fit > P.low() + .5) P.place(); };
  P.load = function (id) {
    if (P.id && P.id !== id) played.push(P.id);
    P.id = id; P.ended = P.paused = false;
    fly.classList.remove("seen");
    pimg.src = base + "pic/v" + id + ".webp";
    src(pv, id); pv.playbackRate = 1;
    try { if (pv.currentTime) pv.currentTime = 0; } catch (e) {}
    firstFrame(pv, function () { if (P.id === id) fly.classList.add("seen"); });
    ctl.reset(); ctl.wait(allowed()); mini.icon();
    q(".mline .fill").style.transform = "scaleX(0)"; HP.stop();
  };
  P.page = function () {
    var v = V[P.id];
    q(".abt").innerHTML = '<div class="wttl">' + v.t + '</div><div class="facts">' + [v.st.replace("&", "&amp;"), v.date, v.res, v.len].join(" · ") + '</div><div class="perf">' + v.who.map(function (p) { return '<span class="pchip" data-off>' + face(p, "") + PEOPLE[p] + "</span>"; }).join("") + "</div>";
    q(".pills").innerHTML = '<button type="button" class="pill like pr-t" data-mark-like="' + P.id + '" aria-pressed="false" aria-label="Like"><i>' + ic("heart", 18) + 'Like</i></button><button type="button" class="pill save pr-t" data-mark-save="' + P.id + '" aria-pressed="false" aria-label="Save"><i>' + ic("save", 18) + 'Save</i></button><button type="button" class="pill pr-t" data-drop aria-label="Count"><i>' + ic("drop", 18) + "<b>" + (drops[P.id] || 0) + '</b></i></button>' + (W >= 418 ? '<span class="pill" data-off><i>' + ic("info", 18) + "Details</i></span>" : "") + '<span class="pill round" data-off><i>' + ic("moreH", 18) + "</i></span>";
    paintMarks(q(".pills")); label(wctls[1], P.id);
  };
  // The full screen controls name the video and carry its marks
  function label(c, id) {
    var v = V[id];
    q(".fst b", c).textContent = v.t; q(".fst span", c).textContent = [v.st].concat(v.names).join(" \u00b7 ");
    q("[data-mark-like]", c).setAttribute("data-mark-like", id); q("[data-mark-save]", c).setAttribute("data-mark-save", id); paintMarks(c);
    q("[data-drop] b", c).textContent = drops[id] || 0; q(".chs", c).hidden = !v.mk;
  }
  // A phone turned sideways shows the video over the whole screen (player_screen_fullscreen.dart), upright the watch page again
  P.turn = function () {
    var a = wctl, had = a.contains(document.activeElement), i = land ? 1 : 0;
    if (land) P.at = wlist.scrollTop;
    ctl.show(false); ctl.wait(false);
    wctl = wctls[i]; ctl = ctls[i];
    if (a === wctl) return;
    wctl.hidden = a.hidden; a.hidden = true;
    if (P.mode === "off") return;
    P.page(); ctl.reset();
    if (had) wctl.focus({ preventScroll: true });
  };
  P.renderNext = function (fade) {
    P.stale = false;
    var order = rank(ALL.filter(function (x) { return x !== P.id; }), P.id).slice(0, 9);
    if (fade && order.join() === P.order.join()) return;
    P.order = order;
    var old = fade && !calm() ? el('<div class="nold"></div>') : null;
    if (old) while (nextBox.firstChild) old.appendChild(nextBox.firstChild);
    nextBox.innerHTML = order.map(function (id, i) { return card(id, true, i < 2); }).join("");
    if (old) {      // D213: the old rows cross-fade into the re-ranked ones, 250 ms
      nextBox.appendChild(old);
      old.animate([{ opacity: 1 }, { opacity: 0 }], { duration: 250, fill: "forwards" }).onfinish = function () { old.remove(); };
      qa(".card", nextBox).forEach(function (c) { if (c.parentNode === nextBox) c.animate([{ opacity: 0 }, { opacity: 1 }], { duration: 250 }); });
    }
    rewarm(wlist); rove(wlist);
  };
  function cover0(on) { scr.classList.toggle("covered", on); }
  P.open = function (id) {
    if (P.mode === "mini" && P.id === id) { P.expand(); return; }
    if (P.moving || P.mode === "full") return;
    if (P.mode === "mini") mini.leave();
    P.mode = "full"; P.hist = []; P.seq++; P.from = id; P.at = 0;
    plr.hidden = false; wpage.hidden = false; wctl.hidden = false; fly.classList.remove("mini", "up");
    P.load(id); P.setFit(P.want(id)); wlist.scrollTop = 0; wlist.last = 0;
    dock.zero(); P.page(); P.renderNext(false); P.place();
    if (scr.contains(document.activeElement)) wctl.focus({ preventScroll: true });
    var end = function () { P.moving = false; cover0(true); if (P.stale) P.renderNext(true); };
    sync(); report();
    if (calm()) { end(); return; }
    P.moving = true;      // page_open_motion.dart: the whole page slides up, 160 ms
    var s = P.seq;
    plr.animate([{ transform: "translateY(" + H + "px)" }, { transform: "none" }], { duration: 160, easing: OPEN }).onfinish = function () { if (s === P.seq) end(); };
  };
  P.close = function (slide) {       // the page leaves the way it came
    if (P.mode === "off") return;
    if (plr.contains(document.activeElement)) toCard();
    var s = ++P.seq, end = function () { if (s !== P.seq) return; plr.hidden = true; pv.pause(); P.moving = false; };
    if (dock.live) slide = false;
    dock.zero();
    if (P.id) played.push(P.id);
    if (P.mode === "mini") mini.leave();
    var wasFull = P.mode === "full";
    P.mode = "off"; P.id = 0; cover0(false); inset();
    ctl.show(false);
    sync(); HP.soon();
    if (!slide || !wasFull || calm()) { P.moving = false; end(); return; }
    P.moving = true;
    plr.animate([{ transform: "none" }, { transform: "translateY(" + H + "px)" }], { duration: 160, easing: "cubic-bezier(.9,0,.8,.4)" }).onfinish = end;
  };
  P.switchTo = function (id, back) {
    if (!back) P.hist.push(P.id);
    P.load(id);
    if (P.mode === "mini") { P.page(); P.renderNext(false); P.setFit(P.want(id)); mini.reshape(); sync(); return; }
    P.page(); P.renderNext(true);
    var from = P.fit, to = P.want(id), s = P.seq;      // the box takes the video's shape in 240 ms
    if (P.refit) P.refit.stop();
    if (Math.abs(from - to) < 1) P.place();
    else P.refit = run(240, function (u) { if (s === P.seq && P.id === id) { P.setFit(lerp(from, to, sheet(u))); P.place(); } });
    sync();
  };
  P.next = function () { if (P.order[0]) P.switchTo(P.order[0]); };
  P.prev = function () { var h = P.hist.pop(); if (h) P.switchTo(h, true); else { pv.currentTime = 0; if (P.ended) { P.ended = false; ctl.icon(); } sync(); } };
  P.toggle = function () {
    if (P.ended) { P.ended = false; pv.currentTime = 0; P.paused = false; } else P.paused = !P.paused;
    ctl.icon(); mini.icon(); sync();
  };
  P.tick = function () {
    if (P.mode === "mini") q(".mline .fill").style.transform = "scaleX(" + clamp(pv.currentTime / (pv.duration || 9), 0, 1) + ")";
    else ctl.paint();
  };
  pv.addEventListener("ended", function () {
    if (P.mode === "off") return;
    if (P.auto && P.order.length && !dock.live) { P.next(); return; }
    P.ended = true; ctl.icon(); mini.icon(); if (P.mode === "full") ctl.show(true, true); sync();
  });
  ["waiting", "playing", "canplay", "pause"].forEach(function (n) { pv.addEventListener(n, function () { ctl.wait(n === "waiting"); }); });
  pv.addEventListener("error", function () { ctl.wait(false); });

  // The dock (player_dock_motion.dart, D158): only the video flies; the page slides 64 down and fades in 140 ms; the release
  // lands in 350 ms on an ease-out cubic with a 6 px landing snap (peak at 84 %); the way back runs without the snap.
  var dock = { live: false, t: 0, top: 0, lift: 0, page: 0, pageTo: 0, settle: null, raf: 0, at: 0, travel: 1 };
  function cubic(r) { return 1 - Math.pow(1 - clamp(r, 0, 1), 3); }
  dock.paint = function () {
    var a = P.rest(), b = mini.box(), w = lerp(a.w, b.w, dock.t), s = w / a.w, x = lerp(a.x, b.x, dock.t), y = lerp(a.y, b.y, dock.top) + dock.lift;
    fly.style.transform = "translate(" + x + "px," + y + "px) scale(" + s + ")";
    fly.style.borderRadius = 12 * dock.t / s + "px";
    wpage.style.transform = dock.page ? "translateY(" + 64 * dock.page + "px)" : "";
    wpage.style.opacity = dock.page ? 1 - dock.page : "";
  };
  dock.zero = function () { dock.stop(); dock.live = false; dock.t = dock.top = dock.lift = dock.page = dock.pageTo = 0; wpage.style.transform = wpage.style.opacity = fly.style.borderRadius = ""; fly.classList.remove("up"); wctl.style.visibility = ""; };
  dock.stop = function () { cancelAnimationFrame(dock.raf); dock.raf = 0; dock.settle = null; };
  dock.start = function () { dock.focus = scr.contains(document.activeElement); dock.live = true; dock.at = now(); fly.classList.add("up"); wctl.style.visibility = "hidden"; ctl.show(false); cover0(false); };
  dock.run = function () { if (!dock.raf) { dock.at = now(); dock.raf = requestAnimationFrame(dock.step); } };
  dock.step = function () {
    var n = now(), dt = Math.min(64, n - dock.at), s = dock.settle, end = false;
    dock.at = n; dock.raf = 0;
    if (s && s.grow) dock.page = s.page * (1 - cubic((n - s.t0) / 350));
    else if (dock.page !== dock.pageTo) dock.page = clamp(dock.page + (dock.pageTo > dock.page ? dt : -dt) / 140, 0, 1);
    if (s) {
      var r = clamp((n - s.t0) / 350, 0, 1), p = cubic(r), w = 0;
      dock.t = s.from + (s.to - s.from) * p; dock.top = dock.t; dock.lift = 0;
      if (s.to === 1) {
        if (r > .6 && r <= .84) { var u = (r - .6) / .24; w = u * u * (3 - 2 * u); }
        else if (r > .84 && r < 1) { var z = 1 - Math.pow((r - .84) / .16, 2); w = z * z; }
        dock.top = dock.t + (1 - dock.t) * w; dock.lift = 6 * w * (mini.box().y >= P.rest().y ? 1 : -1);
      }
      end = r >= 1;
    }
    dock.paint();
    if (end) { dock.settle = null; if (s.to === 1) dock.land(); else dock.back(); return; }
    if (dock.settle || dock.page !== dock.pageTo) dock.raf = requestAnimationFrame(dock.step);
  };
  dock.pull = function () { if (P.moving) return; dock.stop(); dock.start(); dock.pageTo = 1; dock.travel = Math.max(1, mini.box().y - ST); if (calm()) dock.page = 1; dock.run(); };
  dock.follow = function (d) { if (!dock.live || dock.settle) return; dock.t = dock.top = clamp(d / dock.travel, 0, 1); dock.run(); dock.paint(); };
  dock.release = function (d, v) {
    if (!dock.live) return;
    dock.go(v > -700 && (v >= 700 || dock.t >= .2 || d >= 120) ? 1 : 0);
  };
  dock.go = function (to, grow) {
    P.moving = true;
    dock.settle = { from: dock.t, to: to, t0: now(), grow: grow, page: dock.page };
    dock.pageTo = to;
    if (calm()) { dock.settle.t0 = -1e6; dock.page = to; }
    dock.run();
  };
  dock.land = function () {
    P.moving = false; dock.zero(); P.mode = "mini"; mini.rest(); mini.enter();
    if (dock.focus) toCard(); inset(); report(); sync();
  };
  // The keyboard goes back to the card the page was opened from
  function toCard() {
    var a = document.activeElement;
    if (a !== document.body && !plr.contains(a)) return;
    (q('.hit[data-open="' + P.from + '"]', hlist) || q('.hit[tabindex="0"]', hlist) || hlist).focus({ preventScroll: true });
  }
  dock.back = function () {
    P.moving = false; dock.zero(); P.place(); cover0(true);
    if (dock.focus && (document.activeElement === document.body || scr.contains(document.activeElement))) wctl.focus({ preventScroll: true }); if (P.stale) P.renderNext(true); sync(); };
  // Whatever is still moving ends where it was going (a pick from the rail, a resize)
  P.flush = function () {
    if (P.refit) { P.refit.stop(); P.refit = null; if (P.mode === "full") P.setFit(P.want(P.id)); }
    if (dock.live) { var to = dock.settle ? dock.settle.to : 0; dock.stop(); if (to) dock.land(); else dock.back(); return; }
    if (!P.moving) return;
    P.seq++; plr.getAnimations().forEach(function (a) { a.cancel(); }); P.moving = false;
    if (P.mode === "off") { plr.hidden = true; pv.pause(); } else cover0(true);
  };
  P.dock = function () { if (P.mode !== "full" || P.moving || dock.live) return; dock.start(); dock.go(1); };
  P.expand = function () {
    if (P.mode !== "mini" || P.moving) return;
    var had = scr.contains(document.activeElement);
    mini.stop(); mini.leave();
    P.mode = "full"; wpage.hidden = false; wctl.hidden = false;
    if (P.stale) P.renderNext(false);
    flyTo(P.rest());
    dock.start(); dock.focus = had; dock.t = dock.top = dock.page = 1; wstage.style.height = P.stage() + "px"; P.place();
    dock.paint(); dock.go(0, true); report(); sync();
  };

  // The mini player (mini_player_window.dart, mini_player_geometry.dart): 60 % of the width (35 % sideways, at most the free height), a taller video keeps the area,
  // 12 from the edges, rides on the bottom bar, springs to the nearest corner, a throw off its side closes it.
  var mini = { left: false, bottom: true, drag: null, anim: null, on: false, hideT: 0, tapT: 0, r: null }, mctl = q(".mctl");
  mini.box = function () {
    var a = V[P.id || 8].a, w = W * (land ? .35 : .6), h = w / a;
    if (a < 16 / 9 - .01) { var h9 = w * 9 / 16; h = Math.min(Math.sqrt(w * h9 / a), h9 * 1.6); w = h * a; }
    var floor = Math.max(BAR() * (1 - bars.p), SB), z = Math.min(1, (H - floor - ST - 24) / h);
    w *= z; h *= z;
    return { w: w, h: h, x: mini.left ? 12 : W - 12 - w, y: mini.bottom ? H - floor - 12 - h : ST + 12 };
  };
  mini.put = function (r) { mini.r = r; fly.style.transform = "translate(" + r.x + "px," + r.y + "px)"; };
  mini.rest = function () { var b = mini.box(); fly.style.width = b.w + "px"; fly.style.height = b.h + "px"; mini.put(b); };
  mini.enter = function () {
    fly.tabIndex = 0; wpage.hidden = true; wctl.hidden = true; fly.classList.add("mini", "up");
    var b = mini.box(), c = Math.max(48, Math.min(b.w, b.h) * .4), m = Math.max(48, b.h * .5);
    q(".mx").style.cssText = q(".mc").style.cssText = "width:" + c + "px;height:" + c + "px";
    q(".mp").style.cssText = "width:" + m + "px;height:" + m + "px";
    requestAnimationFrame(function () { mini.show(true); });
  };
  mini.leave = function () { fly.removeAttribute("tabindex"); clearTimeout(mini.hideT); mini.stop(); mini.drag = null; mctl.classList.remove("on"); mini.on = false; fly.classList.remove("mini", "up"); fly.style.opacity = ""; };
  mini.stop = function () { if (mini.anim) { mini.anim.stop(); mini.anim = null; } };
  mini.show = function (on) { clearTimeout(mini.hideT); if (P.mode !== "mini") return; mini.on = on; mctl.classList.toggle("on", on); if (on) mini.hideT = setTimeout(function () { mini.show(false); }, 3000); };
  mini.icon = function () { var n = P.ended ? "replay" : P.paused ? "play" : "pause", b = q(".mp"); b.querySelector("path").setAttribute("d", IC[n]); b.setAttribute("aria-label", n === "pause" ? "Pause" : "Play"); };
  mini.reshape = function () {
    var a = { x: mini.r.x, y: mini.r.y, w: fly.offsetWidth, h: fly.offsetHeight };
    mini.stop();
    mini.anim = run(240, function (u) { var b = mini.box(), t = sheet(u); fly.style.width = lerp(a.w, b.w, t) + "px"; fly.style.height = lerp(a.h, b.h, t) + "px"; mini.put({ x: lerp(a.x, b.x, t), y: lerp(a.y, b.y, t) }); }, function () { mini.anim = null; mini.enter(); mini.rest(); inset(); });
  };
  mini.spring = function () {       // critically damped, stiffness 420: no overshoot
    var a = mini.r, t0 = now(); mini.stop();
    if (calm()) { mini.rest(); return; }
    mini.anim = run(420, function () { var b = mini.box(), t = (now() - t0) / 1000 * 20.5, k = 1 - (1 + t) * Math.exp(-t); mini.put({ x: lerp(a.x, b.x, k), y: lerp(a.y, b.y, k) }); }, function () { mini.anim = null; mini.rest(); });
  };
  mini.close = function () {        // fades and shrinks toward its corner, 200 ms
    var r = mini.r, b = mini.box(), s = P.seq;
    mini.stop();
    fly.style.transformOrigin = "0 0";
    mini.anim = run(200, function (u) {
      var t = u * u * u * .5 + u * u * .5, k = 1 - .6 * t;
      fly.style.transform = "translate(" + (r.x + (mini.left ? 0 : b.w * (1 - k))) + "px," + (r.y + (mini.bottom ? b.h * (1 - k) : 0)) + "px) scale(" + k + ")"; fly.style.opacity = 1 - t;
    }, function () { mini.anim = null; if (s === P.seq) { P.close(false); report(); } });
  };
  fly.addEventListener("pointerdown", function (e) {
    if (P.mode !== "mini" || mini.drag || e.button > 0) return;
    mini.stop();
    mini.drag = { id: e.pointerId, x: e.clientX, y: e.clientY, r: mini.r, moved: false, btn: e.target.closest("button"), smp: [] };
  });
  window.addEventListener("pointermove", function (e) {
    var g = mini.drag; if (!g || e.pointerId !== g.id) return;
    var dx = (e.clientX - g.x) / K, d = (e.clientY - g.y) / K;
    if (!g.moved && Math.max(Math.abs(dx), Math.abs(d)) < 8) return;
    if (!g.moved) { g.moved = true; noClick = 1; unpress(); use(); }
    g.smp.push([now(), dx, d]); while (g.smp.length > 2 && now() - g.smp[0][0] > 90) g.smp.shift();
    mini.put({ x: g.r.x + dx, y: g.r.y + d });
  });
  function miniUp(e) {
    var g = mini.drag; if (!g || e && e.pointerId !== g.id) return;
    mini.drag = null;
    if (P.mode !== "mini") return;
    if (!g.moved) {      // a second tap within 300 ms opens the page again, also on the buttons the first tap brought up
      mini.rest();
      if (e && e.type === "pointerup" && (!g.btn || now() - mini.tapT < 300 && g.btn.classList.contains("mp"))) { if (g.btn) noClick = 1; mini.tap(); }
      return;
    }
    var a = g.smp[0], b = g.smp[g.smp.length - 1], dt = b && b[0] > a[0] && now() - b[0] < 60 ? (b[0] - a[0]) / 1000 : 0, vx = dt ? (b[1] - a[1]) / dt : 0, vy = dt ? (b[2] - a[2]) / dt : 0;
    var r = mini.r, w = fly.offsetWidth, h = fly.offsetHeight, right = r.x + w / 2 >= W / 2, floor = H - Math.max(BAR() * (1 - bars.p), SB) - 12;
    if ((12 - r.x) / w > .5 || (r.x + w - (W - 12)) / w > .5 || (r.y + h - floor) / h > .5 || Math.abs(vx) >= 1200 && Math.abs(vx) > Math.abs(vy) && vx > 0 === right) { mini.close(); return; }
    mini.left = r.x + w / 2 + vx * .12 < W / 2; mini.bottom = r.y + h / 2 + vy * .12 >= (ST + 12 + floor) / 2;
    inset(); mini.spring();
  }
  window.addEventListener("pointerup", miniUp);
  window.addEventListener("pointercancel", miniUp);
  mini.tap = function () {
    if (now() - mini.tapT < 300) { mini.tapT = 0; P.paused = false; P.expand(); ctl.icon(); mini.icon(); wctl.focus({ preventScroll: true }); return; }
    mini.tapT = now(); mini.show(!mini.on);
  };
  fly.addEventListener("click", function (e) {
    var b = e.target.closest("[data-m]"); if (!b || noClick || P.mode !== "mini") return;
    var a = b.getAttribute("data-m");
    if (a === "open") { P.expand(); wctl.focus({ preventScroll: true }); } else if (a === "close") mini.close(); else { mini.tapT = now(); P.toggle(); mini.show(true); }
  });
  fly.addEventListener("focusin", function () { if (fly.contains(document.activeElement) && document.activeElement.matches(":focus-visible")) mini.show(true); });
  fly.addEventListener("keydown", function (e) {
    if (e.target !== fly || P.mode !== "mini" || e.key !== "Enter" && e.key !== " ") return;
    e.preventDefault(); if (e.key === " ") P.toggle(); else { P.expand(); wctl.focus({ preventScroll: true }); }
  });
  // the lists keep the room the window takes over their end
  function inset() { var n = P.mode === "mini" && mini.bottom ? mini.box().h + 12 : 0; hlist.style.paddingBottom = n ? BAR() + 8 + n + "px" : ""; }

  // ---------------------------------------------------------------- Reels (reels_page.dart, reels_screen_scroll.dart, reels_landing.dart)
  var rp = q(".rpager"), rpane = panes.reels;
  var R = { pos: 0, page: 0, cur: -1, slots: [], paused: false, scrub: null, anim: null, g: null, bot: q(".rbot"), last: REELS.length - 1, wheelAt: 0, wheelAcc: 0, wheelMax: 0 };
  var rfill = q(".rtrack .fill"), rknob = q(".rknobx"), rtime = q(".rtime"), rbub = q(".rbub"), rprog = q(".rprog"), rflash = q(".flash"), rfast = q(".fast", rpane), rtxt = "";
  for (var ri = 0; ri < 3; ri++) {
    var sl = el('<div class="reel"><img alt=""><video muted loop playsinline preload="auto" tabindex="-1" aria-hidden="true"></video></div>');
    rp.appendChild(sl);
    R.slots.push({ el: sl, img: sl.firstChild, v: sl.lastChild, page: -1 });
  }
  R.slot = function (p) { return R.slots[p % 3]; };
  R.vid = function () { var s = R.slot(R.page); return s.page === R.page ? s.v : null; };
  R.put = function (p) {
    if (p < 0 || p > R.last) return;
    var s = R.slot(p);
    if (s.page !== p) {
      s.page = p;
      drop(s.v); s.el.classList.remove("seen");
      s.img.src = base + "pic/v" + REELS[p] + ".webp";
    }
  };
  R.load = function (p) {
    if (p < 0 || p > R.last) return;
    var s = R.slot(p);
    if (s.page !== p || s.v.cid) return;
    src(s.v, REELS[p]);
    firstFrame(s.v, function () { if (s.page === p) s.el.classList.add("seen"); });
  };
  R.move = function (pos) {
    R.pos = pos;
    R.slots.forEach(function (s) { s.el.style.transform = s.page < 0 ? "translateY(200%)" : "translateY(" + (s.page - pos) * H + "px)"; });
    var c = Math.round(pos);
    if (c !== R.cur) {
      R.cur = c; [c - 1, c, c + 1].forEach(R.put);
      R.slots.forEach(function (s) { s.el.style.transform = s.page < 0 ? "translateY(200%)" : "translateY(" + (s.page - pos) * H + "px)"; });
      var v = V[REELS[c]];
      q(".rttl span").textContent = v.t; q(".rmeta").textContent = [v.names[0], v.st, v.date].join(" \u00b7 ");
      qa("[data-mark-like],[data-mark-save]", R.bot).forEach(function (b) { b.classList.remove("pop", "swap"); b.setAttribute(b.hasAttribute("data-mark-like") ? "data-mark-like" : "data-mark-save", v.id); });
      paintMarks(R.bot);
    }
  };
  // The reel a swipe heads for plays from the moment the finger lifts.
  R.settle = function (p) {
    if (p !== R.page) { R.page = p; R.setPaused(false); R.reveal(); rflash.getAnimations().forEach(function (a) { a.cancel(); }); skipOff(); }
    R.load(p);
    clearTimeout(R.ahead); R.ahead = setTimeout(function () { if (tab === "reels") R.load(R.page + 1); }, 500);
    gap(q(".rtrack"), REELS[p]);
    rprog.setAttribute("aria-valuemax", String(Math.round(V[REELS[p]].d)));
    sync();
  };
  R.setPaused = function (on) { R.paused = on; rpane.classList.toggle("paused", on); if (on) { R.reveal(true); R.paint(); } };
  // The controls leave together after 3 s of playing (reels_auto_hide.dart, reels_screen_hide.dart): loading, a pause and a finger
  // on a control hold the count, 2x and the progress line start it again. A tap or a key brings all of it back, a new reel only its
  // title, names, Save and Like. The progress line and the bottom bar stay.
  R.left = 3000; R.at = 0; R.held = false;
  R.reveal = function (all) { R.left = 3000; rpane.classList.remove("no-info"); if (all) rpane.classList.remove("no-tools"); };
  R.count = function (v) {
    var n = now(), dt = Math.min(100, n - R.at);
    R.at = n;
    if (R.g && R.g.fast) { R.left = 3000; return; }
    if (R.left <= 0 || R.held || v.paused || v.readyState < 3 || !R.slot(R.page).el.classList.contains("seen")) return;
    if ((R.left -= dt) > 0) return;
    if (rpane.querySelector(".rtop :focus-visible, .rinfo :focus-visible")) { R.left = 3000; return; }      // the keyboard is on one of them
    rpane.classList.add("no-tools", "no-info");
  };
  R.stop = function () { if (R.anim) { R.anim.stop(); R.anim = null; } };
  // PageScrollPhysics: mass .5, stiffness 100, ratio 1.1
  R.spring = function (to, v) {
    R.stop();
    var x0 = (R.pos - to) * H, r1 = -9.074, r2 = -22.04, c2 = (v - r1 * x0) / (r2 - r1), c1 = x0 - c2, t0 = now();
    if (calm()) { R.move(to); return; }
    R.anim = run(900, function (u) { var t = (now() - t0) / 1000, x = c1 * Math.exp(r1 * t) + c2 * Math.exp(r2 * t); R.move(u >= 1 ? to : clamp(to + x / H, 0, R.last)); }, function () { R.anim = null; });
  };
  R.go = function (d) {              // keys and the wheel: 400 ms on the sheet curve
    var to = clamp(R.page + d, 0, R.last);
    if (to === R.page) return false;
    var from = R.pos;
    R.stop();
    R.settle(to);
    R.anim = run(400, function (u) { R.move(lerp(from, to, sheet(u))); }, function () { R.anim = null; });
    if (d < 0 || to === R.last) bars.settle(0); else bars.settle(1);
    return true;
  };
  R.wheel = function (e) {
    var n = now(), d = dy(e), a = Math.abs(d), quietFor = n - R.wheelAt;
    if (now() - pageWheel < 250) { pageWheel = n; return; }          // the page is being scrolled: leave it be
    if (R.page + (d > 0 ? 1 : -1) < 0 || R.page + (d > 0 ? 1 : -1) > R.last) { if (quietFor > 350) return; R.wheelAt = n; e.preventDefault(); return; }
    e.preventDefault(); use();
    R.wheelAt = n;
    if (quietFor > 160) { R.wheelAcc = 0; R.wheelMax = 0; R.lock = 0; }
    if (R.lock && n - R.lock < 380) { R.wheelMax = Math.max(R.wheelMax, a); return; }
    if (R.lock && a < 60 && a <= R.wheelMax * 1.2) { R.wheelMax = Math.max(a, R.wheelMax * .97); return; }      // the tail of a trackpad swipe
    R.wheelAcc += d;
    if (Math.abs(R.wheelAcc) < 24) return;
    R.go(R.wheelAcc > 0 ? 1 : -1); R.wheelAcc = 0; R.lock = n; R.wheelMax = a;
  };
  rp.addEventListener("wheel", R.wheel, { passive: false });
  [R.bot, q(".rtop")].forEach(function (n) { n.addEventListener("wheel", R.wheel, { passive: false }); });
  function skipOff() { qa(".skp", rpane).forEach(function (s) { s.classList.remove("on"); }); R.skN = 0; }
  R.seek = function (n) {
    var s = q(n > 0 ? ".skp.f" : ".skp.b", rpane), v = R.vid(); if (!v) return;
    R.skN = (R.skS === n ? R.skN || 0 : 0) + 10; R.skS = n;
    skipOffOther(s); s.querySelector("span").textContent = (n > 0 ? "+" : "\u2212") + R.skN;
    s.classList.remove("on"); void s.offsetWidth; s.classList.add("on");
    clearTimeout(R.skT); R.skT = setTimeout(skipOff, 800);
    var d = v.duration || 10; v.currentTime = clamp(v.currentTime + n, 0, Math.max(0, d - .1)); R.paint();
  };
  function skipOffOther(s) { qa(".skp", rpane).forEach(function (x) { if (x !== s) x.classList.remove("on"); }); }
  R.toggle = function () {
    R.setPaused(!R.paused); R.reveal(true); sync();
    rflash.innerHTML = ic(R.paused ? "play" : "pause", 31);           // reels_play_pause.dart: 220 in, 260 held, 220 out
    rflash.getAnimations().forEach(function (a) { a.cancel(); });
    if (calm()) { rflash.animate([{ opacity: 1 }, { opacity: 1 }], 480); return; }
    rflash.animate([{ opacity: 0 }, { opacity: 1, offset: .314 }, { opacity: 1, offset: .686 }, { opacity: 0 }], 700);
    rflash.firstChild.animate([{ opacity: 0, transform: "scale(.7)" }, { opacity: 1, transform: "none" }], { duration: 160, easing: SHEET });
  };
  // Double tap (reels_hearts.dart): a 104 heart, 0 to 1.25 to .92 to 1, held, then up 110 while it fades; six dots
  var hearts = 0;
  function heart(where, x, y) {
    var id = hearts++, tilt = (id * 37) % 31 - 15, n = el('<div class="heart" style="left:' + x + "px;top:" + y + 'px">' + "<i></i><i></i><i></i><i></i><i></i><i></i>" + ic("heartOn", 104) + "</div>"), svg = n.lastChild;
    where.appendChild(n);
    if (calm()) n.animate([{ opacity: 0 }, { opacity: 1, offset: .15 }, { opacity: 1, offset: .7 }, { opacity: 0 }], 700).onfinish = function () { n.remove(); };
    else {
      n.animate([{ transform: "none" }, { transform: "none", offset: .7, easing: "ease-in" }, { transform: "translateY(-110px)" }], { duration: 950, fill: "both" }).onfinish = function () { n.remove(); };
      var r = " rotate(" + tilt + "deg)";
      svg.animate([{ opacity: 0, transform: "scale(0)" + r, easing: "ease-out" }, { opacity: 1, transform: "scale(1.25)" + r, offset: .14 }, { opacity: 1, transform: "scale(.92)" + r, offset: .28 }, { opacity: 1, transform: "scale(1)" + r, offset: .4 }, { opacity: 1, transform: "scale(1)" + r, offset: .7 }, { opacity: 0, transform: "scale(1.35)" + r }], { duration: 950, fill: "both" });
      qa("i", n).forEach(function (d, i) {
        var a = "rotate(" + (tilt + i * 60) + "deg) ";
        d.animate([{ transform: a + "translateY(-30px) scale(1)" }, { transform: a + "translateY(-78px) scale(.3)" }], { duration: 600, delay: 80, easing: "ease-out" });
        d.animate([{ opacity: 1 }, { opacity: 0 }], { duration: 600, delay: 80 });
      });
    }
  }
  R.like = function (x, y) { heart(rpane, x, y); setMark("like", REELS[R.page], true); };
  var rtap = { t: 0, x: 0, y: 0, one: 0 };
  rp.addEventListener("pointerdown", function (e) {
    if (R.g || e.button > 0) return;
    var p = pt(e), moving = !!R.anim;
    if (moving && R.anim.own) { R.stop(); R.move(R.page); moving = false; }      // the demo turned this page: the tap is a tap
    R.stop();
    R.g = { id: e.pointerId, x: p.x, y: p.y, at: R.pos, sp: R.pos, page: R.page, drag: moving, moved: moving, smp: [[now(), p.y]], hold: 0 };
    if (moving) R.g.off = p.y;
    bars.begin();
    if (!moving && !R.paused) R.g.hold = setTimeout(function () { if (R.g && !R.g.moved) { R.g.fast = true; var v = R.vid(); if (v) v.playbackRate = 2; rfast.classList.add("on"); rpane.classList.add("is2x"); } }, 500);
  });
  window.addEventListener("pointermove", function (e) {
    var g = R.g; if (!g || e.pointerId !== g.id || g.fast) return;
    var p = pt(e), d = p.y - g.y;
    if (!g.moved) { if (Math.abs(d) < 8 && Math.abs(p.x - g.x) < 8) return; clearTimeout(g.hold); g.moved = true; noClick = 1; use(); g.drag = Math.abs(d) >= Math.abs(p.x - g.x); g.off = p.y; }
    if (!g.drag) return;
    g.smp.push([now(), p.y]); while (g.smp.length > 2 && now() - g.smp[0][0] > 90) g.smp.shift();
    var to = clamp(g.at - (p.y - g.off) / H, 0, R.last);
    bars.follow((to - R.pos) * H, false);
    R.move(to);
  });
  function reelUp(e) {
    var g = R.g; if (!g || e && e.pointerId !== g.id) return;
    R.g = null; clearTimeout(g.hold);
    if (g.fast) { var fv = R.vid(); if (fv) fv.playbackRate = 1; rfast.classList.remove("on"); rpane.classList.remove("is2x"); bars.on = false; noClick = 1; return; }
    if (g.moved) {
      var a = g.smp[0], b = g.smp[g.smp.length - 1], v = b[0] > a[0] && now() - b[0] < 60 ? -(b[1] - a[1]) / (b[0] - a[0]) * 1000 : 0;
      if (!g.drag) v = 0;
      var pg = R.pos + (v > 50 ? .5 : v < -50 ? -.5 : 0), to = clamp(Math.round(pg), 0, R.last);
      R.settle(to); R.spring(to, v);
      if (to > g.page && to < R.last) { bars.on = false; bars.settle(1); } else if (to < g.page || to === R.last) { bars.on = false; bars.settle(0); } else bars.end();
      return;
    }
    bars.on = false;
    if (!e || e.type !== "pointerup") return;
    var n = now(), third = g.x < W / 3 ? -1 : g.x > W * 2 / 3 ? 1 : 0;
    if (n - rtap.t < 300 && Math.abs(g.x - rtap.x) < 60 && Math.abs(g.y - rtap.y) < 60) {
      clearTimeout(rtap.one); rtap.t = 0; use();
      if (third) R.seek(third * 10); else R.like(g.x, g.y);
      return;
    }
    rtap.t = n; rtap.x = g.x; rtap.y = g.y;
    clearTimeout(rtap.one); rtap.one = setTimeout(function () { if (tab === "reels") R.toggle(); }, 300);
  }
  window.addEventListener("pointerup", reelUp);
  window.addEventListener("pointercancel", reelUp);
  window.addEventListener("blur", function () { reelUp(); });
  R.paint = function () {
    var v = R.vid(), d = V[REELS[R.page]].d; if (!v) return;
    if (v.duration) d = v.duration;
    var at = R.scrub != null ? R.scrub * d : Math.min(v.currentTime, d), p = clamp(at / d, 0, 1);
    rfill.style.transform = "scaleX(" + p + ")";
    if (R.paused || R.scrub != null) {
      rknob.style.transform = "translateX(" + p * 100 + "%)";
      var s = clock(at) + " / " + clock(Math.round(d)); if (s !== rtxt) rtime.textContent = rbub.textContent = rtxt = s;
    }
    var n = String(Math.floor(at)); if (rprog.getAttribute("aria-valuenow") !== n) { rprog.setAttribute("aria-valuenow", n); rprog.setAttribute("aria-valuetext", clock(at)); }
  };
  R.tick = function () { R.paint(); var v = R.vid(); if (v) R.count(v); };
  [q(".rtop"), q(".rinfo"), rprog].forEach(function (n) { n.addEventListener("pointerdown", function () { R.held = true; }); });
  ["pointerup", "pointercancel", "blur"].forEach(function (n) { window.addEventListener(n, function () { R.held = false; }); });
  rpane.addEventListener("keydown", function () { R.reveal(true); }, true);
  rpane.addEventListener("focusin", function (e) { if (e.target.matches(".rtop *, .rinfo *") && e.target.matches(":focus-visible")) R.reveal(true); });
  function rscrub(e) {
    var w = rprog.offsetWidth, x = pt(e).x - 30, p = clamp((x - 12) / (w - 24), 0, 1);
    R.scrub = p; rpane.classList.add("scrub"); rbub.hidden = false; R.paint();
    var bw = rbub.offsetWidth; rbub.style.transform = "translateX(" + clamp(12 + p * (w - 24) - bw / 2, 0, w - bw) + "px)";
  }
  rprog.addEventListener("pointerdown", function (e) { if (e.button > 0 || R.sid != null) return; R.sid = e.pointerId; use(); rscrub(e); sync(); });
  window.addEventListener("pointermove", function (e) { if (R.sid === e.pointerId && R.scrub != null) rscrub(e); });
  function scrubUp(e) {
    if (R.sid == null || e && e.pointerId !== R.sid) return;
    R.sid = null; R.left = 3000; var v = R.vid(), p = R.scrub; R.scrub = null; rpane.classList.remove("scrub"); rbub.hidden = true;
    if (v && p != null) v.currentTime = p * Math.max(0, (v.duration || 10) - .05);
    R.paint(); sync();
  }
  window.addEventListener("pointerup", scrubUp); window.addEventListener("pointercancel", scrubUp); window.addEventListener("blur", function () { scrubUp(); });
  rprog.addEventListener("keydown", function (e) { var d = e.key === "ArrowRight" ? 1 : e.key === "ArrowLeft" ? -1 : 0, v = R.vid(); if (d && v) { e.preventDefault(); e.stopPropagation(); v.currentTime = clamp(v.currentTime + d, 0, (v.duration || 10) - .1); R.paint(); } });
  rp.addEventListener("keydown", function (e) {
    var k = e.key, d = k === "ArrowDown" || k === "PageDown" ? 1 : k === "ArrowUp" || k === "PageUp" ? -1 : 0;
    if (d) { if (R.go(d)) e.preventDefault(); }
    else if (k === " " || k === "Enter") { e.preventDefault(); R.toggle(); }
    else if (k === "ArrowLeft" || k === "ArrowRight") { e.preventDefault(); R.seek(k === "ArrowRight" ? 10 : -10); }
    else return;
    use();
  });
  R.show = function () { R.reveal(true); R.move(R.pos); R.settle(R.page); };

  // ---------------------------------------------------------------- Feed: the post most in view plays by itself (half of it or more), one at a time
  var F = { cur: null, mode: "all", top: q(".totop"), seen: 2, m: 0, wait: 0 };
  // a post starts once the list has been still for 120 ms, or after 400 ms in view while it still moves: cards that only fly past load nothing
  function soon(o, start) { clearTimeout(o.wait); if (o.next) o.wait = setTimeout(function () { var c = o.next; o.next = null; start(c); }, Math.max(0, Math.min(120, o.since + 400 - now()))); }
  F.scrolled = function () { if (F.next) soon(F, F.start); if (!F.m) F.m = requestAnimationFrame(F.measure); };
  F.measure = function () {
    F.m = 0;
    var y = flist.scrollTop, up = !F.top.hidden;
    if (y > 600 !== up) F.toTop(y > 600);
    if (tab !== "feed") return;
    var from = y + ST + 49 * (1 - bars.p), to = y + H - BAR() * (1 - bars.p), best = null, br = 0;
    var c = flist.children;
    for (var i = 0; i < c.length; i++) {
      if (c[i].hidden) continue;
      var t = c[i].offsetTop, h = c[i].offsetHeight;
      if (t > to) break;
      if (i > F.seen) F.seen = i;
      if (!c[i].hasAttribute("data-v")) continue;
      var r = (Math.min(t + h, to) - Math.max(t, from)) / h;
      if (r >= .5 && r > br + .001) { br = r; best = c[i]; }
    }
    F.set(best);
  };
  F.set = function (c) {
    if (F.cur ? F.cur.el === c : F.next && F.next === c) return;
    if (F.cur) F.cur.el.querySelector(".fmedia").classList.remove("inl");
    F.cur = null; F.next = c; F.since = now(); sync();
    soon(F, F.start);
  };
  F.start = function (c) {
    if (tab !== "feed" || !allowed()) { return; }
    var id = +c.getAttribute("data-v"), box = c.querySelector(".fmedia"), v = box.querySelector("video");
    if (!v) { v = el('<video muted loop playsinline preload="auto" tabindex="-1" aria-hidden="true"></video>'); box.insertBefore(v, box.querySelector("img").nextSibling); }
    F.cur = { el: c, box: box, v: v, left: box.querySelector(".left"), fill: box.querySelector(".fill"), txt: "" };
    src(v, id);
    firstFrame(v, function () { if (F.cur && F.cur.v === v) { F.tick(); box.classList.add("inl"); } });
    var all = qa(".fmedia > video", flist);               // at most three stay loaded
    if (all.length > 3) all.filter(function (x) { return x !== v; }).sort(function (a, b) { return Math.abs(b.closest(".fcard").offsetTop - c.offsetTop) - Math.abs(a.closest(".fcard").offsetTop - c.offsetTop); }).slice(0, all.length - 3).forEach(function (x) { drop(x); x.remove(); });
    sync();
  };
  F.tick = function () {
    var f = F.cur; if (!f) return;
    var d = f.v.duration || V[f.v.cid] && V[f.v.cid].d || 1, at = f.v.currentTime, s = clock(d - at);
    f.fill.style.transform = "scaleX(" + clamp(at / d, 0, 1) + ")";
    if (s !== f.txt) f.left.textContent = f.txt = s;
  };
  F.show = function () { rewarm(flist); F.measure(); };
  F.leave = function () { F.set(null); };
  F.toTop = function (on) {
    var b = F.top.firstChild;
    F.top.hidden = false;
    if (F.ta) F.ta.cancel();
    if (calm()) { F.top.hidden = !on; return; }
    F.ta = b.parentNode.animate(on ? [{ scale: 0 }, { scale: 1 }] : [{ scale: 1 }, { scale: 0 }], { duration: 160, easing: on ? "cubic-bezier(.34,1.4,.64,1)" : "cubic-bezier(.55,0,1,.45)", fill: "forwards" });
    if (!on) F.ta.onfinish = function () { F.top.hidden = true; };
  };
  F.reorder = function () {
    var kids = [].slice.call(flist.children), rest = kids.slice(F.seen + 1).filter(function (c) { return c.hasAttribute("data-v"); });
    if (rest.length < 2) return;
    var by = {}, slots = rest.map(function (c) { by[c.getAttribute("data-v")] = c; var m = document.createComment(""); flist.replaceChild(m, c); return m; });
    rank(rest.map(function (c) { return +c.getAttribute("data-v"); })).forEach(function (id, i) { flist.replaceChild(by[id], slots[i]); });
    rewarm(flist);
  };
  F.setMode = function (m) {
    if (F.mode === m) return;
    F.mode = m;
    qa("[data-mode]").forEach(function (b) { b.setAttribute("aria-checked", String(b.getAttribute("data-mode") === m)); });
    F.set(null);
    qa(".fcard", flist).forEach(function (c) { c.hidden = m === "v" && !c.hasAttribute("data-v") || m === "g" && !c.hasAttribute("data-g"); });
    flist.scrollTop = 0; F.seen = 2; bars.settle(0);
    if (!calm()) flist.animate([{ opacity: 0 }, { opacity: 1 }], { duration: 220 });
    F.show();
  };

  // The Feed's full screen (page_open_motion.dart pop: the page fades in and grows from .96 about the card in 100 ms; the card's own clip plays on)
  var fs = q(".fs"), X = { open: false, id: 12, v: null, paused: false, card: null };
  fs.innerHTML = '<img alt="">' + controls(true) + '<img class="xn" alt=""><img class="xn" alt="">';
  var fsc = q(".ctl", fs), xctl = new Controls(fsc, {
    full: true, pager: true, id: function () { return X.id; }, video: function () { return X.v; }, length: function () { return X.v && X.v.duration || V[X.id].d; },
    playing: function () { return !X.paused; }, ended: function () { return false; }, busy: function () { return !X.open; },
    play: function () { X.paused = !X.paused; xctl.icon(); sync(); }, prev: function () { X.step(-1); }, next: function () { X.step(1); }, close: function () { X.hide(); },
    // an up or down drag is the pager: the next or the previous video follows the finger (player_pager.dart)
    pull: { start: function () { xctl.show(false); if (X.mv) X.mv.stop(); X.near = [-1, 1].map(function (n, i) { var c = X.beside(n), m = xn[i]; if (c) m.src = base + "pic/v" + c.getAttribute("data-v") + ".webp"; m.style.visibility = c ? "visible" : ""; return c; }); },
      move: function (d) { X.put(clamp(d, X.near[1] ? -H : 0, X.near[0] ? H : 0)); },
      end: function (d, v) {
        var from = X.off || 0, to = clamp(Math.round(-from / H + (v < -50 ? .5 : v > 50 ? -.5 : 0)), X.near[0] ? -1 : 0, X.near[1] ? 1 : 0);
        X.mv = run(400, function (u) { X.put(lerp(from, -to * H, sheet(u))); }, function () { X.mv = null; if (to) X.step(to, true); X.put(0); xn.forEach(function (m) { m.style.visibility = ""; }); });
      } }
  });
  var xn = qa(".xn", fs);
  X.put = function (d) { X.off = d; [fs.firstChild, X.v].forEach(function (n) { if (n) n.style.transform = d ? "translateY(" + d + "px)" : ""; }); xn[0].style.transform = "translateY(" + (d - H) + "px)"; xn[1].style.transform = "translateY(" + (d + H) + "px)"; };
  X.beside = function (n) { var c = qa(".fcard[data-v]", flist).filter(function (x) { return !x.hidden; }); return c[c.indexOf(X.card) + n]; };
  X.show = function (id, still) {
    if (X.open || P.mode !== "off") return;
    var c = q('[data-v="' + id + '"]', flist), box = c.querySelector(".fmedia");
    if (!F.cur || F.cur.el !== c) { if (F.cur) F.cur.box.classList.remove("inl"); clearTimeout(F.wait); F.next = null; F.cur = null; F.start(c); }
    if (!F.cur || F.cur.el !== c) return;
    var v = F.cur.v, r = box.getBoundingClientRect(), s = scr.getBoundingClientRect();
    X.open = true; X.id = id; X.v = v; X.paused = false; X.card = c;
    if (X.anim) { X.anim.cancel(); X.anim = null; }
    fs.firstChild.src = base + "pic/v" + id + ".webp";
    fs.insertBefore(v, fsc);
    label(fs, id);
    xctl.reset(); fs.hidden = false;
    fs.style.transformOrigin = (r.left + r.width / 2 - s.left) / K + "px " + (r.top + r.height / 2 - s.top) / K + "px";
    if (!calm() && !still) X.anim = fs.animate([{ opacity: 0, transform: "scale(.96)" }, { opacity: 1, transform: "none" }], { duration: 100, easing: OPEN });
    scr.classList.add("dark-top");
    sync(); if (v.paused && target === v) play(v);
  };
  X.tick = function () { xctl.paint(); };
  X.back = function () { if (X.v) { var b = X.card.querySelector(".fmedia"); X.v.playbackRate = 1; b.insertBefore(X.v, b.querySelector("img").nextSibling); } };
  X.hide = function (now0) {
    if (!X.open) return;
    if (X.mv) { X.mv.stop(); X.mv = null; } X.put(0); xn.forEach(function (m) { m.style.visibility = ""; });
    X.open = false; xctl.show(false); X.back(); X.v = null; scr.classList.remove("dark-top");
    if (X.anim) { X.anim.cancel(); X.anim = null; }
    if (now0 || calm()) fs.hidden = true;
    else { var a = X.anim = fs.animate([{ opacity: 1, transform: "none" }, { opacity: 0, transform: "scale(.96)" }], { duration: 100, easing: "cubic-bezier(.9,0,.8,.4)", fill: "forwards" }); a.onfinish = function () { if (X.anim === a) { X.anim = null; fs.hidden = true; a.cancel(); } }; }
    sync();
    var m = X.card.querySelector(".fmedia"); if (X.key) { X.key = false; rove(flist, m); m.focus({ preventScroll: true }); }
  };
  X.step = function (d, swiped) {            // the next or the previous video post, there and in the Feed behind it
    var c = X.beside(d);
    if (!c) return;
    X.hide(true);
    flist.scrollTop = c.offsetTop - (ST + 61);
    warm(flist); F.start(c); X.show(+c.getAttribute("data-v"), swiped); if (!swiped) xctl.show(true);
  };

  // ---------------------------------------------------------------- an open gallery: the grid and the single photo, on the phone as in the
  // app (lib/features/image/ui, lib/features/feed/ui/feed_theater_motion.dart), in the desktop frame as in the plugin (src/viewer).
  // The grid's mosaic (feed_album_layout.dart, albumLayout.ts): rows of single pictures and stacked pairs in the gallery's order; of all of
  // them the one that fills the stage best, without small or uneven pictures
  function mosaic(r, cw, mh) {
    var sets = [], best = null, top = -Infinity;
    (function stack(i, a) { if (i >= r.length) { sets.push(a); return; } stack(i + 1, a.concat([[i]])); if (i + 1 < r.length) stack(i + 2, a.concat([[i, i + 1]])); })(0, []);
    function ratio(it) { return it.length < 2 ? r[it[0]] : 1 / (1 / r[it[0]] + 1 / r[it[1]]); }
    function upper(it) { return 1 / r[it[0]] / (1 / r[it[0]] + 1 / r[it[1]]); }
    function high(row) { return (cw - (row.length - 1) * 2) / row.reduce(function (s, it) { return s + ratio(it); }, 0); }
    function score(rows) {
      var hs = rows.map(high), h = hs.reduce(function (a, b) { return a + b; }, (rows.length - 1) * 2), k = Math.min(1, mh / h), small = 0, pairs = 0, areas = [];
      rows.forEach(function (row, i) {
        row.forEach(function (it) {
          var w = ratio(it) * hs[i], f = it.length < 2 ? 1 : upper(it);
          if (it.length < 2) { if (Math.min(w, hs[i]) * k < 80) small += .5; areas.push(w * hs[i]); return; }
          pairs++;
          [w, hs[i] * f, hs[i] * (1 - f)].forEach(function (x) { if (x * k < 80) small += .5; });
          areas.push(w * hs[i] * f, w * hs[i] * (1 - f));
        });
      });
      var mean = areas.reduce(function (a, b) { return a + b; }) / areas.length, short = areas.reduce(function (s, a) { return s + Math.max(0, 1 - a / (.6 * mean)); }, 0);
      return k * k * h / mh - Math.min(small, 2) - .01 * pairs - .75 * Math.min(1.5, short);
    }
    sets.forEach(function (items) {
      for (var m = 0; m < 1 << items.length - 1; m++) {
        var rows = [[]];
        items.forEach(function (it, i) { rows[rows.length - 1].push(it); if (m >> i & 1) rows.push([]); });
        if (rows.some(function (x) { return x.length > 5; })) continue;
        var s = score(rows);
        if (s > top) { top = s; best = rows; }
      }
    });
    var out = [], y = 0, R = Math.round;
    best.forEach(function (row) {
      var rh = high(row), h = Math.max(1, R(rh)), x = 0;
      row.forEach(function (it) {
        var w = Math.max(1, R(ratio(it) * rh)), a = it.length < 2 ? h : Math.max(1, R((h - 2) * upper(it)));
        out[it[0]] = [x, y, w, a];
        if (it.length > 1) out[it[1]] = [x, y + a + 2, w, Math.max(1, h - 2 - a)];
        x += w + 2;
      });
      y += h + 2;
    });
    y -= 2;
    var k = Math.min(1, mh / y), dx = R((cw - cw * k) / 2), dy = k < 1 ? 0 : R((mh - y) / 2);
    return out.map(function (c) { return [R(c[0] * k) + dx, R(c[1] * k) + dy, R(c[2] * k), R(c[3] * k)]; });
  }

  var LINE = bez(.22, .8, .2, 1), LEAVE = bez(.55, 0, 1, .45), ZOOM = bez(.2, 0, 0, 1);
  // o: box (the frame's screen), desk, inset() (what the system bars take), cut() (what the phone in front covers of the desktop frame), use, sync, toast, under (what the viewer covers)
  function Viewer(o) {
    var t = this, desk = o.desk, B = function (act, name, icon, cls) { return '<button type="button" data-gv="' + act + '" aria-label="' + name + '" class="' + (cls || "ground") + '">' + (icon ? ic(icon, 24) : name) + "</button>"; };
    var gv = el('<div class="gv ' + (desk ? "gd" : "gp") + '" role="dialog" tabindex="-1" hidden><i class="gshade"></i><div class="ggrid"><i class="gblack"></i><div class="gcon">' +
      (desk ? "" : '<div class="gbar">' + B("leave", "Close", "closeR") + '<b class="gname"></b><span class="gno">1 / 1</span><span class="ground" data-off>' + ic("tuneR", 24) + "</span></div>") +
      '<i class="gchev">' + ic("chevL", 24) + '</i><i class="gchev r">' + ic("chevR", 24) + '</i><div class="gcells" role="group"></div></div></div><i class="gwall"></i>' +
      '<div class="gone"><div class="gstage"><div class="gstrip"></div><img class="gscrub" alt=""></div><div class="gover"></div>' +
      (desk ? B("prev", "Previous image", "chevL", "gedge") + B("next", "Next image", "chevR", "gedge r") : "") +
      '<div class="gcnt"><div class="gline"></div><b class="gpill"></b><i class="gband"></i></div>' +
      (desk ? '<div class="gzoom" role="group" aria-label="Zoom">' + B("out", "&minus;", "", "gz") + B("fit", "100%", "", "gz gpct") + B("in", "+", "", "gz") + "</div>" : "") + '</div><img class="gfly" alt="" hidden>' +
      (desk ? '<div class="vbar">' + B("grid", "Gallery", "", "vchip") + B("one", "Single image", "", "vchip") + '<b class="gname"></b><button type="button" data-gv="info" class="vchip vi" aria-label="Details" aria-pressed="false">' + ic("info", 20) + '</button><span class="vchip" data-off>' + ic("sort", 20) + 'Sort</span><span class="vchip" data-off>' + ic("photoLib", 20) + 'Go to gallery</span><span class="gno">1 / 1</span><span class="ground vt" data-off>' + ic("tune", 24) + "</span>" + B("leave", "Close viewer", "close") + "</div>"
        : '<div class="stat gst" aria-hidden="true">' + SYS + "</div>") + "</div>");
    o.box.appendChild(gv);
    function g1(s) { return gv.querySelector(s); }
    var grid = g1(".ggrid"), black = g1(".gblack"), con = g1(".gcon"), cells = g1(".gcells"), wall = g1(".gwall"), shade = g1(".gshade"), one = g1(".gone"), stage = g1(".gstage"), strip = g1(".gstrip"), scrub = g1(".gscrub"), over = g1(".gover"),
      cnt = g1(".gcnt"), seg = g1(".gline"), pill = g1(".gpill"), band = g1(".gband"), fly = g1(".gfly"), names = g1(".gname"), pct = g1(".gpct");
    var W = 0, H = 0, n = 0, rects = [], slot = desk ? 24 : 15, pos = 0, cen = 0, z = { s: 1, x: 0, y: 0 }, mv = null, sl = null, cl = null, zl = null, restT = 0, tapT = 0, tapAt = 0, moved = false;
    t.open = t.over = false; t.mode = ""; t.shut = -1e9;
    function pic(i, big) { return base + "pic/g" + t.g + "-" + (i + 1) + (big ? "-l" : "") + ".webp"; }
    function shot(i) { return SHOTS[t.g][i]; }
    function k() { return o.box.getBoundingClientRect().width / o.box.offsetWidth; }
    function rc(m) { var a = m.getBoundingClientRect(), b = o.box.getBoundingClientRect(), s = k(); return { x: (a.left - b.left) / s, y: (a.top - b.top) / s, w: a.width / s, h: a.height / s }; }
    function xy(e) { var b = o.box.getBoundingClientRect(), s = k(); return { x: (e.clientX - b.left) / s, y: (e.clientY - b.top) / s }; }
    function side() { return desk || W >= 840; }
    function room() { return desk && t.over ? W - 440 : W; }                      // beside the plugin's open pane the photo is smaller
    function fit(i, w) { var h = shot(i)[3], s = Math.min(w / 900, H / h); return { x: (w - 900 * s) / 2, y: (H - h * s) / 2, w: 900 * s, h: h * s }; }
    function cls(c, on) { gv.classList.toggle(c, on); }
    function mode(m) { t.mode = m; cls("is-grid", m === "grid"); cls("is-one", m === "one"); if (desk) { g1('[data-gv="grid"]').setAttribute("aria-pressed", String(m === "grid")); g1('[data-gv="one"]').setAttribute("aria-pressed", String(m === "one")); } }

    // ---- what is in it
    function build() {
      n = SHOTS[t.g].length;
      gv.setAttribute("aria-label", GAL[t.g].t); names.textContent = GAL[t.g].t; cells.setAttribute("aria-label", GAL[t.g].t);
      cells.innerHTML = SHOTS[t.g].map(function (s, i) { return '<button type="button" class="gcell" data-cell="' + i + '" aria-label="' + esc(s[0]) + '"><img src="' + pic(i) + '" alt=""></button>'; }).join("");
      strip.innerHTML = SHOTS[t.g].map(function (s, i) { return '<div class="gpage" style="left:' + i * 100 + '%"><div class="gpic1"><img src="' + pic(i) + '" alt=""><img class="gbig" alt=""></div></div>'; }).join("");
      seg.innerHTML = SHOTS[t.g].map(function (s, i) { return '<i style="left:' + i * slot + 'px"></i>'; }).join("");
      z = { s: 1, x: 0, y: 0 }; cls("is-zoom", false);
    }
    // the larger pictures: the one on show, then its neighbors
    function big(i) { var m = strip.children[i] && strip.children[i].querySelector(".gbig"); if (!m || m.getAttribute("src")) return; m.addEventListener("load", function () { m.classList.add("in"); if (scrub.at === i) scrub.src = m.src; }); m.src = pic(i, true); }
    function near() { var m = strip.children[t.i].querySelector(".gbig"), i = t.i, g = t.g; function next() { if (t.open && t.g === g && t.i === i) { big(i + 1); big(i - 1); } } big(i); if (m.complete && m.naturalWidth) next(); else m.addEventListener("load", next, { once: true }); }
    function put(p) { pos = p; strip.style.transform = "translateX(" + -p * 100 + "%)"; [].forEach.call(strip.children, function (m, j) { m.style.visibility = Math.abs(j - p) < 1 ? "" : "hidden"; }); }      // no sliver of a neighbor at rest
    function line(c) { cen = c; seg.style.transform = "translateX(" + (-c * slot) + "px)"; }
    function count(i) { pill.textContent = i + 1 + " / " + n; [].forEach.call(seg.children, function (m, j) { m.classList.toggle("on", j <= i); }); }
    // a move; none where it ended at once (reduced motion)
    function roll(ms, fn, end) { var done = false, m = run(ms, fn, function () { done = true; if (end) end(); }); return done ? null : m; }
    function lineTo(i, ms) { var a = cen; if (cl) cl.stop(); cl = roll(ms || 340, function (u) { line(lerp(a, i, LINE(u))); }, function () { cl = null; }); }
    function here(i) { t.i = i; count(i); if (t.mode === "one") near(); if (t.over) fill(); if (desk) { g1(".gedge").classList.toggle("end", i === 0); g1(".gedge.r").classList.toggle("end", i === n - 1); } }
    function place(i) { if (sl) { sl.stop(); sl = null; } if (cl) { cl.stop(); cl = null; } put(i); line(i); here(i); }
    t.layout = function () {
      if (!t.open) return;
      land();
      W = gv.offsetWidth; H = gv.offsetHeight;
      if (o.cut) gv.style.setProperty("--cut", o.cut() + "px");
      var s = o.inset(), edge = desk || W >= 600 ? 48 : 0, top = s[0] + 48, h = Math.max(1, H - s[1] - top), w = Math.floor(W - 2 * edge), mh = Math.max(1, Math.min(Math.floor(h), Math.round(H * .9)));
      rects = mosaic(SHOTS[t.g].map(function (x) { return 900 / x[3]; }), w, mh);
      cls("is-chev", edge > 0); cls("is-side", side());
      [].forEach.call(cells.children, function (m, i) {
        var c = rects[i], y = Math.round(top + (h - mh) / 2);
        rects[i] = { x: edge + c[0], y: y + c[1], w: c[2], h: c[3] };
        m.style.cssText = "left:" + rects[i].x + "px;top:" + rects[i].y + "px;width:" + c[2] + "px;height:" + c[3] + "px";
      });
      if (z.s > 1) zoom(1);
      if (t.over) bands();
    };

    // ---- the moves: a page grows out of a picture and goes back into it (theater_expand: scaled to cover the frame, cut to it)
    function frame(m, a, u, r) {
      var x = lerp(a.x, 0, u), y = lerp(a.y, 0, u), w = lerp(a.w, W, u), h = lerp(a.h, H, u), s = Math.max(w / W, h / H), ix = (W - w / s) / 2, iy = (H - h / s) / 2;
      m.style.transform = "translate(" + (x + w / 2 - W / 2) + "px," + (y + h / 2 - H / 2) + "px) scale(" + s + ")";
      m.style.clipPath = "inset(" + iy + "px " + ix + "px round " + lerp(r, 0, u) / s + "px)";
    }
    function bare(m) { m.style.transform = m.style.clipPath = m.style.opacity = ""; }
    var after = null;
    // ends the move under way at its end
    function land() { if (mv) { mv.stop(); mv = null; } if (t.anim) { t.anim.cancel(); t.anim = null; } var f = after; after = null; if (f) f(); }
    function move(ms, fn, end) { land(); after = end; mv = roll(ms, fn, function () { mv = null; var f = after; after = null; if (f) f(); }); }
    function wipe() { [grid, one, con, wall, shade, black].forEach(bare); fly.hidden = true; cls("is-both", false); cls("is-fly", false); }
    function seen(r) { return r && r.w > 1 && r.y < H && r.y + r.h > 0; }
    // the photo alone flies between two places while the grid stays under it
    function flight(a, b, ms, curve, g0, g1b, end) {
      cls("is-both", true); cls("is-fly", true); fly.hidden = false; fly.src = strip.children[t.i].querySelector(".gbig.in") ? pic(t.i, true) : pic(t.i);
      move(ms, function (u) {
        var v = curve(u);
        fly.style.cssText = "left:" + lerp(a.x, b.x, v) + "px;top:" + lerp(a.y, b.y, v) + "px;width:" + lerp(a.w, b.w, v) + "px;height:" + lerp(a.h, b.h, v) + "px";
        wall.style.opacity = lerp(g0, g1b, v);
      }, function () { wipe(); if (end) end(); });
    }

    // from: the picture or the media it was opened from; opener: where the focus goes back to
    t.show = function (g, i, m, from, opener) {
      if (t.open || now() - t.shut < 100) return;
      t.open = true; t.g = g; t.from = from; t.opener = opener || from; t.first = i; t.kept = m === "grid"; t.at = now(); t.over = false; gv.classList.remove("is-over", "rest", "is-grow");
      land(); gv.hidden = false; wipe(); bare(gv); W = gv.offsetWidth; H = gv.offsetHeight;
      build(); mode(m); t.layout(); place(i);
      o.under().forEach(function (x) { x.inert = true; });
      o.box.classList.add("dark-top");
      o.sync(); wake();
      var r = rc(from);
      if (calm() || !seen(r)) {}
      else if (desk) { var s = Math.max(r.w / W, r.h / H, .05); t.anim = gv.animate([{ opacity: 0, transform: "translate(" + (r.x + r.w / 2 - W / 2) + "px," + (r.y + r.h / 2 - H / 2) + "px) scale(" + s + ")" }, { opacity: 1, transform: "none" }], { duration: 100, easing: OPEN }); }
      else if (m === "one") { gv.style.transformOrigin = r.x + r.w / 2 + "px " + (r.y + r.h / 2) + "px"; t.anim = gv.animate([{ opacity: 0, transform: "scale(.96)" }, { opacity: 1, transform: "none" }], { duration: 100, easing: OPEN }); }
      else move(160, function (u) { var v = sheet(u); frame(grid, r, v, 12); grid.style.opacity = Math.min(1, v * 2); shade.style.opacity = v; }, wipe);
      gv.focus({ preventScroll: true });
    };
    // all the way out; fast: at once, without moving the focus
    t.hide = function (fast) {
      if (!t.open) return;
      var pulled = !fast && con.style.transform ? { g: +black.style.opacity || 1 } : null, m = t.mode, r = t.from.isConnected && rc(t.from), mine = gv.contains(document.activeElement);
      land();
      clearTimeout(tapT); clearTimeout(restT);
      t.open = false; t.shut = now(); t.over = false; cls("is-over", false); over.innerHTML = "";
      o.under().forEach(function (x) { x.inert = false; });
      o.box.classList.remove("dark-top");
      function gone() { gv.hidden = true; wipe(); bare(gv); strip.innerHTML = cells.innerHTML = seg.innerHTML = ""; mode(""); }
      if (fast || calm() || !W) gone();
      else if (m === "grid" && !desk && seen(r)) { con.style.transform = ""; move(240, function (u) { var v = 1 - LEAVE(u); frame(grid, r, v, 12); grid.style.opacity = Math.min(1, v * 2); shade.style.opacity = v * (pulled ? pulled.g : 1); }, gone); }
      else if (m === "one" && t.pulled) { t.pulled = false; move(240, function (u) { gv.style.opacity = 1 - sheet(u); }, gone); }
      else {
        var back = t.i === t.first && seen(r), s = back && Math.max(r.w / W, r.h / H, .05);
        var a = t.anim = gv.animate([{ opacity: 1, transform: "none" }, { opacity: 0, transform: !back ? "none" : desk ? "translate(" + (r.x + r.w / 2 - W / 2) + "px," + (r.y + r.h / 2 - H / 2) + "px) scale(" + s + ")" : "scale(.96)" }], { duration: 100, easing: desk ? OPEN : "cubic-bezier(.9,0,.8,.4)", fill: "forwards" });
        after = gone; a.onfinish = function () { if (t.anim === a) { land(); } };
      }
      o.sync();
      if (!fast && mine && t.opener.isConnected) { if (t.opener.matches(".gpic")) rove(t.opener.closest(".vs"), t.opener); t.opener.focus({ preventScroll: true }); }
    };
    // Back steps one level: details, zoom, single, grid, out (image_viewer_screen.dart PopScope)
    t.back = function () {
      if (mv && after) { var g = t.mode === "grid" && gv.classList.contains("is-fly"); land(); if (g || !t.open) return; }      // on its way to the grid: there at once
      if (t.mode === "one" && t.over) details(false);
      else if (t.mode === "one" && z.s > 1.01) zoom(1, null, true);
      else if (t.mode === "one" && t.kept) t.toGrid();
      else t.hide();
    };
    t.toGrid = function (a, ms) {
      if (t.mode !== "one") return;
      var g = wall.style.opacity === "" ? 1 : +wall.style.opacity, r = a || fit(t.i, room());
      land(); details(false, true); if (z.s > 1) zoom(1);
      t.pulled = false; t.kept = true; mode("grid"); clearTimeout(tapT);
      strip.children[t.i].firstChild.style.transform = "";
      if (!calm()) flight(r, rects[t.i], ms || (desk ? 240 : 160), desk ? LEAVE : sheet, desk ? 0 : g, 0);
      else wipe();
      if (one.contains(document.activeElement) || document.activeElement === document.body) gv.focus({ preventScroll: true });
    };
    // a picture of the grid opens; c false: the plugin's "Single image" chip, which has no cell to grow from
    t.toOne = function (i, c) {
      if (t.mode !== "grid") return;
      land(); t.kept = true; mode("one"); place(i); wake();
      gv.focus({ preventScroll: true });
      if (calm()) return;
      if (!desk) { flight(rects[i], fit(i, W), 160, sheet, 0, 1); return; }
      cls("is-both", true);
      move(c ? 160 : 240, function (u) { var v = sheet(u); if (c) frame(stage, rects[i], v, 12); else { stage.style.opacity = v; stage.style.transform = "scale(" + lerp(.96, 1, v) + ")"; } grid.style.opacity = Math.min(1, 2 - 2 * v); }, function () { bare(stage); wipe(); });
    };

    // ---- from picture to picture
    function slide(to, from) { if (sl) sl.stop(); var a = from == null ? pos : from; here(to); lineTo(to); sl = roll(420, function (u) { put(lerp(a, to, sheet(u))); }, function () { sl = null; }); }
    t.go = function (d) {
      var to = t.i + d;
      if (mv) land();
      if (to < 0 || to >= n) { o.toast(to < 0 ? "First image" : "No more images"); return; }
      if (z.s > 1) zoom(1);
      slide(to); wake();
    };
    // the plugin's edge buttons rest after 2.5 s without the pointer
    function wake() { if (!desk) return; cls("rest", false); clearTimeout(restT); restT = setTimeout(function () { cls("rest", true); }, 2500); }

    // ---- zoom: 2.5x at a double tap or double click, 1 to 5 (viewer_zoom.dart, zoomMath.ts)
    function zput(s, x, y) {
      var f = fit(t.i, room()), mx = Math.max(0, (f.w * s - room()) / 2), my = Math.max(0, (f.h * s - H) / 2);
      z = { s: s, x: s > 1 ? clamp(x, -mx, mx) : 0, y: s > 1 ? clamp(y, -my, my) : 0 };
      strip.children[t.i].firstChild.style.transform = s === 1 ? "" : "translate(" + z.x + "px," + z.y + "px) scale(" + s + ")";
      cls("is-zoom", s > 1.01); if (pct) pct.textContent = Math.round(s * 100) + "%";
    }
    function zoom(s, p, soft) {
      s = clamp(s, 1, 5); if (s < 1.02) s = 1;
      var a = z, cx = p ? p.x - room() / 2 : 0, cy = p ? p.y - H / 2 : 0, x = cx - (cx - a.x) / a.s * s, y = cy - (cy - a.y) / a.s * s;
      if (zl) { zl.stop(); zl = null; }
      if (s === 1) x = y = 0;
      if (soft) zl = roll(240, function (u) { var v = ZOOM(u); zput(lerp(a.s, s, v), lerp(a.x, x, v), lerp(a.y, y, v)); }, function () { zl = null; }); else zput(s, x, y);
    }

    // ---- the details over the photo (image_overlay.dart), beside it in a 440 px pane where there is room (Overlay.tsx)
    function bands() { var f = fit(t.i, W), b = Math.max(0, f.y); over.style.setProperty("--band", (side() ? 0 : b) + "px"); }
    function fill() {
      var s = shot(t.i), kb = s[4] / 1024, act = function (icon, name) { return '<span data-off><i>' + ic(icon, 24) + "</i>" + name + "</span>"; }, chip = function (a, b) { return '<span class="gchip" data-off>' + a + "<b>" + b + "</b></span>"; }, r = s[2] / 20;
      bands();
      over.innerHTML = '<i class="gdim"></i>' + (desk ? "" : '<div class="gpins">' + B("back", "Close details", "backR") + B("grid", "Grid", "gridv") + "</div>") + '<div class="gsheet"><div class="gtext"><h5>' + s[0] + "</h5><p>" + s[1] + '</p><div class="grate"><span class="gstars" data-off>' + [1, 2, 3, 4, 5].map(function (x) {
        var f = desk ? (x <= Math.round(r) ? 1 : 0) : r - x + 1 >= .75 ? 1 : r - x + 1 >= .25 ? .5 : 0;
        return "<i" + (desk ? f ? "" : ' class="z"' : "") + ">" + (desk ? ic("dstar", 24) : ic("starO", 24) + (f ? '<b style="width:' + f * 24 + 'px">' + ic("starR", 24) + "</b>" : "")) + "</i>";
      }).join("") + "</span>" + (desk ? "" : '<b class="gnum">' + r.toFixed(1) + "</b>") + '<span class="gopill" data-off>' + ic("drop", desk ? 18 : 16) + "<b>0</b>" + (desk ? "<i>" + ic("more", 18) + "</i>" : "") + "</span></div>" +
        (desk ? "" : '<div class="gacts">' + act("rot", "Rotate") + act("slides", "Slideshow") + act("sort", "Sort") + act("moreH", "More") + '<button type="button" class="like" data-mark-like="g' + t.g + '" aria-pressed="false" aria-label="Like"><i>' + ic("heart", 24) + "</i>Like</button></div>") +
        (s[5] ? "<h6>Performers</h6>" + '<div class="gchips">' + chip(face(s[5], ""), PEOPLE[s[5]]) + "</div>" : "") + '<div class="gstu" data-off>' + ic("biz", desk ? 18 : 16) + "Crumb &amp; Co. Pictures</div>" +
        "<h6>Galleries</h6>" + '<div class="gchips">' + chip(ic("photos", 18), GAL[t.g].t) + "</div>" +
        '<h6>Details</h6><div class="gfacts"><div data-off><span>Studio</span><b class="lk">Crumb &amp; Co. Pictures</b></div><div><span>Position</span><b>' + (t.i + 1) + " of " + n + '</b></div></div><div class="gfile" data-off>File info \u00b7 mjpeg \u00b7 ' + (desk && kb < 100 ? kb.toFixed(1) : String(Math.round(kb * 10) / 10)) + " KB" + ic("down", 20) + "</div></div></div>";
      paintMarks(over);
    }
    function details(on, still) {
      if (t.over === on) return;
      clearTimeout(tapT);
      var a = desk && fit(t.i, room());
      t.over = on;
      if (on) { clearTimeout(pullT); level(0); fill(); void over.offsetWidth; }
      cls("is-over", on);
      if (desk) {
        g1('[data-gv="info"]').setAttribute("aria-pressed", String(on));
        if (z.s > 1) zoom(1);
        if (!still && !calm()) { var b = fit(t.i, room()), s = a.w / b.w, p = strip.children[t.i], f; p.style.transformOrigin = "0 0"; cls("is-push", true); p.classList.add("cur");
          f = p.animate([{ transform: "translate(" + (a.x - b.x * s) + "px," + (a.y - b.y * s) + "px) scale(" + s + ")" }, { transform: "none" }], { duration: 320, easing: SHEET }); f.onfinish = f.oncancel = function () { cls("is-push", false); p.classList.remove("cur"); }; }
      }
      if (!on && over.contains(document.activeElement)) gv.focus({ preventScroll: true });
    }

    // ---- the line of pictures over the counter: a press picks the one under it, a drag runs through them (viewer_counter_gesture.dart)
    var sc = null;
    function rub(c) { var g = function (x) { return 2.2 * (1 - 1 / (1 + x * .55 / 2.2)); }; return c < 0 ? -g(-c) : c > n - 1 ? n - 1 + g(c - n + 1) : c; }
    function peek(i) { if (scrub.at === i) return; scrub.at = i; var m = strip.children[i].querySelector(".gbig.in"); scrub.src = m ? m.src : pic(i); count(i); scrub.classList.add("on"); }
    band.addEventListener("pointerdown", function (e) { if (e.button > 0 || sc || mv) return; if (cl) { cl.stop(); cl = null; } sc = { id: e.pointerId, x: xy(e).x, c: cen, smp: [], on: false }; sc.grow = setTimeout(function () { cls("is-grow", true); }, desk ? 0 : 100); e.stopPropagation(); });
    window.addEventListener("pointermove", function (e) {
      if (!sc || e.pointerId !== sc.id) return;
      var d = xy(e).x - sc.x;
      if (!sc.on) { if (Math.abs(d) < 8) return; sc.on = true; sc.x += d; d = 0; }
      sc.smp.push([now(), d]); while (sc.smp.length > 2 && now() - sc.smp[0][0] > 90) sc.smp.shift();
      line(rub(sc.c - d / slot)); peek(clamp(Math.round(cen), 0, n - 1));
    });
    function letGo(e) {
      if (!sc || e && e.pointerId !== sc.id) return;
      var s = sc, a = s.smp[0], b = s.smp[s.smp.length - 1], v = a && b[0] > a[0] && now() - b[0] < 60 ? (b[1] - a[1]) / (b[0] - a[0]) * 1000 : 0, to, r = rc(cnt);
      sc = null; clearTimeout(s.grow); cls("is-grow", false); moved = true; setTimeout(function () { moved = false; }, 0);
      if ((!e || e.type === "pointercancel") && !s.on) return;
      to = clamp(Math.round(s.on ? cen - (Math.abs(v) >= 500 ? v / 3 / slot : 0) : cen + (s.x - r.x - r.w / 2) / slot), 0, n - 1);
      if (z.s > 1) zoom(1);
      peek(to); if (sl) { sl.stop(); sl = null; } put(to); here(to); lineTo(to);
      scrub.at = -1; requestAnimationFrame(function () { if (!sc) scrub.classList.remove("on"); });
    }
    window.addEventListener("pointerup", letGo); window.addEventListener("pointercancel", letGo); window.addEventListener("blur", function () { letGo(); drop1(); });

    // ---- fingers and the mouse on the photo and the grid
    var ps = {}, g = null;
    function two() { var a = Object.keys(ps).map(function (x) { return ps[x]; }); return { d: Math.hypot(a[0].x - a[1].x, a[0].y - a[1].y), x: (a[0].x + a[1].x) / 2, y: (a[0].y + a[1].y) / 2 }; }
    function draw(s, x, y, ground) { strip.children[t.i].firstChild.style.transform = "translate(" + x + "px," + y + "px) scale(" + s + ")"; g.at = { s: s, x: x, y: y }; cls("is-pull", true); if (t.kept) { cls("is-both", true); wall.style.opacity = ground; } }
    gv.addEventListener("pointerdown", function (e) {
      moved = false;
      if (e.button > 0 || mv || t.at > now() - 160 || e.target.closest("button,[data-off],.vbar,.gbar,.gband,.gsheet") || desk && e.pointerType === "touch") return;
      if (t.mode === "one" && t.over) return;
      ps[e.pointerId] = xy(e);
      var c = Object.keys(ps).length;
      if (c === 2 && t.mode === "one") { if (pos !== t.i) put(t.i); var m = two(); if (g && g.k === "pull") { cls("is-pull", false); cls("is-both", false); wall.style.opacity = ""; zput(1, 0, 0); } g = { k: "pinch", m: m, z: z }; clearTimeout(tapT); }
      else if (c === 1) { if (sl) { sl.stop(); sl = null; } g = { k: "", a: ps[e.pointerId], z: z, p: pos, smp: [] }; }
    });
    // without this Chromium gives no click to the first tap after a finger's drag
    if (!desk) gv.addEventListener("touchmove", function (e) { if (g && g.k && e.cancelable) e.preventDefault(); }, { passive: false });
    // on the grid the pull starts on a picture as well as beside it
    cells.addEventListener("pointerdown", function (e) { if (e.button > 0 || desk || mv || t.mode !== "grid") return; ps[e.pointerId] = xy(e); g = { k: "", a: ps[e.pointerId], z: z, p: pos, smp: [] }; });
    window.addEventListener("pointermove", function (e) {
      if (desk && t.open && gv.contains(e.target)) wake();
      if (!g || !ps[e.pointerId]) return;
      var p = ps[e.pointerId] = xy(e);
      if (g.k === "pinch") {
        var m = two(), s = g.z.s * m.d / Math.max(1, g.m.d);
        moved = true;
        if (s < 1 && g.z.s === 1) { zput(1, 0, 0); draw(Math.max(.3, s), m.x - g.m.x, m.y - g.m.y, clamp(1 - (1 - s) / .3 * .7, .3, 1)); }
        else { if (g.at) { g.at = null; cls("is-pull", false); cls("is-both", false); wall.style.opacity = ""; } z = g.z; zoom(s, g.m); zput(z.s, z.x + m.x - g.m.x, z.y + m.y - g.m.y); }
        return;
      }
      var dx = p.x - g.a.x, dy = p.y - g.a.y;
      if (!g.k) {
        if (Math.max(Math.abs(dx), Math.abs(dy)) < 7) return;
        moved = true; clearTimeout(tapT);
        g.k = t.mode === "grid" ? dy > Math.abs(dx) ? "drop" : "no" : z.s > 1.01 ? "pan" : desk ? "no" : Math.abs(dx) > Math.abs(dy) ? "page" : dy > 0 ? "pull" : "no";
        if (g.k !== "page" && t.mode === "one" && pos !== t.i) slide(t.i);          // it had stopped a slide under way
        g.a = p; dx = dy = 0;
      }
      g.smp.push([now(), dx, dy]); while (g.smp.length > 2 && now() - g.smp[0][0] > 90) g.smp.shift();
      if (g.k === "pan") zput(g.z.s, g.z.x + dx, g.z.y + dy);
      else if (g.k === "page") { put(clamp(g.p - dx / W, 0, n - 1)); line(pos); count(clamp(Math.round(pos), 0, n - 1)); }
      else if (g.k === "pull") { dy = Math.max(0, dy); draw(1 - Math.min(.3, dy / H * .9), dx, dy, 1 - .7 * Math.min(1, dy / (.25 * H))); }
      else if (g.k === "drop") { dy = Math.max(0, dy); g.d = dy; con.style.transform = "translateY(" + dy * .65 + "px) scale(" + (1 - Math.min(.4, dy / H * .6)) + ")"; black.style.opacity = 1 - .65 * Math.min(1, dy / (.3 * H)); }
    });
    function drop1(e) {
      if (e) { if (!ps[e.pointerId]) return; delete ps[e.pointerId]; } else ps = {};
      if (!g || !t.open) { g = null; return; }
      if (g.k === "pinch" && Object.keys(ps).length) { if (Object.keys(ps).length > 1) return; }
      var h = g, a = h.smp && h.smp[0], b = a && h.smp[h.smp.length - 1], q0 = b && b[0] > a[0] && now() - b[0] < 60 ? 1000 / (b[0] - a[0]) : 0, vx = q0 && (b[1] - a[1]) * q0, vy = q0 && (b[2] - a[2]) * q0, at = h.at;
      g = null;
      if (moved) setTimeout(function () { moved = false; }, 0);
      cls("is-pull", false);
      if (!h.k) { if (t.mode === "one" && !sl && pos !== t.i) slide(t.i); }
      else if (h.k === "page") { var to = clamp(Math.round(pos + (vx < -50 ? .5 : vx > 50 ? -.5 : 0)), 0, n - 1); slide(clamp(to, Math.floor(h.p + .001) - 1, Math.ceil(h.p - .001) + 1)); }
      else if (at) {
        var f = fit(t.i, W), out = h.k === "pull" ? e && (at.y >= 80 || vy >= 700) : at.s < .85, r = { x: W / 2 + (f.x - W / 2) * at.s + at.x, y: H / 2 + (f.y - H / 2) * at.s + at.y, w: f.w * at.s, h: f.h * at.s };
        if (out && (h.k !== "pull" || t.kept)) { t.toGrid(r, 240); return; }
        if (out) { t.pulled = true; t.hide(); return; }
        var w0 = wall.style.opacity === "" ? 1 : +wall.style.opacity, page = strip.children[t.i].firstChild;
        move(240, function (u) { var v = 1 - sheet(u); page.style.transform = "translate(" + at.x * v + "px," + at.y * v + "px) scale(" + lerp(1, at.s, v) + ")"; wall.style.opacity = lerp(1, w0, v); }, function () { page.style.transform = ""; wipe(); });
      }
      else if (h.k === "drop") {
        if (e && (h.d >= 80 || vy >= 700)) { t.hide(); return; }
        var y0 = h.d || 0;
        move(240, function (u) { var y = y0 * (1 - sheet(u)); con.style.transform = "translateY(" + y * .65 + "px) scale(" + (1 - Math.min(.4, y / H * .6)) + ")"; black.style.opacity = 1 - .65 * Math.min(1, y / (.3 * H)); }, wipe);
      }
    }
    window.addEventListener("pointerup", drop1); window.addEventListener("pointercancel", drop1);
    // the details go with a pull down of 64 at the top of their text
    var pd = null, pullT = 0;
    function level(d) { over.style.setProperty("--pull", d + "px"); over.style.setProperty("--thin", String(1 - Math.min(1, d / 320))); }
    function pullAt(y, e) { var d = y - pd.y; if (!pd.on) { var s = over.querySelector(".gsheet"); if (d < -6 || s.contains(pd.t) && s.scrollTop > 0) { pd = null; return; } if (d < 6) return; pd.on = true; pd.y = y; d = 0; moved = true; over.classList.add("drag"); } if (e.cancelable) e.preventDefault(); pd.d = Math.max(0, d); level(pd.d); }
    function pullEnd() { if (!pd) return; var p = pd; pd = null; if (!p.on) return; setTimeout(function () { moved = false; }, 0); over.classList.remove("drag"); void over.offsetWidth; if (p.d < 64) { level(0); return; } details(false); level(p.d + 160); pullT = setTimeout(function () { level(0); }, 260); }
    if (!desk) {
      over.addEventListener("touchstart", function (e) { if (t.over && e.touches.length === 1) pd = { y: xy(e.touches[0]).y, t: e.target }; }, { passive: true });
      over.addEventListener("touchmove", function (e) { if (pd) pullAt(xy(e.touches[0]).y, e); }, { passive: false });
      ["touchend", "touchcancel"].forEach(function (x) { over.addEventListener(x, pullEnd); });
      over.addEventListener("pointerdown", function (e) { if (t.over && e.pointerType === "mouse" && e.button === 0) pd = { y: xy(e).y, t: e.target, m: 1 }; });
      window.addEventListener("pointermove", function (e) { if (pd && pd.m && e.pointerType === "mouse") pullAt(xy(e).y, e); });
      window.addEventListener("pointerup", function () { if (pd && pd.m) pullEnd(); }); window.addEventListener("pointercancel", function () { if (pd && pd.m) pullEnd(); });
    }

    var ACT = {
      leave: function () { t.hide(); }, back: function () { t.back(); }, prev: function () { t.go(-1); }, next: function () { t.go(1); }, grid: function () { t.toGrid(); }, one: function () { t.toOne(0); },
      info: function () { details(!t.over); }, out: function () { zoom(z.s - .15, null, true); }, "in": function () { zoom(z.s + .15, null, true); }, fit: function () { zoom(1, null, true); }
    };
    gv.addEventListener("click", function (e) {
      var b = e.target;
      if (e.detail && (moved || now() - t.at < 300)) { moved = false; e.stopPropagation(); return; }      // the end of a drag, or the second click of a double click that opened it
      if (b.closest("[data-off],[data-mark-like]")) return;
      if ((b = e.target.closest("[data-gv]"))) { if (t.open) ACT[b.getAttribute("data-gv")](); return; }
      if (!t.open || mv) return;
      if (t.mode === "grid") { if ((b = e.target.closest("[data-cell]"))) t.toOne(+b.getAttribute("data-cell"), true); else if (!e.target.closest(".vbar,.gbar")) t.hide(); return; }
      if (e.target.closest(".vbar,.gcnt,.gzoom")) return;
      if (t.over) { details(false); return; }
      var x = now();
      clearTimeout(tapT);
      if (x - tapAt < 300) { tapAt = 0; zoom(z.s > 1.01 ? 1 : 2.5, xy(e), true); return; }
      tapAt = x; tapT = setTimeout(function () { if (t.open && t.mode === "one") details(true); }, 300);
    });
    // keys as in viewer_keys.dart and keys.ts: Left and Right page, Up, Down, Enter and Space show the details, + and - zoom, Escape is Back
    var held = false;
    gv.addEventListener("keydown", function (e) {
      var x = e.key, d = x === "ArrowRight" ? 1 : x === "ArrowLeft" ? -1 : 0;
      if (x === "Tab" || e.altKey || e.metaKey || e.ctrlKey) return;
      if (x === "Escape") t.back();
      else if ((x === "Enter" || x === " ") && e.target !== gv) { e.stopPropagation(); return; }
      else if (t.mode !== "one") return;
      else if (t.over && !desk) { var s = over.querySelector(".gsheet"); if (x === "ArrowDown" || x === "ArrowUp") glide(s, x === "ArrowDown" ? 80 : -80); else if (!d && x !== " ") return; }
      else if (d) { if (z.s > 1.01) zput(z.s, z.x - d * 30, z.y); else t.go(d); }
      else if (desk && (x === "Home" || x === "End")) { var to = x === "Home" ? 0 : n - 1; if (to !== t.i) { if (z.s > 1) zoom(1); slide(to, to + clamp(t.i - to, -1, 1)); } }
      else if (x === "ArrowUp" || x === "ArrowDown") { held = e.repeat; if (held) zoom(z.s + (x === "ArrowUp" ? .05 : -.05)); }
      else if (x === "Enter" || x === " ") details(true);
      else if (x === "+" || x === "=" || x === "-") zoom(z.s + (x === "-" ? -.15 : .15), null, true);
      else return;
      e.preventDefault(); e.stopPropagation(); o.use();
    });
    gv.addEventListener("keyup", function (e) { if ((e.key === "ArrowUp" || e.key === "ArrowDown") && t.open && t.mode === "one") { if (!held && !t.over) details(true); held = false; } });
    // one picture for each turn of the wheel (wheel.ts: a pause of 350 ms ends a turn); past the first and the last the page goes on. On the
    // phone only a sideways one counts, as in the app.
    var wh = { at: 0, sum: 0, done: false };
    gv.addEventListener("wheel", function (e) {
      if (now() - pageWheel < 250) { pageWheel = now(); return; }
      if (t.mode !== "one" || e.target.closest(".gsheet")) return;
      var a = Math.abs(e.deltaX) > Math.abs(e.deltaY), d = a ? e.deltaX * (e.deltaMode ? 33 : 1) : dy(e), x = now();
      if (desk && (e.ctrlKey || e.shiftKey)) { e.preventDefault(); zoom(z.s * Math.exp(-clamp(d, -100, 100) * .0025), xy(e)); o.use(); return; }
      if (e.ctrlKey || t.over && !desk) return;
      if (z.s > 1.01) { if (desk || a) { e.preventDefault(); zput(z.s, z.x - (a ? d : 0), z.y - (a ? 0 : d)); } return; }
      if (!desk && !a) return;
      var to = t.i + (d > 0 ? 1 : -1), fresh = x - wh.at >= 350;
      if (fresh && (to < 0 || to >= n)) return;
      e.preventDefault();
      if (fresh) { wh.sum = 0; wh.done = false; }
      wh.at = x; wh.sum += d;
      if (wh.done || Math.abs(wh.sum) < 10 || sl || mv) return;
      wh.done = true; o.use(); if (to >= 0 && to < n) t.go(to - t.i);
    }, { passive: false });
    gv.addEventListener("pointerleave", function () { if (desk && t.open) wake(); });
    t.root = gv;
  }

  // Opens what was tapped on a gallery's card: a picture of the collage shows that picture, the rest of the card the grid
  function openGallery(v, e) {
    var c = e.target.closest("[data-gpic]"), b = !c && e.target.closest("[data-gal]");
    if (!b && !c) return false;
    var card = (c || b).closest("[data-g]"), g = +card.getAttribute("data-g");
    if (c) v.show(g, +c.getAttribute("data-gpic"), "one", c);
    else if (b.matches(".gset")) v.show(g, 0, "one", card.querySelector("img"), b);
    else v.show(g, 0, "grid", card.querySelector(".gal"), card.querySelector(".gcount"));
    return true;
  }
  var G = new Viewer({ box: scr, desk: false, inset: function () { return [ST, SB]; }, use: function () { use(); }, sync: function () { sync(); if (!G.open && tab === "home") HP.soon(); }, toast: function (x) { toast(x); }, under: function () { return [bar, plr, panes.home, panes.reels, panes.feed]; } });
  // Font Awesome Free (fontawesome.com, CC BY 4.0, fontawesome.com/license/free): the icons Stash's own menu uses
  var FA = {"scenes":[512,512,"M0 256a256 256 0 1 1 512 0 256 256 0 1 1 -512 0zM188.3 147.1c-7.6 4.2-12.3 12.3-12.3 20.9l0 176c0 8.7 4.7 16.7 12.3 20.9s16.8 4.1 24.3-.5l144-88c7.1-4.4 11.5-12.1 11.5-20.5s-4.4-16.1-11.5-20.5l-144-88c-7.4-4.5-16.7-4.7-24.3-.5z"],"images":[448,512,"M64 32C28.7 32 0 60.7 0 96L0 416c0 35.3 28.7 64 64 64l320 0c35.3 0 64-28.7 64-64l0-320c0-35.3-28.7-64-64-64L64 32zm64 80a48 48 0 1 1 0 96 48 48 0 1 1 0-96zM272 224c8.4 0 16.1 4.4 20.5 11.5l88 144c4.5 7.4 4.7 16.7 .5 24.3S368.7 416 360 416L88 416c-8.9 0-17.2-5-21.3-12.9s-3.5-17.5 1.6-24.8l56-80c4.5-6.4 11.8-10.2 19.7-10.2s15.2 3.8 19.7 10.2l26.4 37.8 61.4-100.5c4.4-7.1 12.1-11.5 20.5-11.5z"],"groups":[448,512,"M0 96C0 60.7 28.7 32 64 32l320 0c35.3 0 64 28.7 64 64l0 320c0 35.3-28.7 64-64 64L64 480c-35.3 0-64-28.7-64-64L0 96zM48 368l0 32c0 8.8 7.2 16 16 16l32 0c8.8 0 16-7.2 16-16l0-32c0-8.8-7.2-16-16-16l-32 0c-8.8 0-16 7.2-16 16zm304-16c-8.8 0-16 7.2-16 16l0 32c0 8.8 7.2 16 16 16l32 0c8.8 0 16-7.2 16-16l0-32c0-8.8-7.2-16-16-16l-32 0zM48 240l0 32c0 8.8 7.2 16 16 16l32 0c8.8 0 16-7.2 16-16l0-32c0-8.8-7.2-16-16-16l-32 0c-8.8 0-16 7.2-16 16zm304-16c-8.8 0-16 7.2-16 16l0 32c0 8.8 7.2 16 16 16l32 0c8.8 0 16-7.2 16-16l0-32c0-8.8-7.2-16-16-16l-32 0zM48 112l0 32c0 8.8 7.2 16 16 16l32 0c8.8 0 16-7.2 16-16l0-32c0-8.8-7.2-16-16-16L64 96c-8.8 0-16 7.2-16 16zM352 96c-8.8 0-16 7.2-16 16l0 32c0 8.8 7.2 16 16 16l32 0c8.8 0 16-7.2 16-16l0-32c0-8.8-7.2-16-16-16l-32 0z"],"markers":[384,512,"M0 188.6C0 84.4 86 0 192 0S384 84.4 384 188.6c0 119.3-120.2 262.3-170.4 316.8-11.8 12.8-31.5 12.8-43.3 0-50.2-54.5-170.4-197.5-170.4-316.8zM192 256a64 64 0 1 0 0-128 64 64 0 1 0 0 128z"],"galleries":[576,512,"M96 96c0-35.3 28.7-64 64-64l320 0c35.3 0 64 28.7 64 64l0 256c0 35.3-28.7 64-64 64l-320 0c-35.3 0-64-28.7-64-64L96 96zM24 128c13.3 0 24 10.7 24 24l0 296c0 8.8 7.2 16 16 16l360 0c13.3 0 24 10.7 24 24s-10.7 24-24 24L64 512c-35.3 0-64-28.7-64-64L0 152c0-13.3 10.7-24 24-24zm168 32a32 32 0 1 0 0-64 32 32 0 1 0 0 64zm196.5 11.5c-4.4-7.1-12.1-11.5-20.5-11.5s-16.1 4.4-20.5 11.5l-56.3 92.1-24.5-30.6c-4.6-5.7-11.4-9-18.7-9s-14.2 3.3-18.7 9l-64 80c-5.8 7.2-6.9 17.1-2.9 25.4S174.8 352 184 352l272 0c8.7 0 16.7-4.7 20.9-12.3s4.1-16.8-.5-24.3l-88-144z"],"performers":[448,512,"M224 248a120 120 0 1 0 0-240 120 120 0 1 0 0 240zm-29.7 56C95.8 304 16 383.8 16 482.3 16 498.7 29.3 512 45.7 512l356.6 0c16.4 0 29.7-13.3 29.7-29.7 0-98.5-79.8-178.3-178.3-178.3l-59.4 0z"],"studios":[576,512,"M96 64c-35.3 0-64 28.7-64 64l0 256c0 35.3 28.7 64 64 64l256 0c35.3 0 64-28.7 64-64l0-256c0-35.3-28.7-64-64-64L96 64zM464 336l73.5 58.8c4.2 3.4 9.4 5.2 14.8 5.2 13.1 0 23.7-10.6 23.7-23.7l0-240.6c0-13.1-10.6-23.7-23.7-23.7-5.4 0-10.6 1.8-14.8 5.2L464 176 464 336z"],"tags":[512,512,"M32.5 96l0 149.5c0 17 6.7 33.3 18.7 45.3l192 192c25 25 65.5 25 90.5 0L483.2 333.3c25-25 25-65.5 0-90.5l-192-192C279.2 38.7 263 32 246 32L96.5 32c-35.3 0-64 28.7-64 64zm112 16a32 32 0 1 1 0 64 32 32 0 1 1 0-64z"],"stats":[512,512,"M32 32c17.7 0 32 14.3 32 32l0 336c0 8.8 7.2 16 16 16l400 0c17.7 0 32 14.3 32 32s-14.3 32-32 32L80 480c-44.2 0-80-35.8-80-80L0 64C0 46.3 14.3 32 32 32zM144 224c17.7 0 32 14.3 32 32l0 64c0 17.7-14.3 32-32 32s-32-14.3-32-32l0-64c0-17.7 14.3-32 32-32zm144-64l0 160c0 17.7-14.3 32-32 32s-32-14.3-32-32l0-160c0-17.7 14.3-32 32-32s32 14.3 32 32zm80 32c17.7 0 32 14.3 32 32l0 96c0 17.7-14.3 32-32 32s-32-14.3-32-32l0-96c0-17.7 14.3-32 32-32zM512 96l0 224c0 17.7-14.3 32-32 32s-32-14.3-32-32l0-224c0-17.7 14.3-32 32-32s32 14.3 32 32z"],"settings":[512,512,"M195.1 9.5C198.1-5.3 211.2-16 226.4-16l59.8 0c15.2 0 28.3 10.7 31.3 25.5L332 79.5c14.1 6 27.3 13.7 39.3 22.8l67.8-22.5c14.4-4.8 30.2 1.2 37.8 14.4l29.9 51.8c7.6 13.2 4.9 29.8-6.5 39.9L447 233.3c.9 7.4 1.3 15 1.3 22.7s-.5 15.3-1.3 22.7l53.4 47.5c11.4 10.1 14 26.8 6.5 39.9l-29.9 51.8c-7.6 13.1-23.4 19.2-37.8 14.4l-67.8-22.5c-12.1 9.1-25.3 16.7-39.3 22.8l-14.4 69.9c-3.1 14.9-16.2 25.5-31.3 25.5l-59.8 0c-15.2 0-28.3-10.7-31.3-25.5l-14.4-69.9c-14.1-6-27.2-13.7-39.3-22.8L73.5 432.3c-14.4 4.8-30.2-1.2-37.8-14.4L5.8 366.1c-7.6-13.2-4.9-29.8 6.5-39.9l53.4-47.5c-.9-7.4-1.3-15-1.3-22.7s.5-15.3 1.3-22.7L12.3 185.8c-11.4-10.1-14-26.8-6.5-39.9L35.7 94.1c7.6-13.2 23.4-19.2 37.8-14.4l67.8 22.5c12.1-9.1 25.3-16.7 39.3-22.8L195.1 9.5zM256.3 336a80 80 0 1 0 -.6-160 80 80 0 1 0 .6 160z"],"tsettings":[512,512,"M32 64C14.3 64 0 78.3 0 96s14.3 32 32 32l86.7 0c12.3 28.3 40.5 48 73.3 48s61-19.7 73.3-48L480 128c17.7 0 32-14.3 32-32s-14.3-32-32-32L265.3 64C253 35.7 224.8 16 192 16s-61 19.7-73.3 48L32 64zm0 160c-17.7 0-32 14.3-32 32s14.3 32 32 32l246.7 0c12.3 28.3 40.5 48 73.3 48s61-19.7 73.3-48l54.7 0c17.7 0 32-14.3 32-32s-14.3-32-32-32l-54.7 0c-12.3-28.3-40.5-48-73.3-48s-61 19.7-73.3 48L32 224zm0 160c-17.7 0-32 14.3-32 32s14.3 32 32 32l54.7 0c12.3 28.3 40.5 48 73.3 48s61-19.7 73.3-48L480 448c17.7 0 32-14.3 32-32s-14.3-32-32-32l-246.7 0c-12.3-28.3-40.5-48-73.3-48s-61 19.7-73.3 48L32 384z"],"help":[512,512,"M256 512a256 256 0 1 0 0-512 256 256 0 1 0 0 512zm0-336c-17.7 0-32 14.3-32 32 0 13.3-10.7 24-24 24s-24-10.7-24-24c0-44.2 35.8-80 80-80s80 35.8 80 80c0 47.2-36 67.2-56 74.5l0 3.8c0 13.3-10.7 24-24 24s-24-10.7-24-24l0-8.1c0-20.5 14.8-35.2 30.1-40.2 6.4-2.1 13.2-5.5 18.2-10.3 4.3-4.2 7.7-10 7.7-19.6 0-17.7-14.3-32-32-32zM224 368a32 32 0 1 1 64 0 32 32 0 1 1 -64 0z"],"logout":[512,512,"M505 273c9.4-9.4 9.4-24.6 0-33.9L361 95c-6.9-6.9-17.2-8.9-26.2-5.2S320 102.3 320 112l0 80-112 0c-26.5 0-48 21.5-48 48l0 32c0 26.5 21.5 48 48 48l112 0 0 80c0 9.7 5.8 18.5 14.8 22.2s19.3 1.7 26.2-5.2L505 273zM160 96c17.7 0 32-14.3 32-32s-14.3-32-32-32L96 32C43 32 0 75 0 128L0 384c0 53 43 96 96 96l64 0c17.7 0 32-14.3 32-32s-14.3-32-32-32l-64 0c-17.7 0-32-14.3-32-32l0-256c0-17.7 14.3-32 32-32l64 0z"]};
  FA.settings0 = FA.settings;

  // ================================================================ the plugin in the desktop frame
  var deskBox = box.querySelector("[data-desk]"), dhost = deskBox && deskBox.querySelector(".desk-in");
  if (dhost) D = (function () {
    var IX = {
      menu: "M3 18h18v-2H3v2zm0-5h18v-2H3v2zm0-7v2h18V6H3z", saved: "M3 10h11v2H3zm0-4h11v2H3zm0 8h7v2H3zm13-1v8l6-4z", refresh: "M17.65 6.35A7.96 7.96 0 0 0 12 4a8 8 0 1 0 7.73 10h-2.08A6 6 0 1 1 12 6c1.66 0 3.14.69 4.22 1.78L13 11h7V4l-2.35 2.35z",
      open: "M19 19H5V5h7V3H5a2 2 0 0 0-2 2v14c0 1.100.89 2 2 2h14c1.100 0 2-.9 2-2v-7h-2v7zM14 3v2h3.590l-9.830 9.830 1.410 1.410L19 6.410V10h2V3h-7z", star: "M12 17.270L18.180 21l-1.640-7.030L22 9.240l-7.190-.61L12 2 9.190 8.630 2 9.240l5.460 4.730L5.820 21z",
      theater: "M19 5H5a2 2 0 0 0-2 2v10c0 1.100.9 2 2 2h14c1.100 0 2-.9 2-2V7a2 2 0 0 0-2-2zm0 12H5V7h14v10z", filterS: "M10 18h4v-2h-4v2zM3 6v2h18V6H3zm3 7h12v-2H6v2z"
    };
    Object.keys(IX).forEach(function (k) { IC["d" + k] = IX[k]; });
    var INFO = { 1: [16, 5, "Sourdough takes the stage. The pop is heard around the kitchen."], 2: [13, 5, "A rare view from inside. Warm, orange, surprisingly spacious."], 3: [9, 4, "The sequel nobody asked for and everybody watched."], 4: [7, 4, "A quiet start to the day, caught on the seventh attempt.", "Morning Routine Series", 1], 5: [11, 5, "Forty takes in, we finally got the color. Take 41 is the one.", "Morning Routine Series", 3], 6: [12, 4, "Take 8: same routine, better light.", "Morning Routine Series", 2], 7: [8, 5, "Slow study of the ejection, shot at the speed of anticipation."], 8: [6, 4, "A tale of cooperation, loaded one slice at a time."], 9: [5, 4, "The glow wire wakes. Nothing is said, much is toasted."], 10: [9, 4, "The bread descends. The lever clicks. A hush falls over the counter."], 11: [13, 5, "Unedited footage of a setting-6 incident. Nobody was hurt; one slice was.", "The Midnight Pop Trilogy", 3], 12: [5, 4, "Chromewell is lovingly restored. Day nine: the lever finally springs."], 13: [9, 4, "Backstage with the toasters before the morning rush."], 14: [12, 4, "A controlled experiment. One degree of browning, endless debate."], 15: [9, 5, "A toast with a smiley face. Morale: restored."], 16: [19, 4, "The cut with the smoke. Vertical, intimate, a little smoky.", "The Midnight Pop Trilogy", 2], 17: [17, 4, "Burnt toast at midnight. The smoke alarm was briefed in advance.", "The Midnight Pop Trilogy", 1], 18: [15, 4, "The loading of the bread. A quiet drama in three seconds."], 19: [18, 4, "A study of a toaster in side profile, on a wooden table."], 20: [12, 5, "Miss Ivory takes her time. So should you."] };
    var TAG = { reels: "Reels", sour: "Sourdough", vert: "Vertical", slow: "Slow Pop", close: "Close-Up", gold: "Golden Brown", docu: "Documentary", lever: "Behind the Lever", burnt: "Burnt", vint: "Vintage", rest: "Restoration", smiley: "Smiley" };
    var DHOME = [15, 12, 8, 1, 17, 19, 11, 5, 3, 20, 7, 14, 18, 16, 6], DFEED = [14, 11, 5, "g3", 17, 8, 15, 2, "g1", 9];
    var DW = 1440, DH = 900, k = 1, page = "home", id = 0, drawer = false, visibleD = false, tgt = null, ticking = false;
    var root2 = el('<div class="tp tp-desk" data-demo="desk" role="group" aria-label="The plugin, live"></div>'), s2 = el('<div class="tp-scr dk at-dhome"></div>');
    root2.appendChild(s2);
    function d(s, r) { return (r || s2).querySelector(s); }
    function da(s, r) { return [].slice.call((r || s2).querySelectorAll(s)); }
    function len0(v) { return clock(Math.floor(v.d)); }
    function height(v) { return v.tall ? "1280p" : v.res; }
    function dcard(i, eager) {
      var v = V[i];
      return '<div class="dcard" data-v="' + i + '"><div class="th wait">' + cover(i, eager) + stud(v) + '<span class="ov specs"><b>' + height(v) + "</b>" + len0(v) + '</span></div><div class="dmeta">' + face(v.who[0]) + '<div class="txt"><div class="ttl">' + v.t + "</div>" + line(v) + '</div><span class="dots" data-off>' + ic("more", 20) + '</span></div><button type="button" class="hit" tabindex="-1" data-dopen="' + i + '" aria-label="' + esc(v.t) + ", " + v.len + '"></button></div>';
    }
    function dpost(e) {
      var g = typeof e === "string" && GAL[e.slice(1)], v = g ? null : V[e], b = function (kind, name) { return mark(kind, e, "rx", name, 24); };
      return '<article class="dpost" data-' + (g ? 'g="' + g.id : 'v="' + e) + '"><header' + (g ? " data-gal" : "") + ">" + (g && !g.who.length ? "" : face(g ? g.who[0] : v.who[0])) + '<div class="txt"><div class="ttl">' + (g || v).t + "</div>" + (g ? g.who.length ? line({ names: g.who.map(function (p) { return PEOPLE[p]; }) }) : '<div class="ln"><span>' + g.sub + "</span></div>" : line(v)) + '</div><span class="dots" data-off>' + ic("more", 20) + "</span></header>" +
        (g ? '<div class="gal" data-gal style="aspect-ratio:328/' + Math.min(g.h, 300) + '">' + g.cells.map(function (c, i) {
          var z = Math.min(1, 300 / g.h), pad = (328 - 328 * z) / 2;
          return gpic(g.id, i, 'left:' + ((pad + c[0] * z) / 3.28).toFixed(3) + "%;top:" + (c[1] / g.h * 100).toFixed(3) + "%;width:" + (c[2] * z / 3.28).toFixed(3) + "%;height:" + (c[3] / g.h * 100).toFixed(3) + "%");
        }).join("") + '<span class="ov stu" data-off>Crumb &amp; Co. Pictures</span></div>'
          : '<div class="th fmedia wait" data-dfull="' + e + '" role="button" tabindex="-1" aria-label="' + esc(v.t) + ", " + v.len + '">' + cover(e) + stud(v) + '<span class="ov specs"><b>' + height(v) + "</b>" + len0(v) + '</span><div class="fplay"><button type="button" class="fmute" tabindex="-1" data-mute aria-label="Sound"><i>' + ic("volOff", 24) + "</i></button></div></div>") +
        '<div class="ffoot">' + (g ? gcount(g) : "") + b("meh", "Not for me") + (g ? "" : b("save", "Save")) + b("like", "Like") + "</div></article>";
    }
    function wc(over) {
      return '<div class="dwc" tabindex="0" role="group" aria-label="Video">' + (over ? '<div class="dtop"><button type="button" class="dibtn" data-k="close" aria-label="Close">' + ic("close", 24) + '</button><div class="fst"><b></b><span></span></div></div><div class="dsr"><button type="button" class="dibtn" data-k="up" aria-label="Previous">' + ic("up", 24) + '</button><button type="button" class="dibtn" data-k="down" aria-label="Next">' + ic("down", 24) + "</button></div>" : "") +
        '<div class="ring"><svg viewBox="0 0 40 40"><circle cx="20" cy="20" r="18.5" fill="none" stroke="#E8B56A" stroke-width="3" stroke-linecap="round" stroke-dasharray="80 200"/></svg></div><button type="button" class="ddisc" data-k="play" aria-label="Play">' + ic("play", 56) + '</button><div class="dfl"></div><div class="dpanel"><div class="dctls">' +
        (over ? "" : '<button type="button" class="dcb c" data-k="prev" aria-label="Previous">' + ic("prev", 29) + "</button>") + '<button type="button" class="dcb c p" data-k="play" aria-label="Pause">' + ic("pause", 37) + "</button>" + (over ? "" : '<button type="button" class="dcb c" data-k="next" aria-label="Next">' + ic("next", 29) + "</button>") +
        '<button type="button" class="dcb" data-mute aria-label="Sound">' + ic("volOff", 24) + '</button><button type="button" class="time" data-k="time" aria-label="Time"></button><span class="chap" data-off hidden></span><span class="sp"></span>' + (over ? "" : '<button type="button" class="auto" role="switch" aria-checked="true" data-k="auto" aria-label="Autoplay"><i><b>' + ic("play", 12) + "</b></i></button>") +
        '<span class="dcb" data-off>' + ic("gear", 24) + "</span>" + (over ? "" : '<span class="dcb" data-off>' + ic("dtheater", 24) + "</span>") + '<span class="dcb" data-off>' + ic("full", 24) + '</span></div></div><div class="dedge" tabindex="0" role="slider" aria-label="Seek" aria-valuemin="0"><i class="srail"><i class="fill"></i></i><i class="knobx"><i class="knob"></i></i></div><div class="bub" hidden></div></div>';
    }
    var VID = '<video muted playsinline preload="auto" tabindex="-1" aria-hidden="true"></video>';
    function navRow(key, name) {
      var app = NAV[key];
      return app ? '<button type="button" class="dnav" data-dto="' + key + '"><span class="o"><svg viewBox="0 0 24 24" aria-hidden="true">' + app[0] + "</svg></span>" + name + "</button>"
        : '<span class="dnav" data-off>' + (FA[key] ? '<svg viewBox="0 0 ' + FA[key][0] + " " + FA[key][1] + '" aria-hidden="true"><path d="' + FA[key][2] + '"/></svg>' : ic(key, 24)) + name + "</span>";
    }
    function rbtn(icon, attr, name) { return (attr ? '<button type="button" ' + attr + ' aria-label="' + name + '"' : "<span data-off") + ' class="dibtn' + (attr && attr.indexOf("like") > 0 ? " like" : "") + '">' + ic(icon, 24) + (attr ? "</button>" : "</span>"); }
    s2.innerHTML = '<div class="dstrip"><div><button type="button" class="dibtn" data-k="menu" aria-label="Menu">' + ic("dmenu", 24) + '</button><button type="button" class="dlogo" data-dto="home">' + logo() + 'Toasty Stash</button></div><span class="dsearch" data-off>Search</span><div><span class="dibtn" data-off>' + ic("gear", 28) + "</span></div></div>" +
      '<nav class="dside" aria-label="Plugin">' + navRow("home", "Home") + navRow("reels", "Reels") + navRow("feed", "Feed") + navRow("dsaved", "Saved") + "<hr>" + [["scenes", "Scenes"], ["images", "Images"], ["groups", "Groups"], ["markers", "Markers"], ["galleries", "Galleries"], ["performers", "Performers"], ["studios", "Studios"], ["tags", "Tags"]].map(function (r) { return navRow(r[0], r[1]); }).join("") + "<hr>" + [["stats", "Statistics"], ["settings0", "Settings"], ["tsettings", "Toasty settings"], ["help", "Help"], ["logout", "Log out"]].map(function (r) { return navRow(r[0], r[1]); }).join("") + '</nav><div class="dscrim"></div>' +
      '<section class="dpage dhome on"><div class="vs" tabindex="0" role="group" aria-label="For you"><div class="dbar"><button type="button" class="chip on" data-dtop>For you' + ic("downR", 24) + '</button><i class="cdiv"></i>' + ["Recently released scenes", "Recently added studios", "Recently released groups", "Recently added performers", "Recently released galleries"].map(function (c) { return '<span class="chip" data-off>' + c + "</span>"; }).join("") + '</div><div class="dgrid">' + DHOME.map(function (i, n) { return dcard(i, n < 9); }).join("") + "</div></div></section>" +
      '<section class="dpage dfeed"><div class="vs" tabindex="0" role="group" aria-label="Feed"><div class="dft"><div><div class="seg" role="radiogroup" aria-label="Show">' + [["all", "All"], ["v", "Scenes"], ["g", "Galleries"]].map(function (m, i) { return '<button type="button" role="radio" data-dmode="' + m[0] + '" aria-checked="' + !i + '"><i>' + m[1] + "</i></button>"; }).join("") + '</div><span class="dsort" data-off>' + ic("sort", 24) + 'For you</span><span class="sp"></span><button type="button" class="dibtn" data-dtop aria-label="Refresh" style="margin-right:-8px">' + ic("drefresh", 24) + '</button><span class="dibtn" data-off style="margin-right:-8px">' + ic("dfilterS", 24) + '</span><span class="dibtn" data-off>' + ic("tune", 24) + '</span></div></div><div class="dposts">' + DFEED.map(dpost).join("") + '</div></div><button type="button" class="totop" data-dtop aria-label="Back to top" hidden>' + ic("top", 24) + "</button></section>" +
      '<section class="dpage dwatch"><div class="vs" tabindex="0" role="group" aria-label="Watch page"><div class="dgridw"><div><div class="dstage"><img alt="">' + VID + wc(false) + '</div><div class="dinfo"></div></div><div class="dnext"><h4>Up next</h4></div></div></div></section>' +
      '<section class="dpage dreels"><div class="drp" tabindex="0" role="group" aria-label="Reels"></div><div class="dr-rail"><div style="top:0">' + rbtn("sort") + rbtn("tune") + rbtn("full") + '</div><div style="top:350px">' + rbtn("up", 'data-k="rup"', "Previous") + rbtn("down", 'data-k="rdown"', "Next") + '</div><div style="bottom:0">' + rbtn("expand") + rbtn("volOff", "data-mute", "Sound") + rbtn("save", 'data-mark-save="0" aria-pressed="false"', "Save") + rbtn("heart", 'data-mark-like="0" aria-pressed="false"', "Like") + rbtn("info") + '</div></div><div class="drfoot" tabindex="0" role="slider" aria-label="Seek" aria-valuemin="0"><span style="left:0"></span><i class="drtrack"><i class="fill"></i></i><i class="drknobx"><i></i></i><span style="right:0"></span></div></section>' +
      '<div class="dfs" hidden><div class="dstage"><img alt="">' + wc(true) + "</div></div>";
    var pages = { home: d(".dhome"), feed: d(".dfeed"), watch: d(".dwatch"), reels: d(".dreels") };
    var hv = d(".dhome .vs"), fv = d(".dfeed .vs"), wv = d(".dwatch .vs"), grid = d(".dgrid"), posts = d(".dposts"), st = d(".dwatch .dstage"), dv = d("video", st), nx = d(".dnext");
    [hv, fv, wv].forEach(function (l) {
      l.vh = 852;
      l.addEventListener("scroll", function () { warm(l); if (l === hv) seen(); if (l === fv) feedScroll(); stopPrev(); }, { passive: true });
      l.addEventListener("wheel", function (e) { if (e.deltaY && !atEnd(l, e.deltaY)) useD(); }, { passive: true });
      l.addEventListener("touchstart", useD, { passive: true });
    });
    function useD() { if (!used || quiet || inUse !== "desk") { inUse = "desk"; used = true; quiet = false; rest(); rail.use(); syncD(); sync(); if (page === "feed") feedScroll(); } }
    function list() { return page === "home" ? hv : page === "feed" ? fv : page === "watch" ? wv : null; }
    [d(".dstrip"), d(".dside")].forEach(function (n) {
      n.addEventListener("wheel", function (e) {
        var l = list();
        if (e.ctrlKey || !e.deltaY || now() - pageWheel < 250) { if (now() - pageWheel < 250) pageWheel = now(); return; }
        if (page === "reels") { rwheel(e); return; }
        if (!l || atEnd(l, e.deltaY)) return;
        e.preventDefault(); useD(); glide(l, dy(e));
      }, { passive: false });
    });

    // ---- one clip at a time
    function okD() { return visibleD && inUse !== "phone" && !document.hidden && !quiet && (used || !calm()); }
    function syncD() {
      var t = null;
      if (okD()) {
        if (full2) t = o2.paused ? null : o2.v;
        else if (G2.open) t = null;
        else if (page === "watch") t = w.paused || w.ended ? null : dv;
        else if (page === "reels") t = r.paused || r.scrub != null ? null : r.cur && r.cur.v;
        else if (page === "feed") t = f.cur && f.cur.v;
        else if (page === "home") t = prev.box ? prev.v : null;
      }
      da("video").forEach(function (v) { if (v !== t && !v.paused) v.pause(); });
      tgt = t;
      if (t && t.cid) { if (t.paused) play(t); if (!ticking) { ticking = true; requestAnimationFrame(tick2); } }
      rail.changed();
    }
    function onD() { return !quiet && inUse !== "phone" && !(full2 ? o2.paused : page === "watch" ? w.paused || w.ended : page === "reels" && r.paused); }
    function tick2() {
      if (!tgt) { ticking = false; return; }
      if (full2) sc2.paint(); else if (page === "watch") sc.paint(); else if (page === "reels") rpaint(); else if (page === "home" && prev.bar) prev.bar.style.transform = "scaleX(" + clamp(prev.v.currentTime / (prev.v.duration || 9), 0, 1) + ")";
      requestAnimationFrame(tick2);
    }

    // ---- Home: the pointer rests half a second on a picture and its clip plays over it, muted (PreviewHover.ts)
    var prev = { v: el(VID), t: 0, box: null, bar: null };
    prev.v.className = "dprev"; prev.v.loop = true;
    function startPrev(th, i) {
      stopPrev();
      prev.t = setTimeout(function () {
        prev.box = th;
        var rib = el('<i class="rib"><i></i></i>');
        th.insertBefore(prev.v, th.querySelector(".stu")); th.appendChild(rib); prev.bar = rib.firstChild; prev.rib = rib;
        src(prev.v, i); firstFrame(prev.v, function () { if (prev.box === th) prev.v.classList.add("on"); });
        syncD();
      }, 500);
    }
    function stopPrev() {
      clearTimeout(prev.t);
      if (!prev.box) return;
      prev.box = null; prev.v.classList.remove("on"); prev.v.pause(); prev.rib.remove(); prev.bar = null; prev.v.cid = 0;
      syncD();
    }
    s2.addEventListener("pointerover", function (e) {
      if (e.pointerType !== "mouse") return;
      var c = e.target.closest(".dcard"), th = c && c.querySelector(".th");
      if (th === prev.over) return;
      prev.over = th;
      if (th) { useless = 0; startPrev(th, +c.getAttribute("data-v")); } else stopPrev();
    });
    var useless = 0;
    s2.addEventListener("pointerleave", function () { prev.over = null; stopPrev(); });
    var homeSeenD = 8;
    function seen() { var c = grid.children, b = hv.scrollTop + 852 - 48; while (homeSeenD + 1 < c.length && c[homeSeenD + 1].offsetTop < b) homeSeenD++; }
    function reorderD() {
      var c = [].slice.call(grid.children), keep = c.slice(0, homeSeenD + 1), have = keep.map(function (n) { return +n.getAttribute("data-v"); });
      var ids = rank(HOME.concat(SPARE).filter(function (x) { return x !== "s" && have.indexOf(x) < 0; })).slice(0, c.length - keep.length), by = {};
      c.slice(homeSeenD + 1).forEach(function (n) { by[n.getAttribute("data-v")] = n; n.remove(); });
      ids.forEach(function (i) { grid.appendChild(by[i] || el(dcard(i))); });
      rewarm(hv); rove(hv);
      if (page === "watch") nextList(true); else w.stale = true;
    }

    // ---- the controls of a desktop stage (controlsVisibility.ts, clicks.ts): a pointer move shows them, 3 s without one or 0.5 s after
    // leaving hides them; the first click plays or pauses at once; half a second held plays at 2x
    function Stage(c, o) {
      var t = this, edge = d(".dedge", c), fill = d(".fill", edge), knob = d(".knobx", c), bub = d(".bub", c), time = d(".time", c), disc = d(".ddisc", c), pp = d(".dcb.p", c), fl = d(".dfl", c), ring = d(".ring", c), hideT = 0, remain = false, txt = "", ico = "pause", hold = 0, held = false, sc0 = null, chap = d(".chap", c);
      t.show = function (on, ms) { clearTimeout(hideT); c.classList.toggle("show", on); c.classList.toggle("idle", !on && o.playing()); if (on) { t.paint(true); hideT = setTimeout(function () { if (o.playing() && sc0 == null && !c.querySelector(":focus-visible")) t.show(false); }, ms || 3000); } };
      t.paint = function () {
        var v = o.video(); if (!v) return;
        var D0 = o.length(), at = sc0 != null ? sc0 * D0 : Math.min(v.currentTime, D0), p = clamp(at / D0, 0, 1);
        fill.style.transform = "scaleX(" + p + ")";
        if (c.classList.contains("show") || sc0 != null) { knob.style.transform = "translateX(" + p * 100 + "%)"; var s = (remain ? "-" + clock(D0 - at) : clock(at)) + " / " + clock(Math.round(D0)); if (s !== txt) { time.textContent = txt = s; var m = V[o.id()] || {}; chap.hidden = !(m.mk && at >= m.mk); if (!chap.hidden) chap.textContent = "\u00b7 " + m.mn + " \u203a"; } }
        var n = String(Math.floor(at)); if (edge.getAttribute("aria-valuenow") !== n) { edge.setAttribute("aria-valuenow", n); edge.setAttribute("aria-valuemax", String(Math.round(D0))); }
      };
      t.icon = function () { var n = o.ended() ? "replay" : o.playing() ? "pause" : "play"; disc.classList.toggle("on", n !== "pause"); disc.querySelector("path").setAttribute("d", IC[n === "pause" ? "play" : n]); if (n !== ico) { ico = n; pp.querySelector("path").setAttribute("d", IC[n]); pp.setAttribute("aria-label", n === "pause" ? "Pause" : "Play"); } };
      t.wait = function (on) { ring.classList.toggle("on", on); };
      t.reset = function () { txt = ""; if (V[o.id()]) gap(d(".srail", c), o.id()); sc0 = null; bub.hidden = true; c.classList.remove("scrub", "show"); t.icon(); };
      t.flash = function () { fl.innerHTML = ic(o.playing() ? "pause" : "play", 56); fl.getAnimations().forEach(function (a) { a.cancel(); }); fl.animate([{ opacity: 0, transform: "scale(.7)" }, { opacity: 1, transform: "none", offset: .31 }, { opacity: 1, offset: .69 }, { opacity: 0 }], calm() ? 480 : 700); };
      c.addEventListener("pointermove", function (e) { if (e.pointerType === "mouse") t.show(true); });
      c.addEventListener("pointerleave", function (e) { if (e.pointerType === "mouse" && sc0 == null) { clearTimeout(hideT); hideT = setTimeout(function () { if (o.playing()) t.show(false); }, 500); } });
      function x01(e) { var b = edge.getBoundingClientRect(); return clamp((e.clientX - b.left) / b.width, 0, 1); }
      function scrub(p) { sc0 = p; c.classList.add("scrub"); bub.hidden = false; bub.textContent = clock(p * o.length()); var W0 = edge.offsetWidth, b = bub.offsetWidth; bub.style.transform = "translateX(" + clamp(p * W0 - b / 2, 4, W0 - b - 4) + "px)"; t.paint(); }
      t.seek = function (s) { var v = o.video(), D0 = o.length(); if (s >= D0 && o.over && o.over()) return; v.currentTime = clamp(s, 0, D0 - .05); if (o.ended()) o.unend(); t.paint(); };
      var pid = null;
      edge.addEventListener("pointerdown", function (e) { if (e.button > 0) return; e.preventDefault(); pid = e.pointerId; useD(); scrub(x01(e)); });
      window.addEventListener("pointermove", function (e) { if (pid === e.pointerId) scrub(x01(e)); });
      function done(e) { if (pid == null || e && e.pointerId !== pid) return; pid = null; var p = sc0; sc0 = null; c.classList.remove("scrub"); bub.hidden = true; if (p != null) t.seek(p * o.length()); t.show(true); }
      window.addEventListener("pointerup", done); window.addEventListener("pointercancel", done); window.addEventListener("blur", function () { done(); unhold(); });
      c.addEventListener("pointerdown", function (e) { held = false; if (e.button > 0 || e.target.closest("button,[data-off],.dedge") || !o.playing()) return; hold = setTimeout(function () { held = true; o.video().playbackRate = 2; }, 500); });
      function unhold() { clearTimeout(hold); if (held && o.video()) o.video().playbackRate = 1; }
      window.addEventListener("pointerup", unhold); window.addEventListener("pointercancel", unhold);
      c.addEventListener("click", function (e) {
        var b = e.target.closest("[data-k]");
        if (b) {
          var a = b.getAttribute("data-k");
          if (a === "time") { remain = !remain; txt = ""; t.paint(); } else if (a === "auto") { w.auto = !w.auto; b.setAttribute("aria-checked", String(w.auto)); b.querySelector("path").setAttribute("d", IC[w.auto ? "play" : "pause"]); } else o[a]();
          t.show(true); return;
        }
        if (e.target.closest("button,[data-off],.dedge") || held) { held = false; return; }
        t.flash(); o.play(); t.show(true);
      });
      c.addEventListener("keydown", function (e) {
        var k0 = e.key;
        if ((k0 === " " || k0 === "Enter") && !e.target.closest("button")) { e.preventDefault(); t.flash(); o.play(); }
        else if (o.up && (k0 === "ArrowUp" || k0 === "ArrowDown")) { e.preventDefault(); (k0 === "ArrowUp" ? o.up : o.down)(); }
        else if (k0 === "ArrowLeft" || k0 === "ArrowRight") { e.preventDefault(); t.seek(o.video().currentTime + (k0 === "ArrowRight" ? 1 : -1) * (e.target === edge ? 1 : 5)); }
        else return;
        t.show(true);
      });
    }

    // ---- the watch page
    var w = { auto: true, paused: false, ended: false, order: [], hist: [], stale: true };
    var sc = new Stage(d(".dwc", st), {
      id: function () { return id; },
      video: function () { return dv; }, length: function () { return dv.duration || V[id || 5].d; }, playing: function () { return !w.paused && !w.ended; }, ended: function () { return w.ended; },
      unend: function () { w.ended = false; sc.icon(); syncD(); }, play: function () { if (w.ended) { w.ended = false; dv.currentTime = 0; w.paused = false; } else w.paused = !w.paused; sc.icon(); syncD(); },
      next: function () { if (w.order[0]) open(w.order[0], true); }, prev: function () { var h = w.hist.pop(); if (h) { load(h); } else { dv.currentTime = 0; w.ended = false; sc.icon(); syncD(); } }, over: function () { if (w.auto && w.order[0]) { open(w.order[0], true); return true; } return false; }
    });
    ["waiting", "playing", "canplay", "pause", "error"].forEach(function (n) { dv.addEventListener(n, function () { sc.wait(n === "waiting"); }); });
    dv.addEventListener("ended", function () { if (page !== "watch") return; if (w.auto && w.order[0]) { open(w.order[0], true); return; } w.ended = true; sc.icon(); sc.show(true); syncD(); });
    function load(i) {
      if (id && id !== i) played.push(id);
      id = i; w.paused = w.ended = false;
      var v = V[i], n = INFO[i];
      st.classList.remove("seen"); d("img", st).src = base + "pic/v" + i + ".webp";
      src(dv, i); try { if (dv.currentTime) dv.currentTime = 0; } catch (e) {}
      firstFrame(dv, function () { if (id === i) st.classList.add("seen"); });
      sc.reset();
      d(".dinfo").innerHTML = '<div class="dttl">' + v.t + '</div><div class="facts"><u data-off>' + v.st.replace("&", "&amp;") + "</u> \u00b7 " + [v.date, v.res, v.len].join(" \u00b7 ") + '</div><div class="drow"><div>' + v.who.map(function (p) { return '<span class="pchip" data-off>' + face(p, "") + PEOPLE[p] + "</span>"; }).join("") + '<span class="dadd" data-off>+ Add performer</span></div><div><button type="button" class="dpill like" data-mark-like="' + i + '" aria-pressed="false" aria-label="Like">' + ic("heart", 18) + 'Like</button><button type="button" class="dpill save" data-mark-save="' + i + '" aria-pressed="false" aria-label="Save">' + ic("save", 18) + '<i>Save</i></button><button type="button" class="dpill sq" data-drop aria-label="Count">' + ic("drop", 16) + "<b>" + (drops[i] || 0) + '</b></button><span class="dpill sq" data-off>' + ic("moreH", 16) + '</span><span class="dpill sq ln2" data-off>' + ic("dopen", 16) + "Open scene page</span></div></div>" +
        '<div class="dbox"><p>' + n[0] + ' plays<span class="dstars">' + [1, 2, 3, 4, 5].map(function (x) { return "<span" + (x > n[1] ? ' class="z"' : "") + ">" + ic("dstar", 20) + "</span>"; }).join("") + "</span>" + (n[3] ? "<span><u data-off>" + n[3] + "</u> \u00b7 #" + n[4] + "</span>" : "") + "</p><p>" + n[2] + "</p><p>" + v.tags.map(function (x) { return "<u data-off>" + TAG[x] + "</u>"; }).join("") + '<span class="sp"></span><span class="dadd" data-off>+ Add tag</span></p></div>';
      paintMarks(d(".dinfo"));
      syncD();
    }
    function nextList(fade) {
      var o = rank(HOME.concat(SPARE).filter(function (x) { return x !== "s" && x !== id; }), id).slice(0, 6), old = d(".dnlist:not(.old)", nx);
      w.stale = false;
      if (old && o.join() === w.order.join()) return;
      w.order = o;
      var n = el('<div class="dnlist">' + o.map(function (i, q0) { return dcard(i, q0 < 3); }).join("") + "</div>");
      nx.appendChild(n);
      if (old && fade && !calm()) { old.classList.add("old"); old.animate([{ opacity: 1 }, { opacity: 0 }], { duration: 250, fill: "forwards" }).onfinish = function () { old.remove(); }; n.animate([{ opacity: 0 }, { opacity: 1 }], 250); } else if (old) old.remove();
      rewarm(wv); rove(wv);
    }
    function open(i, inside) {
      stopPrev();
      if (page === "watch" && inside) { w.hist.push(id); load(i); nextList(true); return; }
      w.hist = []; w.from = i; wv.scrollTop = 0; load(i); nextList(false);
      var mine = s2.contains(document.activeElement);
      go("watch");
      if (mine) d(".dwc", st).focus({ preventScroll: true });
    }

    // ---- Reels: one reel per wheel notch or key, 400 ms (Pager.tsx, landing.ts)
    var r = { list: [], i: 0, cur: null, paused: false, scrub: null, lock: 0, at: 0, sum: 0, moved: false }, rp2 = d(".drp"), rs = d(".dreels"), foot = d(".drfoot"), rf = d(".fill", foot), rk = d(".drknobx"), rt = da("span", foot), rtx = "";
    REELS.forEach(function (i) {
      var v = V[i], h = 804, x = v.a * h, W0 = 1332; if (x > W0) { x = W0; h = x / v.a; }
      var n = el('<div class="drg"><div class="drf" style="left:' + (24 + (W0 - x) / 2) + "px;top:" + (16 + (804 - h) / 2) + "px;width:" + x + "px;height:" + h + 'px"><img data-src="' + base + "pic/v" + i + '.webp" alt=""><video muted loop playsinline preload="auto" tabindex="-1" aria-hidden="true"></video>' + skips() + '<div class="flash"></div><div class="drt"><b>' + v.t + "</b><span>" + [v.names[0], v.st.replace("&", "&amp;"), v.date].join(" \u00b7 ") + "</span></div></div></div>");
      rp2.appendChild(n); r.list.push({ n: n, box: n.firstChild, v: n.querySelector("video"), id: i });
    });
    function rload(i) { var x = r.list[i]; if (!x) return; var im = x.n.querySelector("img[data-src]"); if (im) { im.src = im.getAttribute("data-src"); im.removeAttribute("data-src"); } }
    function rplay(i) { var x = r.list[i]; if (!x || x.v.cid) return; src(x.v, x.id); firstFrame(x.v, function () { x.box.classList.add("seen"); }); }
    function rgo(i, first) {
      if (i < 0 || i >= r.list.length || i === r.i && !first) return false;
      r.i = i; r.paused = false; rs.classList.remove("paused");
      if (first) rp2.classList.add("now");
      r.list.forEach(function (x, j) { if (first) x.n.style.transition = "none"; x.n.classList.toggle("cur", j === i); x.n.classList.toggle("before", j < i); if (Math.abs(j - i) > 1 && x.v.cid) { drop(x.v); x.box.classList.remove("seen"); } });
      if (first) { void rp2.offsetWidth; r.list.forEach(function (x) { x.n.style.transition = ""; }); }
      [i - 1, i, i + 1].forEach(rload); rplay(i);
      clearTimeout(r.ahead); r.ahead = setTimeout(function () { if (page === "reels") rplay(r.i + 1); }, 600);
      r.cur = r.list[i]; ract();
      da("[data-mark-like],[data-mark-save]", rs).forEach(function (b) { b.setAttribute(b.hasAttribute("data-mark-like") ? "data-mark-like" : "data-mark-save", r.cur.id); }); paintMarks(rs);
      d('[data-k="rup"]').disabled = i === 0; d('[data-k="rdown"]').disabled = i === r.list.length - 1;
      foot.setAttribute("aria-valuemax", String(Math.round(V[r.cur.id].d))); gap(d(".drtrack"), r.cur.id);
      syncD(); return true;
    }
    function rwheel(e) {
      if (e.ctrlKey || !e.deltaY) return;
      var n = now(), q0 = dy(e), dir = q0 > 0 ? 1 : -1;
      if (n - pageWheel < 250) { pageWheel = n; return; }
      var gap = n - r.at;
      if (r.i + dir < 0 || r.i + dir >= r.list.length) { if (gap > 350) return; r.at = n; e.preventDefault(); return; }
      e.preventDefault(); useD();
      if (gap >= 200) { r.sum = 0; r.moved = false; }
      r.at = n; r.sum += q0;
      if (n - r.lock < 450 || r.moved && Math.abs(q0) < 90 || Math.abs(r.sum) < 10) return;
      r.lock = n; r.moved = true; rgo(r.i + dir);
    }
    [rp2, foot, d(".dr-rail")].forEach(function (n) { n.addEventListener("wheel", rwheel, { passive: false }); });
    // the column, the title and the times go 3 s after the last move or page change while a reel plays, 0.6 s after the pointer left (autoHide.ts)
    function ract(ms) {
      rs.classList.remove("idle"); clearTimeout(r.hide);
      r.hide = setTimeout(function () { if (r.paused || r.scrub != null || d(".dr-rail").matches(":hover") || rs.querySelector(":focus-visible")) ract(); else rs.classList.add("idle"); }, ms || 3000);
    }
    rs.addEventListener("pointermove", function () { ract(); });
    rs.addEventListener("pointerleave", function () { ract(600); });
    function rtoggle() {
      r.paused = !r.paused; rs.classList.toggle("paused", r.paused); ract(); rpaint(); syncD();
      var fl = r.cur.box.querySelector(".flash"); fl.innerHTML = ic(r.paused ? "play" : "pause", 31); fl.getAnimations().forEach(function (a) { a.cancel(); });
      fl.animate([{ opacity: 0, transform: "scale(.7)" }, { opacity: 1, transform: "none", offset: .31 }, { opacity: 1, offset: .69 }, { opacity: 0 }], calm() ? 480 : 700);
    }
    function rpaint() {
      if (!r.cur) return;
      var D0 = r.cur.v.duration || V[r.cur.id].d, at = r.scrub != null ? r.scrub * D0 : Math.min(r.cur.v.currentTime, D0), p = clamp(at / D0, 0, 1), s = clock(at);
      rf.style.transform = "scaleX(" + p + ")"; if (r.paused || r.scrub != null) rk.style.transform = "translateX(" + p * 100 + "%)";
      if (s + r.cur.id !== rtx) { rtx = s + r.cur.id; rt[0].textContent = s; rt[1].textContent = clock(D0); foot.setAttribute("aria-valuenow", String(Math.floor(at))); }
    }
    var rc = { t: 0, x: 0, one: 0 };
    rp2.addEventListener("click", function (e) {
      if (!e.target.closest(".drf") || !r.cur) return;
      useD();
      var b = r.cur.box.getBoundingClientRect(), x = (e.clientX - b.left) / b.width, n = now();
      if (n - rc.t < 300) { clearTimeout(rc.one); rc.t = 0; if (x < 1 / 3 || x > 2 / 3) rseek(x < .5 ? -10 : 10); else { heart(r.cur.box, (e.clientX - b.left) / k, (e.clientY - b.top) / k); setMark("like", r.cur.id, true); } return; }
      rc.t = n; clearTimeout(rc.one); rc.one = setTimeout(function () { if (page === "reels") rtoggle(); }, 300);
    });
    function rseek(n) { var s = d(n > 0 ? ".skp.f" : ".skp.b", r.cur.box), v = r.cur.v; s.classList.remove("on"); void s.offsetWidth; s.classList.add("on"); setTimeout(function () { s.classList.remove("on"); }, 800); v.currentTime = clamp(v.currentTime + n, 0, (v.duration || 10) - .1); rpaint(); }
    rp2.addEventListener("keydown", function (e) {
      var x = e.key, q0 = x === "ArrowDown" || x === "PageDown" ? 1 : x === "ArrowUp" || x === "PageUp" ? -1 : 0;
      if (q0) { if (rgo(r.i + q0)) e.preventDefault(); } else if (x === " " || x === "Enter") { e.preventDefault(); rtoggle(); } else if (x === "ArrowLeft" || x === "ArrowRight") { e.preventDefault(); rseek(x === "ArrowRight" ? 10 : -10); } else return;
      useD();
    });
    var fid = null;
    function fx(e) { var b = d(".drtrack").getBoundingClientRect(); r.scrub = clamp((e.clientX - b.left) / b.width, 0, 1); rs.classList.add("scrub"); rpaint(); }
    foot.addEventListener("pointerdown", function (e) { if (e.button > 0 || !r.cur) return; fid = e.pointerId; useD(); fx(e); syncD(); });
    window.addEventListener("pointermove", function (e) { if (fid === e.pointerId) fx(e); });
    function fdone(e) { if (fid == null || e && e.pointerId !== fid) return; fid = null; var p = r.scrub; r.scrub = null; rs.classList.remove("scrub"); r.cur.v.currentTime = p * Math.max(0, (r.cur.v.duration || 10) - .05); rpaint(); syncD(); }
    window.addEventListener("pointerup", fdone); window.addEventListener("pointercancel", fdone); window.addEventListener("blur", function () { fdone(); });
    foot.addEventListener("keydown", function (e) { var q0 = e.key === "ArrowRight" ? 1 : e.key === "ArrowLeft" ? -1 : 0; if (q0 && r.cur) { e.preventDefault(); r.cur.v.currentTime = clamp(r.cur.v.currentTime + q0, 0, (r.cur.v.duration || 10) - .1); rpaint(); } });

    // ---- Feed: the post most in view plays
    var f = { cur: null, m: 0, t: 0, mode: "all" }, up = d(".dfeed .totop");
    function feedScroll() { if (f.next) soon(f, fstart); if (!f.m) f.m = requestAnimationFrame(fmeasure); }
    function fmeasure() {
      f.m = 0; if (page !== "feed") return;
      var y = fv.scrollTop + 49, y2 = fv.scrollTop + 852, best = null, br = 0;
      up.hidden = fv.scrollTop < 600;
      da("[data-v]", posts).forEach(function (c) { if (c.hidden) return; var t = topIn(c, fv), h = c.offsetHeight, q0 = (Math.min(t + h, y2) - Math.max(t, y)) / h; if (q0 >= .5 && q0 > br + .001) { br = q0; best = c; } });
      fset(best);
    }
    function fset(c) {
      if (f.cur ? f.cur.c === c : f.next && f.next === c) return;
      if (f.cur) f.cur.box.classList.remove("inl");
      f.cur = null; f.next = c; f.since = now(); syncD();
      soon(f, fstart);
    }
    function fstart(c) {
      if (page !== "feed" || !okD()) return;
      var b = c.querySelector(".fmedia"), v = b.querySelector("video");
      if (!v) { v = el(VID); v.loop = true; b.insertBefore(v, b.querySelector("img").nextSibling); }
      f.cur = { c: c, box: b, v: v };
      src(v, +c.getAttribute("data-v")); firstFrame(v, function () { if (f.cur && f.cur.v === v) b.classList.add("inl"); });
      da(".fmedia > video", posts).filter(function (x) { return x !== v && Math.abs(topIn(x.closest(".dpost"), fv) - topIn(c, fv)) > 1300; }).forEach(function (x) { drop(x); x.remove(); });
      syncD();
    }

    // ---- the Feed's full view (feedplay.css): over everything, 100 ms from .96
    var fs2 = d(".dfs"), full2 = false, o2 = { v: null, id: 14, paused: false, c: null }, st2 = d(".dstage", fs2), wc2 = d(".dwc", fs2);
    var sc2 = new Stage(wc2, { id: function () { return o2.id; }, video: function () { return o2.v; }, length: function () { return o2.v && o2.v.duration || V[o2.id].d; }, playing: function () { return !o2.paused; }, ended: function () { return false; }, unend: function () {}, play: function () { o2.paused = !o2.paused; sc2.icon(); syncD(); }, close: function () { close2(); }, up: function () { step2(-1); }, down: function () { step2(1); } });
    // one video per wheel gesture, arrow or button: the old page slides out, the new one in, 400 ms (feedplay/index.tsx, Slide.tsx)
    function near2(n) { var c = da(".dpost[data-v]").filter(function (x) { return !x.hidden; }); return c[c.indexOf(o2.c) + n]; }
    function step2(n) {
      var c = near2(n); if (!c || !full2) return;
      var g = document.createElement("canvas"), v = o2.v, a = V[o2.id].a; g.width = 960; g.height = 600; g.className = "dghost";
      try { var gw = Math.min(960, 600 * a), gh = gw / a, cx = g.getContext("2d"); cx.fillRect(0, 0, 960, 600); cx.drawImage(v, (960 - gw) / 2, (600 - gh) / 2, gw, gh); } catch (e) {}
      close2(true); fv.scrollTop = topIn(c, fv) - 49; warm(fv); fstart(c); open2(+c.getAttribute("data-v"), false, true);
      if (calm() || !full2) return;
      fs2.appendChild(g);
      g.animate([{ transform: "none" }, { transform: "translateY(" + -n * 100 + "%)" }], { duration: 400, easing: SHEET, fill: "forwards" }).onfinish = function () { g.remove(); };
      st2.animate([{ transform: "translateY(" + n * 100 + "%)" }, { transform: "none" }], { duration: 400, easing: SHEET });
    }
    var fw = { at: 0, sum: 0, lock: 0, moved: false };
    fs2.addEventListener("wheel", function (e) {
      if (e.ctrlKey || !e.deltaY || !full2) return;
      var n = now(); e.preventDefault(); useD();
      if (n - fw.at >= 200) { fw.sum = 0; fw.moved = false; }
      fw.at = n; fw.sum += dy(e);
      if (n - fw.lock < 450 || fw.moved || Math.abs(fw.sum) < 10) return;
      fw.lock = n; fw.moved = true; step2(fw.sum > 0 ? 1 : -1);
    }, { passive: false });
    function open2(i, key, still) {
      if (full2) return;
      var c = d('.dpost[data-v="' + i + '"]');
      if (!f.cur || f.cur.c !== c) { if (f.cur) f.cur.box.classList.remove("inl"); clearTimeout(f.wait); f.next = null; f.cur = null; fstart(c); }
      if (!f.cur) return;
      full2 = true; o2.v = f.cur.v; o2.id = i; o2.c = c; o2.paused = false; o2.key = key;
      d("img", st2).src = base + "pic/v" + i + ".webp"; st2.insertBefore(o2.v, wc2); st2.classList.add("seen");
      d(".fst b", fs2).textContent = V[i].t; d(".fst span", fs2).textContent = [V[i].st].concat(V[i].names).join(" \u00b7 ");
      sc2.reset(); fs2.hidden = false; sc2.show(true);
      d('[data-k="up"]', fs2).style.visibility = near2(-1) ? "" : "hidden"; d('[data-k="down"]', fs2).disabled = !near2(1);
      if (!calm() && !still) fs2.animate([{ opacity: 0, transform: "scale(.96)" }, { opacity: 1, transform: "none" }], { duration: 100, easing: OPEN });
      syncD(); wc2.focus({ preventScroll: true });
    }
    function close2(fast) {
      if (!full2) return;
      full2 = false; var b = o2.c.querySelector(".fmedia"); o2.v.playbackRate = 1; b.insertBefore(o2.v, b.querySelector("img").nextSibling); o2.v = null;
      if (fast || calm()) fs2.hidden = true; else fs2.animate([{ opacity: 1, transform: "none" }, { opacity: 0, transform: "scale(.96)" }], { duration: 100, easing: OPEN }).onfinish = function () { if (!full2) fs2.hidden = true; };
      if (o2.key) b.focus({ preventScroll: true });
      syncD();
    }

    var G2 = new Viewer({ box: s2, desk: true, inset: function () { return [0, 0]; }, cut: function () { return Math.max(0, dhost.getBoundingClientRect().right - phone.getBoundingClientRect().left) / k; }, use: useD, sync: function () { syncD(); }, toast: function (x) { toast(x, s2); }, under: function () { return [d(".dstrip"), d(".dside")].concat(da(".dpage")); } });

    // ---- pages
    function setDrawer(on) { drawer = on; s2.classList.toggle("drawer", on); }
    function go(name, quietly) {
      setDrawer(false);
      if (full2) close2(true);
      G2.hide(true);
      if (name === page) return;
      stopPrev(); if (page === "feed") fset(null); if (page === "reels") { clearTimeout(rc.one); clearTimeout(r.hide); }
      if (page === "watch" && id) { played.push(id); id = 0; }
      page = name;
      Object.keys(pages).forEach(function (n) { pages[n].classList.toggle("on", n === name); s2.classList.toggle(n === "reels" ? "at-dreels" : n === "watch" ? "at-watch" : "at-d" + n, n === name); });
      da(".dnav[data-dto]").forEach(function (b) { var t = b.getAttribute("data-dto"), on = t === name; b.classList.toggle("on", on); if (on) b.setAttribute("aria-current", "page"); else b.removeAttribute("aria-current"); b.querySelector("svg").innerHTML = NAV[t][on ? 1 : 0]; });
      if (name === "reels") rgo(r.i, true); else if (name === "feed") { rewarm(fv); fmeasure(); } else if (name === "home") rewarm(hv);
      syncD();
      if (!quietly) report2();
    }
    var fromR = false, lastR = 0;
    function report2() { var i = page === "home" ? 0 : page === "watch" ? 1 : page === "reels" ? 2 : 3; if (i !== lastR) { lastR = i; if (!fromR) rail.go(i, api2, id); } }
    var api2 = {
      show: function (i, vid) {
        fromR = true;
        if (!rail.from) inUse = null;
        if (i === 1) { var c = vid || (page === "watch" && id) || +d("[data-v]", grid).getAttribute("data-v"); if (page !== "watch" || c !== id) open(c, false); } else go(i === 0 ? "home" : i === 2 ? "reels" : "feed");
        lastR = i; fromR = false; syncD();
        return i === 1 ? id : 0;
      },
      on: onD,
      // off: everything plays again, also what the visitor had paused
      quiet: function (off) {
        quiet = off;
        if (!off) { inUse = null; used = false; o2.paused = false; if (w.ended) dv.currentTime = 0; w.paused = w.ended = false; r.paused = false; rs.classList.remove("paused"); sc.icon(); sc2.icon(); if (page === "reels") ract(); }
        syncD();
        if (!off && page === "feed") feedScroll();
      }
    };
    s2.addEventListener("pointerdown", function () { var l = list(); if (l && l.fl) { l.fl.stop(); l.fl = null; } }, true);
    s2.addEventListener("click", useD, true);
    s2.addEventListener("click", function (e) {
      var t = e.target, b, key = !e.detail;
      if (t.closest("[data-off]")) { toast("Not in this demo", s2); return; }
      if (openGallery(G2, e)) return;
      if (t.closest(".dscrim")) { setDrawer(false); return; }
      if ((b = t.closest("[data-dto]"))) { var to = b.getAttribute("data-dto"); if (to === page && list()) toTop2(list()); else go(to); return; }
      if (t.closest("[data-dtop]")) { toTop2(list()); return; }
      if ((b = t.closest("[data-k]"))) { var a = b.getAttribute("data-k"); if (a === "menu") { if (page === "watch" || page === "reels") setDrawer(!drawer); else toast("Not in this demo", s2); } else if (a === "rup") rgo(r.i - 1); else if (a === "rdown") rgo(r.i + 1); return; }
      if (t.closest("[data-mute]")) { soundIcon(); return; }
      var hit = 0;
      ["like", "save", "meh"].forEach(function (n) { var m = t.closest("[data-mark-" + n + "]"); if (m) { hit = 1; setMark(n, m.getAttribute("data-mark-" + n), m.getAttribute("aria-pressed") !== "true", s2); } });
      if (hit) return;
      if ((b = t.closest("[data-drop]"))) { drops[id] = (drops[id] || 0) + 1; b.querySelector("b").textContent = drops[id]; return; }
      if ((b = t.closest("[data-dopen]"))) { var i = +b.getAttribute("data-dopen"); if (page === "watch") open(i, true); else open(i); return; }
      if ((b = t.closest("[data-dmode]"))) {
        f.mode = b.getAttribute("data-dmode"); da("[data-dmode]").forEach(function (x) { x.setAttribute("aria-checked", String(x === b)); });
        fset(null); da(".dpost").forEach(function (c) { c.hidden = f.mode === "v" && !c.hasAttribute("data-v") || f.mode === "g" && !c.hasAttribute("data-g"); }); fv.scrollTop = 0; rewarm(fv); feedScroll(); return;
      }
      if ((b = t.closest("[data-dfull]"))) open2(+b.getAttribute("data-dfull"), key);
    });
    function toTop2(l) { if (!l) return; var from = l.scrollTop; run(420, function (u) { l.scrollTop = from * (1 - sheet(u)); }); }
    s2.addEventListener("keydown", function (e) {
      if (e.key === "Escape") { if (G2.open) G2.back(); else if (drawer) setDrawer(false); else if (full2) close2(); else if (page === "watch") { go("home"); (d('.hit[data-dopen="' + w.from + '"]', grid) || d('.hit[tabindex="0"]', grid) || hv).focus({ preventScroll: true }); } else return; e.preventDefault(); e.stopPropagation(); return; }
      var t = e.target;
      if (t.matches(".fmedia") && (e.key === "Enter" || e.key === " ")) { e.preventDefault(); t.click(); return; }
      if (t.matches(".hit,.fmedia,.gpic") && /^Arrow/.test(e.key)) {
        var l = t.closest(".vs"), a = da(".hit,.fmedia,.gpic", l).filter(function (h) { return h.offsetParent && !h.closest(".old"); }), step = l === hv ? 3 : 1, n = a[a.indexOf(t) + ({ ArrowRight: 1, ArrowLeft: -1, ArrowDown: step, ArrowUp: -step }[e.key])];
        if (!n) return;
        e.preventDefault(); useD(); rove(l, n); n.focus({ preventScroll: true });
        var c = n.closest("[data-v],[data-g]"), y = topIn(c, l) - 56, y2 = topIn(c, l) + c.offsetHeight - 844;
        if (l.scrollTop > y) glide(l, y - l.scrollTop); else if (l.scrollTop < y2) glide(l, y2 - l.scrollTop);
      }
    });
    [hv, fv, wv].forEach(function (l) { l.addEventListener("focusin", function (e) { if (e.target.matches(".hit,.fmedia,.gpic")) rove(l, e.target); }); });
    s2.addEventListener("load", function (e) { var th = e.target.tagName === "IMG" && e.target.closest(".th"); if (th) th.classList.remove("wait"); }, true);
    s2.addEventListener("dragstart", function (e) { e.preventDefault(); });
    root2.addEventListener("pointerenter", function (e) { if (e.pointerType !== "touch") { showOff(-1); rail.hold(true); } });
    root2.addEventListener("pointerleave", function () { rail.hold(false); });
    function layout2() { var w0 = dhost.clientWidth; if (!w0) return; k = w0 / DW; s2.style.width = DW + "px"; s2.style.height = dhost.clientHeight / k + 1 + "px"; s2.style.transform = "scale(" + k + ")"; G2.layout(); }
    function drawn() { return da(".th > img[src]", grid).slice(0, 9).map(function (i) { return i.decode ? i.decode().catch(function () {}) : 0; }); }
    rove(hv); rove(fv); d('.dnav[data-dto="home"]').classList.add("on"); d('.dnav[data-dto="home"] svg').innerHTML = NAV.home[1];
    var on2 = false;
    if ("IntersectionObserver" in window) new IntersectionObserver(function (en) { var v = en[en.length - 1].intersectionRatio >= .3; if (v !== visibleD) { visibleD = v; syncD(); if (v && page === "feed") feedScroll(); } }, { threshold: [0, .3, .6] }).observe(deskBox); else visibleD = true;
    document.addEventListener("visibilitychange", function () { syncD(); if (!document.hidden && page === "feed") feedScroll(); });
    window.addEventListener("resize", function () { if (on2) layout2(); });
    if ("ResizeObserver" in window) new ResizeObserver(function () { if (on2) layout2(); }).observe(dhost);
    return {
      peek: function (at, move) {
        var th = grid.children[1] && grid.children[1].querySelector(".th");
        at(500, function () { if (page === "home" && !prev.over) startPrev(th, +grid.children[1].getAttribute("data-v")); });
        at(4000, function () { if (page === "home" && !prev.over) { stopPrev(); move(hv, 282); } });
        at(6200, function () { if (page === "home") move(hv, 0); });
      },
      step: function () { if (page === "reels" && r.i < r.list.length - 1) rgo(r.i + 1); },
      feed: function (at, move) { fv.scrollTop = 0; at(3000, function () { if (page === "feed") move(fv, 567); }); },
      busy: function () { return G2.open; },
      lists: [hv, fv], api: api2, root: s2, sync: syncD, reorder: reorderD, drawn: drawn,
      mount: function () { if (!on2) { on2 = true; dhost.appendChild(root2); layout2(); } },
      live: function () { dhost.classList.add("live"); rail.demos.unshift(api2); api2.show(rail.at()); },
      off: function () { if (!on2) return; on2 = false; if (full2) close2(true); G2.hide(true); stopPrev(); root2.remove(); dhost.classList.remove("live"); syncD(); }
    };
  })();

  // ---------------------------------------------------------------- tabs, clicks, keys
  function setTab(name) {
    if (X.open) X.hide(true);
    G.hide(true);
    if (name === tab) return;
    if (tab === "feed") { F.leave(); clearTimeout(F.wait); }
    if (tab === "reels") { clearTimeout(rtap.one); skipOff(); R.stop(); R.move(R.page); }
    if (name !== "home" && P.mode === "mini") P.close(false);      // Reels and Feed play their own videos: the mini player leaves
    tab = name;
    Object.keys(panes).forEach(function (k) { panes[k].classList.toggle("on", k === name); });
    scr.classList.toggle("at-reels", name === "reels");
    qa("[data-tabto]").forEach(tabLook);
    bars.on = false; if (bars.anim) { bars.anim.stop(); bars.anim = null; } bars.set(0);
    if (name === "reels") R.show(); else if (name === "feed") F.show(); else warm(hlist);
    if (name === "home") HP.soon(); else HP.stop();
    sync();
  }
  function tabLook(b) {
    var t = b.getAttribute("data-tabto"), on = t === tab;
    b.classList.toggle("on", on);
    if (on) b.setAttribute("aria-current", "page"); else b.removeAttribute("aria-current");
    b.querySelector("svg").innerHTML = NAV[t][on ? 1 : 0];
  }
  scr.addEventListener("click", function (e) {
    if (e.detail && noClick) { noClick = 0; e.stopPropagation(); e.preventDefault(); return; }
    noClick = 0;
    use();
  }, true);
  scr.addEventListener("click", function (e) {
    var t = e.target, k = !e.detail, b;
    if (t.closest("[data-off]")) { toast("Not in this demo"); return; }
    if (openGallery(G, e)) return;
    if ((b = t.closest("[data-tabto]"))) {
      var name = b.getAttribute("data-tabto");
      if (name !== tab) { setTab(name); report(); }
      else if (name === "feed") toTop(flist);
      else if (name === "home") homeTop();
      return;
    }
    if (t.closest("[data-top]")) { if (tab === "feed") toTop(flist); else homeTop(); return; }
    if ((b = t.closest("[data-mute]"))) { soundIcon(); return; }
    var hit = 0;
    ["like", "save", "meh"].forEach(function (n) { var m = t.closest("[data-mark-" + n + "]"); if (m) { hit = 1; setMark(n, m.getAttribute("data-mark-" + n), m.getAttribute("aria-pressed") !== "true"); } });
    if (hit) return;
    if ((b = t.closest("[data-drop]"))) { var di = X.open ? X.id : P.id; drops[di] = (drops[di] || 0) + 1; b.querySelector("b").textContent = drops[di]; return; }
    if ((b = t.closest("[data-open]"))) {
      var id = +b.getAttribute("data-open");
      if (b.closest(".next")) P.switchTo(id); else P.open(id);
      return;
    }
    if ((b = t.closest("[data-full]"))) { X.key = k; X.show(+b.getAttribute("data-full")); if (k) fsc.focus({ preventScroll: true }); }
  });
  var muted = true;
  function homeTop() { if (hlist.scrollTop > 1) toTop(hlist); else refreshHome(); }
  function soundIcon() { muted = !muted; both("[data-mute] svg path").forEach(function (p) { p.setAttribute("d", IC[muted ? "volOff" : "volUp"]); }); }      // the clips carry no sound
  scr.addEventListener("keydown", function (e) {
    if (e.key === "Tab") return;
    var f = e.target, k = e.key;
    if (k === "Escape") {
      if (G.open) { G.back(); e.stopPropagation(); e.preventDefault(); }
      else if (X.open) { X.hide(); e.stopPropagation(); e.preventDefault(); }
      else if (P.mode === "full") { e.stopPropagation(); e.preventDefault(); P.dock(); }
      return;
    }
    if (f.matches(".fmedia") && (k === "Enter" || k === " ")) { e.preventDefault(); f.click(); return; }
    if (f.matches(".hit,.fmedia,.gpic") && (k === "ArrowDown" || k === "ArrowUp" || k === "Home" || k === "End")) {
      var l = f.closest(".vs"), a = qa(".hit,.fmedia,.gpic", l).filter(function (h) { return h.offsetParent; }), i = a.indexOf(f), n = k === "Home" ? a[0] : k === "End" ? a[a.length - 1] : a[i + (k === "ArrowDown" ? 1 : -1)];
      if (!n) return;
      e.preventDefault(); use();
      rove(l, n); n.focus({ preventScroll: true });
      var c = n.closest("[data-v],[data-g]"), pad = l === wlist ? P.low() : ST + (l === flist ? 49 : 104), y = topIn(c, l) - pad, y2 = topIn(c, l) + c.offsetHeight - H + BAR() + 8;
      if (l.scrollTop > y) glide(l, y - l.scrollTop); else if (l.scrollTop < y2) glide(l, Math.min(y2, y) - l.scrollTop);
      bars.settle(0);
    }
  });
  [hlist, flist].forEach(function (l) { l.addEventListener("focusin", function (e) { if (e.target.matches(".hit,.fmedia,.gpic")) rove(l, e.target); }); });

  // ---------------------------------------------------------------- in step with the rail
  var fromRail = false;
  function report() {
    var i = tab === "feed" ? 3 : tab === "reels" ? 2 : P.mode === "full" ? 1 : 0;
    if (i === lastIdx) return;
    lastIdx = i;
    if (!fromRail) rail.go(i, api, P.id);
  }
  function show(i, vid) {
    fromRail = true;
    if (!rail.from) inUse = null;
    P.flush();
    if (X.open && i !== 3) X.hide(true);
    if (i !== (tab === "feed" ? 3 : 0)) G.hide(true);
    if (i === 0) { if (P.mode === "full") P.dock(); else setTab("home"); }
    else if (i === 1) {
      if (tab !== "home") setTab("home");
      if (P.mode === "mini" && (!vid || vid === P.id)) P.expand();
      else if (vid) P.open(vid);
      else if (P.mode === "off") {
        var top = hlist.scrollTop + ST + 96, c = qa("[data-v]", hlist).filter(function (x) { return x.offsetTop + 60 > top; })[0] || q("[data-v]", hlist);
        P.open(+c.getAttribute("data-v"));
      }
    } else { var full0 = P.mode === "full"; setTab(i === 2 ? "reels" : "feed"); if (P.mode !== "off") P.close(full0); }
    lastIdx = i;
    fromRail = false;
    showOff(i);
    if (tab === "home") HP.soon();
    sync();
    return i === 1 ? P.id : 0;
  }

  // ---------------------------------------------------------------- the frame, and the whole window on a phone
  function layout() {
    if (!host) return;
    if (full) { var sb = sheetEl.querySelector(".tp-probe").offsetHeight; if (sb !== SB) insets(0, sb); }
    var w = host.getBoundingClientRect().width, h = host.clientHeight;
    if (!w || !h) return;
    var side = full && w > h;
    var z = full ? clamp(parseFloat(getComputedStyle(document.documentElement).fontSize) / 16, 1, Math.max(1, Math.min(w, h) / 300)) : 1;      // larger text asked for: a larger app
    var nw = full ? Math.min(side ? 960 : 480, w / z) : 360, nk = w / nw, nh = h / nk;
    if (Math.abs(nw - W) < .01 && Math.abs(nh - H) < .01 && Math.abs(nk - K) < .0001) return;
    P.flush();
    var turned = side !== land, stay = full ? [hlist, flist].map(place) : [];
    W = nw; K = nk; H = nh; land = side;
    // sideways (media_grid.dart, feed_root_screen.dart): as many cards of 380 or more in a row as fit, two at most; the Feed keeps one column
    scr.classList.toggle("two", land && W - 32 + 12 >= 2 * 392);
    flist.style.setProperty("--fw", land ? Math.max(Math.min(320, W - 32), Math.min(W - 32, 760, H * .75 * 16 / 9)) + "px" : "auto");
    scr.classList.toggle("land", land);
    scr.style.width = W + "px"; scr.style.height = H + "px"; scr.style.transform = K === 1 ? "" : "scale(" + K + ")";
    stay.forEach(function (put) { if (put) put(); });
    R.stop(); R.move(R.page);
    if (turned) { P.turn(); if (land) HP.stop(); else HP.soon(); }
    if (P.mode !== "off") { P.setFit(P.want(P.id)); if (turned && !land && P.at) wlist.scrollTop = P.at; P.place(); if (P.mode === "mini") { mini.stop(); mini.rest(); mini.enter(); inset(); } }
    bars.set(bars.p); G.layout();
    rewarm(hlist); if (tab === "feed") F.show(); if (P.mode === "full") rewarm(wlist);
  }
  // The card at the top of a list is there again after a turn
  function place(l) {
    var y = l.scrollTop, c = y > 1 && [].filter.call(l.children, function (n) { return !n.hidden && n.offsetTop + n.offsetHeight > y + ST + 48; })[0], d = c && Math.max(c.offsetTop - y, -c.offsetHeight / 2);
    return c && function () { l.scrollTop = c.offsetTop - d; l.last = l.scrollTop; };
  }
  function insets(st, sb) { ST = st; SB = sb; root.style.setProperty("--st", st + "px"); root.style.setProperty("--sb", sb + "px"); q(".handle").hidden = !sb; W = 0; }
  function mount(to) {
    host = to; to.appendChild(root); layout(); setTimeout(sync, 0);
  }
  var opener = el('<button type="button" class="tp-open" aria-label="Try the app"><span class="btn">' + ic("play", 24) + "Try it</span></button>"), sheetEl = null, pushed = false, closing = false;
  // The browser's Back goes one level, as in the app (back_ladder.dart): what is open closes, hidden bars and the list's start come
  // back, then Home; with nothing left it closes the demo. The demo has one step of its own in the history: when Back took it for a
  // level inside, the page goes forward to it again.
  function back() {
    if (P.moving || dock.live) P.flush();
    if (G.open) G.back();
    else if (X.open) X.hide();
    else if (P.mode === "full") P.dock();
    else if (bars.p > .5) { bars.settle(0); if (tab === "home") toTop(hlist); }
    else if (tab !== "home") { setTab("home"); report(); }
    else if (hlist.scrollTop > 1) toTop(hlist);
    else return false;
    return true;
  }
  function openFull(again) {
    if (full) return;
    full = true; visible = true; use();
    sheetEl = el('<div class="tp-full" role="dialog" aria-modal="true" aria-label="The app"><div class="tp-full-bar"><span class="logo"><img src="img/mark.png" width="192" height="148" alt="">Toasty Stash</span><button type="button" data-demo-close>Close' + ic("close", 24) + '</button></div><div class="tp-full-in"></div><i class="tp-probe"></i></div>');
    [].forEach.call(document.body.children, function (n) { if (n.tagName !== "SCRIPT") { n.inert = true; } });
    document.body.appendChild(sheetEl);
    document.documentElement.classList.add("tp-lock");
    insets(0, 0);
    root.style.visibility = "";
    mount(sheetEl.querySelector(".tp-full-in"));
    var b = sheetEl.querySelector("[data-demo-close]");
    b.addEventListener("click", function () { if (pushed) { closing = true; history.back(); } else closeFull(); });
    sheetEl.addEventListener("keydown", function (e) { if (e.key === "Escape") b.click(); });
    b.focus({ preventScroll: true });
    if (!calm()) sheetEl.animate([{ opacity: 0, transform: "translateY(24px)" }, { opacity: 1, transform: "none" }], { duration: 240, easing: SHEET });
    if (again === true) pushed = true; else try { history.pushState({ demo: 1 }, ""); pushed = true; } catch (e) { pushed = false; }
    rail.demos = [api]; show(rail.at());
  }
  function closeFull() {
    if (!full) return;
    full = pushed = closing = false; rail.demos = []; visible = false;
    P.flush(); sync();
    [].forEach.call(document.body.children, function (n) { n.inert = false; });
    document.documentElement.classList.remove("tp-lock");
    root.remove(); host = null;
    var s = sheetEl; sheetEl = null;
    if (calm()) s.remove(); else s.animate([{ opacity: 1 }, { opacity: 0 }], { duration: 160, fill: "forwards" }).onfinish = function () { s.remove(); };
    settle();
    if (opener.isConnected) opener.focus({ preventScroll: true });
  }
  window.addEventListener("popstate", function (e) {
    var ours = !!(e.state && e.state.demo);
    if (full) { if (ours) return; if (!closing && back()) history.forward(); else closeFull(); }
    else if (ours) { if (mqSmall.matches) openFull(true); else history.back(); }
  });
  function settle() {          // phones: the picture and its button; wider: the app in the frame
    if (full) { layout(); return; }          // also when a turned phone counts as wide
    if (mqSmall.matches) {
      if (host) { rail.demos = []; visible = false; sync(); root.remove(); host = null; inline.classList.remove("live"); if (D) D.off(); }
      if (!opener.isConnected) inline.appendChild(opener);
      return;
    }
    opener.remove();
    if (!loaded) return;
    if (host !== inline) { insets(68, 24); mount(inline); if (seen) { seen.unobserve(phone); seen.observe(phone); } if (D) D.mount(); ready(); } else layout();
  }
  var isReady = false;
  function ready() {
    if (isReady) { go(); return; }
    root.style.visibility = "hidden";
    if (D) D.root.style.visibility = "hidden";
    var imgs = qa(".th > img[src]", hlist).slice(0, 3).map(function (i) { return i.decode ? i.decode().catch(function () {}) : 0; });
    var fonts = document.fonts && document.fonts.load ? [400, 500, 700, 900].map(function (w) { return document.fonts.load(w + ' 14px "App Roboto"').catch(function () {}); }) : [];
    var t = new Promise(function (r) { setTimeout(r, 2500); });
    Promise.race([Promise.all(imgs.concat(fonts, D ? D.drawn() : [])), t]).then(function () { isReady = true; if (host === inline) go(); });
    function go() { quiet = rail.still(); root.style.visibility = ""; inline.classList.add("live"); rail.demos = [api]; layout(); show(rail.at()); if (D) { D.root.style.visibility = ""; D.live(); } }
  }
  var api = { show: show, on: on, quiet: function (off) {          // the page's Pause (off) and Resume: everything stops, everything plays again
    quiet = off;
    rest();
    if (!off) {
      used = false; inUse = null;
      if (P.ended) pv.currentTime = 0;
      X.paused = P.paused = P.ended = false; ctl.icon(); mini.icon(); xctl.icon(); R.setPaused(false);
      if (tab === "feed") F.scrolled(); else if (tab === "home") HP.soon();
      showOff(rail.at());
    }
    sync();
  } };

  root.addEventListener("pointerenter", function (e) { if (e.pointerType !== "touch") { showOff(-1); rail.hold(true); } });
  root.addEventListener("pointerleave", function () { rail.hold(false); });
  var seen = null;
  if ("IntersectionObserver" in window) { seen = new IntersectionObserver(function (en) { if (full) return; var on = en[en.length - 1].intersectionRatio >= .3; if (on !== visible) { visible = on; sync(); if (on && tab === "feed") F.scrolled(); if (on && tab === "home") HP.soon(); } }, { threshold: [0, .3, .6] }); seen.observe(phone); } else visible = true;
  document.addEventListener("visibilitychange", function () { if (document.hidden) { endDrag(); reelUp(); miniUp(); } sync(); if (!document.hidden) { if (tab === "feed") F.scrolled(); else if (tab === "home") HP.soon(); } });
  if (mqCalm.addEventListener) { mqCalm.addEventListener("change", sync); mqSmall.addEventListener("change", settle); }
  if ("ResizeObserver" in window) { var ro = new ResizeObserver(function () { layout(); }); ro.observe(inline); }
  window.addEventListener("resize", function () { layout(); });
  opener.addEventListener("click", openFull);

  qa("[data-tabto]").forEach(tabLook);
  rove(hlist); rove(flist);
  warm(hlist);
  // The frames come up after the page's own load: no picture, font or clip of the demo can hold it back
  var loaded = document.readyState === "complete";
  if (!loaded) window.addEventListener("load", function () { loaded = true; settle(); });
  // A page loaded again on the demo's own step shows the site: the step goes away
  function dropStep() { if (!full && history.state && history.state.demo) history.back(); }
  if (loaded) dropStep(); else window.addEventListener("load", function () { setTimeout(dropStep, 0); });
  settle();
})();
