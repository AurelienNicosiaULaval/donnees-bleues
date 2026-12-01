api <- "https://www.donneesquebec.ca/recherche/api/3/action/resource_show"
id <- "b50b99c2-fd80-4dad-ae1b-47d5e0654500"
ressource <- jsonlite::read_json(paste0(api, "?id=", id))
stopifnot(isTRUE(ressource$success))
flux <- jsonlite::fromJSON(ressource$result$url)$data$fr$feeds
url <- flux$url[flux$name == "station_status"]
stopifnot(length(url) == 1L)
stations <- jsonlite::fromJSON(url)$data$stations
head(stations[c("station_id", "num_bikes_available", "num_docks_available")])
