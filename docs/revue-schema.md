# Revue du schéma v0.1

> Relecture du 17/12/2026 : chaque bloc est comparé au montage de référence de la fiche technique de son fabricant.
> Contrôle électrique de KiCad (ERC) : 0 erreur, 0 avertissement.

## Alimentation USB-C (J1, R1, R2, U3, C1)

| Point vérifié                                       | Référence                            | État |
| --------------------------------------------------- | ------------------------------------ | ---- |
| CC1 et CC2 tirées à la masse, chacune par sa propre résistance de 5,1 kΩ | Spécification USB Type-C (appareil alimenté par le câble) | OK |
| D+ (A6/B6) et D− (A7/B7) reliées deux à deux, pour brancher le câble dans les deux sens | Spécification USB Type-C          | OK   |
| SBU1 et SBU2 laissées libres                         | Inutiles en USB 2.0                  | OK   |
| 10 µF au maximum sur VBUS (C1)                       | La norme USB limite la capacité au branchement | OK |
| Protection USBLC6-2SC6 : I/O1 (1, 6) sur D+, I/O2 (3, 4) sur D−, VBUS (5) et GND (2) | Fiche technique ST USBLC6-2SC6 | OK |
| Blindage (SH) relié à la masse                       | Montage courant pour un boîtier plastique | OK |

## Régulateur 3,3 V (U1, C2)

| Point vérifié                                       | Référence                            | État |
| --------------------------------------------------- | ------------------------------------ | ---- |
| Brochage du SOT-23-5 : VIN 1, GND 2, EN 3, NC 4, VOUT 5 | Fiche technique Diodes AP2112      | OK   |
| EN relié à VIN : toujours allumé                     | Fiche technique AP2112               | OK   |
| Condensateurs céramiques d'au moins 1 µF en entrée et en sortie (10 µF posés) | Fiche technique AP2112 | OK |
| 600 mA disponibles, contre environ 350 mA en pointe pour le Wi-Fi de l'ESP32-C3 | Fiche technique ESP32-C3 | OK |
| Chute de tension de 250 mV à 600 mA : 5 V en entrée suffisent | Fiche technique AP2112      | OK   |

## Module ESP32-C3-WROOM-02 (U2)

| Point vérifié                                       | Référence                            | État |
| --------------------------------------------------- | ------------------------------------ | ---- |
| EN : 10 kΩ vers le 3,3 V et 1 µF vers la masse, pour un démarrage propre | Guide de conception matérielle Espressif | OK |
| 100 nF (C3) au plus près de la broche 3V3, avec C2 (10 µF) à proximité | Fiche technique du module | OK, à placer sur le PCB |
| IO9 (BOOT) : 10 kΩ vers le 3,3 V et bouton vers la masse | Broche de configuration : 0 au démarrage = mode programmation | OK |
| IO8 et IO2 : 10 kΩ vers le 3,3 V                     | Broches de configuration : doivent être à 1 au démarrage | OK |
| USB natif : IO18 = D−, IO19 = D+                     | Fiche technique ESP32-C3             | OK   |
| Port série IO20 (RX) et IO21 (TX) sur des points de mesure | Débogage en secours          | OK   |
| IO0, IO6 et IO7 libres, marquées « non connectées »  | —                                    | OK   |

## Accéléromètre LIS3DH (U4, C5, C6, R7, R8)

| Point vérifié                                       | Référence                            | État |
| --------------------------------------------------- | ------------------------------------ | ---- |
| VDD et VDD_IO à 3,3 V (plage de 1,71 à 3,6 V)        | Fiche technique ST LIS3DH            | OK   |
| 100 nF et 10 µF près de VDD                          | Schéma d'application ST              | OK, à placer sur le PCB |
| CS à 1 : mode I2C                                    | Fiche technique ST LIS3DH            | OK   |
| SA0 (SDO) à la masse : adresse I2C 0x18              | Fiche technique ST LIS3DH            | OK   |
| Résistances de tirage I2C de 4,7 kΩ sur SDA et SCL   | Usage courant pour I2C à 3,3 V       | OK   |
| Broches 10 et 12 à la masse, ADC1 à ADC3 libres      | Fiche technique ST LIS3DH            | OK   |
| INT1 sur IO3 et INT2 sur IO1 : broches capables de réveiller l'ESP32-C3 | Fiche technique ESP32-C3 (GPIO0 à GPIO5) | OK, pour la v2 batterie |

## Correction faite pendant la revue

- **LED D1 et résistance R9**
  - Une LED verte classique chute d'environ 3 V. Avec 3,3 V et 1 kΩ, il ne passait que 0,3 mA, et la LED aurait été à peine visible.
  - Remplacée par une LED jaune-vert, qui chute d'environ 2 V, avec une résistance de 680 Ω : environ 2 mA, bien visible.

## Points d'attention pour le PCB

- **Antenne de l'ESP32-C3-WROOM-02**
  - Elle doit dépasser du bord de la carte, ou se trouver au-dessus d'une zone sans cuivre.
  - Aucun composant ni piste à proximité.
  - L'aimant du boîtier doit en être éloigné.
- **Lignes USB D+ et D−** : courtes, parallèles et de même longueur, avec la protection U3 juste derrière le connecteur.
- **Condensateurs de découplage** (C3, C5) : au plus près des broches d'alimentation.
- **Accéléromètre** : sur une zone rigide de la carte, près de la fixation, pour bien sentir les vibrations.
- **Tous les composants sur la face avant**, pour la soudure à la plaque chauffante.
