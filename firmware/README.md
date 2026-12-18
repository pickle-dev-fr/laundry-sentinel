# Firmware ESPHome

[`laundry-sentinel.yaml`](laundry-sentinel.yaml) décrit le détecteur : ESPHome en tire un programme C++, le compile et l'installe sur l'ESP32-C3.

## Première installation (par le câble USB-C)

1. Copier `secrets.yaml.exemple` en `secrets.yaml` et le remplir (Wi-Fi, sujet ntfy, clé). `secrets.yaml` n'est jamais publié.
2. Brancher la SuperMini en USB-C, puis :

   ```sh
   esphome run laundry-sentinel.yaml
   ```

   Si la carte n'est pas détectée : la rebrancher en maintenant le bouton BOOT.
3. Les mises à jour suivantes passent par le Wi-Fi : même commande, choisir l'adresse réseau au lieu du port USB.

## Ce que publie la carte

Sur sa page web (`http://laundry-sentinel.local`) et dans Home Assistant :

| Entité                                 | Rôle                                                        |
| -------------------------------------- | ----------------------------------------------------------- |
| État                                   | `arrêt`, `en marche` ou `terminé`                            |
| Niveau de vibration                    | Écart-type de l'accélération sur 2 s (m/s²), pour calibrer   |
| Durée du dernier cycle                 | En minutes                                                  |
| Seuil de vibration                     | Au-dessus, une fenêtre de 2 s compte comme « vibre » (0,15 par défaut) |
| Durée de vibration pour le démarrage   | 3 min par défaut, dont 60 % de fenêtres qui vibrent          |
| Durée de calme pour la fin             | 10 min par défaut                                           |
| Notification ntfy                      | Interrupteur, pour laisser Home Assistant notifier à la place |
| Redémarrer                             | Bouton ; ou maintenir BOOT 5 s sur la carte                  |

## LED

| Rythme                         | Signification        |
| ------------------------------ | -------------------- |
| Clignote vite                  | Pas de Wi-Fi         |
| 1 s allumée, 1 s éteinte       | Cycle en cours       |
| Un éclair toutes les 2 s       | Cycle terminé        |
| Éteinte                        | Machine à l'arrêt    |

## Calibration

1. Machine à l'arrêt : noter le niveau de vibration (bruit de fond).
2. Pendant un lavage : noter le niveau, surtout pendant les phases calmes (trempage).
3. Régler le seuil entre les deux, depuis la page web ou Home Assistant, sans recompiler.
