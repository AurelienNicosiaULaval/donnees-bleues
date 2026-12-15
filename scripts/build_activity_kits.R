# Dossiers d’amorce générés uniquement pour les tables déjà redistribuables.
# Contrôler les empreintes du ZIP et de chaque table avant toute transformation.
local({
  output <- normalizePath("docs")
  dest <- file.path(output, "trousses")
  dir.create(dest, recursive = TRUE, showWarnings = FALSE)
  source("R/utils_editorial.R", local = TRUE)
  activities <- read.csv("data/metadata/catalogue_activites.csv", colClasses = "character", check.names = FALSE)
  activities <- activities[site_page_is_published(activities$activity_url) & activities$access_mode == "frozen", ]
  steps <- yaml::read_yaml("data/metadata/etapes.yml")
  sha <- function(path) digest::digest(file = path, algo = "sha256")
  number_if_safe <- function(x, name) {
    # Préserver codes, zéros initiaux, chaînes mixtes et grands identifiants.
    if (grepl("(^|_)(id|code|cle|identifiant|matricule|numero|no)(_|$)", name, ignore.case = TRUE)) return(x)
    nonempty <- x[!is.na(x) & nzchar(x)]
    if (!length(nonempty) || !all(grepl("^-?(0|[1-9][0-9]*)([.][0-9]+)?$", nonempty)) ||
        any(nchar(sub("[.].*$", "", nonempty)) > 15L)) return(x)
    as.numeric(x)
  }
  build <- function(id) {
    archive <- file.path("assets/classroom", paste0(id, ".zip"))
    record <- paste0(archive, ".json")
    kit <- jsonlite::read_json(record)
    stopifnot(identical(kit$mode, "frozen"), identical(kit$dataset_id, id),
      identical(sha(archive), kit$archive_sha256), length(kit$tables) > 0L)
    work <- tempfile("kit-")
    dir.create(work)
    on.exit(unlink(work, recursive = TRUE))
    tables <- vapply(kit$tables, "[[", "", "path")
    stopifnot(all(grepl("^data/processed/[^/]+/[^/]+[.]csv$", tables)))
    entries <- utils::unzip(archive, list = TRUE)$Name
    notices <- entries[grepl("^(CITATIONS[.]md|provenance[.]json|LICENCE-CONTENUS[.]md|LICENSE|DATA_LICENSES[.]md|datasets/[^/]+/[^/]+[.]md|datasets/[^/]+/.+/DICTIONNAIRE[^/]*[.]xlsx)$", entries)]
    stopifnot(!any(grepl("(^|/)[.][.](/|$)", notices)))
    utils::unzip(archive, files = c(tables, notices), exdir = work)
    stopifnot(file.copy(record, file.path(work, "source.json")),
      file.copy("templates/importer-activite.py", file.path(work, "importer.py")))
    sheets <- sprintf("Table %02d", seq_along(tables))
    data <- lapply(kit$tables, function(t) {
      path <- file.path(work, t$path)
      stopifnot(identical(sha(path), t$sha256))
      df <- readr::read_csv(path, na = character(), col_types = readr::cols(.default = "c"),
        trim_ws = FALSE, progress = FALSE, show_col_types = FALSE)
      stopifnot(nrow(df) == t$rows, nrow(df) < 1048576L, identical(names(df), unlist(t$columns)),
        !nrow(readr::problems(df)), ncol(df) <= 16384L)
      for (name in names(df)) df[[name]] <- number_if_safe(df[[name]], name)
      df
    })
    names(data) <- sheets
    index <- data.frame(Feuille = sheets, Fichier = basename(tables),
      Lignes = vapply(data, nrow, 1L), Colonnes = vapply(data, ncol, 1L))
    writexl::write_xlsx(c(list(Sommaire = index), data), file.path(work, "donnees.xlsx"))
    stopifnot(identical(readxl::excel_sheets(file.path(work, "donnees.xlsx")), c("Sommaire", sheets)))
    selected <- activities[activities$dataset_id == id, ]
    lessons <- unlist(lapply(seq_len(nrow(selected)), function(i) {
      x <- selected[i, ]
      plan <- steps[[x$id]]
      stopifnot(length(plan) > 0)
      c("", x$title, x$question, "", unlist(lapply(seq_along(plan), function(j) {
        step <- plan[[j]]
        c(paste0(j, ". ", step$task), paste("   Résultat attendu", step$result))
      })), "", x$expected_output, paste0("https://donneesbleues.ca/", sub("[.]qmd$", ".html", x$activity_url)), "")
    }))
    for (tool in c("python", "excel")) {
      python <- identical(tool, "python")
      instructions <- if (python) c("Exécutez python3 importer.py dans le dossier extrait.",
        "Le script vérifie les fichiers et affiche leurs dimensions. La fonction lignes(1) parcourt la première table.",
        "Les champs sont lus comme du texte. Convertissez uniquement les mesures utiles avant les calculs.") else
        c("Ouvrez donnees.xlsx. La feuille Sommaire associe chaque table à son fichier CSV.",
          "Vérifiez les unités, les codes et les valeurs manquantes avant de calculer.",
          "Les CSV originaux font référence pour les dates, les identifiants et la précision des nombres.")
      writeLines(c(kit$title, "Dossier de démarrage · Données bleues", "", instructions,
        "Choisissez votre activité ci-dessous. Les analyses sont à réaliser.", "",
        paste(sheets, basename(tables)), lessons, "Source et conditions", kit$source_name,
        kit$source_url, kit$license_url,
        if (id == "meteo-quebec") "Données gratuites d’Environnement et Changement climatique Canada. Leur utilisation vaut acceptation des conditions de la source. Conserver ces conditions lors de toute redistribution.",
        "Consulter les notices jointes avant toute réutilisation.", "Les empreintes de source.json décrivent la trousse R d’origine et ses tables.",
        "Les CSV sont repris à l’identique. Le classeur Excel, s’il est fourni, en est une conversion pédagogique."),
        file.path(work, "ACTIVITES.txt"), useBytes = TRUE)
      target <- file.path(dest, paste0(id, "-", tool, ".zip"))
      files <- c("ACTIVITES.txt", "source.json", notices, tables, if (python) "importer.py" else "donnees.xlsx")
      zip::zip(target, files, root = work, mode = "mirror", include_directories = FALSE)
      stopifnot(setequal(utils::unzip(target, list = TRUE)$Name, files))
    }
    message(id, " · Python et Excel")
  }
  for (id in unique(activities$dataset_id)) build(id)
  zip::zipr(file.path(dest, "tutoriel-maisons-r.zip"),
    c("assets/data/maisons-quebec.csv", "assets/tools/tutoriel-maisons-quebec.R",
      "datasets/maisons-quebec/DATA_LICENSES.md", "LICENSE", "LICENCE-CONTENUS.md"))
})
