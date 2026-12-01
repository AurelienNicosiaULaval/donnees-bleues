import json
from urllib.request import urlopen

import pandas as pd

def lire_json(url):
    with urlopen(url) as reponse:
        return json.load(reponse)

api = "https://www.donneesquebec.ca/recherche/api/3/action/resource_show"
ressource = lire_json(api + "?id=b50b99c2-fd80-4dad-ae1b-47d5e0654500")
flux = lire_json(ressource["result"]["url"])["data"]["fr"]["feeds"]
url = next(item["url"] for item in flux if item["name"] == "station_status")
stations = pd.DataFrame(lire_json(url)["data"]["stations"])
print(stations[["station_id", "num_bikes_available", "num_docks_available"]].head())
