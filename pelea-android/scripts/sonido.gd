extends Node
## Efectos de sonido y música tipo consola antigua.
## MÚSICA: si pones un archivo en la carpeta "musica" (por ejemplo musica/bosque.mp3),
## el juego lo usa. Si no hay archivo, suena una melodía hecha con código.

const MR := 22050
var sonidos := {}
var jugadores: Array[AudioStreamPlayer] = []
var siguiente := 0

const CARPETA_MUSICA := "res://musica/"
const EXTENSIONES := ["ogg", "mp3", "wav"]
const MR_MUSICA := 11025

## Melodías propias (notas: nombre+octava:duración en corcheas; "-" es silencio)
const CANCIONES := {
	"titulo": {"bpm": 116, "duty": 0.25,
		"mel": "C5:2 E5:1 G5:1 C6:3 B5:1 A5:2 G5:2 E5:4 F5:2 A5:1 C6:1 B5:3 G5:1 A5:2 B5:2 C6:4 E5:2 G5:1 E5:1 D5:3 C5:1 D5:2 E5:2 F5:4 E5:2 D5:2 G4:2 B4:2 C5:6 -:2",
		"bajo": "C3:4 G2:4 A2:4 E2:4 F2:4 G2:4 A2:4 G2:4 C3:4 E3:4 D3:4 B2:4 F2:4 G2:4 C3:8"},
	"bosque": {"bpm": 104, "duty": 0.5,
		"mel": "A4:2 C5:2 E5:2 D5:1 C5:1 B4:4 G4:2 B4:2 A4:2 C5:2 E5:2 G5:1 F5:1 E5:6 -:2 F5:2 E5:2 D5:2 C5:2 B4:2 C5:1 D5:1 E5:4 D5:2 C5:2 B4:2 G#4:2 A4:6 -:2",
		"bajo": "A2:4 E3:4 G2:4 D3:4 A2:4 E3:4 C3:4 G2:4 F2:4 C3:4 G2:4 E3:4 D3:4 E3:4 A2:8"},
	"torneo": {"bpm": 138, "duty": 0.25, "ritmo": true,
		"mel": "D5:1 F#5:1 A5:2 A5:1 B5:1 A5:2 F#5:1 E5:1 D5:2 E5:4 G5:1 F#5:1 E5:2 D5:1 E5:1 F#5:2 A5:2 D6:2 A5:4 B5:1 A5:1 G5:2 F#5:1 G5:1 A5:2 F#5:1 E5:1 D5:2 B4:4 G4:1 A4:1 B4:2 C#5:2 E5:2 D5:6 -:2",
		"bajo": "D3:2 A2:2 D3:2 A2:2 G2:2 D3:2 A2:2 E3:2 G2:2 D3:2 A2:2 E3:2 D3:2 A2:2 D3:2 F#3:2 G2:2 D3:2 D3:2 A2:2 B2:2 F#3:2 G2:2 D3:2 E3:2 A2:2 E3:2 A2:2 D3:4 A2:4"},
	"ruinas": {"bpm": 96, "duty": 0.125,
		"mel": "E5:3 D5:1 B4:4 C5:2 B4:2 A4:2 G4:2 F#4:6 -:2 E5:3 F#5:1 G5:4 A5:2 G5:2 F#5:2 D#5:2 E5:6 -:2 G5:2 F#5:2 E5:2 B4:2 C5:3 B4:1 A4:4 B4:2 A4:2 G4:2 F#4:2 E4:8",
		"bajo": "E2:4 E3:4 C3:4 A2:4 B2:4 B2:4 E2:4 E3:4 E2:4 E3:4 C3:4 B2:4 A2:4 C3:4 B2:4 E2:4"},
	"jefe": {"bpm": 158, "duty": 0.25, "ritmo": true,
		"mel": "C5:1 C5:1 D#5:1 C5:1 G5:2 F5:1 D#5:1 D5:1 D5:1 F5:1 D5:1 G#5:2 G5:2 C5:1 C5:1 D#5:1 C5:1 G5:2 A#5:2 G#5:1 G5:1 F5:1 D#5:1 D5:4 C6:2 A#5:1 G#5:1 G5:2 D#5:2 F5:2 G#5:2 G5:4 C5:1 D#5:1 G5:1 C6:1 B5:4 G5:4",
		"bajo": "C3:1 C3:1 C4:1 C3:1 C3:1 C3:1 C4:1 C3:1 A#2:1 A#2:1 A#3:1 A#2:1 G#2:1 G#2:1 G#3:1 G#2:1"},
	"final": {"bpm": 100, "duty": 0.5,
		"mel": "G4:2 C5:2 E5:2 G5:4 F5:2 E5:2 D5:2 C5:6 -:2 A4:2 D5:2 F5:2 A5:4 G5:2 F5:2 E5:2 D5:6 -:2 E5:2 G5:2 C6:4 B5:2 A5:2 G5:2 F5:2 E5:2 D5:2 C5:8",
		"bajo": "C3:4 E3:4 F2:4 G2:4 D3:4 F3:4 G2:4 G2:4 C3:4 A2:4 F2:4 G2:4 C3:8"},
	"caida": {"bpm": 80, "duty": 0.5,
		"mel": "E5:2 D5:2 C5:2 B4:2 A4:6 -:2 C5:2 B4:2 A4:2 G#4:2 A4:8",
		"bajo": "A2:4 E2:4 F2:4 E2:4 A2:8"},
}

var musica_player: AudioStreamPlayer
var musica_actual := ""
var musica_cache := {}

func _ready() -> void:
	musica_player = AudioStreamPlayer.new()
	musica_player.volume_db = -15
	add_child(musica_player)
	musica_player.finished.connect(func(): if musica_actual != "": musica_player.play())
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
	sonidos["rueda"] = _crear(0.18, func(t, k): return _ruido() * (1.0 - k) * 0.25 + _cuadrada(t, 140 + 120 * k) * (1.0 - k) * 0.2)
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

# ---------------------------------------------------------
# Música
# ---------------------------------------------------------
func musica_activa() -> bool:
	return Juego.datos.get("musica", true) and not Juego.prueba

## Toca la canción de un momento del juego (titulo, bosque, torneo, ruinas, jefe, final, caida)
func musica(nombre: String) -> void:
	if not musica_activa():
		return
	if nombre == musica_actual and musica_player.playing:
		return
	musica_actual = nombre
	musica_player.stream = _cancion(nombre)
	musica_player.play()

func parar_musica() -> void:
	musica_actual = ""
	musica_player.stop()

## Primero busca tu archivo en la carpeta musica; si no está, usa la melodía propia
func _cancion(nombre: String) -> AudioStream:
	for ext in EXTENSIONES:
		var ruta: String = CARPETA_MUSICA + nombre + "." + ext
		if ResourceLoader.exists(ruta):
			var st = load(ruta)
			if st is AudioStreamOggVorbis or st is AudioStreamMP3:
				st.loop = true
			return st
	if not musica_cache.has(nombre):
		musica_cache[nombre] = _generar(CANCIONES.get(nombre, CANCIONES["titulo"]))
	return musica_cache[nombre]

## Convierte "C#5:2 -:1" en una lista de [frecuencia, corcheas]
func _notas(texto: String) -> Array:
	var nombres := {"C": 0, "C#": 1, "D": 2, "D#": 3, "E": 4, "F": 5, "F#": 6, "G": 7, "G#": 8, "A": 9, "A#": 10, "B": 11}
	var out := []
	for tok in texto.split(" ", false):
		var partes := tok.split(":")
		var dur := int(partes[1])
		if partes[0] == "-":
			out.append([0.0, dur])
			continue
		var n := partes[0]
		var oct := int(n.substr(n.length() - 1))
		var midi: int = 12 * (oct + 1) + nombres[n.substr(0, n.length() - 1)]
		out.append([440.0 * pow(2.0, (midi - 69) / 12.0), dur])
	return out

func _generar(c: Dictionary) -> AudioStreamWAV:
	var corchea: float = 60.0 / c["bpm"] / 2.0
	var mel := _notas(c["mel"])
	var bajo := _notas(c["bajo"])
	var total := 0
	for n in mel:
		total += n[1]
	var muestras := int(total * corchea * MR_MUSICA)
	var buf := PackedFloat32Array()
	buf.resize(muestras)
	_pista(buf, mel, corchea, c["duty"], 0.32)
	# el bajo se repite hasta llenar la canción
	var largo_bajo := 0
	for n in bajo:
		largo_bajo += n[1]
	var vueltas := int(ceil(float(total) / largo_bajo))
	var bajo_largo := []
	for v in vueltas:
		bajo_largo.append_array(bajo)
	_pista(buf, bajo_largo, corchea, 0.5, 0.22)
	if c.get("ritmo", false):
		var paso := int(corchea * MR_MUSICA)
		var golpes := muestras / paso
		for k in golpes:
			var ini := k * paso
			var largo := int(MR_MUSICA * (0.05 if k % 2 == 0 else 0.02))
			for i in largo:
				if ini + i < muestras:
					buf[ini + i] += (randf() * 2.0 - 1.0) * 0.12 * (1.0 - float(i) / largo)
	var bytes := PackedByteArray()
	bytes.resize(muestras * 2)
	for i in muestras:
		bytes.encode_s16(i * 2, int(clamp(buf[i], -1.0, 1.0) * 26000))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = MR_MUSICA
	s.data = bytes
	s.loop_mode = AudioStreamWAV.LOOP_FORWARD
	s.loop_end = muestras
	return s

## Escribe una voz de onda cuadrada (como las consolas de 8 bits) con un pequeño desvanecido por nota
func _pista(buf: PackedFloat32Array, notas: Array, corchea: float, duty: float, vol: float) -> void:
	var pos := 0
	for n in notas:
		var largo := int(n[1] * corchea * MR_MUSICA)
		var f: float = n[0]
		if f > 0:
			var fase := 0.0
			var paso := f / MR_MUSICA
			for i in largo:
				if pos + i >= buf.size():
					break
				var env := 1.0 - 0.6 * float(i) / largo
				if i > largo - 120:
					env *= float(largo - i) / 120.0
				buf[pos + i] += (vol if fase < duty else -vol) * env
				fase = fmod(fase + paso, 1.0)
		pos += largo
