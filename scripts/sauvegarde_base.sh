#!/usr/bin/env bash
# Sauvegarde logique de la base puis envoi dans un dépôt restic (SFTP).
# Prérequis : restic installé, dépôt initialisé, mot de passe dans /root/.restic_pw
# Usage : ./sauvegarde_base.sh <depot_restic>   ex : sftp:sauv@10.n.5.10:/srv/restic
set -euo pipefail
REPO="${1:?dépôt restic}"
export RESTIC_REPOSITORY="$REPO" RESTIC_PASSWORD_FILE=/root/.restic_pw
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
mariadb-dump --single-transaction --routines marchepei | gzip > "$TMP/marchepei.sql.gz"
restic backup "$TMP/marchepei.sql.gz" --tag base --host marchepei-db
restic forget --tag base --keep-last 24 --keep-daily 7 --prune
echo "Sauvegarde terminée : $(date '+%F %T')"
