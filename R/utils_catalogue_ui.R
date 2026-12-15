# Shared controls for the data and activity catalogues.
source("R/utils_editorial.R")
source("R/utils_resource_identity.R")
source("R/utils_catalogue_filters.R")

catalogue_escape <- function(value) {
  as.character(htmltools::htmlEscape(as.character(value), attribute = TRUE))
}

catalogue_tokens <- function(values) {
  unique(trimws(unlist(strsplit(paste(values, collapse = ";"), ";", fixed = TRUE))))
}

catalogue_select <- function(name, label, values, help = NULL, kind = "", show_label = TRUE) {
  values <- values[!is.na(values) & nzchar(values) & !duplicated(values)]
  if (is.null(names(values))) values <- setNames(values, values)
  id <- paste(kind, name, sep = "-")
  cat('<label for="', id, '">', if (show_label) catalogue_escape(label) else '', '<select id="', id,
      '" data-filter="', name, '" aria-label="', catalogue_escape(label), '"', if (!is.null(help)) paste0(' aria-describedby="', id, '-help"') else '',
      '><option value="">Tous</option>',
      paste0('<option value="', catalogue_escape(unname(values)), '">', catalogue_escape(names(values)), '</option>', collapse = ''),
      '</select>', if (!is.null(help)) paste0('<span class="catalogue-filter-help" id="', id, '-help">', catalogue_escape(help), '</span>') else '',
      '</label>', sep = '')
}

dataset_range_controls <- function(filter) {
  key <- filter$name
  label <- catalogue_escape(filter$label)
  stops <- sort(unique(c(0, filter$values)), na.last = NA)
  last <- length(stops) - 1L
  cat('<div class="dataset-range" data-range="', key, '" data-stops="',
      paste(format(stops, scientific = FALSE, trim = TRUE), collapse = ','), '">', sep = '')
  cat('<div class="dataset-track"><span class="dataset-track-line" aria-hidden="true"></span>')
  for (side in c("min", "max")) {
    caption <- if (side == "min") "minimum" else "maximum"
    cat('<input type="range" class="dataset-thumb" data-thumb="', side, '" min="0" max="', last,
        '" step="1" value="', if (side == "min") 0 else last, '" aria-label="', label, ', ', caption,
        '" aria-valuetext="', if (side == "min") 0 else max(stops), '">', sep = '')
  }
  cat('</div><div class="dataset-bounds">')
  for (side in c("min", "max")) {
    caption <- if (side == "min") "Minimum" else "Maximum"
    cat('<label>', caption, '<input type="number" min="0" step="1" inputmode="numeric" data-bound="',
        side, '" placeholder="', if (side == "min") 0 else format(max(stops), scientific = FALSE),
        '" aria-label="', label, ', saisie du ', tolower(caption), '"></label>', sep = '')
  }
  cat('</div><small role="status" data-range-error hidden></small></div>')
}

dataset_catalogue_filter <- function(filter) {
  key <- filter$name
  label <- catalogue_escape(filter$label)
  id <- paste0("donnees-", key)
  cat('<details class="dataset-filter" data-facet="', key, '"',
      if (length(filter$type) && filter$type %in% c("range", "features")) ' open' else '', '><summary>', label, '</summary><div class="dataset-filter-content">', sep = '')
  if (identical(filter$type, "search")) {
    cat('<input type="search" id="', id, '" data-filter="', key, '" aria-label="', label,
        '" placeholder="', catalogue_escape(filter$hint), '" list="', id, '-suggestions" autocomplete="off">',
        '<datalist id="', id, '-suggestions">',
        paste0('<option value="', catalogue_escape(filter$values), '"></option>', collapse = ''),
        '</datalist>', sep = '')
  } else if (identical(filter$type, "range")) {
    dataset_range_controls(filter)
  } else if (identical(filter$type, "features")) {
    cat('<div class="dataset-choices" role="group" aria-label="', label, '" aria-describedby="', id, '-help">', sep = '')
    for (choice in names(filter$values)) {
      cat('<label class="dataset-choice"><input type="checkbox" data-feature-type value="',
          catalogue_escape(filter$values[[choice]]), '">', catalogue_escape(choice), '</label>', sep = '')
    }
    cat('</div><p class="dataset-choice-help" id="', id,
        '-help">Chaque type coché doit être présent dans le jeu de données.</p>', sep = '')
  } else {
    catalogue_select(key, filter$label, filter$values, filter$help, "donnees", show_label = FALSE)
  }
  cat('</div></details>')
}

activity_choices <- function(filter) {
  key <- filter$name
  id <- paste0("activite-", key)
  all <- identical(key, "concept")
  options <- filter$values
  if (is.null(names(options))) names(options) <- options
  cat('<div class="activity-dropdown"><label for="', id, '">', catalogue_escape(filter$label), '</label>',
      '<button id="', id, '" type="button" aria-expanded="false" aria-controls="', id, '-choices">Tous</button>',
      '<fieldset hidden id="', id, '-choices" class="activity-choices" data-choices="', key,
      '" data-match="', if (all) 'all' else 'any', '"><legend class="visually-hidden">',
      catalogue_escape(filter$label), '</legend>', sep = '')
  if (all) cat('<p>Toutes les notions cochées doivent être présentes.</p>')
  if (key == "level") cat('<p>Les niveaux suggérés servent à orienter la recherche.</p>')
  for (name in names(options)) {
    cat('<label><input type="checkbox" name="', key, '" value="',
        catalogue_escape(options[[name]]), '">', catalogue_escape(name), '</label>', sep = '')
  }
  cat('</fieldset></div>')
}

catalogue_controls <- function(kind, count, filters) {
  ids <- c(donnees = "dataset-search", activite = "activity-search", document = "document-search",
           application = "application-search", ressource = "resource-query")
  panels <- c(donnees = "catalogue-filters", activite = "preparer-un-cours", document = "document-filters",
              application = "application-filters", ressource = "resource-filters")
  stopifnot(kind %in% names(ids))
  id <- unname(ids[[kind]])
  sidebar <- kind %in% c("activite", "donnees")
  section <- if (kind == "donnees") "jeux de données" else "activités"
  cat(if (sidebar) paste0('<div class="catalogue-controls" role="search" aria-label="Recherche et filtres des ', section, '">') else '<div class="catalogue-controls">',
      '<label class="catalogue-query" for="', id, '">',
      'Rechercher<input id="', id, '" data-query type="search" placeholder="',
      if (sidebar) 'Titre ou mot-clé' else 'Titre, notion, lieu, auteur ou cours', '" autocomplete="off"></label>',
      sep = '')
  cat('<details class="catalogue-filter-panel" id="', panels[[kind]], '" open>',
      '<summary>', if (kind == "activite") "Filtres" else "Affiner les résultats",
      '</summary><div class="catalogue-filter-fields">', sep = '')
  for (filter in filters) {
    if (kind == "donnees") dataset_catalogue_filter(filter)
    else if (kind == "activite" && filter$name != "type") activity_choices(filter)
    else if (kind == "activite") catalogue_select(filter$name, filter$label, filter$values, kind = kind)
    else catalogue_select(filter$name, filter$label, filter$values, filter$help, kind)
  }
  reset <- '<button type="button" class="catalogue-reset-link" data-reset>Réinitialiser</button>'
  cat('</div></details>', if (sidebar) paste0(reset, '</div><div class="', if (kind == 'donnees') 'dataset-matches' else 'activity-matches', '">') else '</div>',
      '<div class="catalogue-results-bar"><p data-result-count role="status" aria-live="polite">',
      count, if (sidebar) paste0(' ', section, '</p>') else ' ressources</p>', sep = '')
  if (!sidebar) cat(reset)
  cat('</div>',
      '<div class="catalogue-active-filters" data-active-filters aria-label="Filtres appliqués"></div>', sep = '')
}

catalogue_attributes <- function(values) {
  paste0(' data-', names(values), '="', catalogue_escape(values), '"', collapse = '')
}
