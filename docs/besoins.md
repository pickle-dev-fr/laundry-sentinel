# Cahier des besoins : laundry-sentinel

> Version 0.6 du 18/12/2026 : la carte publie à Home Assistant, qui notifie ; détection sur moyennes d'une minute ; programme de calibration.

## 1. Contexte et objectif

Savoir quand la machine à laver a fini, sans aller vérifier.

Un petit boîtier posé sur la machine détecte les vibrations. Il publie l'état de la machine à Home Assistant, qui tourne sur le serveur de la maison. Quand le cycle est fini, Home Assistant envoie une notification sur le téléphone (ntfy).

Le projet est open source : firmware, câblage et boîtier sont publiés.

Pourquoi le faire soi-même plutôt qu'une prise connectée avec mesure de consommation ? Pour apprendre l'électronique, le firmware et la conception de boîtier. Le détecteur par vibrations a aussi un avantage : il ne touche pas au secteur.

## 2. Principe retenu

- **Détection par vibrations** avec un accéléromètre. Aucune connexion au 230 V.
- **Deux modules tout faits** reliés par des fils : une carte ESP32-C3 SuperMini et un module accéléromètre GY-521 (MPU6050).
- **Firmware ESPHome** : configuration en YAML, mise à jour par le Wi-Fi (OTA), intégration native à Home Assistant.
- **La carte ne notifie personne** : elle publie à Home Assistant l'état, le niveau de vibration et la durée du cycle. Home Assistant envoie les notifications : on change de service (ntfy ou autre) sans toucher à la carte.
- **Un programme de calibration** publie le niveau de vibration chaque seconde, pour tracer la courbe d'un cycle complet et choisir le seuil.

## 3. Exigences fonctionnelles

Priorités : **M** = indispensable (Must), **S** = important (Should), **C** = bonus (Could).

| ID   | Exigence                                                                                                            | Prio |
| ---- | ------------------------------------------------------------------------------------------------------------------- | ---- |
| F-01 | Détecter le début d'un cycle : moyenne sur 1 min au-dessus du seuil pendant des minutes consécutives (10 par défaut)  | M    |
| F-02 | Détecter la fin d'un cycle : moyenne sur 1 min sous le seuil pendant une durée réglable (1 min par défaut)            | M    |
| F-03 | Ne pas conclure à une fin pendant les pauses normales du cycle : durée de fin réglée d'après la courbe de calibration | M    |
| F-04 | Notification à la fin du cycle, envoyée par Home Assistant (ntfy ou autre), jamais par la carte                       | M    |
| F-05 | Publier à Home Assistant l'état (`arrêt`, `en marche`, `terminé`), le niveau de vibration, la durée du cycle et le temps depuis le démarrage | M    |
| F-06 | Régler les seuils et les durées depuis Home Assistant, sans reflasher                                                | S    |
| F-08 | Programme de calibration : publier le niveau de vibration chaque seconde, pour tracer la courbe d'un cycle complet     | M    |
| F-09 | LED d'état (Wi-Fi, cycle en cours, cycle terminé) : celle de la carte SuperMini                                      | S    |
| F-10 | Rappel tant que le linge n'est pas sorti (capteur de porte à aimant)                                                 | C    |
| F-11 | Fonctionner aussi sur un sèche-linge (même boîtier, autres réglages)                                                | C    |

## 4. Exigences non fonctionnelles

| ID   | Exigence                                                                                          |
| ---- | ------------------------------------------------------------------------------------------------- |
| N-01 | Aucune tension secteur : alimentation 5 V par l'USB-C de la carte SuperMini                       |
| N-02 | Fixation sans outil ni perçage : aimant dans le boîtier, posé sur le dessus ou le côté de la machine |
| N-03 | Le module accéléromètre est bloqué entre ses plots et le couvercle (picots dans ses trous, sans vis) ; le boîtier doit être bien solidaire de la machine, sinon il amortit les vibrations |
| N-04 | Supporter l'humidité d'une buanderie (boîtier fermé, pas d'exigence d'étanchéité)                   |
| N-05 | Mise à jour du firmware par le Wi-Fi (OTA)                                                         |
| N-06 | Aucun secret dans le dépôt : identifiants Wi-Fi et clé de chiffrement dans `secrets.yaml`, ignoré par git |
| N-07 | Modules achetés tout faits ; seuls les fils sont soudés, au fer                                     |
| N-08 | Coût du détecteur sous 15 € visé, frais de port et de douane compris                               |

## 5. Architecture

```
┌──────────────── Boîtier (sur la machine) ─────────────────┐
│  USB-C 5 V ─► carte ESP32-C3 SuperMini (Wi-Fi, LED, BOOT) │
│                          │ 5 fils (I²C, alimentation, INT1)│
│               module GY-521 MPU6050 (bloqué au fond)       │
└─────────────────────────────┬─────────────────────────────┘
                              │ Wi-Fi
                              ▼
                 Home Assistant (API ESPHome)
                 historique, courbes, automatisations
                              │
                              ▼
                ntfy (ou autre service) ─► téléphone
```

## 6. Choix techniques

| Bloc          | Choix                                                         | Raison                                                                    |
| ------------- | ------------------------------------------------------------- | ------------------------------------------------------------------------- |
| MCU           | Carte ESP32-C3 SuperMini (USB-C, LED et bouton BOOT intégrés) | Pas chère, petite, USB natif : flashée directement par l'USB-C            |
| Accéléromètre | Module GY-521 (MPU6050), en I2C à l'adresse 0x68              | Pris en charge par ESPHome, vendu en France (Amazon) sans frais de douane |
| Firmware      | ESPHome : `calibration.yaml` et `laundry-sentinel.yaml`       | YAML lisible, OTA, intégration Home Assistant                             |
| Boîtier       | Impression 3D (PLA ou PETG), aimant néodyme                   | Sur mesure, sans perçage                                                  |

### Câblage

![Schéma de câblage](img/cablage.png)

Aucun pont sur le module : AD0 a déjà une résistance vers la masse (adresse 0x68). Les broches XDA, XCL et AD0 restent libres. 5 fils vers la SuperMini :

| GY-521 | SuperMini | Rôle                                                      |
| ------ | --------- | --------------------------------------------------------- |
| VCC    | 3V3       | Alimentation                                              |
| GND    | GND       | Masse                                                     |
| SDA    | GPIO6     | Données I2C                                               |
| SCL    | GPIO7     | Horloge I2C                                               |
| INT    | GPIO3     | Alerte de mouvement, pour une future version sur batterie |

GPIO8 (LED de la carte) et GPIO9 (bouton BOOT) gardent leur usage d'origine.

## 7. Décisions

- **17/12/2026**
  - Alimentation USB, toujours branchée. Une version sur batterie viendra plus tard (la broche d'interruption de l'accéléromètre, sur GPIO3, pourra réveiller l'ESP32-C3).
  - Un seul bouton (BOOT) : maintenu au branchement pour le mode flash, appui long de 5 s pour redémarrer (géré par le firmware).
  - Une seule LED d'état : les états se distinguent par leur rythme de clignotement.
  - Fixation par aimant collé dans le boîtier.
- **18/12/2026**
  - Pas de carte électronique sur mesure (PCB) pour l'instant : pour un seul exemplaire, port, droits de douane et outillage la rendent bien plus chère que des modules tout faits.
  - Accéléromètre : MPU6050 (module GY-521) plutôt que LIS3DH, trouvé en France sans douane. Il consomme un peu plus, ce qui ne compte qu'en version sur batterie.
  - La carte ne parle qu'à Home Assistant : les notifications sont son affaire, pour pouvoir changer de service sans toucher à la carte.
  - Le calcul reste sur la carte (un niveau par seconde, une moyenne par minute) : envoyer les mesures brutes au serveur gaspillerait le réseau et le serveur.
  - Détection sur des moyennes d'une minute, réglée à partir de la courbe d'un cycle complet relevée par le programme de calibration.
  - Le projet KiCad est retiré du dépôt. Il reste dans l'historique git (commit `058b857`) si une série le rend rentable un jour.

Solutions écartées : le **LIS3DH** (module CJMCU-LIS3DH), seulement trouvé depuis la Chine avec frais de douane, et le **capteur de vibration à bille (SW-420)**. Le SW-420 ne donne qu'un signal tout ou rien, trop grossier pour distinguer une pause d'une vraie fin de cycle.

## 8. Algorithme de détection

1. Lire l'accéléromètre à 50 Hz.
2. Chaque seconde, calculer l'écart-type de la norme du vecteur d'accélération sur les 50 mesures : c'est le niveau sur 1 s. La gravité, constante, disparaît : il ne reste que la vibration.
3. Chaque minute, faire la moyenne des 60 niveaux sur 1 s et la comparer à deux seuils : `S_marche` pour démarrer, `S_arrêt` (plus bas) pour finir. L'écart entre les deux (hystérésis) évite les va-et-vient autour d'un seuil unique.
4. Machine à états :
   - `ARRÊT` ou `TERMINÉ` → `EN_MARCHE` : `T_début` minutes d'affilée au-dessus de `S_marche` (10 min, 0,07 m/s² par défaut).
   - `EN_MARCHE` → `TERMINÉ` : `T_fin` minutes d'affilée sous `S_arrêt` (1 min, 0,04 m/s² par défaut).
   - `TERMINÉ` reste affiché jusqu'au cycle suivant ; Home Assistant notifie au passage à `terminé`.
5. Calibration : relever la courbe d'un cycle complet avec `calibration.yaml`, puis placer les deux seuils entre le plus haut niveau à l'arrêt et le plus bas niveau en marche (moyennes sur 1 min). Premier essai : 0,03 à l'arrêt, 0,09 au plus bas en marche. Si le cycle a des pauses plus longues que `T_fin`, allonger `T_fin`.

## 9. Feuille de route

| Jalon | Contenu                                                | Sortie attendue           |
| ----- | ------------------------------------------------------ | ------------------------- |
| J0    | Cadrage (ce document)                                  | Besoins validés           |
| J1    | Commande des modules                                   | Modules reçus             |
| J2    | Boîtier 3D, dessiné pendant la livraison               | Boîtier imprimé           |
| J3    | Firmware ESPHome (calibration et détection)            | Firmware prêt à flasher   |
| J4    | Câblage, premier flash, essais                         | Détecteur fonctionnel     |
| J5    | Home Assistant sur le serveur, appareil ajouté         | Mesures enregistrées      |
| J6    | Calibration : courbe d'un cycle complet, puis seuil    | Seuils fiables            |
| J7    | Automatisation de notification (ntfy) dans Home Assistant | Notification à la fin du cycle |

## 10. Questions ouvertes

- Où est la machine : le dessus est-il accessible ? Est-il en métal, pour l'aimant ?
- Y a-t-il une prise ou un chargeur USB à proximité ?
- Le Wi-Fi capte-t-il bien à cet endroit (buanderie, cave) ?
- Faut-il aussi gérer un sèche-linge (F-11) ?
- Le modèle de l'imprimante 3D, pour affiner les tolérances.
