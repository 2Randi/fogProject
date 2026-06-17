# FOG Project — Automated OS Deploy

Déploiement d'image système par PXE avec FOG : configuration DHCP/PXE, workflow de
capture/déploiement en masse, et hook de personnalisation exécuté au premier
démarrage de chaque machine.

> Exemple de laboratoire (IP, VLAN génériques).

## Contenu du dépôt

```
fog-project-os-deploy/
├── config/
│   └── dhcp-pxe-snippet.conf   # configuration DHCP/PXE pointant vers le serveur FOG
├── scripts/
│   └── postinstall-hook.sh      # personnalisation post-imaging (testé en --dry-run)
└── docs/
    └── imaging-workflow.md      # workflow complet (capture, déploiement, schéma de séquence)
```

## Hook post-imaging

`postinstall-hook.sh` s'exécute au premier démarrage d'une machine fraîchement
imagée et : renomme la machine selon son tag d'inventaire FOG, prépare la jonction
au domaine (placeholder à compléter selon l'environnement), et active l'agent de
supervision Zabbix (cf. dépôt
[`monitoring`]([../](https://github.com/2Randi/monitoring.git))).

```bash
./scripts/postinstall-hook.sh -t PC-COMPTA-042 --dry-run
```

Testé en mode `--dry-run` (les actions sont journalisées mais pas exécutées),
puisqu'aucune machine FOG réelle n'est disponible dans cet environnement.

## Pourquoi PXE + multicast plutôt qu'une installation manuelle

Sur un parc de plusieurs dizaines de postes identiques, l'imagerie manuelle
(clé USB, installation poste par poste) prend facilement ~2h par machine. FOG en
mode `Group Deploy` (multicast) permet de déployer un groupe entier de machines en
parallèle pendant qu'un seul flux d'image est diffusé sur le réseau, ramenant le
temps moyen par poste à environ 15 minutes — voir le détail dans
`docs/imaging-workflow.md`.

## Réseau requis

Le serveur FOG doit être joignable en TFTP/HTTP par les postes au démarrage PXE.
Voir `config/dhcp-pxe-snippet.conf` pour le snippet DHCP correspondant, et penser au
relais DHCP (`ip helper-address` sur le switch L3) si FOG n'est pas sur le même VLAN.
