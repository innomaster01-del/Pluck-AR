#!/usr/bin/env bash
# Copies MediaPipe hand tracking into www/vendor so the app works offline.
set -euo pipefail
cd "$(dirname "$0")/.."
MP=node_modules/@mediapipe/tasks-vision
[ -d "$MP" ] || npm install --no-audit --no-fund
rm -rf www/vendor && mkdir -p www/vendor/wasm
cp "$MP/vision_bundle.mjs" www/vendor/
cp "$MP"/wasm/* www/vendor/wasm/
curl -fsSL -o www/vendor/hand_landmarker.task \
  https://storage.googleapis.com/mediapipe-models/hand_landmarker/hand_landmarker/float16/1/hand_landmarker.task
ls -la www/vendor www/vendor/wasm
