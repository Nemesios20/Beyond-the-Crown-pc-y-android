#!/bin/bash
# Prueba automática: juega N historias completas solo y comprueba el orden, los jefes, los vuelos, etc.
# Uso: bash herramientas/pruebas/historias.sh 12
# Bien = 0 líneas "SCRIPT ERROR" y 24 líneas "PRUEBA ... OK".
GODOT=${GODOT:-godot}
N=${1:-12}
cd "$(dirname "$0")/../../pelea-android"
timeout 1500 $GODOT --headless --path . --fixed-fps 60 -- --prueba --historias=$N > /tmp/prueba_historias.log 2>&1
echo "SCRIPT ERROR: $(grep -c 'SCRIPT ERROR' /tmp/prueba_historias.log)"
grep -E "^PRUEBA|FALL" /tmp/prueba_historias.log
