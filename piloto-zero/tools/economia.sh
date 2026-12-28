#!/bin/bash
# simula carreiras: um processo por perfil. uso: tools/economia.sh [carreiras]
cd "$(dirname "$0")/.."
D=$(mktemp -d)   # pasta própria: duas medições ao mesmo tempo não se misturam
for i in 0 1 2 3 4; do timeout 100 godot --headless --path . res://tests/economia.tscn -- ${1:-3} $i $2 2>&1 | grep -E "mediana|carro/|ERROR|liga [0-9]:" | cut -c1-240 > $D/$i & done; wait; cat $D/?; rm -r "$D"
