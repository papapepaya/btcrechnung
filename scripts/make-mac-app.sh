#!/bin/bash
# ============================================================================
#  BTCRechnung – macOS-Integration einrichten
# ----------------------------------------------------------------------------
#  Erstellt im BTCRechnung-Ordner eine echte "BTCRechnung.app" mit eigenem
#  Icon. Die App kann dann:
#    - in den Dock gezogen werden (manueller Start per Klick), und
#    - über  Systemeinstellungen -> Allgemein -> Anmeldeobjekte  autostarten.
#
#  Verwendung (im Terminal):
#     bash make-mac-app.sh /Pfad/zum/BTCRechnung-Ordner
#  Ohne Pfad wird ~/BTCRechnung versucht.
# ============================================================================
set -uo pipefail

INSTALL="${1:-$HOME/BTCRechnung}"
BIN="$INSTALL/BTCRechnung"
ICON="$INSTALL/_internal/app/static/icon-512.png"
if [ ! -f "$ICON" ]; then
  # Fallback: icon-512.png an anderer Stelle im Bundle suchen
  ICON="$(find "$INSTALL/_internal" -name 'icon-512.png' 2>/dev/null | head -1)"
fi

echo "=========================================================="
echo " BTCRechnung macOS-Integration"
echo " Install-Ordner: $INSTALL"
echo "=========================================================="

[ -d "$INSTALL" ] || { echo "FEHLER: Ordner '$INSTALL' existiert nicht."; exit 1; }
[ -f "$BIN" ]     || { echo "FEHLER: '$BIN' nicht gefunden. Ist das der BTCRechnung-Ordner?"; exit 1; }
[ -f "$ICON" ]    || { echo "FEHLER: Icon '$ICON' nicht gefunden."; exit 1; }

APP="$INSTALL/BTCRechnung.app"
echo "-> Erzeuge $APP ..."
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

# ---- Launcher: findet den Install-Ordner selbst (parent ODER ~/BTCRechnung) ----
cat > "$APP/Contents/MacOS/BTCRechnung" <<'LAUNCHER'
#!/bin/bash
# BTCRechnung-Launcher. Findet die Installation automatisch.
SELF="$(cd "$(dirname "$0")/../../.." 2>/dev/null && pwd)"
if [ -x "$SELF/BTCRechnung" ]; then
  INSTALL="$SELF"
elif [ -x "$HOME/BTCRechnung/BTCRechnung" ]; then
  INSTALL="$HOME/BTCRechnung"
else
  /usr/bin/osascript -e 'display dialog "BTCRechnung wurde nicht gefunden. Lege diese App in deinen BTCRechnung-Ordner (oder nach ~/BTCRechnung)." buttons {"OK"} default button "OK" with icon stop' >/dev/null 2>&1
  exit 1
fi
BIN="$INSTALL/BTCRechnung"
# Läuft BTCRechnung bereits? Dann nur die Seite öffnen (kein zweiter Server).
if /usr/sbin/lsof -iTCP:8000 -sTCP:LISTEN >/dev/null 2>&1; then
  /usr/bin/open "http://127.0.0.1:8000"
  exit 0
fi
# Gatekeeper-Quarantäne bei Bedarf entfernen
if /usr/bin/xattr -p com.apple.quarantine "$BIN" >/dev/null 2>&1; then
  /usr/bin/xattr -cr "$INSTALL" 2>/dev/null
fi
chmod +x "$BIN" 2>/dev/null
exec "$BIN" "$@"
LAUNCHER
chmod +x "$APP/Contents/MacOS/BTCRechnung"

# ---- Info.plist ----
# Version aus dem git-Tag bestimmen (in CI vorhanden), sonst Fallback.
APP_VERSION="$(git describe --tags --abbrev=0 2>/dev/null | sed 's/^v//')"
case "$APP_VERSION" in
  ''|*[!0-9.]*) APP_VERSION="1.6.4" ;;
esac
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key>              <string>BTCRechnung</string>
    <key>CFBundleDisplayName</key>       <string>BTCRechnung</string>
    <key>CFBundleIdentifier</key>        <string>de.yumi.btcrechnung</string>
    <key>CFBundleExecutable</key>        <string>BTCRechnung</string>
    <key>CFBundleIconFile</key>          <string>AppIcon</string>
    <key>CFBundlePackageType</key>       <string>APPL</string>
    <key>CFBundleVersion</key>           <string>$APP_VERSION</string>
    <key>CFBundleShortVersionString</key><string>$APP_VERSION</string>
    <key>LSMinimumSystemVersion</key>    <string>11.0</string>
    <key>NSHighResolutionCapable</key>   <true/>
</dict>
</plist>
PLIST

# ---- Icon: PNG -> ICNS (alle nötigen Größen) ----
echo "-> Erzeuge Icon (AppIcon.icns) ..."
ICONSET="$(mktemp -d)/AppIcon.iconset"
mkdir -p "$ICONSET"
for s in 16 32 128 256 512; do
  sips -z "$s" "$s"        "$ICON" --out "$ICONSET/icon_${s}x${s}.png"    >/dev/null 2>&1
  sips -z "$((s*2))" "$((s*2))"   "$ICON" --out "$ICONSET/icon_${s}x${s}@2x.png" >/dev/null 2>&1
done
iconutil -c icns "$ICONSET" -o "$APP/Contents/Resources/AppIcon.icns" 2>&1 | grep -v "^$" || true
rm -rf "$(dirname "$ICONSET")"

if [ ! -f "$APP/Contents/Resources/AppIcon.icns" ]; then
  echo "FEHLER: Icon konnte nicht erzeugt werden."; exit 1
fi

# Icon-Cache antouchen, damit das Symbol sofort sichtbar ist
touch "$APP"

echo ""
echo "=========================================================="
echo " FERTIG:  $APP"
echo "=========================================================="
echo ""
echo " Nächste Schritte:"
echo "   1) Dock:       BTCRechnung.app aus diesem Ordner in den Dock ziehen."
echo "   2) Autostart:   Systemeinstellungen -> Allgemein -> Anmeldeobjekte"
echo "                    ->  '+'  -> BTCRechnung.app auswählen."
echo "   3) Start:       Auf das Dock-Icon klicken (die App öffnet sich in einem eigenen Fenster)."
echo ""
echo " Hinweis: Beim ersten Start fragt macOS evtl. nach einem unbekannten"
echo "          Entwickler. Einmal Rechtsklick -> 'Öffnen' bestätigen."
echo "          (Das Launcher-Skript entfernt die Quarantäne sonst selbst.)"
echo ""