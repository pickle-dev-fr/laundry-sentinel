# laundry-sentinel

*Open-source washing machine end-of-cycle detector: ESP32 + accelerometer, ESPHome, ntfy and Home Assistant.*

Détecteur de fin de cycle de machine à laver, open source. Un boîtier posé sur la machine détecte les vibrations. Il publie l'état de la machine à [Home Assistant](https://www.home-assistant.io), qui envoie une notification ([ntfy](https://ntfy.sh) ou autre) à la fin du cycle.

**État : modules commandés, boîtier v0 et firmware prêts à tester.** Voir le [cahier des besoins](docs/besoins.md).

## Contenu du dépôt

| Dossier      | Contenu                              |
| ------------ | ------------------------------------ |
| `docs/`      | Besoins, choix techniques, notes     |
| `firmware/`  | Configuration ESPHome                |
| `enclosure/` | Boîtier imprimé en 3D                |

## Licences

- Firmware et logiciel : [MIT](LICENSE-MIT)
- Matériel (câblage, boîtier) : [CERN-OHL-S v2](LICENSE-CERN-OHL-S)
