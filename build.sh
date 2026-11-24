#!/bin/bash
set -e

echo "=== [1/3] Setting up Flutter SDK on Vercel ==="
if [ ! -d "_flutter" ]; then
  git clone https://github.com/flutter/flutter.git --depth 1 -b stable _flutter
fi

export PATH="$PATH:$(pwd)/_flutter/bin"
flutter --version

echo "=== [2/3] Getting Flutter Dependencies ==="
cd dusksense_app
flutter pub get

echo "=== [3/3] Compiling Flutter Web Release ==="
flutter build web --release --no-tree-shake-icons

echo "=== Build Complete! Output in dusksense_app/build/web ==="
