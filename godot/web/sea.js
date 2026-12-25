// SEA: สะพานระหว่างเกม Godot กับเบราว์เซอร์
// เสียงพูด (Text-to-Speech), ฟังเสียง (Speech Recognition, en-US), ตรวจคำตอบ และเล่นคลิปวิดีโอ clips/<nodeId>.mp4
(function () {
  "use strict";
  var SR = window.SpeechRecognition || window.webkitSpeechRecognition;
  var CLIP_BASE = "clips/";

  // ======================= ตรวจคำพูด =======================
  var NUM = { 0: "zero", 1: "one", 2: "two", 3: "three", 4: "four", 5: "five", 6: "six", 7: "seven", 8: "eight", 9: "nine", 10: "ten" };
  var CONTR = {
    "i'm": "i am", "i'll": "i will", "i've": "i have", "i'd": "i would", "you're": "you are", "you'll": "you will",
    "he's": "he is", "she's": "she is", "it's": "it is", "that's": "that is", "there's": "there is", "here's": "here is",
    "what's": "what is", "who's": "who is", "let's": "let us", "they're": "they are", "we're": "we are", "we'll": "we will",
    "don't": "do not", "doesn't": "does not", "didn't": "did not", "isn't": "is not", "aren't": "are not", "wasn't": "was not",
    "can't": "can not", "cannot": "can not", "won't": "will not", "lina's": "lina s", "ok": "okay"
  };
  function words(s) {
    s = String(s || "").toLowerCase().replace(/[‘’`]/g, "'");
    var out = [];
    s.replace(/[^a-z0-9'\s-]/g, " ").replace(/-/g, " ").split(/\s+/).forEach(function (w) {
      w = w.replace(/^'+|'+$/g, "");
      if (!w) return;
      var e = CONTR[w];
      if (e) { e.split(" ").forEach(function (x) { out.push(x); }); return; }
      w = w.replace(/'s$/, "").replace(/'/g, "");
      if (NUM[w]) w = NUM[w];
      if (w) out.push(w);
    });
    return out;
  }
  function lev(a, b) {
    var m = a.length, n = b.length;
    if (!m) return n; if (!n) return m;
    var prev = [], i, j;
    for (j = 0; j <= n; j++) prev[j] = j;
    for (i = 1; i <= m; i++) {
      var cur = [i];
      for (j = 1; j <= n; j++) cur[j] = Math.min(prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + (a[i - 1] === b[j - 1] ? 0 : 1));
      prev = cur;
    }
    return prev[n];
  }
  function close(t, h) {
    if (t === h) return true;
    var d = lev(t, h);
    return t.length >= 8 ? d <= 2 : t.length >= 4 ? d <= 1 : false;
  }
  // marks: ผลต่อคำบนจอ (true = พูดแล้ว)
  function scoreSpeech(target, heard) {
    var tokens = String(target).split(/\s+/).map(words);
    var flat = [], owner = [];
    tokens.forEach(function (p, ti) { p.forEach(function (w) { flat.push(w); owner.push(ti); }); });
    var hw = words(heard);
    var used = hw.map(function () { return false; });
    var got = flat.map(function () { return false; });
    function free(k, n) { if (k + n > hw.length) return false; for (var q = k; q < k + n; q++) if (used[q]) return false; return true; }
    for (var j = 0; j < flat.length; j++) {
      if (got[j]) continue;
      var t = flat[j], i = -1, k, n, q, done = false;
      for (k = 0; k < hw.length; k++) if (!used[k] && close(t, hw[k])) { i = k; break; }
      if (i >= 0) { used[i] = got[j] = true; continue; }
      for (n = 2; n <= 3 && !done && j + n <= flat.length; n++) {
        var joined = flat.slice(j, j + n).join("");
        for (k = 0; k < hw.length; k++) if (!used[k] && close(joined, hw[k])) {
          used[k] = true; for (q = j; q < j + n; q++) got[q] = true; done = true; break;
        }
      }
      if (done) continue;
      for (n = 2; n <= 3 && !done; n++) {
        for (k = 0; k + n <= hw.length; k++) {
          if (!free(k, n) || !close(t, hw.slice(k, k + n).join(""))) continue;
          for (q = k; q < k + n; q++) used[q] = true;
          got[j] = done = true; break;
        }
      }
    }
    var total = flat.length, hit = got.filter(Boolean).length;
    var marks = tokens.map(function (_, ti) {
      for (var j2 = 0; j2 < flat.length; j2++) if (owner[j2] === ti && !got[j2]) return false;
      return true;
    });
    var recall = hit / Math.max(total, 1);
    var precision = hw.length ? used.filter(Boolean).length / hw.length : 0;
    var wordScore = recall * (0.75 + 0.25 * precision);
    var tj = flat.join(""), hj = hw.join("");
    var charScore = Math.max(0, 1 - lev(tj, hj) / Math.max(tj.length, hj.length, 1));
    return { score: Math.max(wordScore, charScore), marks: marks, missing: total - hit, total: total };
  }
  var MARGIN = 0.12;
  // missSetting: -1 = อัตโนมัติ (1 คำต่อทุก 10 คำ), 0..n = จำนวนคำที่พลาดได้ (แต่ต้องพูดได้อย่างน้อยครึ่งประโยค)
  var missSetting = -1;
  function allowedMiss(total) {
    if (missSetting < 0) return Math.floor(total / 10);
    return Math.min(missSetting, Math.floor(total / 2));
  }
  function matchOptions(texts, heard) {
    var res = texts.map(function (t) { return scoreSpeech(t, heard); });
    var order = res.map(function (_, i) { return i; }).sort(function (a, b) { return res[b].score - res[a].score; });
    var best = order[0], second = order.length > 1 ? res[order[1]].score : 0;
    var top = res[best];
    var ok = !!heard && top.missing <= allowedMiss(top.total) && top.score - second >= (texts.length > 1 ? MARGIN : 0);
    return { ok: ok, best: best, marks: res.map(function (r) { return r.marks; }), missing: top.missing };
  }

  // ======================= เสียงพูด =======================
  var canSpeak = !!window.speechSynthesis;
  var voices = { m: null, f: null, any: null };
  var MALE = /(david|mark|guy|george|daniel|alex|fred|ryan|thomas|christopher|eric|roger|steffan|male|tom|aaron|arthur|google uk english male)/i;
  var FEMALE = /(zira|samantha|aria|jenny|susan|hazel|libby|sonia|victoria|karen|moira|tessa|female|google us english|google uk english female|serena|ava|allison)/i;
  function pickVoices() {
    if (!canSpeak) return;
    var en = speechSynthesis.getVoices().filter(function (v) { return v.lang && v.lang.toLowerCase().replace("_", "-").indexOf("en") === 0; });
    var us = en.filter(function (v) { return /en-(us|gb)/i.test(v.lang.replace("_", "-")); });
    var pool = us.length ? us : en;
    function best(list) {
      for (var i = 0; i < list.length; i++) if (/natural|online|premium|enhanced|neural/i.test(list[i].name)) return list[i];
      return list[0] || null;
    }
    voices.m = best(pool.filter(function (v) { return MALE.test(v.name); }));
    voices.f = best(pool.filter(function (v) { return FEMALE.test(v.name) && !/male/i.test(v.name.replace(/female/i, "")); }));
    voices.any = best(pool);
  }
  if (canSpeak) { pickVoices(); speechSynthesis.onvoiceschanged = pickVoices; }
  var speaking = false, speakToken = 0;
  function speak(text, gender, rate) {
    stopSpeak();
    if (!canSpeak) { speaking = false; return false; }
    var token = ++speakToken;
    var u = new SpeechSynthesisUtterance(text);
    u.lang = "en-US";
    var v = gender === "m" ? voices.m : voices.f;
    u.voice = v || voices.any;
    u.rate = rate || 0.95;
    if (gender === "boy" || gender === "girl") u.pitch = gender === "boy" ? 1.3 : 1.5;   // เสียงเด็ก
    else u.pitch = !v && gender === "m" ? 0.75 : gender === "f" && !v ? 1.15 : 1;
    speaking = true;
    var fin = function () { if (token === speakToken) speaking = false; };
    u.onend = fin; u.onerror = fin;
    // กันค้างในเบราว์เซอร์ที่ไม่ส่ง onend
    setTimeout(fin, 1500 + text.length * 110 / (u.rate || 1));
    speechSynthesis.speak(u);
    return true;
  }
  function stopSpeak() { speakToken++; speaking = false; if (canSpeak) try { speechSynthesis.cancel(); } catch (e) {} }

  // ======================= ไมโครโฟน =======================
  var rec = null, mic = null;
  var st = { mode: "idle", heard: "", marks: null, best: -1, left: 0, limit: 0, msg: "" };
  function joinSegments(results) {
    var segs = [];
    for (var i = 0; i < results.length; i++) {
      var t = results[i][0].transcript.trim();
      if (!t) continue;
      var prev = segs[segs.length - 1];
      if (prev && t.toLowerCase().indexOf(prev.toLowerCase()) === 0) segs[segs.length - 1] = t; else segs.push(t);
    }
    return segs.join(" ");
  }
  function micText() { return mic ? mic.done.concat(mic.session ? [mic.session] : []).join(" ").trim() : ""; }
  function openRec() {
    rec = new SR();
    rec.lang = "en-US"; rec.interimResults = true; rec.continuous = true; rec.maxAlternatives = 1;
    rec.onresult = function (e) { if (mic) { mic.session = joinSegments(e.results); live(); } };
    rec.onerror = function (e) {
      if (!mic) return;
      if (e.error === "not-allowed" || e.error === "service-not-allowed") mic.fatal = "denied";
      // "network" มักเป็นชั่วคราว (บริการฟังเสียงของเบราว์เซอร์หลุด): ลองต่อใหม่เองก่อน 3 ครั้ง
      else if (e.error === "network") { if (++mic.netFails > 3) mic.fatal = "network"; }
      else if (e.error === "audio-capture") mic.fatal = "nomic";
    };
    rec.onstart = function () { if (mic) mic.active = true; };
    rec.onend = function () {
      if (!mic) return;
      mic.active = false;
      if (mic.session) { mic.done.push(mic.session); mic.session = ""; }
      if (mic.fatal) { var m = mic.fatal; end("error"); st.msg = m; return; }
      if (mic.stopping) { finish(); return; }
      if (++mic.restarts > 200) { finish(); return; }
      setTimeout(restart, mic.netFails ? 600 : 150);
    };
  }
  function restart(tries) {
    tries = tries || 0;
    if (!mic || mic.stopping) return;
    try { openRec(); rec.start(); } catch (e) { if (tries < 5) setTimeout(function () { restart(tries + 1); }, 300); }
  }
  function live() {
    var said = micText();
    st.heard = said;
    if (!mic || mic.stopping || !said) return;
    var m = matchOptions(mic.options, said);
    st.marks = m.marks;
    if (m.ok) { mic.stopping = true; finish(); }
  }
  function finish() {
    if (!mic) return;
    clearTimeout(mic.stopTimer);
    var said = micText(), opts = mic.options;
    end("idle");
    var m = matchOptions(opts, said);
    st.heard = said; st.marks = m.marks; st.best = m.best;
    st.mode = m.ok ? "done" : "fail";
    st.msg = said ? (m.ok ? "" : "incomplete") : "silent";
  }
  function end(mode) {
    if (mic) { clearTimeout(mic.stopTimer); clearInterval(mic.tick); }
    mic = null;
    if (rec) { rec.onstart = rec.onend = rec.onresult = rec.onerror = null; try { rec.abort(); } catch (e) {} }
    rec = null;
    st.mode = mode;
  }
  function listen(optionsJson, limit) {
    stopSpeak();
    if (!SR) { st.mode = "error"; st.msg = "nosr"; return false; }
    if (mic) end("idle");
    var opts = JSON.parse(optionsJson);
    mic = { options: opts, done: [], session: "", stopping: false, fatal: null, restarts: 0, netFails: 0, active: false, stopTimer: null, tick: null };
    st = { mode: "listening", heard: "", marks: null, best: -1, left: limit, limit: limit, msg: "" };
    mic.deadline = Date.now() + limit * 1000;
    mic.tick = setInterval(function () {
      if (!mic || mic.stopping) return;
      var left = Math.max(0, mic.deadline - Date.now());
      st.left = left / 1000;
      if (left <= 0) stopListen();
    }, 100);
    openRec();
    try { rec.start(); } catch (e) { end("error"); st.msg = "start"; return false; }
    return true;
  }
  // หยุดแล้วตรวจคำตอบทันที
  function stopListen() {
    if (!mic || mic.stopping) return;
    mic.stopping = true;
    if (!mic.active || !rec) { finish(); return; }
    mic.stopTimer = setTimeout(finish, 1200);
    try { rec.stop(); } catch (e) { finish(); }
  }
  function cancelListen() { end("idle"); st.heard = ""; st.marks = null; }

  // ======================= คลิปวิดีโอ =======================
  // ฉากที่ยาวเกิน 10 วินาทีแบ่งเป็นหลายคลิปได้: <id>.mp4 แล้ว <id>_2.mp4, <id>_3.mp4 ... เล่นต่อกัน
  var clips = {}, parts = {}, probing = 0;
  function probeOne(name, done) {
    probing++;
    fetch(CLIP_BASE + name + ".mp4", { method: "HEAD", cache: "no-cache" })
      .then(function (r) { return r.ok && !/text\/html/i.test(r.headers.get("content-type") || ""); })
      .catch(function () { return false; })
      .then(function (ok) { done(ok); probing--; });
  }
  function probe(idsJson) {
    JSON.parse(idsJson).forEach(function (id) {
      if (id in clips) return;
      clips[id] = null; parts[id] = [];
      (function next(n) {
        var name = n === 1 ? id : id + "_" + n;
        probeOne(name, function (ok) {
          if (ok) { parts[id].push(name); if (n < 5) next(n + 1); }
          if (n === 1) clips[id] = ok;
        });
      })(1);
    });
  }
  // ใช้ <video> ตัวเดียวตลอดเกม และ "ปลดล็อก" ตอนผู้เล่นแตะจอครั้งแรก
  // (iPhone/มือถือไม่ยอมเล่นวิดีโอมีเสียงเอง ถ้าไม่เคยเล่นจากการแตะจอมาก่อน)
  var BLANK = "data:video/mp4;base64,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";
  var vid = null, box = null, vidState = "none", unlocked = false, fallbackText = null;
  function ensureVideo() {
    if (vid) return;
    box = document.createElement("div");
    box.style.cssText = "position:fixed;z-index:5;overflow:hidden;border-radius:18px;background:#111;pointer-events:none;box-shadow:0 10px 40px rgba(0,0,0,.45);display:none;left:0;top:0;width:1px;height:1px;";
    vid = document.createElement("video");
    vid.playsInline = true; vid.setAttribute("playsinline", ""); vid.setAttribute("webkit-playsinline", "");
    vid.preload = "auto";
    vid.style.cssText = "display:block;width:100%;height:100%;object-fit:cover;object-position:50% 30%;";
    box.appendChild(vid);
    document.body.appendChild(box);
    vid.onended = function () {
      if (vidState !== "playing") return;
      if (qi + 1 < queue.length) { qi++; startPart(); } else vidState = "ended";
    };
    vid.onerror = function () { if (vidState === "playing") failClip(); };
  }
  function unlock() {
    if (unlocked) return;
    unlocked = true;
    ensureVideo();
    if (vidState !== "none") return;
    try {
      vid.muted = true;
      vid.src = BLANK;
      var p = vid.play();
      var done = function () { if (vidState === "none") { try { vid.pause(); } catch (e) {} } vid.muted = false; };
      if (p && p.then) p.then(done, done); else done();
    } catch (e) {}
  }
  ["pointerdown", "touchend", "keydown", "click"].forEach(function (ev) { window.addEventListener(ev, unlock, { capture: true, passive: true }); });
  function rectFor(nx, ny, nw, nh) {
    var canvas = document.querySelector("canvas");
    var r = canvas ? canvas.getBoundingClientRect() : { left: 0, top: 0, width: innerWidth, height: innerHeight };
    return "left:" + (r.left + nx * r.width) + "px;top:" + (r.top + ny * r.height) + "px;width:" + (nw * r.width) + "px;height:" + (nh * r.height) + "px;";
  }
  function setRect(nx, ny, nw, nh) {
    box.style.cssText = box.style.cssText.replace(/left:[^;]*;top:[^;]*;width:[^;]*;height:[^;]*;?/, "") + rectFor(nx, ny, nw, nh);
  }
  // เล่นไม่ได้เลย: ให้เกมกลับไปใช้ตัวละครวาด + เสียงอ่าน
  function failClip() {
    vidState = "failed";
    box.style.display = "none";
  }
  var queue = [], qi = 0;
  function startPart() {
    vid.muted = false;
    vid.src = CLIP_BASE + queue[qi] + ".mp4";
    vidState = "playing";
    var p = vid.play();
    if (p && p.catch) p.catch(function (err) {
      if (vidState !== "playing") return;
      if (err && err.name === "NotAllowedError") {
        // เบราว์เซอร์ไม่ยอมเล่นแบบมีเสียง: เล่นแบบปิดเสียงแล้วให้เสียงอ่านพูดแทน
        vid.muted = true;
        var p2 = vid.play();
        if (fallbackText) speak(fallbackText.text, fallbackText.gender, fallbackText.rate);
        if (p2 && p2.catch) p2.catch(function () { if (vidState === "playing") failClip(); });
      } else if (!err || err.name !== "AbortError") {
        failClip();
      }
    });
  }
  function playClip(id, nx, ny, nw, nh, text, gender, rate, whole) {
    stopClip();
    if (!clips[id]) return false;
    ensureVideo();
    vid.style.objectFit = whole ? "contain" : "cover";   // คลิปปิดท้าย: โชว์เต็มภาพ ไม่ตัดขอบ
    fallbackText = text ? { text: text, gender: gender, rate: rate } : null;
    queue = parts[id] && parts[id].length ? parts[id].slice() : [id];
    qi = 0;
    setRect(nx, ny, nw, nh);
    box.style.display = "block";
    startPart();
    return true;
  }
  function placeClip(nx, ny, nw, nh) {
    if (!box || box.style.display === "none") return;
    setRect(nx, ny, nw, nh);
  }
  // ซ่อน/โชว์คลิปชั่วคราว (ตอนเปิดหน้าต่างซ้อนบนเกม เพราะวิดีโออยู่ชั้นบนสุด)
  function setClipVisible(on) {
    if (!box || vidState === "none" || vidState === "failed") return;
    box.style.display = on ? "block" : "none";
  }
  function stopClip() {
    vidState = "none";
    if (vid) { try { vid.pause(); } catch (e) {} }
    if (box) box.style.display = "none";
  }
  function replayClip() {
    if (!vid || box.style.display === "none") return false;
    if (qi !== 0) { qi = 0; startPart(); }
    else { vid.currentTime = 0; vidState = "playing"; var p = vid.play(); if (p && p.catch) p.catch(function () {}); }
    return true;
  }

  window.SEA = {
    hasSR: function () { return !!SR; },
    isBrave: function () { return !!(navigator.brave && typeof navigator.brave.isBrave === "function"); },
    canSpeak: function () { return canSpeak; },
    speak: speak,
    stopSpeak: stopSpeak,
    isSpeaking: function () { return speaking; },
    listen: listen,
    stopListen: stopListen,
    cancelListen: cancelListen,
    poll: function () { return JSON.stringify(st); },
    setMiss: function (n) { missSetting = Number(n); return true; },
    check: function (optionsJson, text) { return JSON.stringify(matchOptions(JSON.parse(optionsJson), text)); },
    probe: probe,
    probing: function () { return probing; },
    hasClip: function (id) { return !!clips[id]; },
    playClip: playClip,
    stopClip: stopClip,
    placeClip: placeClip,
    setClipVisible: setClipVisible,
    openPage: function (url) { window.open(url, "_blank"); },
    replayClip: replayClip,
    clipState: function () { return vidState; },
    lang: function () { return (navigator.language || "").toLowerCase(); }
  };
})();
