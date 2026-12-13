#!/usr/bin/env bash
#
# Baut die Debug-APK der Wochenplan-App unter Linux/macOS.
# Voraussetzungen: Node.js 22+, JDK 21, Android SDK 36,
#                  Umgebungsvariable ANDROID_HOME gesetzt.
#
# Aufruf:  bash scripts/build-apk.sh
#
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

fail() {
  echo ""
  echo "FEHLER: $1"
  echo ""
  exit 1
}

echo "==> Voraussetzungen prüfen"

command -v node >/dev/null 2>&1 || fail "Node.js ist nicht installiert. Benötigt: Node 22 oder neuer."
command -v npm  >/dev/null 2>&1 || fail "npm ist nicht installiert."

NODE_MAJOR="$(node -p 'process.versions.node.split(".")[0]')"
if [ "$NODE_MAJOR" -lt 22 ]; then
  fail "Node.js 22 oder neuer wird benötigt (gefunden: $(node -v))."
fi
echo "    Node.js: $(node -v)"

command -v java >/dev/null 2>&1 || fail "Java ist nicht installiert. Benötigt: JDK 21."

# Java-Version ermitteln (akzeptiert 21 und neuer).
JAVA_RAW="$(java -version 2>&1 | head -n 1)"
JAVA_MAJOR="$(printf '%s' "$JAVA_RAW" | sed -E 's/.*version "([0-9]+).*/\1/')"
if [ -z "$JAVA_MAJOR" ] || [ "$JAVA_MAJOR" -lt 21 ]; then
  fail "JDK 21 oder neuer wird benötigt (gefunden: $JAVA_RAW)."
fi
echo "    Java: $JAVA_RAW"

if [ -z "${ANDROID_HOME:-}" ] && [ -z "${ANDROID_SDK_ROOT:-}" ]; then
  fail "ANDROID_HOME ist nicht gesetzt. Beispiel: export ANDROID_HOME=\"\$HOME/Android/Sdk\""
fi
echo "    Android SDK: ${ANDROID_HOME:-$ANDROID_SDK_ROOT}"

echo ""
echo "==> Abhängigkeiten installieren"
npm install --no-audit --no-fund

echo ""
echo "==> Web-App nach www/ kopieren"
npm run build:web

if [ ! -d "android" ]; then
  echo ""
  echo "==> Android-Projekt erzeugen (einmalig)"
  npx cap add android
fi

echo ""
echo "==> Capacitor synchronisieren"
npx cap sync android

echo ""
echo "==> Debug-APK bauen (Gradle)"
cd android
chmod +x gradlew
./gradlew assembleDebug --no-daemon
cd ..

APK="$ROOT/android/app/build/outputs/apk/debug/app-debug.apk"
[ -f "$APK" ] || fail "Der Build lief durch, aber die APK wurde nicht gefunden."

echo ""
echo "======================================================"
echo " FERTIG: $APK"
echo " Größe:  $(du -h "$APK" | cut -f1)"
echo "======================================================"
echo ""
echo "Installation auf einem angeschlossenen Gerät:"
echo "  adb install -r \"$APK\""
echo ""
