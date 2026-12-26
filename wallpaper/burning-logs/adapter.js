(function () {
  'use strict';
  // Adaptateur Wallpaper Engine (wallpaper de type web).
  // - Expose des proprietes dans l'editeur WE : langue, musique.
  // - Redemande la reprise de l'AudioContext sans geste utilisateur (sur le
  //   bureau, aucun clic ni touche ne parvient au wallpaper).
  var want = { lang: 'fr', music: true };
  var applied = { lang: 'fr', music: true }; // etat initial de la page : FR, musique ON
  var api = null;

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

  window.wallpaperPropertyListener = {
    applyUserProperties: function (props) {
      if (props.lang && props.lang.value != null) {
        want.lang = String(props.lang.value).toLowerCase() === 'en' ? 'en' : 'fr';
      }
      if (props.music && props.music.value != null) {
        want.music = props.music.value === true || props.music.value === 'true';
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
    setInterval(function () {
      if (!api || api.audioState() === 'running') return;
      try { document.dispatchEvent(new Event('pointerdown')); } catch (e) {}
    }, 500);
  }, 100);
})();
