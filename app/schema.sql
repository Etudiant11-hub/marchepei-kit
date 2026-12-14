-- Schéma MarchéPéi (MariaDB 11.8)
CREATE TABLE IF NOT EXISTS produits (
  id INT PRIMARY KEY AUTO_INCREMENT,
  nom VARCHAR(80) NOT NULL,
  prix_cents INT NOT NULL,
  stock INT NOT NULL DEFAULT 0
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS commandes (
  id INT PRIMARY KEY AUTO_INCREMENT,
  client VARCHAR(60) NOT NULL,
  produit_id INT NOT NULL,
  quantite INT NOT NULL,
  total_cents INT NOT NULL,
  cree_le BIGINT NOT NULL,
  FOREIGN KEY (produit_id) REFERENCES produits(id)
) ENGINE=InnoDB;
-- Le catalogue (60 000 produits) se charge avec generer_catalogue.py
