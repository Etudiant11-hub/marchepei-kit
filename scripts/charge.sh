#!/usr/bin/env bash
# Palier de charge avec ApacheBench : mesure débit et temps de réponse.
# Usage : ./charge.sh <url> [nb_requetes_par_palier] > resultats.csv
# Paliers de concurrence : 1 2 5 10 20 40 80
URL="${1:?url à tester}"; N="${2:-2000}"
echo "concurrence;debit_req_s;moyenne_ms;p95_ms;echecs"
for c in 1 2 5 10 20 40 80; do
  out=$(ab -q -n "$N" -c "$c" "$URL" 2>/dev/null)
  rps=$(echo "$out" | awk '/Requests per second/ {print $4}')
  moy=$(echo "$out" | awk '/Time per request/ && /mean\)/ && !/across/ {print $4; exit}')
  p95=$(echo "$out" | awk '/^  95%/ {print $2}')
  ko=$(echo "$out" | awk '/Failed requests/ {print $3}')
  echo "${c};${rps};${moy};${p95};${ko}"
  sleep 3
done
