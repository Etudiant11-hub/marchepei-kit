#!/usr/bin/env bash
# Restaure la dernière sauvegarde de la base depuis restic.
# Usage : ./restaurer_base.sh <depot_restic>
set -euo pipefail
REPO="${1:?dépôt restic}"
export RESTIC_REPOSITORY="$REPO" RESTIC_PASSWORD_FILE=/root/.restic_pw
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
restic restore latest --tag base --target "$TMP"
f=$(find "$TMP" -name marchepei.sql.gz | head -1)
mariadb -e 'DROP DATABASE IF EXISTS marchepei; CREATE DATABASE marchepei CHARACTER SET utf8mb4;'
gunzip -c "$f" | mariadb marchepei
echo "Restauration terminée : $(mariadb -N marchepei -e 'SELECT COUNT(*) FROM commandes') commandes"
