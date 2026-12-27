#!/bin/bash
# progresso salvo com o armazenamento cheio (monta uma pasta de 1 MB; precisa de root)
cd "$(dirname "$0")/.."; D=$(mktemp -d); mount -t tmpfs -o size=1m tmpfs "$D" || exit 1
XDG_DATA_HOME=$D timeout 40 godot --headless --path . res://tests/disco.tscn 2>&1 | grep -E "DISCO|SCRIPT"; umount "$D"; rmdir "$D"
