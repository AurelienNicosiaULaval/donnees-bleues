import json
import sqlite3
from contextlib import closing
from pathlib import Path
from tempfile import TemporaryDirectory
from urllib.request import urlopen, urlretrieve
from zipfile import ZipFile

import pandas as pd

api = "https://www.donneesquebec.ca/recherche/api/3/action/resource_show"
identifiant = "d09ae743-f3ca-4bfc-90d5-65c2614a679e"
with urlopen(f"{api}?id={identifiant}") as reponse:
    ressource = json.load(reponse)

with TemporaryDirectory() as dossier:
    archive = Path(dossier) / "inventaire.zip"
    urlretrieve(ressource["result"]["url"], archive)
    with ZipFile(archive) as fichiers:
        gpkg = fichiers.extract("PET5.gpkg", dossier)
    with closing(sqlite3.connect(gpkg)) as connexion:
        arbres = pd.read_sql_query(
            "SELECT ID_ARBRE, ESSENCE, DHP FROM DENDRO_ARBRES LIMIT 100", connexion
        )

print(arbres.head())
