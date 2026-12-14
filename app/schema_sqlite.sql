CREATE TABLE produits (id INTEGER PRIMARY KEY AUTOINCREMENT, nom TEXT, prix_cents INT, stock INT);
CREATE TABLE commandes (id INTEGER PRIMARY KEY AUTOINCREMENT, client TEXT, produit_id INT, quantite INT, total_cents INT, cree_le INT);
INSERT INTO produits (nom, prix_cents, stock) VALUES ('Vanille', 1290, 500), ('Rhum', 2450, 200);
