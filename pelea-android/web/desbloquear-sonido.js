// Desbloquea el sonido en navegadores de celular.
// 1) Los navegadores no dejan sonar una página hasta que la persona la toca. Godot solo
//    intenta reactivar el audio con algunos toques; aquí lo reactivamos con CUALQUIER
//    toque, clic o tecla, y también al volver a la pestaña.
// 2) En iPhone, el interruptor de silencio apaga el audio de las páginas web. Pedimos
//    modo "reproducción" y tocamos un audio mudo, como hacen los reproductores de video.
(function () {
  var contextos = [];
  var Original = window.AudioContext || window.webkitAudioContext;
  if (Original) {
    var Vigilado = class extends Original {
      constructor(opciones) { super(opciones); contextos.push(this); }
    };
    window.AudioContext = Vigilado;
    if (window.webkitAudioContext) window.webkitAudioContext = Vigilado;
  }
  try { if (navigator.audioSession) navigator.audioSession.type = "playback"; } catch (e) {}
  var mudo = null;
  function activar() {
    contextos.forEach(function (c) { if (c.state !== "running" && c.state !== "closed") c.resume().catch(function () {}); });
    if (!mudo) {
      // medio segundo de silencio en formato WAV
      mudo = document.createElement("audio");
      mudo.setAttribute("playsinline", "");
      mudo.loop = true;
      mudo.src = "data:audio/wav;base64,UklGRiQAAABXQVZFZm10IBAAAAABAAEAQB8AAEAfAAABAAgAZGF0YQAAAAA=";
      mudo.play().catch(function () {});
    }
  }
  ["pointerdown", "pointerup", "touchstart", "touchend", "mousedown", "click", "keydown"].forEach(function (ev) {
    window.addEventListener(ev, activar, { capture: true, passive: true });
  });
  document.addEventListener("visibilitychange", function () { if (!document.hidden) activar(); });
  window.__contextosAudio = contextos;
})();
