#!/usr/bin/env bash
# ===== PRAKTIKUM 12 (Kode 13.4 - Tugas Mandiri 13.5.1): SKRIP QUALITY GATE & BUILD RELEASE (macOS/Linux) =====
set -e

flutter analyze
flutter test
flutter build appbundle --release

echo "Build selesai: build/app/outputs/bundle/release/app-release.aab"
