-- =========================================
-- Lab 6 : Jointures, Vues et Sous-requêtes
-- Base : bibliotheque
-- =========================================

USE bibliotheque;

-- =========================================
-- ÉTAPE 2 : JOINTURES CLASSIQUES
-- =========================================

-- INNER JOIN : emprunts avec le nom de l'abonné
SELECT e.id, a.nom, e.date_debut
FROM emprunt e
INNER JOIN abonne a ON e.abonne_id = a.id;

-- LEFT JOIN : ouvrages et date du dernier emprunt (s'il existe)
SELECT o.titre, MAX(e.date_debut) AS dernier_emprunt
FROM ouvrage o
LEFT JOIN emprunt e ON e.ouvrage_id = o.id
GROUP BY o.id, o.titre;

-- CROSS JOIN : toutes les combinaisons Abonné / Auteur (coûteux)
SELECT a.nom AS abonne, au.nom AS auteur
FROM abonne a
CROSS JOIN auteur au;

-- =========================================
-- ÉTAPE 3 : VUES
-- =========================================

-- Vue : nombre total d'emprunts par abonné
CREATE OR REPLACE VIEW vue_emprunts_par_abonne AS
SELECT a.id, a.nom, COUNT(e.id) AS total_emprunts
FROM abonne a
LEFT JOIN emprunt e ON e.abonne_id = a.id
GROUP BY a.id, a.nom;

-- Utilisation de la vue
SELECT *
FROM vue_emprunts_par_abonne
WHERE total_emprunts > 5;

-- =========================================
-- ÉTAPE 4 : SOUS-REQUÊTES NON CORRÉLÉES
-- =========================================

-- Sous-requête dans SELECT : nombre d'emprunts par ouvrage
SELECT 
  o.titre,
  (SELECT COUNT(*)
   FROM emprunt e
   WHERE e.ouvrage_id = o.id
  ) AS nb_emprunts
FROM ouvrage o;

-- Sous-requête dans WHERE : abonnés avec plus de 3 emprunts
SELECT nom, email
FROM abonne
WHERE id IN (
  SELECT abonne_id
  FROM emprunt
  GROUP BY abonne_id
  HAVING COUNT(*) > 3
);

-- =========================================
-- ÉTAPE 5 : SOUS-REQUÊTES CORRÉLÉES
-- =========================================

-- Premier ouvrage emprunté par chaque abonné
SELECT a.nom,
  (SELECT o.titre
   FROM emprunt e2
   JOIN ouvrage o ON e2.ouvrage_id = o.id
   WHERE e2.abonne_id = a.id
   ORDER BY e2.date_debut
   LIMIT 1
  ) AS premier_titre
FROM abonne a;

-- =========================================
-- ÉTAPE 6 : VUES + SOUS-REQUÊTES
-- =========================================

-- Vue : emprunts par mois
CREATE OR REPLACE VIEW vue_emprunts_mensuels AS
SELECT 
  YEAR(date_debut) AS annee,
  MONTH(date_debut) AS mois,
  COUNT(*) AS total_emprunts
FROM emprunt
GROUP BY annee, mois;

-- Mois les plus chargés par année
SELECT v.annee, v.mois, v.total_emprunts
FROM vue_emprunts_mensuels v
WHERE v.total_emprunts = (
  SELECT MAX(total_emprunts)
  FROM vue_emprunts_mensuels
  WHERE annee = v.annee
);

-- =========================================
-- ÉTAPE 7 : EXERCICES PRATIQUES
-- =========================================

-- Exercice 1 : auteurs sans ouvrage
SELECT au.id, au.nom
FROM auteur au
LEFT JOIN ouvrage o ON o.auteur_id = au.id
WHERE o.id IS NULL;

-- Exercice 2 : vue abonnés actifs par mois
CREATE OR REPLACE VIEW vue_abonnes_actifs_mois AS
SELECT 
  YEAR(date_debut) AS annee,
  MONTH(date_debut) AS mois,
  COUNT(DISTINCT abonne_id) AS abonnes_actifs
FROM emprunt
GROUP BY annee, mois;

-- Exercice 3 : dernier abonné ayant emprunté chaque ouvrage
SELECT o.titre,
  (SELECT a.nom
   FROM emprunt e
   JOIN abonne a ON a.id = e.abonne_id
   WHERE e.ouvrage_id = o.id
   ORDER BY e.date_debut DESC
   LIMIT 1
  ) AS dernier_abonne
FROM ouvrage o;
