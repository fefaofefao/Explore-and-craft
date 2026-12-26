#!/bin/bash
# simula carreiras: um processo por perfil. uso: tools/economia.sh [carreiras]
cd "$(dirname "$0")/.."
for i in 0 1 2 3 4; do timeout 100 godot --headless --path . res://tests/economia.tscn -- ${1:-3} $i $2 2>&1 | grep -E "mediana|carro/|ERROR" | cut -c1-240 > /tmp/eco_$i & done; wait; cat /tmp/eco_?
