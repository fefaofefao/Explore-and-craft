#!/bin/bash
# quatro macacos em paralelo. uso: tools/macaco.sh [toques]
cd "$(dirname "$0")/.."; D=$(mktemp -d)
for q in "1 ${1:-900} 0" "2 ${1:-900} 4" "3 ${1:-900} 12" "4 ${1:-900} 25"; do set -- $q; timeout 70 godot --headless --fixed-fps 12 --path . res://tests/macaco.tscn -- $q > $D/$1 2>&1 & done; wait
for i in 1 2 3 4; do echo "== $i"; grep "macaco ok" $D/$i || echo "NAO TERMINOU: $(grep -v "^ \|^$" $D/$i | tail -2)"; grep -A6 "ERROR" $D/$i | grep -v "still in use\|core/io/res" | awk '!s[$0]++' | head -16; done; rm -r $D
