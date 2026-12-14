#!/usr/bin/env bash
# Installe MariaDB, crée la base et charge le schéma (à lancer en root).
# Usage : ./installer_base.sh <hote_autorise> <mot_de_passe_base>
# Exemple : ./installer_base.sh '10.10.%' 'Secret!123'  (tout-en-un : '127.0.0.1')
set -euo pipefail
NET="${1:?réseau autorisé, ex : 10.%}"; PW="${2:?mot de passe}"
apt-get update -qq
DEBIAN_FRONTEND=noninteractive apt-get install -y -qq mariadb-server
sed -i 's/^bind-address.*/bind-address = 0.0.0.0/' /etc/mysql/mariadb.conf.d/50-server.cnf
systemctl restart mariadb
mariadb <<SQL
CREATE DATABASE IF NOT EXISTS marchepei CHARACTER SET utf8mb4;
CREATE USER IF NOT EXISTS 'marchepei'@'${NET}' IDENTIFIED BY '${PW}';
GRANT SELECT, INSERT, UPDATE, DELETE ON marchepei.* TO 'marchepei'@'${NET}';
FLUSH PRIVILEGES;
SQL
mariadb marchepei < "$(dirname "$0")/../app/schema.sql"
python3 "$(dirname "$0")/../app/generer_catalogue.py" 60000 | mariadb marchepei
echo "Base prête. Pense à filtrer le port 3306 sur pfSense."
