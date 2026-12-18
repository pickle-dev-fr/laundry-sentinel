# Cahier des besoins : laundry-sentinel

> Version 0.5 du 18/12/2026 : v1 en modules tout faits, accéléromètre MPU6050.

## 1. Contexte et objectif

Savoir quand la machine à laver a fini, sans aller vérifier.

Un petit boîtier posé sur la machine détecte les vibrations. Quand elles s'arrêtent pour de bon, il envoie une notification sur le téléphone (ntfy). Il s'intègre aussi à Home Assistant, qui tourne sur le serveur de la maison.

Le projet est open source : firmware, câblage et boîtier sont publiés.

Pourquoi le faire soi-même plutôt qu'une prise connectée avec mesure de consommation ? Pour apprendre l'électronique, le firmware et la conception de boîtier. Le détecteur par vibrations a aussi un avantage : il ne touche pas au secteur.

## 2. Principe retenu

- **Détection par vibrations** avec un accéléromètre. Aucune connexion au 230 V.
- **Deux modules tout faits** reliés par des fils : une carte ESP32-C3 SuperMini et un module accéléromètre GY-521 (MPU6050).
- **Firmware ESPHome** : configuration en YAML, mise à jour par le Wi-Fi (OTA), intégration native à Home Assistant.
- **Notification ntfy** envoyée directement par le boîtier. Elle marche même si Home Assistant est arrêté. Le canal pourra changer plus tard.

## 3. Exigences fonctionnelles

Priorités : **M** = indispensable (Must), **S** = important (Should), **C** = bonus (Could).

| ID   | Exigence                                                                                                            | Prio |
| ---- | ------------------------------------------------------------------------------------------------------------------- | ---- |
| F-01 | Détecter le début d'un cycle : vibrations soutenues pendant une durée réglable (3 min par défaut)                     | M    |
| F-02 | Détecter la fin d'un cycle : plus aucune vibration pendant une durée réglable (10 min par défaut)                     | M    |
| F-03 | Ne pas conclure à une fin pendant les pauses normales du cycle (trempage, repos entre deux essorages)                | M    |
| F-04 | Envoyer une notification ntfy à la fin du cycle (serveur, topic et priorité réglables)                               | M    |
| F-05 | Exposer à Home Assistant l'état (`arrêt`, `en marche`, `terminé`), le niveau de vibration et la durée du cycle        | M    |
| F-06 | Régler les seuils et les durées depuis Home Assistant, sans reflasher                                                | S    |
| F-07 | Pouvoir couper la notification ntfy directe quand Home Assistant prend le relais (pas de doublon)                    | S    |
| F-08 | Mode calibration : publier le niveau de vibration brut pour régler les seuils sur sa propre machine                  | S    |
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
| N-06 | Aucun secret dans le dépôt : identifiants Wi-Fi et topic ntfy dans `secrets.yaml`, ignoré par git  |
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
               ┌──────────────┴──────────────┐
               ▼                             ▼
        ntfy (ntfy.sh ou auto-hébergé)   Home Assistant (API ESPHome)
               │                             │
               ▼                             ▼
           téléphone                   automatisations futures
```

## 6. Choix techniques

| Bloc          | Choix                                                         | Raison                                                                    |
| ------------- | ------------------------------------------------------------- | ------------------------------------------------------------------------- |
| MCU           | Carte ESP32-C3 SuperMini (USB-C, LED et bouton BOOT intégrés) | Pas chère, petite, USB natif : flashée directement par l'USB-C            |
| Accéléromètre | Module GY-521 (MPU6050), en I2C à l'adresse 0x68              | Pris en charge par ESPHome, vendu en France (Amazon) sans frais de douane |
| Firmware      | ESPHome, avec `http_request` pour ntfy                        | YAML lisible, OTA, intégration Home Assistant                             |
| Boîtier       | Impression 3D (PLA ou PETG), aimant néodyme                   | Sur mesure, sans perçage                                                  |

### Câblage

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
  - Le projet KiCad est retiré du dépôt. Il reste dans l'historique git (commit `058b857`) si une série le rend rentable un jour.

Solutions écartées : le **LIS3DH** (module CJMCU-LIS3DH), seulement trouvé depuis la Chine avec frais de douane, et le **capteur de vibration à bille (SW-420)**. Le SW-420 ne donne qu'un signal tout ou rien, trop grossier pour distinguer une pause d'une vraie fin de cycle.

## 8. Algorithme de détection (première approche)

1. Lire l'accéléromètre à environ 50 Hz.
2. Toutes les 2 s, calculer l'écart-type de la norme du vecteur d'accélération. La gravité, constante, disparaît : il ne reste que la vibration.
3. Au-dessus du seuil `S_vib`, la fenêtre compte comme « vibre ».
4. Machine à états :
   - `ARRÊT` → `EN_MARCHE` : au moins 60 % de fenêtres « vibre » sur les 3 dernières minutes.
   - `EN_MARCHE` → `TERMINÉ` : aucune fenêtre « vibre » pendant `T_fin` (10 min par défaut).
   - `TERMINÉ` : envoie la notification, puis revient à `ARRÊT`.
5. Régler `S_vib` et `T_fin` avec les mesures de calibration (F-08) sur plusieurs vrais cycles.

## 9. Feuille de route

| Jalon | Contenu                                                | Sortie attendue           |
| ----- | ------------------------------------------------------ | ------------------------- |
| J0    | Cadrage (ce document)                                  | Besoins validés           |
| J1    | Commande des modules                                   | Modules reçus             |
| J2    | Boîtier 3D, dessiné pendant la livraison               | Boîtier imprimé           |
| J3    | Firmware ESPHome et ntfy, écrit pendant la livraison   | Firmware prêt à flasher   |
| J4    | Câblage, premier flash, essais                         | Détecteur fonctionnel     |
| J5    | Calibration sur 3 à 5 vrais cycles                     | Seuils par défaut fiables |
| J6    | Intégration Home Assistant (quand le serveur est prêt) | Automatisations en place  |

## 10. Questions ouvertes

- Où est la machine : le dessus est-il accessible ? Est-il en métal, pour l'aimant ?
- Y a-t-il une prise ou un chargeur USB à proximité ?
- Le Wi-Fi capte-t-il bien à cet endroit (buanderie, cave) ?
- ntfy : utiliser ntfy.sh, public, ou une instance auto-hébergée sur le serveur ?
- Faut-il aussi gérer un sèche-linge (F-11) ?
- Le modèle de l'imprimante 3D, pour affiner les tolérances.
