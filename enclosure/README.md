# Boîtier imprimé en 3D

Boîtier en deux pièces, `fond` et `couvercle`, décrit dans [`boitier.scad`](boitier.scad) (OpenSCAD, toutes les cotes en paramètres).

- La carte ESP32-C3 SuperMini repose sur deux barrettes, prise USB-C face à l'ouverture de la paroi. Un patin du couvercle appuie sur la prise : la carte ne bouge pas quand on branche le câble.
- Le module accéléromètre GY-521 (MPU6050) s'enfile sur deux picots par ses trous de fixation. En fermant le couvercle, deux tubes viennent le plaquer sur ses plots : il est pris en sandwich, sans vis ni colle, et démontable. Deux aimants ronds de 8 × 2 mm sont emmanchés en force par-dessous, un sous chaque carte : ils affleurent et touchent directement le métal de la machine.
- Le couvercle se clipse : quatre bossettes de sa lèvre entrent dans des rainures des grands côtés du fond. Une encoche, côté opposé à l'USB, permet de le soulever avec un tournevis. Deux trous : la LED d'état et le bouton BOOT (à presser avec un trombone).

## Cotes à mesurer à la réception des cartes

Les valeurs marquées « À MESURER » dans `boitier.scad` sont estimées :

| Paramètre                         | Quoi                                                    |
| --------------------------------- | ------------------------------------------------------- |
| `sm_e`, `usb_h`                   | Épaisseur de la SuperMini, hauteur de sa prise USB-C    |
| `led_x`, `led_y`, `boot_x`, `boot_y` | Position de la LED bleue et du bouton BOOT            |
| `acc_l`, `acc_w`                  | Longueur et largeur du module GY-521                    |
| `acc_trou_d`, `acc_trou_bord`     | Diamètre de ses trous de fixation, distance aux bords   |
| `acc_e`                           | Épaisseur de son circuit                                |

![Aperçu du boîtier assemblé](apercu.png)

## Aimants

- Logements de 8 mm pile (`aim_jeu = 0`) : les petits trous sortent un peu plus étroits à l'impression, l'aimant rentre en forçant.
- Ne pas les bloquer au fer à souder : un aimant néodyme perd de sa force au-delà d'environ 80 °C. S'ils prennent du jeu, une goutte de colle cyanoacrylate (« super glue »).
- Si un aimant ne rentre pas du tout, passer `aim_jeu` à 0,1 et réimprimer le fond.

## Fichiers STL

Le dossier [`stl/`](stl) contient `boitier.stl`, les deux pièces côte à côte pour une seule impression, et chaque pièce séparément pour en réimprimer une seule. C'est la **version d'essai v0** (fond 54,4 × 26,6 × 16 mm, couvercle 54,4 × 26,6 × 8,6 mm). Elle sert à tester le clip du couvercle et l'emmanchement des aimants ; les cotes des cartes sont encore estimées.

## Export et impression

```sh
openscad -D 'piece="fond"' -o fond.stl boitier.scad
openscad -D 'piece="couvercle"' -o couvercle.stl boitier.scad
openscad -D 'piece="plateau"' -o boitier.stl boitier.scad
```

- PLA ou PETG, couches de 0,2 mm, sans support.
- Fond posé sur sa face extérieure ; couvercle posé sur sa face extérieure, lèvre vers le haut.
- Si le couvercle se clipse trop dur ou ne tient pas, ajuster `clip_r` (saillie des bossettes, 0,6 mm par défaut).
