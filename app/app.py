#!/usr/bin/env python3
"""MarchéPéi : application e-commerce minimale du fil rouge.

Variables d'environnement :
  DB_HOST, DB_PORT, DB_USER, DB_PASSWORD, DB_NAME : accès MariaDB
  DB_SQLITE : chemin d'un fichier SQLite (tests locaux uniquement)
"""
import os
import time
import sqlite3
from flask import Flask, jsonify, request, Response

app = Flask(__name__)
SQLITE = os.environ.get("DB_SQLITE")
START = time.time()
COMPTEURS = {"requetes": 0, "commandes": 0, "erreurs_db": 0}


def connexion():
    """Retourne une connexion et le caractère de substitution des paramètres."""
    if SQLITE:
        c = sqlite3.connect(SQLITE)
        c.row_factory = sqlite3.Row
        return c, "?"
    import pymysql
    import pymysql.cursors
    c = pymysql.connect(
        host=os.environ.get("DB_HOST", "127.0.0.1"),
        port=int(os.environ.get("DB_PORT", "3306")),
        user=os.environ.get("DB_USER", "marchepei"),
        password=os.environ.get("DB_PASSWORD", ""),
        database=os.environ.get("DB_NAME", "marchepei"),
        cursorclass=pymysql.cursors.DictCursor,
        connect_timeout=3,
        autocommit=False,
    )
    return c, "%s"


def requete(sql, params=(), ecriture=False):
    """Exécute une requête ; sql utilise {p} comme marqueur de paramètre."""
    c, p = connexion()
    try:
        cur = c.cursor()
        cur.execute(sql.replace("{p}", p), params)
        if ecriture:
            c.commit()
            return cur.lastrowid
        return [dict(r) for r in cur.fetchall()]
    finally:
        c.close()


@app.before_request
def compter():
    COMPTEURS["requetes"] += 1


@app.route("/")
def accueil():
    return jsonify(service="MarchéPéi", version="1.0", instance=os.uname().nodename)


@app.route("/health")
def health():
    """Sonde de santé : 200 si la base répond, 503 sinon."""
    try:
        requete("SELECT 1 AS ok")
        return jsonify(statut="ok", instance=os.uname().nodename)
    except Exception as e:  # noqa: BLE001
        COMPTEURS["erreurs_db"] += 1
        return jsonify(statut="ko", erreur=str(e)[:80]), 503


@app.route("/produits")
def produits():
    """Catalogue paginé : /produits?page=1 (50 produits par page)."""
    try:
        page = max(1, int(request.args.get("page", "1")))
    except ValueError:
        page = 1
    return jsonify(requete(
        "SELECT id, nom, prix_cents, stock FROM produits ORDER BY id LIMIT 50 OFFSET {p}",
        ((page - 1) * 50,)))


@app.route("/recherche")
def recherche():
    """Recherche par début de nom : /recherche?q=Vanille (30 résultats maximum)."""
    q = request.args.get("q", "")[:40]
    if len(q) < 2:
        return jsonify(erreur="saisir au moins 2 caractères"), 400
    return jsonify(requete(
        "SELECT id, nom, prix_cents FROM produits WHERE nom LIKE {p} ORDER BY nom LIMIT 30",
        (q + "%",)))


@app.route("/produit/<int:pid>")
def produit(pid):
    lignes = requete("SELECT id, nom, prix_cents, stock FROM produits WHERE id = {p}", (pid,))
    if not lignes:
        return jsonify(erreur="produit inconnu"), 404
    return jsonify(lignes[0])


@app.route("/commande", methods=["POST"])
def commande():
    """Crée une commande : {"client": "...", "produit_id": 1, "quantite": 2}."""
    d = request.get_json(silent=True) or {}
    try:
        client = str(d["client"])[:60]
        pid = int(d["produit_id"])
        qte = int(d.get("quantite", 1))
    except (KeyError, ValueError, TypeError):
        return jsonify(erreur="requête invalide"), 400
    if qte < 1 or qte > 20:
        return jsonify(erreur="quantité hors limites"), 400
    try:
        p = requete("SELECT prix_cents, stock FROM produits WHERE id = {p}", (pid,))
        if not p:
            return jsonify(erreur="produit inconnu"), 404
        if p[0]["stock"] < qte:
            return jsonify(erreur="stock insuffisant"), 409
        total = p[0]["prix_cents"] * qte
        cid = requete(
            "INSERT INTO commandes (client, produit_id, quantite, total_cents, cree_le) "
            "VALUES ({p}, {p}, {p}, {p}, {p})",
            (client, pid, qte, total, int(time.time())),
            ecriture=True,
        )
        COMPTEURS["commandes"] += 1
        return jsonify(commande_id=cid, total_cents=total), 201
    except Exception as e:  # noqa: BLE001
        COMPTEURS["erreurs_db"] += 1
        return jsonify(erreur="base indisponible", detail=str(e)[:80]), 503


@app.route("/commandes/derniere")
def derniere():
    r = requete("SELECT MAX(id) AS dernier, COUNT(*) AS total FROM commandes")
    return jsonify(r[0])


@app.route("/metrics")
def metrics():
    """Métriques au format texte Prometheus (sans dépendance externe)."""
    lignes = [
        "# HELP marchepei_requetes_total Nombre de requêtes HTTP reçues",
        "# TYPE marchepei_requetes_total counter",
        f"marchepei_requetes_total {COMPTEURS['requetes']}",
        "# HELP marchepei_commandes_total Commandes enregistrées",
        "# TYPE marchepei_commandes_total counter",
        f"marchepei_commandes_total {COMPTEURS['commandes']}",
        "# HELP marchepei_erreurs_db_total Erreurs d'accès à la base",
        "# TYPE marchepei_erreurs_db_total counter",
        f"marchepei_erreurs_db_total {COMPTEURS['erreurs_db']}",
        "# HELP marchepei_uptime_secondes Durée de fonctionnement",
        "# TYPE marchepei_uptime_secondes gauge",
        f"marchepei_uptime_secondes {int(time.time() - START)}",
    ]
    return Response("\n".join(lignes) + "\n", mimetype="text/plain")


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8000)
