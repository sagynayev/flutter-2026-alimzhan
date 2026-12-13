#!/usr/bin/env sh
set -eu
cd "$(dirname "$0")/.."
if [ ! -f android/key.properties ]; then
    printf '%s\n' 'Create android/key.properties from android/key.properties.example to sign the release.' >&2
    exit 1
fi
version=$(sed -n 's/^version: //p' pubspec.yaml)
flutter build apk --release --split-per-abi --target-platform android-arm64 \
  --obfuscate --split-debug-info="build/symbols/${version}" \
  --dart-define-from-file="${1:-env/prod.json}"
