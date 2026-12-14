#!/usr/bin/env bash
# Sonde de disponibilité : interroge une URL chaque seconde, journalise les
# changements d'état et affiche la durée d'indisponibilité (RTO mesuré).
# Usage : [CURL_OPTS=-k] ./probe.sh <url> [fichier_journal]     Arrêt : Ctrl+C
# (CURL_OPTS=-k ignore la vérification du certificat, utile avec une autorité interne)
URL="${1:?url à sonder}"; LOG="${2:-probe.log}"
etat=""; debut_panne=0; total=0
resume() { echo; echo "Indisponibilité cumulée : ${total} s (voir ${LOG})"; exit 0; }
trap resume INT TERM
while true; do
  if curl -fsS -m 2 ${CURL_OPTS:-} -o /dev/null "$URL" 2>/dev/null; then n="UP"; else n="DOWN"; fi
  t=$(date +%s)
  if [ "$n" != "$etat" ]; then
    echo "$(date '+%F %T') $n" | tee -a "$LOG"
    if [ "$n" = "DOWN" ]; then debut_panne=$t; fi
    if [ "$n" = "UP" ] && [ "$debut_panne" -gt 0 ]; then
      d=$((t - debut_panne)); total=$((total + d))
      echo "$(date '+%F %T') durée de la panne : ${d} s" | tee -a "$LOG"; debut_panne=0
    fi
    etat="$n"
  fi
  sleep 1
done
