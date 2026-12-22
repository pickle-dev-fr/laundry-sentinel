# Firmware ESPHome

Deux programmes, qui partagent [`commun.yaml`](commun.yaml) (Wi-Fi, accéléromètre, calcul du niveau de vibration, LED, bouton) :

| Fichier                                          | Rôle                                                                                       |
| ------------------------------------------------ | ------------------------------------------------------------------------------------------ |
| [`calibration.yaml`](calibration.yaml)           | Publie le niveau de vibration **chaque seconde**, sans détection : sert à tracer la courbe d'un cycle complet |
| [`laundry-sentinel.yaml`](laundry-sentinel.yaml) | Usage normal : détecte le début et la fin du cycle et publie l'état                          |

La carte ne notifie personne : elle publie tout à Home Assistant, qui envoie les notifications (ntfy ou autre). Changer de service de notification ne demande donc pas de toucher à la carte.

ESPHome lit ces fichiers sur le PC, en tire un programme C++, le compile et l'installe sur l'ESP32-C3.

## Installation

1. Copier `secrets.yaml.exemple` en `secrets.yaml` et le remplir. `secrets.yaml` n'est jamais publié.
2. Première fois : brancher la SuperMini en USB-C, puis :

   ```sh
   esphome run calibration.yaml
   ```

   Si la carte n'est pas détectée : la rebrancher en maintenant le bouton BOOT.
3. Ensuite, tout passe par le Wi-Fi : même commande, en choisissant l'adresse réseau au lieu du port USB. On passe d'un programme à l'autre de la même façon.
4. Dans Home Assistant : Paramètres → Appareils et services → ESPHome, l'appareil « Laundry Sentinel » est découvert tout seul. La clé demandée est `api_cle` de `secrets.yaml`.

## Mesure

- L'accéléromètre est lu 50 fois par seconde.
- **Niveau sur 1 s** : écart-type de la norme de l'accélération sur ces 50 mesures. La gravité, constante, disparaît : il ne reste que la vibration (m/s²).
- **Moyenne sur 1 min** : moyenne des 60 niveaux sur 1 s. C'est elle qui sert à la détection.

## Calibration

1. Installer `calibration.yaml` (LED : un éclair par seconde).
2. Laisser tourner pendant un cycle complet, plus 15 min avant et après, machine à l'arrêt.
3. Dans Home Assistant, ouvrir l'historique de « Vibration (1 s) » et de « Vibration (moyenne 1 min) » : c'est la courbe du cycle. L'historique peut aussi être téléchargé en CSV.
4. Choisir le seuil **sur la moyenne 1 min**, entre :
   - le plus haut niveau machine à l'arrêt ;
   - le plus bas niveau machine en marche, pauses comprises.
5. Vérifier sur la courbe la plus longue pause du cycle (trempage, remplissage) : la durée de calme pour la fin doit être plus longue.
6. Installer `laundry-sentinel.yaml` et régler le seuil (voir ci-dessous).

## Détection (laundry-sentinel.yaml)

Chaque minute, la moyenne sur 1 min est comparée à deux seuils (hystérésis) :

- **Arrêt → en marche** : au moins 10 minutes d'affilée au-dessus du **seuil de démarrage** (0,07 m/s²).
- **En marche → terminé** : 1 minute sous le **seuil d'arrêt** (0,04 m/s²).
- Premier essai (21/12/2026) : 0,03 m/s² machine arrêtée, 0,09 au plus bas machine en marche.
- **Terminé** reste affiché jusqu'au cycle suivant.

| Entité Home Assistant                    | Rôle                                                       |
| ---------------------------------------- | ---------------------------------------------------------- |
| État                                     | `arrêt`, `en marche` ou `terminé`                           |
| Vibration (moyenne 1 min)                | Niveau mesuré, mis à jour chaque minute                     |
| Durée du cycle                           | En minutes, mise à jour chaque minute pendant le cycle      |
| Seuil de démarrage, Seuil d'arrêt        | 0,07 et 0,04 m/s² par défaut, à affiner avec la courbe      |
| Minutes de vibration pour le démarrage   | 10 par défaut                                              |
| Minutes de calme pour la fin             | 1 par défaut                                               |
| Temps depuis le démarrage, Signal Wi-Fi  | Diagnostic                                                 |
| Mémoire libre, Cause du dernier démarrage | Diagnostic                                                |
| Historique (1 h)                         | Les 60 dernières moyennes par minute, en millièmes de m/s² ; désactivée par défaut dans Home Assistant |
| Redémarrer                               | Bouton ; ou maintenir BOOT 5 s sur la carte                 |

Les réglages se changent depuis Home Assistant ou la page web de la carte (`http://laundry-sentinel.local`), sans recompiler.

## Coupures et redémarrages

- Sans Wi-Fi ou sans Home Assistant, la carte continue à mesurer et à détecter. Elle ne redémarre pas d'elle-même pour autant.
- Elle garde en mémoire la dernière heure (60 moyennes par minute). [`mesures/enregistrer.py`](../mesures/enregistrer.py) s'en sert pour combler les trous. Cet historique est perdu au redémarrage.
- L'état et la durée du cycle sont sauvegardés en mémoire flash : après un redémarrage, le suivi reprend.

## LED

| Rythme                      | Signification      |
| --------------------------- | ------------------ |
| Clignote vite               | Pas de Wi-Fi       |
| Un éclair par seconde       | Calibration        |
| 1 s allumée, 1 s éteinte    | Cycle en cours     |
| Un éclair toutes les 2 s    | Cycle terminé      |
| Éteinte                     | Machine à l'arrêt  |

## Notification ntfy depuis Home Assistant (exemple)

Dans `configuration.yaml` de Home Assistant. Les noms d'entités sont à vérifier dans Home Assistant.

```yaml
rest_command:
  ntfy:
    url: "https://ntfy.sh"
    method: POST
    content_type: "application/json"
    payload: '{"topic": "MON-SUJET", "title": "{{ titre }}", "message": "{{ message }}"}'

automation:
  - alias: "Lessive terminée"
    triggers:
      - trigger: state
        entity_id: sensor.laundry_sentinel_etat
        to: "terminé"
    actions:
      - action: rest_command.ntfy
        data:
          titre: "Lessive terminée"
          message: "Cycle de {{ states('sensor.laundry_sentinel_duree_du_cycle') | int }} min"
```
