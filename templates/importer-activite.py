"""Vérifier les tables et préparer l'analyse. Python 3, sans installation de modules."""
from pathlib import Path
import csv
import hashlib
import json

DOSSIER = Path(__file__).resolve().parent
TABLES = json.loads((DOSSIER / "source.json").read_text(encoding="utf-8"))["tables"]


def lignes(numero=1):
    """Lire une table ligne par ligne en conservant les codes et les zéros initiaux."""
    table = TABLES[numero - 1]
    chemin = DOSSIER / table["path"]
    with chemin.open(encoding="utf-8-sig", newline="") as fichier:
        donnees = csv.DictReader(fichier)
        if donnees.fieldnames != table["columns"]:
            raise ValueError(f"Colonnes inattendues dans {chemin.name}")
        yield from donnees


def verifier():
    for numero, table in enumerate(TABLES, start=1):
        chemin = DOSSIER / table["path"]
        with chemin.open("rb") as fichier:
            empreinte = hashlib.sha256()
            for bloc in iter(lambda: fichier.read(1024 * 1024), b""):
                empreinte.update(bloc)
        if empreinte.hexdigest() != table["sha256"]:
            raise ValueError(f"Le fichier {chemin.name} a changé.")
        n = sum(1 for _ in lignes(numero))
        if n != table["rows"]:
            raise ValueError(f"Nombre de lignes inattendu dans {chemin.name}")
        print(numero, chemin.name, n, "lignes", len(table["columns"]), "colonnes")
        print("Première observation", next(lignes(numero), None))


if __name__ == "__main__":
    verifier()
    # Consulter ACTIVITES.txt, puis ajouter vos calculs ici.
    # Exemple pour la première colonne de la première table.
    from collections import Counter

    colonne = TABLES[0]["columns"][0]
    effectifs = Counter(ligne[colonne] for ligne in lignes())
    print("Cinq modalités les plus fréquentes", colonne, effectifs.most_common(5))
