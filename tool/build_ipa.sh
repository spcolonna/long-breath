#!/bin/bash
# IPA de tienda desde cero, verificando que cada binario sea de iPhone
# (arm64, plataforma 2). Ver ~/.claude/lecciones-app-store.md, 1.1.
set -euo pipefail
cd "$(dirname "$0")/.."
flutter clean
flutter pub get
flutter build ipa --release
IPA=build/ios/ipa/long_breath.ipa
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
unzip -q "$IPA" -d "$T"
APP=$(echo "$T"/Payload/*.app)
bad=0
check() {
  local a p
  a=$(lipo -archs "$1" | xargs)
  p=$(otool -l "$1" | awk '/LC_BUILD_VERSION/{f=1} f&&/platform/{print $2; exit}')
  echo "$(basename "$1"): $a / plataforma ${p:-?}"
  [[ "$a" == arm64 && "$p" == 2 ]] || bad=1
}
check "$APP/Runner"
for f in "$APP"/Frameworks/*.framework; do check "$f/$(basename "$f" .framework)"; done
codesign --verify --deep --strict "$APP" && echo "firma: ok"
for k in CFBundleIdentifier CFBundleShortVersionString CFBundleVersion ITSAppUsesNonExemptEncryption; do
  echo "$k: $(/usr/libexec/PlistBuddy -c "Print $k" "$APP/Info.plist")"
done
ls -lh "$IPA"
[[ $bad == 0 ]] || { echo "ERROR: hay binarios que no son de iPhone"; exit 1; }
echo "IPA lista"
