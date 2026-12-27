"""BTCRechnung – Einstiegspunkt für PyInstaller.

Startet den Server und zeigt die App in einem nativen Fenster (pywebview,
macOS). Ist pywebview nicht verfügbar (z. B. Windows/Linux), wird der
Standard-Browser geöffnet.
"""
import os
import sys
import threading
import time
import urllib.request
import webbrowser

# Bestimme den Projekt-Root
if getattr(sys, '_MEIPASS', False):
    PROJECT_ROOT = sys._MEIPASS
else:
    PROJECT_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

sys.path.insert(0, PROJECT_ROOT)

from app.main import app

URL = "http://127.0.0.1:8000"


def _run_server() -> None:
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)


def _wait_for_server(timeout: float = 60.0) -> bool:
    """Wartet, bis der Server antwortet, damit das Fenster nicht leer startet."""
    deadline = time.time() + timeout
    while time.time() < deadline:
        try:
            with urllib.request.urlopen(URL + "/health", timeout=2) as response:
                if response.status == 200:
                    return True
        except Exception:
            pass
        time.sleep(0.4)
    return False


def _show_ui(server_thread: threading.Thread) -> None:
    """App in einem nativen Fenster zeigen; Fallback: Standard-Browser."""
    try:
        import webview
        # Downloads erlauben: <a download> öffnet dann den macOS-Speicher-Dialog
        # (Standard: Downloads-Ordner). Ohne diese Einstellung werden PDFe in der
        # App nur navigiert statt heruntergeladen (Sackgasse).
        try:
            webview.settings['ALLOW_DOWNLOADS'] = True
        except Exception:
            pass
        webview.create_window(
            "BTCRechnung",
            URL,
            width=1280,
            height=880,
            min_size=(900, 600),
        )
        webview.start()  # blockiert; Fenster schließen => App endet
        return
    except Exception:
        pass
    # Fallback: Standard-Browser öffnen und Prozess am Leben halten,
    # damit der Server weiterläuft (bisheriges Verhalten).
    webbrowser.open(URL)
    try:
        server_thread.join()
    except KeyboardInterrupt:
        pass


if __name__ == "__main__":
    server = threading.Thread(target=_run_server, daemon=True)
    server.start()
    _wait_for_server()
    _show_ui(server)