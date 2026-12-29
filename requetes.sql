-- Reapprovisionnement
SELECT f.nom_fournisseur, p.nom_produit, SUM(l.quantite)-p.stock AS quantite_a_acheter
FROM Ligne l JOIN Produit p ON l.id_produit=p.id_produit
JOIN Fournisseur f ON p.id_fournisseur=f.id_fournisseur
JOIN Commande c ON l.id_commande=c.id_commande

WHERE DATE(c.arrivee) = '2026-11-19'
GROUP BY p.id_produit HAVING SUM(l.quantite)>p.stock;

-- Delais
SELECT c.id_commande, cl.nom_client, p.nom_produit, l.quantite,
CASE WHEN (SELECT SUM(l2.quantite) FROM Ligne l2 JOIN Commande c2 ON l2.id_commande=c2.id_commande
WHERE l2.id_produit=p.id_produit AND DATE(c2.arrivee)=DATE(c.arrivee) 
AND (c2.arrivee<c.arrivee OR (c2.arrivee=c.arrivee AND c2.id_commande<=c.id_commande))) <= p.stock
THEN 0 ELSE p.delai END AS delai_jours
FROM Ligne l JOIN Commande c ON l.id_commande=c.id_commande
JOIN Client cl ON c.id_client=cl.id_client JOIN Produit p ON l.id_produit=p.id_produit
 WHERE DATE(c.arrivee) = '2026-11-19'
 ORDER BY c.arrivee,c.id_commande,p.id_produit;

-- Factures TTC
SELECT c.id_commande, cl.nom_client, ROUND(SUM(l.quantite*p.prix_vente_ht)*1.196,2) AS total_ttc
FROM Commande c JOIN Client cl ON c.id_client=cl.id_client JOIN Ligne l ON c.id_commande=l.id_commande JOIN Produit p ON l.id_produit=p.id_produit
WHERE DATE(c.arrivee) = '2026-11-19'
GROUP BY c.id_commande;

-- Valeur stock HT
SELECT ROUND(SUM(stock*prix_achat_ht),2) AS valeur_stock_ht FROM Produit;

-- Produit le plus demande
WITH demandes AS (SELECT p.nom_produit, SUM(l.quantite) AS total FROM Produit p JOIN Ligne l ON p.id_produit=l.id_produit JOIN Commande c ON l.id_commande=c.id_commande WHERE DATE(c.arrivee) = '2026-11-19' GROUP BY p.id_produit)
SELECT * FROM demandes WHERE total=(SELECT MAX(total) FROM demandes);
