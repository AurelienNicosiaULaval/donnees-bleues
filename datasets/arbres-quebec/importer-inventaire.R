api <- "https://www.donneesquebec.ca/recherche/api/3/action/resource_show"
id <- "d09ae743-f3ca-4bfc-90d5-65c2614a679e"
ressource <- jsonlite::read_json(paste0(api, "?id=", id))
stopifnot(isTRUE(ressource$success))

archive <- tempfile(fileext = ".zip")
curl::curl_download(ressource$result$url, archive)
gpkg <- unzip(archive, files = "PET5.gpkg", exdir = tempdir())

connexion <- DBI::dbConnect(RSQLite::SQLite(), gpkg, flags = RSQLite::SQLITE_RO)
arbres <- tryCatch(DBI::dbGetQuery(connexion,
  "SELECT ID_ARBRE, ESSENCE, DHP FROM DENDRO_ARBRES LIMIT 100"),
  finally = DBI::dbDisconnect(connexion))
head(arbres)
