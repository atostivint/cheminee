(function () {
  'use strict';
  // Adaptateur Wallpaper Engine (wallpaper de type web).
  // - Proprietes WE : langue, musique, qualite (resolution interne), images/s.
  // - Reduit l'empreinte : plafonne la resolution interne du framebuffer,
  //   limite la cadence de rendu, arrete la relance audio quand elle tourne.
  // - Redemande la reprise de l'AudioContext sans geste utilisateur.

  var QUALITY_CAPS = { eco: 1280, equilibre: 1920, native: 0 };
  var QKEY = 'cheminee_wallpaper_quality';

  var want = { lang: 'fr', music: true, quality: 'equilibre', fps: 15 };
  var applied = { lang: 'fr', music: true }; // etat initial de la page : FR, musique ON
  var api = null;
  var audioTimer = null;

  // Qualite deja appliquee a ce chargement (survit au reload via sessionStorage).
  try {
    var savedQ = window.sessionStorage.getItem(QKEY);
    if (savedQ && QUALITY_CAPS.hasOwnProperty(savedQ)) { want.quality = savedQ; }
  } catch (e) {}
  var builtQuality = want.quality;

  function qualityFactor(q) {
    var cap = QUALITY_CAPS[q] || 0;
    if (!(cap > 0)) return 1;
    return Math.min(1, cap / Math.max(1, window.innerWidth));
  }
  // Lu par le script principal de la page au moment de p_init.
  window.__chemineeQuality = qualityFactor(builtQuality);

  // Plafonne requestAnimationFrame a la cadence demandee (avant le 1er frame).
  var nativeRAF = window.requestAnimationFrame.bind(window);
  var targetFps = want.fps;
  var lastTick = 0;
  window.requestAnimationFrame = function (cb) {
    return nativeRAF(function (ts) {
      var interval = 1000 / targetFps;
      if (ts - lastTick >= interval - 1.5) { lastTick = ts; cb(ts); return; }
      window.requestAnimationFrame(cb);
    });
  };

  function sendKey(code) {
    if (!api) return;
    try { api.ex.p_key(api.handle, code); } catch (e) {}
  }
  function apply() {
    if (!api) return;
    if (want.lang !== applied.lang) { sendKey(108); applied.lang = want.lang; }
    if (want.music !== applied.music) {
      if (api.musicOn() !== want.music) sendKey(109);
      applied.music = want.music;
    }
  }
  function reloadForQuality(q) {
    try { window.sessionStorage.setItem(QKEY, q); } catch (e) {}
    window.location.reload();
  }

  window.wallpaperPropertyListener = {
    applyUserProperties: function (props) {
      if (props.lang && props.lang.value != null) {
        want.lang = String(props.lang.value).toLowerCase() === 'en' ? 'en' : 'fr';
      }
      if (props.music && props.music.value != null) {
        want.music = props.music.value === true || props.music.value === 'true';
      }
      if (props.fps && props.fps.value != null) {
        var f = parseFloat(props.fps.value);
        if (isFinite(f)) targetFps = Math.max(4, Math.min(60, f));
      }
      if (props.quality && props.quality.value != null) {
        var q = String(props.quality.value);
        if (QUALITY_CAPS.hasOwnProperty(q)) {
          want.quality = q;
          if (!api) {
            // Pas encore initialise : on peut encore choisir la resolution.
            builtQuality = q;
            window.__chemineeQuality = qualityFactor(q);
          } else if (q !== builtQuality) {
            reloadForQuality(q);
            return;
          }
        }
      }
      apply();
    }
  };

  // Attend que la page Blood (window.__cheminee) soit initialisee.
  var wait = setInterval(function () {
    if (!window.__cheminee) return;
    api = window.__cheminee;
    clearInterval(wait);
    apply();
    // Debloque l'audio : l'evenement pointerdown declenche unlockAudio() de la page.
    // Des que le contexte tourne, on arrete la relance (plus aucun travail en fond).
    audioTimer = setInterval(function () {
      if (!api) return;
      if (api.audioState() === 'running') { clearInterval(audioTimer); audioTimer = null; return; }
      try { document.dispatchEvent(new Event('pointerdown')); } catch (e) {}
    }, 500);
  }, 100);
})();
