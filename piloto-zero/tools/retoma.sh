#!/bin/bash
# fecha o jogo à força no meio de uma corrida, abre de novo e termina (progresso em pasta à parte)
cd "$(dirname "$0")/.."; D=$(mktemp -d)
for i in 1 2; do XDG_DATA_HOME=$D timeout 80 godot --headless --fixed-fps 60 --path . res://tests/retoma.tscn -- $i 2>&1 | grep -E "MORREU|janelas|VOLTOU|RETOMA|RUIM|SCRIPT|^ +at: .*gd:"; done; rm -r "$D"
