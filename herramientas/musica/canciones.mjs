// Banda sonora de Beyond the Crown (Android), hecha con BeepBox.
// Para usarlo: instala Node.js, luego en esta carpeta: npm install beepbox@4.2.0
// y ejecuta:  node canciones.mjs            (crea todas las canciones .wav y enlaces.txt)
//        o:  node canciones.mjs torneo     (solo una)
//
// Cómo se escribe una melodía: cada compás va separado por "|" y tiene 16 pasos.
// Cada nota es "grado:duración" (por ejemplo "4:2" = el 5.º grado durante 2 pasos).
// El grado 0 es la nota principal de la canción; 7 es la misma nota una octava más arriba.
// "r:4" es un silencio de 4 pasos.
import {Song, Synth} from "beepbox";
import fs from "fs";

const MODOS = {
  mayor:   [0, 2, 4, 5, 7, 9, 11],
  menor:   [0, 2, 3, 5, 7, 8, 10],
  armonico:[0, 2, 3, 5, 7, 8, 11],  // menor con una nota más tensa (para el jefe)
  dorico:  [0, 2, 3, 5, 7, 9, 10],  // menor con un toque de mercado
  lidio:   [0, 2, 4, 6, 7, 9, 11],  // mágico, flotante
  frigio:  [0, 1, 4, 5, 7, 8, 10],  // con sabor andaluz (Aurenmark, v0.8.2)
};

// Ritmos de batería: [paso, sonido, volumen]. Sonidos: 2 = bombo, 7 = caja, 11 = platillo
const BATERIAS = {
  nada: [],
  suave: [[0, 2, 60], [4, 11, 28], [8, 2, 50], [12, 11, 28], [14, 11, 20]],
  marcha: [[0, 2, 65], [2, 11, 20], [4, 7, 50], [6, 11, 20], [8, 2, 60], [10, 11, 20], [12, 7, 50], [14, 7, 30]],
  rapido: [[0, 2, 70], [2, 11, 25], [4, 7, 60], [6, 2, 55], [8, 2, 65], [10, 11, 25], [12, 7, 60], [14, 11, 30]],
  jefe: [[0, 2, 75], [3, 2, 55], [4, 7, 65], [6, 2, 60], [8, 2, 70], [11, 2, 55], [12, 7, 65], [14, 7, 45], [15, 7, 35]],
  mercado: [[0, 2, 60], [3, 11, 30], [6, 7, 45], [8, 11, 25], [10, 2, 50], [13, 11, 30]],
  reloj: [[0, 11, 40], [4, 11, 22], [8, 11, 40], [12, 11, 22]],          // tic-tac
  martillo: [[0, 2, 80], [4, 7, 60], [6, 7, 35], [8, 2, 80], [12, 7, 60]], // golpes de yunque
  palmas: [[0, 2, 65], [3, 7, 45], [6, 7, 50], [8, 2, 55], [10, 7, 45], [12, 7, 55], [14, 11, 30]], // como palmas y castañuelas
};

const CANCIONES = {
  titulo: {
    clave: "D", modo: "mayor", bpm: 96, bat: "suave", bajo: "andante", acomp: "arpegio", lider: "1/4 pulse",
    acordes: [0, 4, 5, 3, 0, 4, 3, 4, 5, 3, 0, 4, 5, 3, 4, 0],
    mel: "4:6 2:2 4:4 7:4|6:8 4:4 1:4|2:6 4:2 5:4 4:4|3:12 r:4|4:6 2:2 4:4 7:4|8:8 7:4 6:4|5:4 4:4 3:4 2:4|1:12 r:4|" +
         "5:4 7:4 9:6 7:2|8:8 7:4 5:4|4:4 2:4 4:4 7:4|6:12 4:4|5:4 7:4 9:4 10:4|8:4 7:4 5:8|4:4 6:4 8:4 7:2 6:2|7:12 r:4",
  },
  intro: {
    clave: "D", modo: "menor", bpm: 72, bat: "nada", bajo: "largo", acomp: "pad", lider: "triangle",
    acordes: [0, 5, 3, 4, 0, 5, 6, 4],
    mel: "4:8 3:4 2:4|0:12 r:4|3:6 4:2 5:8|4:16|4:8 7:4 6:4|5:8 3:8|4:4 3:4 1:8|0:16",
  },
  pueblo: {
    clave: "F", modo: "mayor", bpm: 112, bat: "suave", bajo: "andante", acomp: "arpegio", lider: "square",
    acordes: [0, 3, 4, 0, 0, 3, 4, 4, 3, 4, 0, 5, 3, 4, 0, 0],
    mel: "0:2 2:2 4:4 4:2 5:2 4:4|3:4 5:4 3:2 2:2 1:4|2:2 4:2 6:4 5:2 4:2 2:4|0:8 r:8|" +
         "0:2 2:2 4:4 4:2 5:2 7:4|5:4 3:4 5:2 3:2 5:4|4:2 3:2 2:2 3:2 4:4 1:4|1:12 r:4|" +
         "3:4 5:4 7:4 5:4|4:4 6:4 4:4 2:4|2:2 4:2 7:4 4:4 2:4|5:12 r:4|" +
         "3:4 2:2 3:2 5:4 3:4|1:4 2:4 4:4 6:4|4:4 2:4 1:4 2:4|0:12 r:4",
  },
  patio: {
    clave: "C", modo: "mayor", bpm: 120, bat: "marcha", bajo: "pulso", acomp: "arpegio", lider: "1/4 pulse",
    acordes: [0, 4, 0, 4, 3, 0, 4, 0, 3, 4, 0, 5, 3, 4, 0, 0],
    mel: "0:3 0:1 4:4 4:3 4:1 5:4|4:8 1:8|1:3 1:1 4:4 4:3 4:1 3:4|2:8 0:8|3:4 5:4 7:4 5:4|4:4 2:4 0:8|1:4 2:4 3:4 4:4|0:12 r:4|" +
         "5:4 3:4 5:4 7:4|4:4 6:4 8:4 6:4|7:3 7:1 4:4 2:4 4:4|5:12 r:4|3:3 3:1 5:4 7:3 5:1 3:4|4:4 2:4 4:4 1:4|2:2 3:2 4:2 5:2 6:4 1:4|0:12 r:4",
  },
  mercado: {
    clave: "A", modo: "dorico", bpm: 100, bat: "mercado", bajo: "andante", acomp: "arpegio", lider: "double pulse",
    acordes: [0, 3, 0, 4, 5, 3, 4, 0, 5, 6, 0, 4, 3, 4, 0, 0],
    mel: "4:2 3:2 2:2 0:2 2:4 4:4|3:4 5:2 3:2 2:8|4:2 6:2 7:4 6:2 4:2 3:4|4:12 r:4|" +
         "7:4 6:2 4:2 5:4 3:4|2:2 3:2 4:4 2:4 0:4|1:4 2:4 3:2 4:2 1:4|0:12 r:4|" +
         "5:2 6:2 7:2 9:2 7:4 5:4|6:4 4:2 6:2 7:8|7:2 6:2 4:2 3:2 4:4 2:4|1:12 r:4|3:2 4:2 5:2 3:2 4:4 2:4|1:2 2:2 3:2 1:2 -1:4 1:4|2:4 3:4 1:4 -1:4|0:12 r:4",
  },
  biblioteca: {
    clave: "E", modo: "menor", bpm: 84, bat: "nada", bajo: "largo", acomp: "arpegio", lider: "rounded",
    acordes: [0, 5, 3, 4, 0, 3, 4, 0],
    mel: "7:8 6:4 4:4|5:12 r:4|3:8 4:4 5:4|4:12 r:4|7:4 9:4 8:4 7:4|5:8 3:8|4:4 3:4 2:4 1:4|0:12 r:4",
  },
  torneo: {
    clave: "E", modo: "menor", bpm: 140, bat: "rapido", bajo: "pulso", acomp: "arpegio", lider: "square",
    acordes: [0, 5, 6, 0, 0, 5, 6, 4, 3, 4, 0, 5, 3, 4, 6, 0],
    mel: "0:2 0:2 4:2 0:2 7:4 6:2 4:2|5:4 4:2 2:2 4:8|6:2 6:2 5:2 4:2 5:4 6:4|7:12 r:4|" +
         "7:2 7:2 9:2 7:2 10:4 9:2 7:2|8:4 7:2 5:2 7:8|6:2 7:2 8:2 7:2 6:4 4:4|4:12 r:4|" +
         "3:4 4:2 5:2 7:4 5:4|4:4 6:2 7:2 8:4 7:4|7:2 6:2 4:2 2:2 4:4 7:4|5:12 r:4|" +
         "5:2 6:2 7:2 8:2 10:4 8:4|7:4 8:2 9:2 11:4 9:4|8:4 7:4 6:4 5:4|7:12 r:4",
  },
  jefe: {
    clave: "C", modo: "armonico", bpm: 150, bat: "jefe", bajo: "pulso", acomp: "arpegio", lider: "sawtooth",
    acordes: [0, 5, 3, 4, 0, 5, 1, 4, 3, 4, 0, 5, 1, 4, 0, 4],
    mel: "0:2 r:2 0:2 1:2 2:4 1:2 0:2|-1:4 0:4 4:8|5:2 4:2 3:2 4:2 5:4 6:4|7:8 6:8|" +
         "7:2 r:2 7:2 8:2 9:4 8:2 7:2|6:4 5:4 4:8|3:2 4:2 5:2 3:2 2:4 1:4|-1:8 r:8|" +
         "3:2 3:2 5:2 3:2 6:4 5:2 3:2|4:2 4:2 6:2 4:2 7:4 6:2 4:2|7:2 8:2 9:2 7:2 10:4 9:4|8:8 7:8|6:2 5:2 4:2 3:2 2:4 1:4|-1:2 0:2 1:2 2:2 3:4 4:4|7:4 4:4 2:4 0:4|-1:8 r:8",
  },
  final: {
    clave: "G", modo: "mayor", bpm: 88, bat: "suave", bajo: "andante", acomp: "arpegio", lider: "triangle",
    acordes: [0, 4, 5, 3, 3, 0, 4, 0],
    mel: "4:8 5:4 4:4|2:8 1:4 2:4|0:6 2:2 4:8|3:12 r:4|5:6 4:2 3:4 2:4|4:6 2:2 0:8|1:4 2:4 3:4 1:4|0:12 r:4",
  },
  caida: {
    clave: "A", modo: "menor", bpm: 70, bat: "nada", bajo: "largo", acomp: "pad", lider: "triangle",
    acordes: [0, 3, 4, 0],
    mel: "4:8 3:4 2:4|1:8 0:8|-1:8 0:4 1:4|0:16",
  },
  vara: {
    clave: "D", modo: "lidio", bpm: 76, bat: "nada", bajo: "largo", acomp: "pad", lider: "rounded",
    acordes: [0, 1, 0, 1, 5, 1, 4, 0],
    mel: "4:8 3:4 4:4|5:12 r:4|7:6 6:2 4:8|3:16|4:4 5:4 7:4 9:4|8:8 7:8|6:4 5:4 3:4 1:4|0:16",
  },

  frontera: { // el Gran Muro: fría, de montaña, con paso de marcha
    clave: "B", modo: "dorico", bpm: 108, bat: "marcha", bajo: "pulso", acomp: "arpegio", lider: "square",
    acordes: [0, 5, 3, 4, 0, 5, 6, 4, 3, 4, 0, 5, 3, 4, 5, 0],
    mel: "0:4 2:2 3:2 4:6 3:2|2:4 0:4 -1:4 0:4|4:4 5:2 7:2 8:6 7:2|7:12 r:4|" +
         "0:4 2:2 3:2 4:6 5:2|4:4 2:4 3:4 1:4|2:2 3:2 4:4 2:4 -1:4|0:12 r:4|" +
         "7:4 9:4 10:4 9:4|7:6 5:2 4:8|5:4 7:4 8:4 7:2 5:2|4:12 r:4|" +
         "3:2 4:2 5:4 7:4 5:4|4:2 3:2 2:4 4:4 3:4|2:4 1:4 -1:4 1:4|0:12 r:4",
  },

  // ---- v0.7.1: canciones que faltaban ----
  historia: { // los diálogos entre peleas: tranquila, de cuento
    clave: "G", modo: "mayor", bpm: 92, bat: "suave", bajo: "andante", acomp: "arpegio", lider: "triangle",
    acordes: [0, 3, 4, 0, 5, 3, 4, 0],
    mel: "4:4 5:4 4:4 2:4|3:8 1:8|2:4 4:4 5:4 7:4|6:12 r:4|7:4 6:4 5:4 4:4|5:8 3:8|2:4 3:4 1:4 2:4|0:12 r:4",
  },
  creador: { // crear tu personaje: animada y alegre
    clave: "C", modo: "mayor", bpm: 132, bat: "rapido", bajo: "pulso", acomp: "arpegio", lider: "square",
    acordes: [0, 4, 5, 3, 0, 4, 3, 4],
    mel: "0:2 2:2 4:2 7:2 4:2 2:2 4:4|5:2 4:2 5:2 7:2 9:4 7:4|9:2 7:2 5:2 4:2 5:4 2:4|3:2 4:2 5:2 3:2 1:4 r:4|" +
         "0:2 2:2 4:2 7:2 9:2 7:2 9:4|11:2 9:2 7:2 9:2 7:4 4:4|5:2 4:2 3:2 4:2 5:4 6:4|7:12 r:4",
  },
  entreno: { // los entrenamientos: animada, con paso firme
    clave: "D", modo: "dorico", bpm: 126, bat: "marcha", bajo: "pulso", acomp: "arpegio", lider: "double pulse",
    acordes: [0, 6, 0, 6, 3, 4, 0, 4],
    mel: "0:2 0:2 2:2 3:2 4:4 3:4|2:2 1:2 2:2 3:2 1:8|0:2 0:2 2:2 3:2 4:4 6:4|7:8 r:8|" +
         "7:2 6:2 4:2 6:2 7:4 4:4|5:2 4:2 2:2 4:2 5:4 3:4|4:2 3:2 2:2 1:2 2:4 3:4|4:12 r:4",
  },
  prueba: { // la Prueba de Ascenso: épica
    clave: "A", modo: "menor", bpm: 128, bat: "marcha", bajo: "pulso", acomp: "arpegio", lider: "sawtooth",
    acordes: [0, 5, 6, 4, 0, 5, 3, 4],
    mel: "0:4 4:4 7:6 6:2|5:4 4:4 5:8|3:4 4:4 5:4 7:4|6:12 r:4|7:4 9:4 10:6 9:2|8:4 7:4 5:8|6:2 5:2 4:2 3:2 4:4 6:4|7:12 r:4",
  },
  recuerdo: { // el pasado del villano: triste
    clave: "E", modo: "menor", bpm: 66, bat: "nada", bajo: "largo", acomp: "pad", lider: "rounded",
    acordes: [0, 5, 3, 4],
    mel: "7:8 5:4 4:4|3:8 2:8|4:6 3:2 1:8|0:16",
  },
  camara: { // la cámara de las varas: tensa, con tic-tac
    clave: "C", modo: "armonico", bpm: 96, bat: "reloj", bajo: "pulso", acomp: "pad", lider: "sawtooth",
    acordes: [0, 0, 5, 4, 0, 1, 5, 4],
    mel: "0:4 r:4 1:4 0:4|-1:8 r:8|3:4 4:4 5:4 4:4|4:12 r:4|0:2 1:2 0:2 -1:2 0:8|1:4 2:4 3:4 1:4|5:4 4:4 3:4 2:4|1:12 r:4",
  },
  persecucion: { // persiguiendo al traidor: rápida y animada
    clave: "E", modo: "menor", bpm: 156, bat: "rapido", bajo: "pulso", acomp: "arpegio", lider: "square",
    acordes: [0, 6, 5, 4, 0, 6, 5, 4],
    mel: "0:2 2:2 3:2 4:2 7:2 4:2 3:2 2:2|6:4 5:4 4:8|5:2 4:2 3:2 2:2 3:2 4:2 5:2 3:2|4:12 r:4|" +
         "7:2 9:2 10:2 9:2 7:2 6:2 7:2 9:2|10:4 9:4 8:8|9:2 8:2 7:2 6:2 5:2 4:2 3:2 2:2|4:12 r:4",
  },

  // ---- Las 15 Magic Canes: una canción para la historia de cada una ----
  vara0: { // Valkiria del Juicio: heroica
    clave: "D", modo: "mayor", bpm: 108, bat: "marcha", bajo: "pulso", acomp: "arpegio", lider: "square",
    acordes: [0, 4, 3, 4, 0, 5, 3, 0],
    mel: "0:4 4:4 7:6 6:2|5:4 4:4 2:8|3:4 5:4 7:4 9:4|8:12 r:4|7:4 9:4 11:6 9:2|10:4 9:4 7:8|6:4 5:4 4:4 1:4|0:12 r:4",
  },
  vara1: { // Tejedor del Intervalo: un reloj
    clave: "A", modo: "menor", bpm: 90, bat: "reloj", bajo: "pulso", acomp: "arpegio", lider: "1/8 pulse",
    acordes: [0, 5, 3, 4, 0, 3, 4, 0],
    mel: "4:2 r:2 4:2 r:2 3:2 r:2 2:2 r:2|0:2 r:2 2:2 r:2 4:8|5:2 r:2 5:2 r:2 4:2 r:2 3:2 r:2|2:12 r:4|7:2 r:2 6:2 r:2 5:2 r:2 4:2 r:2|3:2 r:2 4:2 r:2 5:8|4:2 3:2 2:2 1:2 -1:4 1:4|0:12 r:4",
  },
  vara2: { // Soberana del Crepúsculo: oscura y lenta
    clave: "B", modo: "menor", bpm: 64, bat: "nada", bajo: "largo", acomp: "pad", lider: "rounded",
    acordes: [0, 5, 3, 4, 0, 5, 4, 0],
    mel: "4:8 3:8|2:12 r:4|0:6 2:2 3:8|4:16|7:8 6:4 5:4|4:8 2:8|3:4 2:4 1:4 -1:4|0:16",
  },
  vara3: { // Forjador del Núcleo: martillo y yunque
    clave: "E", modo: "armonico", bpm: 100, bat: "martillo", bajo: "pulso", acomp: "arpegio", lider: "sawtooth",
    acordes: [0, 5, 3, 4, 0, 5, 4, 0],
    mel: "0:4 0:2 1:2 2:4 0:4|-1:4 0:4 4:8|3:4 3:2 4:2 5:4 3:4|2:12 r:4|4:4 4:2 5:2 6:4 4:4|7:4 6:4 4:8|3:2 4:2 3:2 2:2 1:4 -1:4|0:12 r:4",
  },
  vara4: { // Señor de la Galerna: viento rápido
    clave: "G", modo: "dorico", bpm: 132, bat: "rapido", bajo: "pulso", acomp: "arpegio", lider: "double pulse",
    acordes: [0, 3, 6, 4, 0, 3, 4, 0],
    mel: "0:2 2:2 4:2 7:2 9:4 7:4|8:2 7:2 5:2 4:2 2:8|3:2 5:2 7:2 9:2 10:4 9:4|7:12 r:4|9:2 7:2 5:2 4:2 5:4 7:4|4:2 2:2 0:2 2:2 4:8|3:2 4:2 5:2 6:2 4:4 1:4|0:12 r:4",
  },
  vara5: { // Guardián de la Cimentación: grave y firme
    clave: "C", modo: "menor", bpm: 76, bat: "suave", bajo: "largo", acomp: "arpegio", lider: "triangle",
    acordes: [0, 5, 3, 4, 0, 3, 4, 0],
    mel: "0:8 -1:4 0:4|2:8 0:8|3:6 2:2 0:8|-1:16|0:4 2:4 3:4 4:4|5:8 4:8|3:4 2:4 1:4 -1:4|0:16",
  },
  vara6: { // Pulso del Vacío: notas sueltas en el espacio
    clave: "E", modo: "lidio", bpm: 84, bat: "nada", bajo: "largo", acomp: "pad", lider: "1/4 pulse",
    acordes: [0, 1, 0, 1, 4, 1, 4, 0],
    mel: "7:4 r:4 7:4 r:4|8:4 r:4 9:8|11:8 9:4 8:4|7:16|4:4 r:4 4:4 r:4|5:4 r:4 6:8|4:8 3:4 1:4|0:16",
  },
  vara7: { // Heraldo del Cenit: luminosa y solemne
    clave: "A", modo: "mayor", bpm: 96, bat: "suave", bajo: "andante", acomp: "arpegio", lider: "triangle",
    acordes: [0, 3, 0, 4, 5, 3, 4, 0],
    mel: "4:6 5:2 7:8|9:6 7:2 5:8|4:4 5:4 7:4 4:4|2:12 r:4|7:6 9:2 11:8|10:4 9:4 7:8|5:4 4:4 2:4 1:4|0:12 r:4",
  },
  vara8: { // Segador del Hilo: inquietante
    clave: "D", modo: "armonico", bpm: 70, bat: "nada", bajo: "largo", acomp: "pad", lider: "double saw",
    acordes: [0, 4, 5, 4, 3, 4, 4, 0],
    mel: "4:4 3:4 4:4 1:4|0:12 r:4|4:4 5:4 6:4 7:4|6:12 r:4|7:4 6:4 4:4 3:4|1:8 2:8|0:4 -1:4 -2:4 -1:4|0:16",
  },
  vara9: { // Espiral del Abismo: arpegios que giran
    clave: "F", modo: "menor", bpm: 112, bat: "suave", bajo: "pulso", acomp: "arpegio", lider: "square",
    acordes: [0, 3, 5, 4, 0, 3, 4, 0],
    mel: "0:1 2:1 4:1 7:1 4:1 2:1 0:2 r:8|3:1 5:1 7:1 10:1 7:1 5:1 3:2 r:8|4:2 3:2 2:2 1:2 0:8|-1:12 r:4|0:1 2:1 4:1 7:1 9:1 7:1 4:2 r:8|5:1 7:1 9:1 12:1 9:1 7:1 5:2 r:8|4:2 3:2 2:2 1:2 -1:4 1:4|0:12 r:4",
  },
  vara10: { // Árbol de la Renovación: tranquila, de bosque
    clave: "G", modo: "mayor", bpm: 88, bat: "suave", bajo: "andante", acomp: "arpegio", lider: "rounded",
    acordes: [0, 3, 0, 4, 0, 3, 4, 0],
    mel: "0:4 2:4 4:6 2:2|3:4 4:4 5:8|4:4 2:4 0:4 2:4|1:12 r:4|4:4 5:4 7:6 5:2|6:4 5:4 4:8|3:4 2:4 1:4 2:4|0:12 r:4",
  },
  vara11: { // Rayo de la Cumbre: eléctrica y rápida
    clave: "B", modo: "menor", bpm: 150, bat: "rapido", bajo: "pulso", acomp: "arpegio", lider: "1/8 pulse",
    acordes: [0, 5, 3, 4, 0, 5, 4, 0],
    mel: "7:2 7:2 r:2 7:2 9:2 7:2 5:4|4:2 4:2 r:2 4:2 5:2 4:2 2:4|3:2 4:2 5:2 7:2 9:2 10:2 11:4|9:12 r:4|7:2 7:2 r:2 7:2 9:2 10:2 11:4|12:2 11:2 9:2 7:2 5:8|4:2 5:2 4:2 2:2 1:4 -1:4|0:12 r:4",
  },
  vara12: { // Reflejo Astral: cada frase tiene su eco
    clave: "C", modo: "lidio", bpm: 92, bat: "nada", bajo: "largo", acomp: "arpegio", lider: "triangle",
    acordes: [0, 1, 0, 1, 5, 1, 4, 0],
    mel: "7:2 r:2 7:2 r:2 9:4 7:4|r:8 7:2 r:2 9:4|11:4 9:4 7:4 4:4|r:4 4:4 7:8|8:2 r:2 8:2 r:2 9:4 8:4|r:8 8:2 r:2 9:4|7:4 4:4 3:4 1:4|0:16",
  },
  vara13: { // Mariscal del Acero: marcha militar
    clave: "C", modo: "menor", bpm: 116, bat: "marcha", bajo: "pulso", acomp: "arpegio", lider: "square",
    acordes: [0, 5, 3, 4, 0, 5, 4, 0],
    mel: "0:3 0:1 0:4 4:4 3:4|2:3 2:1 2:4 0:8|3:3 3:1 3:4 5:4 4:4|4:12 r:4|7:3 7:1 7:4 9:4 8:4|7:3 5:1 4:4 3:8|2:4 3:4 4:4 1:4|0:12 r:4",
  },
  vara14: { // Voluntad del Linaje: himno real
    clave: "D", modo: "mayor", bpm: 100, bat: "marcha", bajo: "andante", acomp: "arpegio", lider: "1/4 pulse",
    acordes: [0, 4, 3, 4, 0, 3, 4, 0],
    mel: "0:4 4:4 4:4 5:4|7:8 4:8|5:4 7:4 9:4 7:4|4:12 r:4|7:4 9:4 11:4 9:4|12:8 11:4 9:4|7:4 5:4 4:4 1:4|0:12 r:4",
  },
  voz: { // la voz del villano en la noche: oscura y lenta
    clave: "D", modo: "armonico", bpm: 70, bat: "nada", bajo: "largo", acomp: "pad", lider: "sawtooth",
    acordes: [0, 0, 5, 4, 0, 1, 5, 4],
    mel: "0:8 r:4 1:4|0:4 -1:4 r:8|3:4 4:4 5:8|4:12 r:4|7:6 6:2 5:8|4:4 5:4 4:8|3:4 2:4 1:4 2:4|-1:12 r:4",
  },
  despedida: { // despedirte de tu familia: emotiva
    clave: "F", modo: "mayor", bpm: 78, bat: "suave", bajo: "largo", acomp: "arpegio", lider: "rounded",
    acordes: [0, 4, 5, 3, 0, 4, 3, 4],
    mel: "4:4 2:2 4:2 7:8|6:4 5:2 4:2 4:8|5:4 4:2 2:2 0:8|3:6 2:2 1:8|4:4 2:2 4:2 7:6 8:2|9:4 8:2 7:2 6:8|5:4 6:2 5:2 3:4 2:4|1:12 r:4",
  },
  juramento: { // el juramento de los ocho: solemne, sabiendo que van a la guerra (v0.7.6)
    clave: "C", modo: "menor", bpm: 84, bat: "marcha", bajo: "largo", acomp: "pad", lider: "square",
    acordes: [0, 5, 2, 6, 0, 5, 3, 4],
    mel: "4:8 3:4 4:4|5:8 4:8|2:4 4:4 7:8|6:12 r:4|7:6 6:2 5:8|5:4 4:4 3:8|3:4 4:4 5:4 6:4|7:12 r:4",
  },
  vuelo: { // volar hacia el castillo del villano: tensa y épica (v0.7.6)
    clave: "D", modo: "armonico", bpm: 120, bat: "marcha", bajo: "pulso", acomp: "arpegio", lider: "sawtooth",
    acordes: [0, 5, 3, 4, 0, 5, 6, 4],
    mel: "0:4 4:4 7:4 6:4|5:8 4:4 3:4|3:4 4:2 5:2 7:8|6:12 r:4|7:4 9:2 10:2 11:8|10:4 9:4 7:8|8:2 7:2 6:2 5:2 4:4 3:4|4:12 r:4",
  },
  castillo: { // el castillo del cielo: misteriosa
    clave: "B", modo: "menor", bpm: 100, bat: "suave", bajo: "caminata", acomp: "pad", lider: "triangle",
    acordes: [0, 5, 3, 4, 0, 5, 6, 4],
    mel: "4:4 3:4 4:2 5:2 7:4|5:8 4:4 r:4|3:4 2:4 3:2 4:2 5:4|4:12 r:4|7:4 6:4 7:2 9:2 10:4|9:8 7:4 r:4|6:4 5:4 4:4 3:4|4:12 r:4",
  },
  mano: { // pelea contra la Mano Derecha: dura y rápida
    clave: "A", modo: "armonico", bpm: 150, bat: "jefe", bajo: "pulso", acomp: "arpegio", lider: "sawtooth",
    acordes: [0, 0, 5, 4, 0, 0, 1, 4],
    mel: "0:2 0:2 7:2 0:2 6:2 0:2 5:2 4:2|3:4 4:4 0:8|5:2 5:2 7:2 5:2 4:2 3:2 2:2 1:2|-1:12 r:4|7:2 7:2 9:2 10:2 11:4 10:4|9:4 7:4 6:8|8:2 7:2 6:2 5:2 4:2 3:2 2:2 1:2|-1:8 0:8",
  },
  cima: { // la batalla final en la cima del castillo: épica, oscura y rápida
    clave: "D", modo: "armonico", bpm: 162, bat: "jefe", bajo: "pulso", acomp: "pad", lider: "sawtooth",
    acordes: [0, 5, 3, 4, 0, 5, 1, 4],
    mel: "7:4 6:2 7:2 9:4 7:4|8:6 7:2 5:8|5:2 7:2 8:2 10:2 9:4 8:4|7:2 6:2 4:4 6:8|7:4 6:2 7:2 11:4 10:4|12:6 10:2 8:8|8:2 10:2 11:2 10:2 8:2 6:2 4:2 3:2|4:4 6:4 7:8",
  },
  mano2: { // pelea contra Sorel, la Mano Izquierda: hilos que se enredan, rápida y nerviosa
    clave: "E", modo: "armonico", bpm: 144, bat: "jefe", bajo: "pulso", acomp: "arpegio", lider: "square",
    acordes: [0, 0, 3, 4, 5, 3, 1, 4],
    mel: "7:1 6:1 7:1 4:1 7:1 6:1 7:1 2:1 7:1 6:1 7:1 4:1 2:4|0:2 2:2 4:2 6:2 7:8|8:2 7:2 5:2 3:2 5:4 r:4|6:2 4:2 6:2 7:2 6:8|9:1 8:1 9:1 7:1 9:1 8:1 9:1 5:1 9:4 7:4|8:2 7:2 5:4 3:8|2:2 3:2 4:2 5:2 6:2 7:2 8:2 9:2|10:4 9:4 6:8",
  },
};

// ---------------------------------------------------------
// De aquí en adelante: convertir la descripción en una canción de BeepBox
// ---------------------------------------------------------
// v0.8.2 · los reinos (sus cinemáticas de llegada)
CANCIONES.aurenmark = { // Aurenmark: campos dorados, molinos y palacios; con aire andaluz
  clave: "E", modo: "frigio", bpm: 126, bat: "palmas", bajo: "caminata", acomp: "arpegio", lider: "square",
  acordes: [0, 6, 5, 4, 0, 6, 5, 4],
  mel: "7:2 8:2 7:2 6:2 5:4 4:4|6:4 5:2 4:2 3:4 2:4|3:2 4:2 5:2 6:2 5:4 4:4|4:12 r:4|7:2 8:2 9:2 8:2 7:4 6:4|8:4 7:2 6:2 5:4 4:4|5:2 4:2 3:2 2:2 1:4 2:4|0:12 r:4",
};

CANCIONES.valderach = { // Valderach (0.8.3): montañas, lagos y campanas; saltos grandes como un canto de montaña
  clave: "F", modo: "mayor", bpm: 112, bat: "suave", bajo: "caminata", acomp: "arpegio", lider: "triangle",
  acordes: [0, 3, 4, 0, 5, 3, 4, 0],
  mel: "0:2 4:2 7:4 4:2 7:2 9:4|8:4 7:2 5:2 3:4 r:4|4:2 6:2 8:4 6:2 8:2 11:4|9:8 7:4 r:4|5:2 7:2 9:2 12:2 11:4 9:4|8:2 7:2 5:2 3:2 5:4 7:4|6:2 8:2 11:2 9:2 8:4 6:4|7:12 r:4",
};

CANCIONES.isla = { // Isla Brumosa (0.8.4): acantilados, niebla y un baile saltarín de puerto
  clave: "D", modo: "dorico", bpm: 138, bat: "suave", bajo: "caminata", acomp: "arpegio", lider: "square",
  acordes: [0, 6, 0, 3, 0, 6, 4, 0],
  mel: "4:3 3:1 2:2 0:2 2:3 3:1 4:2 7:2|6:3 4:1 6:2 8:2 7:4 6:4|4:3 3:1 2:2 0:2 2:2 4:2 7:2 9:2|8:2 7:2 6:2 4:2 3:4 2:4|7:3 8:1 9:2 7:2 8:3 7:1 6:2 4:2|6:3 4:1 6:2 8:2 7:4 r:4|9:2 8:2 7:2 6:2 5:2 4:2 3:2 2:2|0:12 r:4",
};

CANCIONES.cenizal = { // Cenizal (0.8.6): un volcán, una bahía y una danza rápida y apasionada de calle
  clave: "A", modo: "armonico", bpm: 152, bat: "marcha", bajo: "pulso", acomp: "arpegio", lider: "sawtooth",
  acordes: [0, 3, 4, 0, 5, 3, 4, 0],
  mel: "4:2 4:2 5:2 4:2 3:2 2:2 1:2 0:2|3:4 2:2 3:2 5:4 3:4|4:2 4:2 6:2 4:2 3:2 2:2 3:2 4:2|6:8 4:4 r:4|7:2 6:2 7:2 8:2 9:4 7:4|8:2 7:2 5:2 3:2 5:4 r:4|4:2 6:2 4:2 3:2 2:2 1:2 2:2 3:2|0:12 r:4",
};

CANCIONES.mareluz = { // Mareluz (0.8.7): puerto caribeño, calles de piedra y música en cada esquina; alegre y saltarina
  clave: "C", modo: "mayor", bpm: 138, bat: "marcha", bajo: "pulso", acomp: "arpegio", lider: "square",
  acordes: [0, 4, 3, 4, 0, 4, 3, 0],
  mel: "4:2 r:1 4:1 5:2 4:2 2:3 0:1 2:2 4:2|6:3 5:1 4:2 2:2 4:4 r:4|5:2 r:1 5:1 6:2 5:2 3:3 1:1 3:2 5:2|4:3 3:1 2:2 1:2 2:4 r:4|7:2 r:1 7:1 8:2 7:2 6:3 4:1 6:2 7:2|8:3 7:1 6:2 4:2 6:4 r:4|5:2 6:2 5:2 3:2 4:2 5:2 4:2 2:2|0:12 r:4",
};

const pat = (lista) => ({notes: lista.map(([t, d, p, v = 80]) => ({pitches: Array.isArray(p) ? p : [p],
  points: [{tick: t, pitchBend: 0, volume: v}, {tick: t + d, pitchBend: 0, volume: Math.max(0, v - 30)}]}))});
const uniq = (arr) => { const pats = [], seq = []; for (const p of arr) { const k = JSON.stringify(p); let i = pats.findIndex(q => JSON.stringify(q) === k); if (i < 0) { pats.push(p); i = pats.length - 1; } seq.push(i + 1); } return {pats, seq}; };
const canal = (tipo, inst, lista, oct) => { const {pats, seq} = uniq(lista); return {type: tipo, instruments: [inst], patterns: pats, sequence: seq, octaveScrollBar: oct}; };
const base = {volume: 80, eqFilter: [], effects: [], fadeInSeconds: 0, fadeOutTicks: -1, unison: "none", envelopes: []};

function crear(nombre, c) {
  const esc = MODOS[c.modo];
  const nota = (g) => { const o = Math.floor(g / 7); const k = ((g % 7) + 7) % 7; return esc[k] + 12 * o; };
  const triada = (r) => [nota(r), nota(r + 2), nota(r + 4)];
  const compases = c.mel.split("|");
  if (compases.length !== c.acordes.length) throw new Error(nombre + ": melodía y acordes no tienen los mismos compases");
  const mel = compases.map((txt, i) => {
    let t = 0; const notas = [];
    for (const tok of txt.trim().split(/\s+/)) {
      const [g, d, v] = tok.split(":");
      if (g !== "r") notas.push([t, +d, 36 + nota(+g), v ? +v : 80]);
      t += +d;
    }
    if (t !== 16) throw new Error(`${nombre}: el compás ${i + 1} tiene ${t} pasos (deben ser 16)`);
    return pat(notas);
  });
  const acomp = c.acordes.map(r => c.acomp === "pad" ? pat([[0, 16, triada(r).map(x => x + 24), 40]]) : pat([[0, 16, triada(r).map(x => x + 24), 45]]));
  const bajo = c.acordes.map(r => {
    const b = 12 + nota(r), q = 12 + nota(r + 4);
    if (c.bajo === "pulso") return pat([0, 2, 4, 6, 8, 10, 12, 14].map((t, k) => [t, 2, k === 4 ? q : b, k % 2 ? 60 : 75]));
    if (c.bajo === "largo") return pat([[0, 16, b, 65]]);
    return pat([[0, 3, b, 75], [4, 3, b, 60], [8, 3, q, 70], [12, 3, b, 60]]);
  });
  const bat = pat(BATERIAS[c.bat].map(([t, p, v]) => [t, 1, p, v]));
  const canales = [
    canal("pitch", {...base, type: "chip", wave: c.lider, volume: 70, effects: ["vibrato", "reverb"], vibrato: "light", reverb: 30}, mel, 3),
    canal("pitch", {...base, type: "chip", wave: c.acomp === "pad" ? "rounded" : "triangle", volume: c.acomp === "pad" ? 45 : 55,
      effects: ["chord type", "echo", "reverb"], chord: c.acomp === "pad" ? "simultaneous" : "arpeggio", echoSustain: 30, echoDelayBeats: 0.5, reverb: 45}, acomp, 3),
    canal("pitch", {...base, type: "chip", wave: "triangle", volume: 80, effects: []}, bajo, 2),
  ];
  if (c.bat !== "nada") canales.push(canal("drum", {...base, type: "noise", wave: "retro", volume: 45, effects: ["reverb"], reverb: 20}, Array(c.acordes.length).fill(bat), 0));
  const json = {format: "BeepBox", version: 9, scale: "expert", key: c.clave, introBars: 0, loopBars: c.acordes.length,
    beatsPerBar: 4, ticksPerBeat: 4, beatsPerMinute: c.bpm, layeredInstruments: false, patternInstruments: false, channels: canales};
  const song = new Song(); song.fromJsonObject(json);
  return song;
}

function guardar(nombre, song, c) {
  const synth = new Synth(song);
  const sr = synth.samplesPerSecond;
  const n = Math.ceil(sr * c.acordes.length * 4 * 60 / c.bpm);
  const L = new Float32Array(n), R = new Float32Array(n);
  synth.synthesize(L, R, n, true);
  let pico = 0; for (let i = 0; i < n; i++) pico = Math.max(pico, Math.abs(L[i]), Math.abs(R[i]));
  const g = 0.8 / pico;
  const buf = Buffer.alloc(44 + n * 4);
  buf.write("RIFF", 0); buf.writeUInt32LE(36 + n * 4, 4); buf.write("WAVEfmt ", 8); buf.writeUInt32LE(16, 16); buf.writeUInt16LE(1, 20); buf.writeUInt16LE(2, 22);
  buf.writeUInt32LE(sr, 24); buf.writeUInt32LE(sr * 4, 28); buf.writeUInt16LE(4, 32); buf.writeUInt16LE(16, 34); buf.write("data", 36); buf.writeUInt32LE(n * 4, 40);
  for (let i = 0; i < n; i++) {
    buf.writeInt16LE(Math.round(Math.max(-1, Math.min(1, L[i] * g)) * 32767), 44 + i * 4);
    buf.writeInt16LE(Math.round(Math.max(-1, Math.min(1, R[i] * g)) * 32767), 46 + i * 4);
  }
  fs.writeFileSync(nombre + ".wav", buf);
  console.log(nombre, (n / sr).toFixed(1) + " s");
}

const pedidas = process.argv.slice(2);
const enlaces = [];
for (const [nombre, c] of Object.entries(CANCIONES)) {
  if (pedidas.length && !pedidas.includes(nombre)) continue;
  const song = crear(nombre, c);
  guardar(nombre, song, c);
  enlaces.push(nombre + ": https://www.beepbox.co/#" + song.toBase64String());
}
fs.writeFileSync("enlaces.txt", enlaces.join("\n") + "\n");
