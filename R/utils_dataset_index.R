# Même table et mêmes étiquettes dans le catalogue et sur la fiche.
dataset_kit_receipt <- function(metadata, ctx) {
  path <- file.path(ctx$root, "assets", "classroom", paste0(metadata$id, ".zip.json"))
  if (file.exists(path)) jsonlite::read_json(path) else NULL
}

dataset_primary_kit_table <- function(metadata, receipt) {
  if (!length(receipt$tables)) return(NULL)
  paths <- vapply(receipt$tables, "[[", character(1), "path")
  primary <- metadata$publication$classroom$primary_file
  if (is.null(primary)) {
    if (length(metadata$processed_file) && metadata$processed_file %in% paths) primary <- metadata$processed_file else return(receipt$tables[[1L]])
  }
  ix <- which(paths == primary)
  if (length(ix) != 1L) stop("Table principale absente ou ambiguë : ", metadata$id)
  receipt$tables[[ix]]
}

dataset_has_python_import <- function(m, receipt) {
  identical(receipt$mode, "frozen") ||
    (length(m$download_url) == 1L && grepl("[.]csv($|[?])", m$download_url, ignore.case = TRUE))
}

dataset_feature_choices <- c("Numériques" = "Numériques", "Catégoriques" = "Catégorielles", "Dates et temps" = "Dates")
dataset_subjects <- function(m, subjects) {
  topic <- names(subjects)[vapply(subjects, function(terms) any(m$theme %in% terms), logical(1))]
  if (length(m$catalogue_subjects)) topic <- unique(as.character(unlist(m$catalogue_subjects)))
  if (!length(topic)) stop("Sujet à classer pour ", m$id, " : ", m$theme)
  topic
}

dataset_index_entry <- function(m, receipt, subjects) {
  topic <- dataset_subjects(m, subjects)
  table <- NULL
  ref <- m$catalogue_reference
  if (identical(receipt$mode, "frozen") || isTRUE(ref$use_kit_table)) {
    table <- dataset_primary_kit_table(m, receipt)
    stopifnot(!is.null(table))
    rows <- table$rows
    columns <- length(table$columns)
    scope <- if (length(m$publication$classroom$primary_label)) m$publication$classroom$primary_label else basename(table$path)
  } else {
    rows <- if (is.null(ref$rows)) NA_integer_ else ref$rows
    columns <- if (is.null(ref$columns)) NA_integer_ else ref$columns
    scope <- ref$label
  }
  attributes <- if (length(table$columns)) unlist(table$columns) else unlist(m$variables_principales)
  keywords <- sort(unique(c(m$tags, m$search_aliases, m$theme, m$concepts)))
  examples <- m$catalogue_feature_types
  if (anyDuplicated(names(examples)) || !all(names(examples) %in% unname(dataset_feature_choices)) ||
      !all(unlist(examples, use.names = FALSE) %in% attributes)) {
    stop("Type de variable ou colonne témoin à vérifier pour ", m$id)
  }
  feature <- intersect(unname(dataset_feature_choices), names(examples))
  list(subjects = topic, rows = rows, columns = columns, scope = scope,
       keyword = keywords, attribute = attributes, feature = feature,
       month = substr(m$date_added, 1, 7))
}

dataset_number <- function(n) {
  if (is.na(n)) "Non déterminé" else format(n, scientific = FALSE, big.mark = " ", trim = TRUE)
}

dataset_topic_links <- function(entry, catalogue_url) {
  paste0('<a class="dataset-topic" href="', catalogue_url, '?theme=',
    vapply(entry$subjects, utils::URLencode, character(1), reserved = TRUE), '">',
    htmltools::htmlEscape(entry$subjects), '</a>', collapse = ' ')
}
