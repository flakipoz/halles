import sqlite3
import csv
from pathlib import Path

dossier = Path(__file__).resolve().parent
conn = sqlite3.connect(dossier / "marche_legumes.db")
cur = conn.cursor()
for i in range(1, 6):
    cur.execute("SELECT * FROM requete_" + str(i))
    with open(dossier / ("resultat_" + str(i) + ".csv"), "w", newline="", encoding="utf-8-sig") as fichier:
        writer = csv.writer(fichier, delimiter=";")
        writer.writerow([col[0] for col in cur.description])
        writer.writerows(cur.fetchall())
conn.close()
