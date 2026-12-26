#!/bin/bash
# BTCRechnung – Doppelklick zum Starten (macOS)
#
# Nach dem Download aus dem Internet markiert macOS die Dateien mit einem
# "Quarantäne-Attribut". Gatekeeper blockiert daraus resultierend den
# Doppelklick ("Apple konnte nicht überprüfen..." / "Python.framework ist
# beschädigt"). Dieses Skript entfernt das Attribut automatisch und startet
# dann die App.
#
# Falls macOS DIESES Skript beim ersten Doppelklick blockiert:
#   Rechtsklick auf die Datei -> "Öffnen", oder einmalig im Terminal:
#   xattr -cr  <Pfad-zum-BTCRechnung-Ordner>
# Danach klappt der Doppelklick.

cd "$(dirname "$0")" || exit 1

# Startbarkeit sicherstellen
chmod +x BTCRechnung 2>/dev/null

# Quarantäne-Attribute entfernen (ganzer Ordner, inkl. _internal/)
xattr -cr . 2>/dev/null

echo ""
echo "  BTCRechnung wird gestartet ..."
echo "  Der Browser öffnet sich in wenigen Sekunden unter:"
echo ""
echo "      http://127.0.0.1:8000"
echo ""
echo "  Dieses Fenster geöffnet lassen. Zum Beenden: Strg+C"
echo "  ------------------------------------------------------"
echo ""

./BTCRechnung

# Fenster nicht sofort schliessen (Fehlerfall anzeigen)
echo ""
read -p "BTCRechnung beendet. Enter zum Schliessen..." _