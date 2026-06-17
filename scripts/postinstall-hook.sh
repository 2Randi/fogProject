#!/usr/bin/env bash
#
# postinstall-hook.sh — Hook de personnalisation exécuté après le déploiement d'une
# image FOG (appelé automatiquement par le client FOG en fin d'imaging, ou
# manuellement pour test).
#
# Actions :
#   1. Renomme la machine à partir de son tag d'inventaire FOG (variable HOSTNAME_TAG)
#   2. Prépare la jonction au domaine Active Directory (placeholder, à compléter
#      avec les identifiants réels au moment du déploiement)
#   3. Installe/active l'agent de supervision Zabbix
#   4. Journalise l'opération pour audit
#
# Usage :
#   ./postinstall-hook.sh -t PC-COMPTA-042 [--dry-run]
#
# En production, FOG transmet le tag via une variable d'environnement
# (FOG_HOST_NAME ou équivalent selon la version) ; ce script accepte aussi -t
# pour un test manuel hors FOG.

set -uo pipefail

HOSTNAME_TAG="${FOG_HOST_NAME:-}"
DRY_RUN=0
LOGFILE="/var/log/postinstall-hook.log"

while [[ $# -gt 0 ]]; do
  case "$1" in
    -t) HOSTNAME_TAG="$2"; shift 2 ;;
    --dry-run) DRY_RUN=1; shift ;;
    *) echo "Option inconnue: $1"; exit 1 ;;
  esac
done

if [[ -z "$HOSTNAME_TAG" ]]; then
  echo "Erreur : aucun tag de hostname fourni (ni -t, ni \$FOG_HOST_NAME)."
  exit 1
fi

log() {
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOGFILE" 2>/dev/null || echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

run() {
  if [[ "$DRY_RUN" -eq 1 ]]; then
    log "[DRY-RUN] $*"
  else
    log "Exécution : $*"
    "$@"
  fi
}

log "=== Démarrage du hook post-imaging pour ${HOSTNAME_TAG} ==="

# --- 1) Renommage de la machine -------------------------------------------------

log "Étape 1/3 : renommage de la machine en '${HOSTNAME_TAG}'"
run hostnamectl set-hostname "$HOSTNAME_TAG"

if [[ -f /etc/hosts ]]; then
  if [[ "$DRY_RUN" -eq 1 ]]; then
    log "[DRY-RUN] mise à jour de /etc/hosts avec le nouveau hostname"
  else
    sed -i "s/^127\.0\.1\.1.*/127.0.1.1\t${HOSTNAME_TAG}/" /etc/hosts || true
  fi
fi

# --- 2) Préparation de la jonction au domaine (placeholder) ----------------------

log "Étape 2/3 : préparation de la jonction au domaine (placeholder)"
log "  -> À compléter avec les identifiants de jonction réels au moment du déploiement,"
log "     par ex. via 'realm join' (Linux) ou 'djoin' (Windows, jonction hors ligne)."
run echo "realm join --user=join-domain-svc DOMAIN.EXAMPLE.LOCAL  # placeholder, non exécuté par défaut"

# --- 3) Activation de l'agent de supervision -------------------------------------

log "Étape 3/3 : activation de l'agent de supervision Zabbix"
if command -v systemctl >/dev/null 2>&1; then
  run systemctl enable --now zabbix-agent2
else
  log "  systemctl indisponible sur cette image, étape ignorée."
fi

log "=== Hook post-imaging terminé pour ${HOSTNAME_TAG} ==="
exit 0
