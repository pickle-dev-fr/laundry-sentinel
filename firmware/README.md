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
- **Seconde qui bouge** : niveau sur 1 s d'au moins 0,06 m/s². C'est leur nombre par minute qui sert à la détection.
- **Moyenne sur 1 min** : pour information. Elle écrase les secousses d'un lavage lent : 0,043 en marche contre 0,041 au repos.

## Calibration

1. Installer `calibration.yaml` (LED : un éclair par seconde).
2. Laisser tourner pendant un cycle complet, plus 15 min avant et après, machine à l'arrêt.
3. Enregistrer avec [`mesures/enregistrer.py`](../mesures/enregistrer.py), puis ouvrir la courbe avec [`mesures/courbes.py`](../mesures/courbes.py). La page permet d'essayer les réglages et montre les départs et les fins obtenus.
4. Choisir les réglages, installer `laundry-sentinel.yaml` et les reporter (voir ci-dessous).

`laundry-sentinel.yaml` publie aussi la vibration sur 1 s : l'enregistreur et la page marchent avec les deux programmes.

## Détection (laundry-sentinel.yaml)

Une minute est **active** si au moins 3 secondes bougent (0,06 m/s² ou plus).

- **Arrêt → en marche** : 6 minutes actives sur les 10 dernières. Un choc ou un déplacement n'en donne qu'une ou deux.
- **En marche → terminé** : 5 minutes calmes d'affilée.
- **Terminé** reste affiché jusqu'au cycle suivant.
- Réglages choisis sur un seul cycle (22/12/2026, 1 h 07), à confirmer avec d'autres programmes.

| Entité Home Assistant                    | Rôle                                                       |
| ---------------------------------------- | ---------------------------------------------------------- |
| État                                     | `arrêt`, `en marche` ou `terminé`                           |
| Vibration (moyenne 1 min)                | Niveau mesuré, mis à jour chaque minute                     |
| Durée du cycle                           | En minutes, mise à jour chaque minute pendant le cycle      |
| Secondes qui bougent                     | Nombre dans la dernière minute                             |
| Vibration (1 s)                          | Pour tracer la courbe ; désactivée par défaut dans Home Assistant |
| Seuil d'une seconde qui bouge            | 0,06 m/s² par défaut                                       |
| Secondes pour une minute active          | 3 par défaut                                               |
| Minutes actives sur 10 pour le départ    | 6 par défaut                                               |
| Minutes calmes pour la fin               | 5 par défaut                                               |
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

# Mémorise qu'un cycle est en cours : une seule notification par cycle, même si la
# carte redémarre ou si la fin tombe pendant une coupure
input_boolean:
  lessive_en_cours:
    name: "Lessive en cours"

automation:
  - alias: "Lessive : cycle démarré"
    triggers:
      - trigger: state
        entity_id: sensor.laundry_sentinel_etat
        to: "en marche"
    actions:
      - action: input_boolean.turn_on
        target:
          entity_id: input_boolean.lessive_en_cours

  - alias: "Lessive terminée"
    triggers:
      - trigger: state
        entity_id: sensor.laundry_sentinel_etat
        to: "terminé"
    conditions:
      - condition: state
        entity_id: input_boolean.lessive_en_cours
        state: "on"
    actions:
      - action: input_boolean.turn_off
        target:
          entity_id: input_boolean.lessive_en_cours
      - action: rest_command.ntfy
        data:
          titre: "Lessive terminée"
          message: "Cycle de {{ states('sensor.laundry_sentinel_duree_du_cycle') | float(0) | round | int }} min"

  - alias: "Lessive : carte injoignable"
    triggers:
      - trigger: state
        entity_id: sensor.laundry_sentinel_etat
        to: "unavailable"
        for: "00:10:00"
    actions:
      - action: rest_command.ntfy
        data:
          titre: "Détecteur de lessive"
          message: "La carte ne répond plus depuis 10 minutes"
```
