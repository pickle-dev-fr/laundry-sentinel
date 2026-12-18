# laundry-sentinel

*Open-source washing machine end-of-cycle detector: ESP32 + accelerometer, ESPHome, ntfy and Home Assistant.*

Détecteur de fin de cycle de machine à laver, open source. Un boîtier posé sur la machine détecte les vibrations. Quand le cycle est fini, il envoie une notification [ntfy](https://ntfy.sh) et remonte son état à [Home Assistant](https://www.home-assistant.io).

**État : commande des modules, boîtier en conception.** Voir le [cahier des besoins](docs/besoins.md).

## Contenu du dépôt

| Dossier      | Contenu                              |
| ------------ | ------------------------------------ |
| `docs/`      | Besoins, choix techniques, notes     |
| `firmware/`  | Configuration ESPHome                |
| `enclosure/` | Boîtier imprimé en 3D                |

## Licences

- Firmware et logiciel : [MIT](LICENSE-MIT)
- Matériel (câblage, boîtier) : [CERN-OHL-S v2](LICENSE-CERN-OHL-S)
