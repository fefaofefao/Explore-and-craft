#!/bin/bash
# Confere erros de script em todo o projeto.
cd "$(dirname "$0")/.."
for f in $(find src tests tools -name '*.gd'); do
  (timeout 25 godot --headless --path . --check-only -s "res://$f" 2>&1 | grep -A1 "Parse Error" | grep -v "Identifier not found: \(Dados\|Jogo\|Som\)" | grep -B1 "at:.*$(basename $f)") &
done; wait
