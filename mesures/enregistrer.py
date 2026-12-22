#!/usr/bin/env python3
"""Enregistre en CSV les vibrations publiées par la carte (programme de calibration).

Usage : enregistrer.py <adresse de la carte> <fichier.csv>
Se reconnecte tout seul si la carte ou le Wi-Fi coupe. Les moyennes par minute
manquées sont alors reprises de l'historique d'une heure gardé par la carte
(capteur « 1min_rattrapee », ajouté à la suite : trier par heure avant de tracer).
"""
import datetime
import json
import sys
import time
import urllib.request

CAPTEURS = {
    "sensor/Vibration (1 s)": "1s",
    "sensor/Vibration (moyenne 1 min)": "1min",
}
HISTORIQUE = "text_sensor/Historique (1 h)"


def manquantes(texte, maintenant, connues):
    """Minutes de l'historique (la dernière date de maintenant) absentes du fichier."""
    valeurs = [int(v) / 1000 for v in texte.split(",") if v]
    resultat = []
    for i, valeur in enumerate(valeurs):
        heure = maintenant - datetime.timedelta(minutes=len(valeurs) - 1 - i)
        if all(abs((heure - c).total_seconds()) > 40 for c in connues):
            resultat.append((heure, valeur))
    return resultat


def minutes_connues(fichier):
    try:
        with open(fichier) as f:
            lignes = [l.split(",") for l in f]
    except FileNotFoundError:
        return []
    return [datetime.datetime.fromisoformat(l[0]) for l in lignes if len(l) == 3 and l[1].startswith("1min")]


def main(adresse, fichier):
    connues = minutes_connues(fichier)
    with open(fichier, "a", buffering=1) as sortie:
        if sortie.tell() == 0:
            sortie.write("heure,capteur,valeur\n")
        while True:
            try:
                with urllib.request.urlopen(f"http://{adresse}/events", timeout=20) as flux:
                    print("connecté", flush=True)
                    for ligne in flux:
                        if not ligne.startswith(b"data: {"):
                            continue
                        try:
                            d = json.loads(ligne[6:])
                        except ValueError:
                            continue
                        maintenant = datetime.datetime.now()
                        # À la connexion, la carte renvoie tous les états avec leur nom :
                        # l'âge de l'historique est alors inconnu, on attend le suivant.
                        if d.get("id") == HISTORIQUE and "name" not in d:
                            for quand, valeur in manquantes(d["value"], maintenant, connues):
                                sortie.write(f"{quand.isoformat(timespec='seconds')},1min_rattrapee,{valeur}\n")
                                connues.append(quand)
                            connues = connues[-200:]
                            continue
                        capteur = CAPTEURS.get(d.get("id"))
                        if capteur and d.get("value") is not None:
                            if "name" in d:
                                continue  # valeur déjà ancienne, renvoyée à la connexion
                            heure = maintenant.isoformat(timespec="seconds")
                            sortie.write(f"{heure},{capteur},{d['value']}\n")
                            if capteur == "1min":
                                connues.append(maintenant)
            except OSError as e:
                print("coupure :", e, flush=True)
            time.sleep(3)


if __name__ == "__main__":
    main(*sys.argv[1:3])
