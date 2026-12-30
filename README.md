# Halles : base de données SQL d'un grossiste

TP de Terminale NSI : concevoir et exploiter la base de données d'un grossiste en légumes (fournisseurs, produits, clients, commandes).

**Note : 21,75/20.** Schéma conceptuel 5/5, base relationnelle 5/5, requêtes SQL 10/10, plus les bonus draw.io et Python/CSV. Ma solution a ensuite été reprise par mon professeur comme corrigé pour la classe.

## Le schéma conceptuel

Réalisé avec draw.io (`schema.drawio`).

- Un **fournisseur** fournit 0 ou plusieurs produits ; chaque **produit** a exactement un fournisseur.
- Un **client** passe 0 ou plusieurs commandes ; chaque **commande** appartient à un seul client.
- Une **commande** contient au moins un produit (avec une quantité) ; un **produit** peut n'être commandé dans aucune commande certains jours (0,n).

```mermaid
erDiagram
    FOURNISSEUR ||--o{ PRODUIT : fournit
    CLIENT ||--o{ COMMANDE : passe
    COMMANDE ||--|{ LIGNE : contient
    PRODUIT ||--o{ LIGNE : "apparaît dans"
    FOURNISSEUR {
        int id_fournisseur PK
        text nom_fournisseur
        text ville
    }
    PRODUIT {
        int id_produit PK
        text nom_produit
        int stock
        real prix_achat_ht
        real prix_vente_ht
        int delai
        int id_fournisseur FK
    }
    CLIENT {
        int id_client PK
        text nom_client
    }
    COMMANDE {
        int id_commande PK
        text arrivee
        int id_client FK
    }
    LIGNE {
        int id_commande PK
        int id_produit PK
        int quantite
    }
```

## La base relationnelle

Cinq tables SQLite : `Fournisseur`, `Produit`, `Client`, `Commande` et `Ligne`. L'association n-n entre commandes et produits devient la table `Ligne`, avec une clé primaire composée (`id_commande`, `id_produit`). Des contraintes `CHECK` empêchent un stock négatif ou une quantité nulle.

Données fictives : 10 fournisseurs, 25 produits, 15 clients, 30 commandes et 100 lignes de commande.

## Les requêtes (`requetes.sql`)

1. **Réapprovisionnement** : pour chaque produit dont la demande du jour dépasse le stock, la quantité à racheter et le fournisseur à contacter.
2. **Délais de livraison** : pour chaque ligne de commande, 0 jour si le stock suffit, sinon le délai du fournisseur. La requête calcule, pour chaque ligne, le stock déjà consommé par les commandes arrivées avant elle (par heure, puis par numéro de commande). Une même commande peut donc être livrée tout de suite pour un produit et attendre le réapprovisionnement pour un autre.
3. **Factures TTC** : le total de chaque commande, TVA de 19,6 % comprise.
4. **Valeur du stock** : la valeur hors taxes du stock, au prix d'achat.
5. **Produit le plus demandé** de la journée (en gérant les égalités).

## Bonus : export en CSV

`export.py` exécute les cinq requêtes (enregistrées comme vues dans la base) et écrit chaque résultat dans un fichier CSV (`resultat_1.csv` à `resultat_5.csv`).

```
python export.py
```

## Hypothèses

- Une journée de commandes (le 19/11/2026), avec le stock initial en kg.
- Un seul fournisseur par produit, transport immédiat.
- Une ligne est livrée en entier, après réapprovisionnement si nécessaire.
- Les commandes sont traitées par heure d'arrivée, puis par numéro.

## Ouvrir le projet

- `marche_legumes.db` : la base, à ouvrir avec DB Browser for SQLite.
- `requetes.sql` : les cinq requêtes.
- `schema.drawio` : le schéma, à ouvrir sur app.diagrams.net.
