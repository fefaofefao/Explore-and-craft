#!/bin/bash
# Gera e confere o APK assinado com a chave de teste (não serve para a Play Store).
set -e; cd "$(dirname "$0")/.."
V=$(sed -n 's/^version\/name="\(.*\)"/\1/p' export_presets.cfg); O=dist/piloto-zero-$V.apk
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="$PWD/assinatura/debug.keystore" GODOT_ANDROID_KEYSTORE_RELEASE_USER=androiddebugkey GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD=android
mkdir -p dist; godot --headless --path . --export-release Android "$O" 2>&1 | grep -E "ERROR|WARNING|at:" || true
apksigner verify --print-certs "$O" | head -2; ls -lh "$O"
