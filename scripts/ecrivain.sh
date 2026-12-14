#!/usr/bin/env bash
# Génère une commande par seconde et journalise le dernier identifiant reçu.
# Sert à mesurer la perte de données (RPO) lors d'un incident.
# Usage : [CURL_OPTS=-k] ./ecrivain.sh <url_base> [journal]    ex : CURL_OPTS=-k ./ecrivain.sh https://192.168.10.10
URL="${1:?url de base}"; LOG="${2:-ecrivain.log}"
while true; do
  r=$(curl -fsS -m 2 ${CURL_OPTS:-} -X POST -H 'Content-Type: application/json' \
      -d '{"client":"test-rpo","produit_id":3,"quantite":1}' "$URL/commande" 2>/dev/null) \
    && echo "$(date +%s) OK $r" >> "$LOG" \
    || echo "$(date +%s) ECHEC" >> "$LOG"
  sleep 1
done
