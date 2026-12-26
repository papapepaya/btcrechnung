# BTCRechnung

[![License: EUPL-1.2](https://img.shields.io/badge/License-EUPL--1.2-blue.svg)](https://joinup.ec.europa.eu/collection/eupl/eupl-text-eupl-12)

**Rechnungen & Buchhaltung für Kleinunternehmer mit Bitcoin-Zahlungsoption.**

## Features

- **Rechnungen als PDF** mit ZUGFeRD 2.2 E-Rechnung (Basic + XRechnung mit Leitweg-ID)
- **Bitcoin + Lightning** Zahlung (optional, Live-Kurs via Kraken API, BTCPay-Webhook)
- **Angebote** mit 1-Klick-Umwandlung in Rechnungen, **Kundenstamm**, **Abos**, **Mahnwesen** mit Mahn-PDF
- **EÜR-Export** als PDF oder CSV, **GoBD-Export** (ZIP), DATEV-Export (Pro)
- **Buchhaltung**: Ausgaben mit Beleg-OCR, Einnahmen, Dashboard, Bankimport (CSV/CAMT, Pro), Kassenbuch (Pro), Zeiterfassung, Anlagen mit AfA-Rechner
- **Dark Mode**
- **Passwort-Schutz** (Login-System, Rate-Limit, CSRF)
- **Self-Hosted**: Läuft lokal oder auf dem eigenen Server
- **Portable Builds**: Windows `.exe`, Linux-Binary oder Docker (`docker compose up`)

## Schnellstart

### Ausführbare Version (Windows / Linux / macOS)

1. Download der neuesten Version von [GitHub Releases](https://github.com/papapepaya/btcrechnung/releases/latest)
2. Entpacken (`BTCRechnung-windows.zip`, `-linux.tar.gz` oder `-macos.tar.gz` für Apple Silicon)
3. `BTCRechnung` doppelklicken (Windows: `BTCRechnung.exe`)
4. Browser öffnet sich automatisch unter `http://127.0.0.1:8000`
5. Passwort setzen → fertig

**macOS – einmalige Freigabe (wichtig):**

Das Binary ist nicht von Apple signiert/notariert. macOS markiert deshalb jede aus dem Internet geladene Datei mit einem „Quarantäne-Attribut", und Gatekeeper blockiert den ersten Doppelklick mit „**BTCRechnung nicht geöffnet** – Apple konnte nicht überprüfen …". Das ist **kein App-Fehler**, sondern der macOS-Sicherheitsmechanismus. Ein einziger Terminal-Befehl hebt die Blockade auf:

Terminal öffnen (Cmd+Leertaste → „Terminal" → Enter) und diesen Befehl ausführen – **den Pfad anpassen**, falls der Ordner anderswo liegt (Standard beim Doppelklick-Entpacken ist `Downloads`):

```bash
xattr -cr ~/Downloads/BTCRechnung
```

Danach auf `BTCRechnung` doppelklicken. Der Browser öffnet sich unter `http://127.0.0.1:8000` (beim ersten Start: Passwort mit mind. 8 Zeichen vergeben).

**Zwei harmlose Meldungen, die dabei erscheinen können:**

- `Not enough arguments for option -c … got 0` → Der Befehl wurde **ohne Pfad** ausgeführt. Hinten den Ordnerpfad anhängen – oder `xattr -cr ` (mit leerzeichen am Ende) tippen und den Ordner `BTCRechnung` per Mouse-Drag in das Terminal-Fenster ziehen, dann Enter.
- `xattr: No such file: …/BTCRechnung/_internal/Python` → Beim Entpacken wurden einige symlinks in `Python.framework` nicht korrekt angelegt. **Harmlos:** Die entscheidende Datei (die ausführbare `BTCRechnung`) wurde freigegeben und die App startet trotzdem.

**Wenn die App trotzdem nicht startet** (z. B. „Python.framework ist beschädigt"): einmalig sauber per `tar` entpacken (erhält symlinks) und erneut freigeben:

```bash
rm -rf ~/BTCRechnung
tar -xzf ~/Downloads/BTCRechnung-macos.tar.gz -C ~
xattr -cr ~/BTCRechnung
```

**Alltag ab sofort:** Nach der einmaligen Freigabe genügt ein Doppelklick auf `Start BTCRechnung.command` – das Skript entfernt das Quarantäne-Attribut automatisch und startet die App.

**Direkter Terminal-Start (Fallback):**
```bash
cd ~/BTCRechnung
./BTCRechnung
```

Für Beleg-OCR zusätzlich: `brew install tesseract tesseract-lang`

### Aus dem Quellcode (Linux / macOS)

Python 3.11+ wird benötigt (3.14+ ist nicht kompatibel).

```bash
git clone https://github.com/papapepaya/btcrechnung.git
cd btcrechnung
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
chmod +x start.sh
./start.sh
```

Browser: http://127.0.0.1:8000

### Per Docker

```bash
git clone https://github.com/papapepaya/btcrechnung.git
cd btcrechnung
docker compose up --build
```

Browser: http://127.0.0.1:8000 – Daten liegen in `./data/` (inkl. SQLite-DB).

## Ersteinrichtung

1. Passwort setzen (beim ersten Start)
2. **Einstellungen** → Firmenname, Adresse, Logo, Bankverbindung
3. **Bitcoin (optional):** zpub aus deiner Wallet eintragen → [Anleitung](docs/wallet-setup.md)

## Versionen

| Feature | Basic (29 €) | Pro (69 €) |
|---------|-------------|-----------|
| Rechnungen mit ZUGFeRD | ✅ (0% MwSt) | ✅ (mit MwSt) |
| Bitcoin-Zahlung | ✅ | ✅ |
| Angebote, Abos, Mahnwesen | ✅ | ✅ |
| EÜR + GoBD-Export | ✅ | ✅ |
| MwSt auf Rechnungen | ❌ | ✅ |
| Vorsteuer bei Ausgaben | ❌ | ✅ |
| UStVA | ❌ | ✅ |
| Bankimport + Kassenbuch | ❌ | ✅ |
| Audit-Log mit Prüfsummen | ❌ | ✅ |

## Bitcoin-Wallet einrichten

Für Bitcoin-Zahlungen brauchst du einen Extended Public Key (zpub):

1. Wallet erstellen ([Sparrow Wallet](https://sparrowwallet.com) empfohlen)
2. **Native SegWit** wählen
3. zpub kopieren (Settings → Script Policy → Master Public Key)
4. In BTCRechnung unter Einstellungen eintragen

Siehe [docs/wallet-setup.md](docs/wallet-setup.md) für Details.

## Tech-Stack

| Komponente | Technologie |
|-----------|-------------|
| Framework | FastAPI + Jinja2 |
| PDF | xhtml2pdf |
| ZUGFeRD | factur-x v1.10 |
| QR-Codes | qrcode + Pillow |
| Bitcoin | bip-utils, Kraken API, Blockstream API, BTCPay-Webhook |
| Daten | SQLite (WAL, lokal, mit JSON-Migration) |
| Build | PyInstaller (Windows + Linux), Docker |

## Lizenz

**European Union Public Licence (EUPL) 1.2** – siehe [LICENSE](LICENSE).

---

## Haftungsausschluss

Dieses Tool ist ein **Software-Produkt, keine Steuerberatung**. Wir übernehmen keine Verantwortung für die steuerrechtliche Konformität deiner Buchhaltung, Rechnungen oder EÜR. Für steuerliche Fragen empfehlen wir die Prüfung durch einen Steuerberater. Die Software wird ohne Gewährleistung bereitgestellt.
