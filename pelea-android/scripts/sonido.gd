extends Node
## Efectos de sonido tipo consola antigua, generados con código.

const MR := 22050
var sonidos := {}
var jugadores: Array[AudioStreamPlayer] = []
var siguiente := 0

func _ready() -> void:
	for i in 8:
		var p := AudioStreamPlayer.new()
		p.volume_db = -8
		add_child(p)
		jugadores.append(p)
	sonidos["golpe"] = _crear(0.12, func(t, k): return _ruido() * (1.0 - k) * 0.9 + sin(t * TAU * 90) * (1.0 - k) * 0.6)
	sonidos["aire"] = _crear(0.08, func(t, k): return _ruido() * (1.0 - k) * 0.35)
	sonidos["magia"] = _crear(0.25, func(t, k): return _cuadrada(t, 300 + 700 * k) * (1.0 - k) * 0.4)
	sonidos["salto"] = _crear(0.12, func(t, k): return _cuadrada(t, 250 + 400 * k) * (1.0 - k) * 0.35)
	sonidos["ko"] = _crear(0.35, func(t, k): return _cuadrada(t, 400 - 320 * k) * (1.0 - k) * 0.45)
	sonidos["dano"] = _crear(0.18, func(t, k): return _cuadrada(t, 180 - 80 * k) * (1.0 - k) * 0.5 + _ruido() * 0.2 * (1.0 - k))
	sonidos["poder"] = _crear(0.9, func(t, k): return _cuadrada(t, [262, 330, 392, 523, 659, 784][int(k * 6) % 6]) * (1.0 - k * 0.7) * 0.35)
	sonidos["texto"] = _crear(0.03, func(t, k): return _cuadrada(t, 660) * 0.15)
	sonidos["boton"] = _crear(0.07, func(t, k): return _cuadrada(t, 520 + 300 * k) * 0.3)
	sonidos["logro"] = _crear(0.5, func(t, k): return _cuadrada(t, [523, 659, 784, 1046][int(k * 4) % 4]) * 0.3)

func _ruido() -> float:
	return randf() * 2.0 - 1.0

func _cuadrada(t: float, f: float) -> float:
	return 1.0 if fmod(t * f, 1.0) < 0.5 else -1.0

func _crear(dur: float, f: Callable) -> AudioStreamWAV:
	var n := int(MR * dur)
	var bytes := PackedByteArray()
	bytes.resize(n * 2)
	for i in n:
		var t := float(i) / MR
		var v: float = clamp(f.call(t, float(i) / n), -1.0, 1.0)
		bytes.encode_s16(i * 2, int(v * 20000))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = MR
	s.data = bytes
	return s

func tocar(nombre: String, tono: float = 1.0) -> void:
	if not sonidos.has(nombre) or Juego.prueba:
		return
	var p := jugadores[siguiente]
	siguiente = (siguiente + 1) % jugadores.size()
	p.stream = sonidos[nombre]
	p.pitch_scale = tono
	p.play()
