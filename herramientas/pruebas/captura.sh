#!/bin/bash
# Graba cuadros PNG de una escena para mirarla. Necesita xvfb-run (pantalla virtual) en Linux.
# Uso: bash herramientas/pruebas/captura.sh MODO CUADROS [CARPETA]
# MODO es uno de los modos "--captura=" que reconoce scripts/main.gd (por ejemplo reino_cenizal, remate_duelo, escoba).
GODOT=${GODOT:-godot}
M=$1; N=$2; D=${3:-/tmp/capturas/$M}
rm -rf "$D"; mkdir -p "$D"
cd "$(dirname "$0")/../../pelea-android"
timeout 300 xvfb-run -a -s "-screen 0 1280x720x24" $GODOT --path . --rendering-driver opengl3 --resolution 640x360 --fixed-fps 30 --write-movie "$D/f.png" --quit-after $N -- --captura=$M > "$D/log.txt" 2>&1
grep -E "ERROR|SCRIPT" "$D/log.txt" | sort | uniq -c | head -5
echo "$(ls "$D" | wc -l) archivos en $D"
