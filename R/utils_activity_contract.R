source(if (file.exists("R/utils_donnees_quebec.R")) "R/utils_donnees_quebec.R" else "../../R/utils_donnees_quebec.R")
source(if (file.exists("R/utils_editorial.R")) "R/utils_editorial.R" else "../../R/utils_editorial.R")
source(if (file.exists("R/utils_resource_identity.R")) "R/utils_resource_identity.R" else "../../R/utils_resource_identity.R")
`%||%` <- function(x, y) {
  if (is.null(x) || length(x) == 0L || all(is.na(x))) y else x
}

activity_contract_html_escape <- function(value) {
  value <- as.character(value)
  value[is.na(value)] <- ""
  value <- gsub("&", "&amp;", value, fixed = TRUE)
  value <- gsub("<", "&lt;", value, fixed = TRUE)
  value <- gsub(">", "&gt;", value, fixed = TRUE)
  value <- gsub('"', "&quot;", value, fixed = TRUE)
  gsub("'", "&#39;", value, fixed = TRUE)
}

activity_contract_values <- function(value) {
  value <- unlist(value %||% character(), use.names = FALSE)
  value <- trimws(as.character(value))
  value[!is.na(value) & nzchar(value)]
}

activity_contract_list <- function(value) {
  values <- activity_contract_values(value)
  paste0(
    "<ul>",
    paste0("<li>", activity_contract_html_escape(values), "</li>", collapse = ""),
    "</ul>"
  )
}

activity_contract_status_label <- function(value) {
  switch(
    as.character(value %||% ""),
    pret_a_enseigner = "Fichiers inclus",
    a_consolider = "Acquisition préalable",
    ebauche = "Ébauche",
    "Je ne sais pas."
  )
}

activity_contract_metadata <- function() {
  input <- tryCatch(knitr::current_input(dir = TRUE), error = function(e) NA_character_)
  if (length(input) == 0L || is.na(input) || !nzchar(input)) {
    stop("Impossible d'identifier la page d'activité en cours de rendu.", call. = FALSE)
  }

  input <- normalizePath(input, mustWork = FALSE)
  metadata_path <- file.path(
    dirname(input),
    paste0(tools::file_path_sans_ext(basename(input)), ".yml")
  )
  if (!file.exists(metadata_path)) {
    stop("Métadonnées d'activité introuvables : ", metadata_path, call. = FALSE)
  }
  if (!requireNamespace("yaml", quietly = TRUE)) {
    stop("Le package yaml est requis pour afficher le contrat pédagogique.", call. = FALSE)
  }

  yaml::read_yaml(metadata_path)
}

source(if (file.exists("R/utils_activity_sheet.R")) "R/utils_activity_sheet.R" else "../../R/utils_activity_sheet.R")

render_activity_header <- function() {
  x <- activity_sheet_item(activity_contract_metadata(), resource_root)
  kits <- c(R = file.path(resource_root, x$classroom_archive))
  if (identical(x$access_mode, "frozen")) {
    for (tool in c("Python", "Excel")) kits[tool] <- file.path(resource_root, "trousses", paste0(x$dataset_id, "-", tolower(tool), ".zip"))
  }
  details <- switch(x$access_mode,
    frozen = paste0("R inclut le script ", basename(x$script_file), ". Les dossiers de démarrage Python et Excel contiennent les données, les consignes et une aide à l’importation."),
    documentation = "La trousse R contient la documentation et l’index des ressources géographiques.",
    source_required = "Les données doivent être obtenues auprès du producteur. La trousse contient les scripts d’acquisition.")
  render_lesson(activity_heading(x, resource_root),
    analysis_plan(x$question, x$learning_objectives, x$steps, kits, details))
}

render_activity_contract <- function() {
  metadata <- activity_contract_metadata()
  input <- normalizePath(knitr::current_input(dir = TRUE), mustWork = TRUE)
  source <- paste(readLines(input, warn = FALSE, encoding = 'UTF-8'), collapse = '\n')
  # A task already stated in the instructions is not repeated as an objective
  # or a criterion. Keep distinct criteria and adaptations from the metadata.
  repeated <- function(value) grepl(value, source, fixed = TRUE)
  criteria <- activity_contract_values(metadata$success_criteria)
  criteria <- criteria[!vapply(criteria, repeated, logical(1))]
  escape <- activity_contract_html_escape
  cat('<section class="activity-contract"><h2>Vérifier le travail</h2>', activity_contract_list(criteria),
      '<details><summary>Adaptations</summary>', activity_contract_list(metadata$adaptations), '</details>',
      '<p>Statut documenté : ', escape(metadata$status), '.</p></section>', sep = '')
}

activity_project_path <- function(path) {
  if (file.exists(path)) return(path)
  alternative <- file.path('../..', path)
  if (file.exists(alternative)) return(alternative)
  stop('Ressource d’activité absente : ', path, call. = FALSE)
}

render_activity_resources <- function() {
  metadata <- activity_contract_metadata()
  receipt_path <- activity_project_path(paste0(metadata$classroom_archive, '.json'))
  receipt <- jsonlite::read_json(receipt_path)
  archive_url <- paste0('../../', metadata$classroom_archive)
  cat('<div class="activity-download"><p>Trousse R · ', format(round(receipt$archive_bytes / 1024), big.mark = ' '), ' Ko. Préparation : ',
    activity_contract_html_escape(activity_preparation_date(receipt$prepared_at_utc)), '.</p>',
    '<p>', activity_contract_html_escape(switch(receipt$mode, frozen = 'Les fichiers de données sont inclus dans la trousse.', documentation = 'Cette trousse contient la documentation publique utilisée par le script.', source_required = 'Les données doivent être obtenues auprès de la source avant la séance.')), '</p>',
    '<p><a href="', activity_contract_html_escape(receipt$license_url), '">Conditions de la source</a> · ',
    '<a href="', activity_contract_html_escape(paste0(archive_url, '.json')), '">Provenance et empreinte du ZIP</a></p>', sep = '')
  if (length(receipt$tables)) {
    cat('<details><summary>Fichiers inclus</summary><ul>')
    for (table in receipt$tables) {
      cat('<li><code>', activity_contract_html_escape(basename(table$path)), '</code> : ',
          format(table$rows, big.mark = ' '), ' lignes, ', length(table$columns), ' colonnes.</li>', sep = '')
    }
    cat('</ul></details>')
  }
  if (metadata$dataset_id == 'meteo-quebec') {
    cat('<p>Données gratuites d’Environnement et Changement climatique Canada. Leur utilisation vaut acceptation des conditions liées ci-dessus; conserver ces conditions lors d’une redistribution.</p>')
  }
  cat(dq_sources_html(metadata$dataset_id), '</div>\n', sep = '')
}

render_activity_code <- function() {
  metadata <- activity_contract_metadata()
  code <- readLines(activity_project_path(metadata$script_file), warn = FALSE, encoding = 'UTF-8')
  # Masquer le minutage du commentaire d’en-tête sans altérer les fichiers archivés.
  if (length(code) && startsWith(code[1], "#")) {
    code[1] <- sub(", [0-9]+( à [0-9]+)? minutes( indicatives)?", "", code[1])
  }
  cat('\n<details class="activity-code-panel"><summary>Afficher le script R</summary>\n\n```r\n',
      paste(code, collapse = '\n'), '\n```\n\n</details>\n', sep = '')
}

activity_preparation_date <- function(value) {
  date <- as.POSIXct(value, format = "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  if (is.na(date)) return(value)
  paste0(format(date, "%d/%m/%Y à %H:%M", tz = "America/Toronto"), " (heure du Québec)")
}
