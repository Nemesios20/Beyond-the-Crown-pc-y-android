# Beyond the Crown: Línea de Batalla (versión 0.2)

Juego de pelea de lado (beat 'em up) en pixel art, hecho con **Godot 4.4.1**.
Todo el dibujo y los sonidos se generan con código: no hay imágenes ni músicas copiadas.

## Qué hay en esta carpeta

- `pelea-android/`: el proyecto de Godot del juego de Android.
  - `project.godot`: ábrelo con Godot para editar el juego.
  - `scripts/mundo.gd`: datos del mundo (escuelas, magias, familias, Magic Canes, Segunda Piel, Coronación, preguntas del caballo).
  - `scripts/historia.gd`: todos los diálogos entre etapas. Para añadir escenas, se escribe aquí.
  - `scripts/juego.gd`: destino del personaje, logros y guardado.
  - `scripts/pelea.gd` y `scripts/actor.gd`: el combate, los enemigos y los jefes.
  - `scripts/arte.gd`: el pixel art (personajes, retratos, monstruos, fondos).
  - `scripts/main.gd`: las pantallas (título, crear personaje, destino, examen, final, logros).
- `herramientas/preparar_web.py`: prepara la versión web para publicarla como página.
- `claves-android/` (no está en GitHub, solo en el .zip): **la llave para firmar la app de Android y su contraseña.** Guárdala en un lugar seguro y no la compartas. Sin ella no podrás publicar actualizaciones de la app en Google Play.

## Cómo abrir el proyecto en tu PC (cuando quieras)

1. Descarga Godot 4.4.1 (versión normal, no la ".NET") de godotengine.org. Es un solo archivo, no hace falta instalarlo.
2. Ábrelo, pulsa "Importar" y elige el archivo `pelea-android/project.godot`.
3. Pulsa el botón de "Play" (triángulo, arriba a la derecha) para jugar en la PC.

## Controles

- Celular: palanca a la izquierda; a la derecha GOLPE, SALTO, ESQUIVA, MAGIA (la runa) y ESPECIAL; II para pausa.
- PC: flechas o WASD para moverte, J golpe, K salto, U o Shift esquiva, L magia, I especial, Esc pausa.
- Combos: GOLPE varias veces = puños; GOLPE + adelante = patadas. En el aire, GOLPE + abajo = pisotón.

## Música

Pon tus canciones (por ejemplo de BeepBox) en `pelea-android/musica/` con estos nombres:
`titulo`, `bosque`, `torneo`, `ruinas`, `jefe`, `final`, `caida` (.mp3, .ogg o .wav).
Si falta una, suena una melodía hecha con código. Lee `musica/LEEME.txt`.

## Prueba automática

Desde una terminal, en la carpeta `pelea-android`:

    godot --headless --path . --fixed-fps 60 -- --prueba --historias=16

Un jugador automático juega 16 historias completas y avisa si algo falla.
Al final escribe tres revisiones: que ningún jefe termine la etapa sin recibir daño
(PRUEBA JEFES), que el compañero te siga (PRUEBA ALIADO) y qué logros no se consiguieron.

## Capturas de pantallas

    godot --path . -- --captura=pausa

Abre directamente una pantalla para revisarla: titulo, creador, destino, logros, como,
examen, dialogo, opciones, pelea, pausa, caida, aliado, mejoras, magia1, magia2, magia3, final.

## Segunda Piel y Coronación

"Secondth" y "Thirdth" son nombres del anime, así que aquí tienen nombres propios:
- **Segunda Piel** (tu Secondth): transformación para quien tiene 2 líneas o más. Hay una distinta para cada una de las 22 magias.
- **Coronación** (tu Thirdth): solo para 3 líneas. Invocas a la deidad de tu Magic Cane. Hay 15, una por vara.
