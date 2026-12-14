#!/usr/bin/env python3
"""Génère le catalogue de 60 000 produits au format SQL (sortie standard).

Usage : python3 generer_catalogue.py [nombre] | mariadb marchepei
Le résultat est déterministe : tous les élèves obtiennent les mêmes données.
"""
import random
import sys

N = int(sys.argv[1]) if len(sys.argv) > 1 else 60000
random.seed(974)
BASES = ["Vanille", "Curcuma", "Piment", "Safran", "Girofle", "Cannelle", "Letchi",
         "Ananas Victoria", "Mangue", "Goyavier", "Combava", "Gingembre", "Café Bourbon",
         "Rhum arrangé", "Confiture", "Chutney", "Rougail", "Thé", "Miel", "Poivre sauvage"]
FORMATS = ["en bocal", "en sachet", "moulu", "en gousses", "en coffret", "bio", "séché",
           "en poudre", "artisanal", "grand format"]
print("SET autocommit=0;")
print("DELETE FROM commandes; DELETE FROM produits;")
print("ALTER TABLE produits AUTO_INCREMENT = 1;")
lot = []
for i in range(1, N + 1):
    nom = f"{random.choice(BASES)} {random.choice(FORMATS)} réf. {i:05d}".replace("'", "''")
    lot.append(f"('{nom}', {random.randint(300, 6500)}, {random.randint(20, 900)})")
    if len(lot) == 1000:
        print("INSERT INTO produits (nom, prix_cents, stock) VALUES " + ",".join(lot) + ";")
        lot = []
if lot:
    print("INSERT INTO produits (nom, prix_cents, stock) VALUES " + ",".join(lot) + ";")
print("COMMIT;")
