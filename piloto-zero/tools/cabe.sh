#!/bin/bash
# alguma tela passa da largura do celular? quatro momentos da carreira em paralelo
cd "$(dirname "$0")/.."; D=$(mktemp -d)
for i in 0 1 2 3; do timeout 90 godot --headless --fixed-fps 60 --path . res://tests/cabe.tscn -- $i > $D/$i 2>&1 & done; wait
for i in 0 1 2 3; do grep -E "PASSA|CABE|SCRIPT|^ +at: .*gd:" $D/$i || echo "NAO TERMINOU $i"; done | sort | uniq -c | head -${LIN:-30}; rm -r "$D"
