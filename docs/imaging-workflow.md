# Workflow de déploiement d'image (FOG)

## Vue d'ensemble

```mermaid
sequenceDiagram
    participant PC as Poste client (PXE)
    participant DHCP as Serveur DHCP
    participant FOG as Serveur FOG
    participant Hook as postinstall-hook.sh

    PC->>DHCP: DHCPDISCOVER
    DHCP-->>PC: DHCPOFFER (next-server = FOG, filename = bootloader PXE)
    PC->>FOG: Requête TFTP du bootloader (undionly.kpxe / iPXE)
    FOG-->>PC: Bootloader, puis menu de démarrage FOG
    PC->>FOG: Sélection de la tâche d'imaging (capture ou déploiement)
    FOG-->>PC: Image disque (multicast ou unicast selon la charge)
    Note over PC: Redémarrage après imaging
    PC->>Hook: Exécution du hook post-imaging (au premier boot)
    Hook->>Hook: Renommage, préparation jonction domaine, agent supervision
```

## Étapes manuelles (préparation d'une image de référence)

1. Installer l'OS de référence sur une VM/machine modèle, appliquer toutes les
   mises à jour, désinstaller les logiciels non désirés.
2. Généraliser l'image (`sysprep /generalize /oobe /shutdown` côté Windows, ou
   nettoyage des identifiants machine côté Linux : `/etc/machine-id`, clés SSH host).
3. Démarrer la machine modèle en PXE et lancer une tâche de **capture** FOG.
4. Associer l'image capturée à un groupe de hosts (ex : "Postes-Comptabilite").

## Déploiement en masse

1. Enregistrer chaque future machine dans FOG (par adresse MAC), avec son
   `Host Name` cible (le tag utilisé par `postinstall-hook.sh`).
2. Planifier une tâche de déploiement groupée (`Group Deploy`) — FOG bascule
   automatiquement en multicast au-delà d'un seuil de machines simultanées, ce qui
   permet de réduire un déploiement manuel de l'ordre de 2h par poste à environ
   15 minutes en moyenne sur un parc important.
3. Démarrer les machines en PXE : elles récupèrent automatiquement leur tâche
   programmée sans intervention manuelle supplémentaire.
4. Le hook post-imaging (`scripts/postinstall-hook.sh`) s'exécute au premier
   démarrage pour personnaliser chaque machine (nom, agent de supervision, etc.).

## Réseau

Voir `config/dhcp-pxe-snippet.conf` pour la configuration DHCP/PXE nécessaire, et
penser au relais DHCP si le serveur FOG n'est pas sur le même VLAN que les postes à
imager.
