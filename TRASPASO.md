# Traspaso del proyecto Beyond the Crown (para la próxima IA)

Este archivo explica **todo** lo que se hizo y cómo seguir. Está en los dos repositorios.
Lo escribió Claude (la IA que trabajó con el usuario hasta el 2026-12-16) para que otra IA
siga sin perder nada. Léelo entero antes de empezar.

---

## 1. Cómo trabajar con el usuario (reglas que pidió)

- **Escríbele siempre en español**, también los mensajes cortos mientras trabajas. Se quejó varias veces cuando salían en inglés. Es de República Dominicana.
- **Es nuevo en programación** y quiere aprender. Explica sencillo y con honestidad: qué se puede y qué no.
- **Al terminar cada cambio o versión**, cierra con tres partes cortas:
  1. **Qué hice**: archivos y funciones tocadas.
  2. **Cómo lo harías tú**: pasos sencillos en Godot.
  3. **Qué instalar**: normalmente solo Godot 4.4.1.
- **No empieces una versión hasta que diga "comienza" y el número** (por ejemplo, "comienza 0.2"). Si pide "organiza" o "dime si entendiste", solo organiza y pregunta: no programes.
- Trabaja por **versiones pequeñas y jugables** (0.1, 0.1.1, 0.2…). Si se alarga, divide en subversiones.
- **Prueba antes de decir que algo funciona** (capturas y pruebas automáticas). Di siempre lo que no pudiste comprobar.
- **No instales nada sin su permiso.** Antes dile qué hace, de dónde viene, su licencia y si es seguro.
- **Todo el contenido debe ser original.** Los juegos que nombra (Zelda, Pokémon, Black Clover, Power Rangers…) son solo referencias del tipo de juego. No copies personajes, nombres, música ni dibujos.
- **Las imágenes mándalas aparte de las apps** y con vista previa: a veces no veía las imágenes cuando iban juntas.
- **Música:**
  - la del juego de **Android** la hizo Claude con BeepBox (él lo aprobó);
  - la del juego de **PC** la hará la IA, pero **no con BeepBox** (dijo que no quedaría bien para este juego). Antes de usar la skill de música hay que pedirle permiso, porque descarga cosas.
- **Seguridad:** nunca subas a GitHub la llave de Android (`release.keystore`), su contraseña (`clave.txt`), la carpeta `.godot/` ni las builds grandes (`.apk`, `build/`). Los datos personales del usuario son privados.

---

## 2. Los dos repositorios

| Repositorio | Qué tiene | Rama |
|---|---|---|
| `Nemesios20/beyond-the-crown-pc-y-android` | El juego de **Android** (terminado, v1.0.0) | `claude/project-thread-bafnin` (todo el trabajo está ahí; `main` puede estar atrasada) |
| `Nemesios20/Beyond-the-Crown-pc-` | El juego de **PC** (empezando) | `main` |

Herramientas: **Godot 4.4.1** (normal, no .NET). Renderizador "GL Compatibility" (va en web y en equipos viejos).
En Linux, Godot está en `/opt/godot/Godot_v4.4.1-stable_linux.x86_64`; los scripts usan la variable `GODOT` (por defecto, `godot`).

---

## 3. El mundo de Beyond the Crown (resumen)

El usuario tenía un juego de texto original. Todo el detalle está en `DOCUMENTO-JUEGO-ANDROID.md`, en el repo de Android: el mundo, las escuelas, las 22 magias, las 15 Magic Canes, las 8 varas malditas, los 5 reinos, la historia por capítulos y los finales.

- **5 reinos**, cada uno inspirado (no copiado) en un lugar real:

  | Reino | Inspiración | Capital |
  |---|---|---|
  | Aurenmark | Madrid y Castilla | — |
  | Valderach | Alpes suizos | Cumbrealta |
  | Isla Brumosa | Irlanda | — |
  | Cenizal | Nápoles y el Vesubio | Ascuaria |
  | Mareluz | Zona Colonial de Santo Domingo | Puerto Coral |

  Tienen banderas inventadas. Hubo una guerra y después un tratado de paz; los primeros 5 Visionarios Divinos fueron los 5 reyes. Se puede cruzar a otro reino en paz, pero no para pelear: por eso en Android viajan de incógnito.
- **3 escuelas:** Easton, Walkis y Saint Ars.
- **Líneas mágicas** (1 a 3) y **magias**. Todos tienen una vara. Una **Magic Cane** es una de las 15 varas legendarias que solo eligen a alguien con 3 líneas. Hay además **8 varas malditas**, nacidas del sufrimiento de la guerra.
- **Poderes avanzados:**
  - "Segunda Piel" (2+ líneas), que en PC se llamará **Resonancia**;
  - "Coronación / INVOCAR" (3 líneas, el poder de la Magic Cane), que en PC necesita otro nombre.
- **El villano** es uno de los 8 Visionarios Divinos, que traiciona. Tiene dos "manos", Garran y Sorel, y un subordinado.

---

## 4. Juego de Android (TERMINADO, v1.0.0)

Beat 'em up de lado, en pixel art dibujado por código, para celular.

- **Proyecto:** `pelea-android/` (Godot). Archivos principales en `pelea-android/scripts/`:
  - `main.gd`: pantallas, flujo de la historia, pruebas automáticas y modos de captura.
  - `historia.gd`: todos los diálogos.
  - `mundo.gd`: datos del mundo.
  - `juego.gd`: personaje, logros, guardado y finales.
  - `pelea.gd` y `actor.gd`: combate, enemigos y jefes.
  - `arte.gd`: todo el dibujo.
  - `*_cine.gd`, `intro.gd` y `epilogo.gd`: las cinemáticas.
  - `escoba.gd`: el vuelo en escoba.
  - `sonido.gd`: efectos de sonido.
- **Música:** `pelea-android/musica/*.ogg`, hecha con BeepBox. El código de las canciones está en `herramientas/musica/canciones.mjs`.
- **Dos apps (presets de exportación):**
  - "Android": la de los amigos.
  - "Android Pruebas" ("BtC Pruebas"): para el usuario, con "Ver escenas", "Probar una etapa" y "Historia a mi gusto".
  - También hay un preset **Web**.
- **Versión actual:** 1.0.0 (código 57). Hay un tráiler de 53 segundos (no está en GitHub; lo tiene el usuario).
- **Web:** se publicaba como página privada de Claude en la cuenta anterior. Desde otra cuenta hay que publicarla de nuevo. Para prepararla: `python3 herramientas/preparar_web.py build/web build/web-publicar`.
- **Firmar la app:** la llave `release.keystore` y `clave.txt` **no están en GitHub**; el usuario las tiene en su .zip. Sin esa llave no se puede actualizar la app ya instalada.
- **Probar:**
  - `bash herramientas/pruebas/revisar.sh`: busca errores de código.
  - `bash herramientas/pruebas/historias.sh 12`: juega 12 historias solo. Bien = 0 SCRIPT ERROR y 24 "PRUEBA … OK".
  - `bash herramientas/pruebas/captura.sh MODO CUADROS`: graba cuadros de una escena.
- **Lo que quedó sin hacer (con honestidad):** el multijugador con código de sala no existe, porque necesita un servidor. Si algún día se hace, debe ir apagado hasta que el usuario lo active.

---

## 5. Juego de PC (EMPEZANDO): lo que quiere el usuario

**Decidido:**

- **Estilo: 3D con texturas pixeladas**, como la imagen de la página de Godot. Al construir el juego, el usuario pidió:
  - **una cámara que se pueda mover** (girar, acercar y alejar);
  - **que el movimiento sea más fluido**, porque en la prueba se sentía trabado. Ideas: más resolución o un SubViewport, interpolación de física, aceleración y frenado, y cámara suave.

  - **menos pixelado, pero no todo:** los personajes siguen en pixel art; las estructuras (casas, muros, castillos, terreno) se ven más limpias. Para eso, el 3D se dibuja a la resolución real de la pantalla y las estructuras usan texturas de más resolución o con filtro suave.

  La prueba está en `prueba-estilo/`, y la decisión está en `DECISIONES.md`.
- Motor: Godot 4.4.1. Se juega con **teclado y con mando**, y todos los botones se pueden cambiar.
- **6 magias equipadas:** 3 de tu propia magia y 3 elegidas entre 6 que te enseñan. Sirven para puzles y para llegar a zonas nuevas.
  - Tu propia magia: **Ctrl + 1/2/3**. La magia aprendida: **Shift + 1/2/3** (Alt no, por Windows).
  - Con mando: **LB + X/Y/B** y **RB + X/Y/B**.
  - Un **libro de magias** en el menú de objetos permite cambiarlas en cualquier momento.
- **Moneda: "luntos"**, de cobre, plata y oro, con una luna.
- "Segunda Piel" pasa a llamarse **"Resonancia"**. La "Coronación" necesita otro nombre: no le gustaron Teofanía, Epifanía, Manifestación ni El Clamor del Dios. Propón otros.
- **Desbloquear habilidades:** recomendé **pergaminos** ganados en pruebas y mazmorras, y que el nivel solo aumente la fuerza. Confirma con el usuario.

**Ideas que pidió:**

- Introducción buena, pero corta.
- Un mapa muy grande, con **7-8 horas mínimo** por historia (el juego es solo para él).
- **Visitar los 5 reinos**, cada uno por un motivo distinto. Los motivos están por decidir: pregúntale.
- Nacer en cualquiera de los 5 reinos y poder entrar a una academia de otro reino.
  - Academias propuestas: Easton en Aurenmark, Walkis en Valderach y Saint Ars en Mareluz.
  - Isla Brumosa para la prueba de magia y vara, y Cenizal para forjar varas.
  - Le pareció bien que las propusiera.
- Descubrir tu magia y tu varita en una prueba.
- **Relaciones hablando con los NPC:** lo que pasa depende de con quién hables, no de diálogos automáticos como en Android.
- **Tiendas que funcionen:** ropa, medicinas, mejoras y escobas mejores.
- Menú de configuración completo: volumen, idioma, resolución, controles…
- Combate en tiempo real tipo Zelda: esquivas, las 6 magias, patrones de jefes y especiales con cinemática.
- **Villanos macabros al estilo DreamWorks, pero para niños.**
- **Logros tipo platino:** de 30 a 40, pocos y difíciles (bronce, plata, oro y platino).
- Diseños mucho mejores que los de Android.
- **Enseñarle desde cero** a hacer el juego, con una lección en cada versión.
- Referencias (solo el tipo de juego): Zelda Minish Cap, Pokémon y el capítulo 17 de Black Clover ("El destructor"), por su combate. No pudo describirlo; me pidió proponer.

**Lo siguiente** (cuando diga "comienza"): un plan por versiones. Por ejemplo:
- 0.1: un pueblo 3D pixelado con cámara libre y movimiento fluido, hablar con NPC y la tienda con luntos;
- 0.2: el combate y las magias.

Pregúntale antes el motivo de cada reino y el nombre de la Coronación.

---

## 6. Recursos del repositorio de PC

- `.claude/skills/`: **73 skills aprobadas por el usuario**. `.claude/skills/LEEME.md` explica cada una: de dónde viene, su licencia y para qué sirve.
  - Las principales: awesome-gamedev-agent-skills (Godot y diseño de juegos), codixel (pixel art), pixelfx (efectos; su librería está en `herramientas/pixelfx`), music-production (música; **pide permiso antes**, descarga bancos de sonido), unslop-anything, las 29 charles-skills (interfaz y animación), anime-scenes, cartoon-shorts-studio y readme-visual-kit.
  - **sprite-gen NO** (el usuario dijo que no).
  - Atlantis está como referencia en `referencias/atlantis`.
- **ForgeGUI no sirve:** es de pago y solo funciona con Roblox. Ya se le explicó al usuario.
- `assets/anokolisa-pixel-crawler/`: el paquete gratis de **Anokolisa**. Se puede usar y modificar, también en juegos comerciales; no se puede revender. Los créditos no son obligatorios, pero hay que ponerlos.
- `prueba-estilo/`: la prueba de los 3 estilos.
  - `datos/pueblo.json` es el mapa que leen los tres.
  - `scripts/pueblo_2d.gd` y `scripts/pueblo_3d.gd`.
  - Las capturas están en `prueba-estilo/capturas/`.
- `herramientas/estilo/`: scripts de Python que vistieron al personaje, armaron las casas, crearon el suelo y recortaron las texturas, más `captura.sh`.
- `herramientas/preparar_web.py`: prepara la exportación web para publicarla como página de Claude.
- `DECISIONES.md`: las decisiones del juego de PC.

---

## 7. Lo que tenía en mi memoria (copiado aquí para no perderlo)

- El usuario quiere aprender: después de cada cambio, resumen, cómo hacerlo él mismo y qué instalar.
- **Música:**
  - no generar música a menos que él lo apruebe;
  - Android: la hizo Claude con BeepBox (aprobado);
  - PC: la hace la IA, pero no con BeepBox; pedir permiso para la skill de música.
- **Juego de Android:** todo el historial de versiones de la 0.1 a la 1.0.0, con estas decisiones de historia:
  - el villano de las ruinas es un subordinado, y el secuestro del amigo era para conseguir su sangre y abrir un sello;
  - el villano verdadero es un Visionario Divino traidor que sale al azar: el Gran Custodio u otro;
  - su motivo: ninguna Magic Cane le hizo caso, así que creó una maldita y prepara un hechizo para que las 15 le obedezcan;
  - sus manos son Garran y Sorel, cada una con dos formas;
  - batalla final en el castillo del cielo: el villano revive con una línea prohibida;
  - 8 finales de Visionario Divino, más "Recordado igual", "El hechizo completo", el camino de robar el poder y el de unirse al villano en la cima;
  - las pruebas de Visionario Divino van al final;
  - las líneas de la cara se quitaron porque parecían sangre;
  - los personajes se quedan con su diseño.
- **Juego de PC:** todo lo de la sección 5.

---

## 8. Cosas útiles que aprendí del entorno

- Para ver el juego sin pantalla: `xvfb-run … --write-movie carpeta/f.png --quit-after N`. Graba cuadros PNG que luego se pueden mirar.
- **Prueba de estilo:** se abre directo en un estilo con `-- --ir=2d|pixel|ps2`, y el héroe camina solo para las capturas.
- **Juego de Android:**
  - `-- --captura=MODO` abre una escena concreta;
  - `-- --prueba --historias=N` lanza la prueba automática.
- **Godot 4:** un triángulo se ve por delante cuando sus vértices van **en el sentido del reloj**; si las caras de una malla salen al revés, hay que cambiar el orden.
- Exportar a web necesita las plantillas de exportación de Godot 4.4.1 (`web_nothreads_release.zip`).
