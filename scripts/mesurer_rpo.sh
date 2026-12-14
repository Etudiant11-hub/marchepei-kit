#!/usr/bin/env bash
# Compare le journal de l'écrivain avec la base restaurée ou répliquée.
# Usage : [CURL_OPTS=-k] ./mesurer_rpo.sh <journal_ecrivain> <url_base_secours>
# Affiche le RPO mesuré en nombre de commandes et en durée.
LOG="${1:?journal de ecrivain.sh}"; URL="${2:?url de la base de secours}"
dernier_ack=$(grep ' OK ' "$LOG" | tail -1 | sed -E 's/.*"commande_id":[ ]*([0-9]+).*/\1/')
ts_ack=$(grep ' OK ' "$LOG" | tail -1 | cut -d' ' -f1)
dernier_dr=$(curl -fsS -m 3 ${CURL_OPTS:-} "$URL/commandes/derniere" | sed -E 's/.*"dernier":[ ]*([0-9]+).*/\1/')
echo "Dernière commande acquittée côté client : ${dernier_ack} (à $(date -d @"$ts_ack" '+%T'))"
echo "Dernière commande présente côté secours : ${dernier_dr}"
echo "Commandes perdues : $((dernier_ack - dernier_dr))   (RPO mesuré, en nombre de commandes)"
ts_dr=$(grep "\"commande_id\":${dernier_dr}," "$LOG" | tail -1 | cut -d' ' -f1)
if [ -n "$ts_dr" ]; then
  d=$((ts_ack - ts_dr))
  echo "Dernière commande conservée émise à $(date -d @"$ts_dr" '+%T') : RPO mesuré en durée = ${d} s ($((d / 60)) min $((d % 60)) s)"
else
  echo "Commande ${dernier_dr} absente du journal : durée de RPO non calculable"
fi
