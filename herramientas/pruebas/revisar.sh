#!/bin/bash
# Arranca el juego de Android unos segundos sin pantalla y muestra errores de código.
# Uso (desde la raíz del repositorio): bash herramientas/pruebas/revisar.sh
# Es normal ver una sola línea "1 ERROR: 2 resources still in use": es de Godot al cerrar.
GODOT=${GODOT:-godot}
cd "$(dirname "$0")/../../pelea-android"
timeout 60 $GODOT --headless --path . --quit-after 120 2>&1 | grep -E "ERROR|Parse|Compile" | sort | uniq -c | head
echo "revisión terminada"
