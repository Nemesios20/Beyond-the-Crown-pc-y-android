// Canción del bosque (Beyond the Crown, Android), hecha con BeepBox.
// Para usarlo: instala Node.js, luego en esta carpeta: npm install beepbox@4.2.0
// y ejecuta: VUELTAS=1 node bosque.mjs   (crea bosque.wav y muestra el enlace de beepbox.co)
import {Song, Synth} from "beepbox";
import fs from "fs";
// Notas: grado de la escala mayor -> semitonos
const G = [0,2,4,5,7,9,11];
const nota = (grado, oct=0) => { const o = Math.floor(grado/7); const g = ((grado%7)+7)%7; return G[g] + 12*(o+oct); };
// patrón a partir de lista [inicio, duración, pitches, volumen]
const pat = (lista) => ({notes: lista.map(([t,d,p,v=80]) => ({pitches: Array.isArray(p)?p:[p], points:[{tick:t,pitchBend:0,volume:v},{tick:t+d,pitchBend:0,volume:Math.max(0,v-30)}]}))});
const B = 36; // octava base melodía
// Melodía: 16 compases, 16 pasos por compás (4 tiempos x 4)
const m = (secuencia) => pat(secuencia.map(([t,d,g,v]) => [t,d,B+nota(g),v]));
const mel = [
 m([[0,4,4],[4,2,5],[6,2,4],[8,6,2],[14,2,0]]),            // 1 G
 m([[0,4,2],[4,4,4],[8,8,-2]]),                              // 2 Em
 m([[0,4,0],[4,2,2],[6,2,4],[8,4,5],[12,4,4]]),              // 3 C
 m([[0,8,1],[8,4,-1],[12,4,1]]),                             // 4 D
 m([[0,4,4],[4,2,5],[6,2,7],[8,6,9],[14,2,7]]),              // 5 G
 m([[0,4,6],[4,4,4],[8,8,2]]),                               // 6 Em
 m([[0,2,5],[2,2,4],[4,4,2],[8,4,0],[12,4,1]]),              // 7 C -> D
 m([[0,16,0,70]]),                                           // 8 G (larga)
 m([[0,2,7],[2,2,9],[4,4,7],[8,4,4],[12,4,5]]),              // 9 C
 m([[0,6,4],[6,2,2],[8,8,0]]),                               // 10 G
 m([[0,2,5],[2,2,7],[4,4,5],[8,4,2],[12,4,4]]),              // 11 Am
 m([[0,8,1],[8,8,-1,65]]),                                   // 12 D
 m([[0,4,7],[4,4,9],[8,4,11],[12,4,9]]),                     // 13 Em
 m([[0,4,7],[4,4,5],[8,8,4]]),                               // 14 C
 m([[0,4,2],[4,4,4],[8,4,5],[12,4,6]]),                      // 15 D
 m([[0,16,7,70]]),                                           // 16 G
];
// Acordes (arpegio): raíz como grado
const acordes = [0,5,3,4, 0,5,3,0, 3,0,5,4, 5,3,4,0]; // G Em C D ...
const triada = (r) => [nota(r),nota(r+2),nota(r+4)].map(x=>x+24);
const arp = acordes.map(r => pat([[0,16,triada(r),45]]));
const bajo = acordes.map(r => pat([[0,3,12+nota(r),75],[4,3,12+nota(r),60],[8,3,12+nota(r+4),70],[12,3,12+nota(r),60]]));
// Batería suave: "retro" en pasos
const bat = [pat([[0,1,3,60],[4,1,10,30],[8,1,3,50],[12,1,10,30],[14,1,10,22]])];
const uniq = (arr) => { const pats=[], seq=[]; for (const p of arr){ const k=JSON.stringify(p); let i=pats.findIndex(q=>JSON.stringify(q)===k); if(i<0){pats.push(p); i=pats.length-1;} seq.push(i+1);} return {pats, seq}; };
const canal = (tipo, inst, lista, oct) => { const {pats, seq} = uniq(lista); return {type:tipo, instruments:[inst], patterns:pats, sequence:seq, octaveScrollBar:oct}; };
const base = {volume:80, eqFilter:[], effects:[], fadeInSeconds:0, fadeOutTicks:-1, unison:"none", envelopes:[]};
const json = {
 format:"BeepBox", version:9, scale:"normal :)", key:"G", introBars:0, loopBars:16, beatsPerBar:4, ticksPerBeat:4, beatsPerMinute:104,
 layeredInstruments:false, patternInstruments:false,
 channels:[
  canal("pitch", {...base, type:"chip", wave:"1/4 pulse", volume:70, effects:["vibrato","reverb"], vibrato:"light", reverb:30}, mel, 3),
  canal("pitch", {...base, type:"chip", wave:"triangle", volume:55, effects:["chord type","echo","reverb"], chord:"arpeggio", echoSustain:30, echoDelayBeats:0.5, reverb:40}, arp, 3),
  canal("pitch", {...base, type:"chip", wave:"triangle", volume:80, effects:[]}, bajo, 2),
  canal("drum", {...base, type:"noise", wave:"retro", volume:45, effects:["reverb"], reverb:20}, Array(16).fill(bat[0]), 0),
 ],
};
const song = new Song(); song.fromJsonObject(json);
console.log("ENLACE https://www.beepbox.co/#" + song.toBase64String());
const synth = new Synth(song);
const sr = synth.samplesPerSecond;
const secs = 16*4*60/104; const vueltas = +(process.env.VUELTAS||2);
const n = Math.ceil(sr*secs*vueltas);
const L = new Float32Array(n), R = new Float32Array(n);
synth.synthesize(L, R, n, true);
const buf = Buffer.alloc(44 + n*4);
buf.write("RIFF",0); buf.writeUInt32LE(36+n*4,4); buf.write("WAVEfmt ",8); buf.writeUInt32LE(16,16); buf.writeUInt16LE(1,20); buf.writeUInt16LE(2,22);
buf.writeUInt32LE(sr,24); buf.writeUInt32LE(sr*4,28); buf.writeUInt16LE(4,32); buf.writeUInt16LE(16,34); buf.write("data",36); buf.writeUInt32LE(n*4,40);
let pico=0; for (let i=0;i<n;i++){ pico=Math.max(pico,Math.abs(L[i]),Math.abs(R[i])); }
const g = 0.8/pico;
for (let i=0;i<n;i++){ buf.writeInt16LE(Math.round(Math.max(-1,Math.min(1,L[i]*g))*32767),44+i*4); buf.writeInt16LE(Math.round(Math.max(-1,Math.min(1,R[i]*g))*32767),46+i*4); }
fs.writeFileSync("bosque.wav", buf);
console.log("sr", sr, "segundos", (n/sr).toFixed(1), "pico", pico.toFixed(3));
const back = song.toJsonObject();
console.log("CANALES", JSON.stringify(back.channels.map(c=>[c.type, c.instruments[0].wave, c.instruments[0].effects, c.patterns.length, c.sequence.join(",")])));
