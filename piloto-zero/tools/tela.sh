#!/bin/bash
# Roda uma cena com tela virtual: tools/tela.sh cena.tscn args...   (aborta no primeiro erro de script)
cd "$(dirname "$0")/.."; C=$1; shift; L=$(mktemp)
R=${RES:-540x1200}
setsid xvfb-run -a -s "-screen 0 ${R}x24" godot --audio-driver Dummy --fixed-fps 60 --path . --resolution $R res://tests/$C -- "$@" >$L 2>&1 &
P=$!; F=$((SECONDS+${T:-55}))
while kill -0 $P 2>/dev/null; do
  sleep .3
  if grep -qE "Parse Error|Failed to load script|SCRIPT ERROR" $L || [ $SECONDS -gt $F ]; then sleep .5; kill -- -$P 2>/dev/null; [ $SECONDS -gt $F ] && echo "TEMPO ESGOTADO"; break; fi
done
grep -vE "V-Sync|OpenGL API|^Godot|^$|set_use_vsync|godot-cpu-note" $L | head -${LIN:-30}; rm $L
