# Liste des composants (v0.1)

> Références fabricant (MPN) à chercher chez TME (Pologne, sans douane).
> Les modules ESP32 sont achetés en lot chez LCSC.
> Disponibilité à vérifier au moment de commander. Si une pièce manque, on prend un équivalent **de même boîtier**.

| Repère          | Qté | Composant                            | Boîtier            | Référence proposée (MPN)                  | Remarque |
| --------------- | --- | ------------------------------------ | ------------------ | ----------------------------------------- | -------- |
| U2              | 1   | Module Wi-Fi ESP32-C3, flash de 4 Mo | WROOM-02           | Espressif **ESP32-C3-WROOM-02-N4**        | LCSC C2934560, acheté en lot |
| U4              | 1   | Accéléromètre 3 axes                 | LGA-16, 3 × 3 mm   | ST **LIS3DHTR**                           | |
| U1              | 1   | Régulateur 3,3 V, 600 mA             | SOT-23-5           | Diodes **AP2112K-3.3TRG1**                | |
| U3              | 1   | Protection ESD USB                   | SOT-23-6           | ST **USBLC6-2SC6**                        | |
| J1              | 1   | Connecteur USB-C 16 broches          | Montage en surface | HRO **TYPE-C-31-M-12**                    | **À vérifier en premier** : si TME ne l'a pas, je change l'empreinte pour un modèle qu'il a |
| SW1             | 1   | Bouton poussoir 6 × 6 mm, CMS        | 6 × 6 × 4,3 mm     | C&K **PTS645SM43SMTR92 LFS**              | Tout bouton 6 × 6 CMS à 4 pattes convient |
| D1              | 1   | LED jaune-vert, tension ≈ 2 V        | 0805               | Kingbright **KPT-2012CGCK**               | Toute LED 0805 rouge, orange ou jaune-vert convient |
| R1, R2          | 2   | Résistance 5,1 kΩ 1 %                | 0805               | Yageo RC0805FR-075K1L                     | |
| R3, R4, R5, R6  | 4   | Résistance 10 kΩ 1 %                 | 0805               | Yageo RC0805FR-0710KL                     | |
| R7, R8          | 2   | Résistance 4,7 kΩ 1 %                | 0805               | Yageo RC0805FR-074K7L                     | |
| R9              | 1   | Résistance 680 Ω 1 %                 | 0805               | Yageo RC0805FR-07680RL                    | |
| C1, C2, C6      | 3   | Condensateur 10 µF, 10 V min., X5R   | 0805               | Samsung CL21A106KOQNNNE                   | |
| C3, C5          | 2   | Condensateur 100 nF, 50 V, X7R       | 0805               | Samsung CL21B104KBCNNNC                   | |
| C4              | 1   | Condensateur 1 µF, 25 V, X7R         | 0805               | Samsung CL21B105KAFNNNE                   | |
| TP1 à TP5       | —   | Points de mesure                     | —                  | —                                         | Simples pastilles du PCB, rien à acheter |

## Conseils d'achat

- **Résistances et condensateurs** : ils se vendent souvent par 10, 50 ou 100, pour quelques centimes. Prends des quantités rondes : ils serviront aux projets suivants.
- **Une marge sur les petites pièces** : 1 ou 2 accéléromètres et connecteurs USB-C en plus, au cas où l'un s'envole ou se soude mal.
- **Le plus simple pour tes futurs projets** : un assortiment de résistances et de condensateurs 0805, acheté une fois.
