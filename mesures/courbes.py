#!/usr/bin/env python3
"""Page locale pour regarder les enregistrements et essayer des règles de détection.

Usage : courbes.py   puis ouvrir http://localhost:8765
Lit les fichiers .csv de ce dossier, sans jamais les modifier ni parler à la carte.
"""
import http.server
import json
import pathlib
import urllib.parse

DOSSIER = pathlib.Path(__file__).resolve().parent


class Page(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        chemin = urllib.parse.unquote(urllib.parse.urlparse(self.path).path)
        fichiers = {f.name: f for f in DOSSIER.glob("*.csv")}
        if chemin == "/":
            self.repondre((DOSSIER / "courbes.html").read_bytes(), "text/html")
        elif chemin == "/fichiers":
            noms = sorted(fichiers, key=lambda n: fichiers[n].stat().st_mtime, reverse=True)
            self.repondre(json.dumps(noms).encode(), "application/json")
        elif chemin.removeprefix("/donnees/") in fichiers:
            self.repondre(fichiers[chemin.removeprefix("/donnees/")].read_bytes(), "text/csv")
        else:
            self.send_error(404)

    def repondre(self, corps, type_):
        self.send_response(200)
        self.send_header("Content-Type", type_ + "; charset=utf-8")
        self.send_header("Content-Length", str(len(corps)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(corps)

    def log_message(self, *args):
        pass


if __name__ == "__main__":
    print("http://localhost:8765", flush=True)
    http.server.ThreadingHTTPServer(("127.0.0.1", 8765), Page).serve_forever()
