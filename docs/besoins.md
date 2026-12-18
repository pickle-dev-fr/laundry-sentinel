# Cahier des besoins : laundry-sentinel

> Version 0.3 du 17/12/2026 : brouillon de cadrage, à valider.

## 1. Contexte et objectif

Savoir quand la machine à laver a fini, sans aller vérifier.

Un petit boîtier posé sur la machine détecte les vibrations. Quand elles s'arrêtent pour de bon, il envoie une notification sur le téléphone (ntfy). Il s'intègre aussi à Home Assistant, qui tourne sur le serveur de la maison.

Le projet est open source : firmware, schéma, PCB et boîtier sont publiés.

Pourquoi le faire soi-même plutôt qu'une prise connectée avec mesure de consommation ? Pour apprendre l'électronique de bout en bout (schéma, PCB, firmware, boîtier). Le détecteur par vibrations a aussi un avantage : il ne touche pas au secteur.

## 2. Principe retenu

- **Détection par vibrations** avec un accéléromètre. Aucune connexion au 230 V.
- **Microcontrôleur ESP32** avec Wi-Fi intégré.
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
| F-09 | LED d'état (Wi-Fi, cycle en cours, cycle terminé)                                                                   | S    |
| F-10 | Rappel tant que le linge n'est pas sorti (prévoir un connecteur pour un capteur de porte à aimant)                   | C    |
| F-11 | Fonctionner aussi sur un sèche-linge (même boîtier, autres réglages)                                                | C    |

## 4. Exigences non fonctionnelles

| ID   | Exigence                                                                                          |
| ---- | ------------------------------------------------------------------------------------------------- |
| N-01 | Aucune tension secteur sur le PCB : alimentation 5 V par USB-C                                     |
| N-02 | Fixation sans outil ni perçage : aimants dans le boîtier, posé sur le dessus ou le côté de la machine |
| N-03 | Le boîtier doit être bien solidaire de la machine, sinon il amortit les vibrations                  |
| N-04 | Supporter l'humidité d'une buanderie (boîtier fermé, pas d'exigence d'étanchéité)                   |
| N-05 | Mise à jour du firmware par le Wi-Fi (OTA)                                                         |
| N-06 | Aucun secret dans le dépôt : identifiants Wi-Fi et topic ntfy dans `secrets.yaml`, ignoré par git  |
| N-07 | Composants disponibles chez LCSC ; PCB nu commandé chez JLCPCB ; tout soudé à la main (voir § 6 bis) |
| N-08 | Coût du boîtier assemblé sous 15 € visé (PCB compris, hors frais de port)                          |

## 5. Architecture

```
┌──────────── Boîtier (sur la machine) ────────────┐
│  USB-C 5 V ─► régulateur 3,3 V ─► ESP32 (Wi-Fi)  │
│                                   │  I²C         │
│                          accéléromètre 3 axes     │
│                     LED d'état · boutons BOOT/RESET │
└────────────────────────┬──────────────────────────┘
                         │ Wi-Fi
          ┌──────────────┴──────────────┐
          ▼                             ▼
   ntfy (ntfy.sh ou auto-hébergé)   Home Assistant (API ESPHome)
          │                             │
          ▼                             ▼
      téléphone                   automatisations futures
```

## 6. Choix techniques proposés (à valider)

| Bloc           | Proposition                                                         | Raison                                                                                                     |
| -------------- | ------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------- |
| MCU            | ESP32-C3, module ESP32-C3-WROOM-02                                  | Wi-Fi, bien pris en charge par ESPHome, pas cher. Ses pattes latérales se soudent à la main                 |
| Accéléromètre  | **LIS3DH** (LGA-16, 3 × 3 mm), en I2C à l'adresse 0x18           | Pris en charge officiellement par ESPHome, avec interruption de mouvement. BMI160 en fin de vie, MPU-6050 plus fabriqué |
| Alimentation   | USB-C 16 broches (5,1 kΩ sur CC, protection ESD USBLC6-2SC6) et LDO AP2112K-3.3 (600 mA) | Le Wi-Fi tire des pointes de courant. Éviter l'AMS1117, dont la chute de tension est trop forte                 |
| Programmation  | USB natif de l'ESP32-C3, sans puce USB-série                         | Moins de composants                                                                                        |
| Firmware       | ESPHome, avec `http_request` pour ntfy                               | YAML lisible, OTA, intégration Home Assistant                                                               |
| CAO électronique | KiCad 10, assisté par le serveur MCP KiCAD-MCP-Server             | Open source, standard du libre                                                                             |
| Boîtier        | Impression 3D, aimants néodyme                                       | Sur mesure, sans perçage                                                                                   |

## 6 quater. Décision du 18/12/2026 : v1 en modules tout faits

- La première commande d'une carte maison revient trop cher pour un seul exemplaire : port, droits de douane par catégorie, plaque chauffante.
- **Le v1 utilise donc des modules tout faits** : une carte ESP32-C3 SuperMini et un module CJMCU-LIS3DH, reliés par des fils.
- La carte KiCad (dossier `hardware/`) reste prête pour une future série ou une v2.

## 6 ter. Décisions du 17/12/2026

- v1 alimentée en USB, toujours connectée. La batterie rechargeable viendra en v2 : les interruptions du LIS3DH sont déjà sur IO3 et IO1, qui peuvent réveiller l'ESP32-C3 de son sommeil.
- Un seul bouton (BOOT, IO9) :
  - maintenu au branchement : mode flash ;
  - appui long de 5 s : redémarrage (géré par le firmware) ;
  - pour un redémarrage forcé, il suffit de débrancher.
- Une seule LED d'état : les différents états se distinguent par leur rythme de clignotement.
- Pas de connecteur supplémentaire : pas de capteur de porte en v1, donc F-10 est reporté.
- Fixation : aimant collé dans le boîtier imprimé, posé sur la machine.
- Soudure : pâte à braser, pochoir et mini plaque chauffante (refusion). Le fer sert aux retouches.
- Carte de 45 × 35 mm visée, composants sur une seule face.

## 6 bis. Contraintes de fabrication

- Pas de prototype sur breadboard : on passe directement du schéma au PCB.
- Le PCB arrive nu, et tous les CMS sont soudés à la main par quelqu'un qui débute en CMS.
- Conséquences sur le schéma :
  - passifs en boîtier 0805 au minimum ;
  - circuits à pattes visibles (SOT-23, SOT-223, SOIC) dès que possible ;
  - tous les composants d'un seul côté de la carte ;
  - points de test et connecteur de programmation accessibles.
- Le boîtier est imprimé en 3D (PLA ou PETG, buse 0,4 mm, jeu de 0,2 mm), puis livré en STL et en 3MF.
- La calibration se fait sur la carte finale, grâce aux réglages modifiables depuis Home Assistant (F-06 et F-08).

Solution écartée : le **capteur de vibration à bille (SW-420)**. Il ne donne qu'un signal tout ou rien, trop grossier pour distinguer une pause d'une vraie fin de cycle.

## 7. Algorithme de détection (première approche)

1. Lire l'accéléromètre à environ 50 Hz.
2. Toutes les 2 s, calculer l'écart-type de la norme du vecteur d'accélération. La gravité, constante, disparaît : il ne reste que la vibration.
3. Au-dessus du seuil `S_vib`, la fenêtre compte comme « vibre ».
4. Machine à états :
   - `ARRÊT` → `EN_MARCHE` : au moins 60 % de fenêtres « vibre » sur les 3 dernières minutes.
   - `EN_MARCHE` → `TERMINÉ` : aucune fenêtre « vibre » pendant `T_fin` (10 min par défaut).
   - `TERMINÉ` : envoie la notification, puis revient à `ARRÊT`. Si F-10 est en place, il attend l'ouverture de la porte.
5. Régler `S_vib` et `T_fin` avec les mesures de calibration (F-08) sur plusieurs vrais cycles.

## 8. Feuille de route

| Jalon | Contenu                                                                                                   | Sortie attendue                          |
| ----- | --------------------------------------------------------------------------------------------------------- | ---------------------------------------- |
| J0    | Cadrage (ce document)                                                                                     | Besoins validés                          |
| J1    | Schéma KiCad, avec contrôle des règles électriques (ERC)                                                   | Schéma relu                              |
| J2    | PCB, contrôle des règles de conception (DRC), fichiers de fabrication, commande JLCPCB et LCSC              | PCB et composants reçus                  |
| J3    | Firmware ESPHome et ntfy, écrit pendant la livraison                                                       | Firmware prêt à flasher                  |
| J4    | Soudure, premier flash, essais                                                                             | Carte fonctionnelle                      |
| J5    | Boîtier 3D, à partir du modèle 3D exporté par KiCad                                                        | Boîtier v1 en service                    |
| J6    | Calibration sur 3 à 5 vrais cycles                                                                         | Seuils par défaut fiables                |
| J7    | Intégration Home Assistant (quand le serveur est prêt)                                                     | Automatisations en place                 |

## 9. Questions ouvertes

- Où est la machine : le dessus est-il accessible ? Est-il en métal, pour les aimants ?
- Y a-t-il une prise ou un chargeur USB à proximité ?
- Le Wi-Fi capte-t-il bien à cet endroit (buanderie, cave) ?
- ntfy : utiliser ntfy.sh, public, ou une instance auto-hébergée sur le serveur ?
- Faut-il aussi gérer un sèche-linge (F-11) ?
- Quel matériel de soudure as-tu (flux, tresse, brucelles) ? Une plaque chauffante est-elle envisageable ?
- Le modèle de l'imprimante 3D, pour affiner les tolérances.
