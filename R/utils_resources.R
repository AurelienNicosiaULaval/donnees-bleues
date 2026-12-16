resource_root <- if (file.exists("data/metadata/ressources.yml")) "." else if (file.exists("../data/metadata/ressources.yml")) ".." else "../.."
for (helper in c("editorial", "resource_identity", "catalogue_filters", "dataset_index")) {
  source(file.path(resource_root, "R", paste0("utils_", helper, ".R")))
}
# Catalogue commun : les métadonnées existantes restent la source de référence.
library(readr)
library(yaml)
library(htmltools)


resource_text <- function(x, fallback = "Non renseigné") {
  x <- as.character(unlist(x, use.names = FALSE))
  x <- x[!is.na(x) & nzchar(trimws(x))]
  if (length(x)) paste(x, collapse = "; ") else fallback
}
resource_escape <- function(x) as.character(htmlEscape(resource_text(x, ""), attribute = TRUE))
resource_url <- function(x) {
  stopifnot(length(x) == 1L, grepl("^https://", x))
  resource_escape(x)
}
resource_extra <- function(root = ".") {
  items <- read_yaml(file.path(root, "data/metadata/ressources.yml"))
  ids <- vapply(items, function(x) x$id, character(1))
  stopifnot(!anyDuplicated(ids), all(grepl("^[a-z0-9-]+$", ids)))
  for (x in items) {
    validate_resource_dates(x)
    stopifnot(x$type %in% c("document", "application"), length(x$authors) > 0,
              length(x$themes) > 0, nzchar(x$title), nzchar(x$description))
    resource_url(x$url)
    resource_url(x$evidence_url)
    if (!is.null(x$code_url)) resource_url(x$code_url)
  }
  items
}
resource_catalogue <- function(root = ".") {
  d <- read_csv(file.path(root, "data/metadata/catalogue.csv"), show_col_types = FALSE)
  a <- read_csv(file.path(root, "data/metadata/catalogue_activites.csv"), show_col_types = FALSE)
  d <- d[site_page_is_published(d$fiche, root), ]
  a <- a[site_page_is_published(a$activity_url, root), ]
  dataset_metadata <- lapply(d$id, function(id) read_yaml(file.path(root, "datasets", id, "metadata.yml")))
  nav <- catalogue_navigation(root)
  topics <- setNames(lapply(dataset_metadata, dataset_subjects, nav$subjects), d$id)
  result <- lapply(seq_len(nrow(d)), function(i) list(
    id = paste0("donnees-", d$id[i]), type = "donnees", title = d$title[i],
    description = dataset_metadata[[i]]$summary,
    subjects = topics[[d$id[i]]], themes = d$theme[i], concepts = d$concepts[i], search_aliases = d$search_aliases[i],
    authors = editorial_sources(dataset_metadata[[i]]), author_label = "Source des données", contributor = d$contributor_name[i],
    date_added = dataset_metadata[[i]]$date_added, date_updated = dataset_metadata[[i]]$date_updated,
    courses = dataset_metadata[[i]]$courses, url = sub("[.]qmd$", ".html", d$fiche[i])))
  result <- c(result, lapply(seq_len(nrow(a)), function(i) {
    j <- match(a$dataset_id[i], d$id)
    stopifnot(!is.na(j))
    activity_metadata <- read_yaml(file.path(root, sub("[.]qmd$", ".yml", a$activity_url[i])))
    list(id = a$id[i], type = "activite", title = a$title[i], description = a$question[i],
      subjects = topics[[d$id[j]]], themes = d$theme[j], concepts = a$concepts[i], search_aliases = a$search_aliases[i],
      authors = activity_authors(activity_metadata, dataset_metadata[[j]]), author_label = "Contribution pédagogique",
      date_added = activity_metadata$date_added, date_updated = activity_metadata$date_updated,
      contributor = d$contributor_name[j], courses = activity_metadata$courses,
      dataset_title = a$dataset_title[i], related_datasets = a$dataset_id[i],
      context = a$context[i],
      expected_output = activity_metadata$expected_output,
      pedagogical_status = a$pedagogical_status[i], access_mode = a$access_mode[i],
      url = sub("[.]qmd$", ".html", a$activity_url[i]))
  }))
  c(result, lapply(resource_extra(root), function(x) {
    x$subjects <- activity_subjects(x, topics, nav)
    x$activity_path <- nav$activities[[x$id]]$path
    x$url <- paste0("resources/", x$id, ".html")
    x
  }))
}
resource_labels <- c(donnees = "Données", activite = "Activités", document = "Documents", application = "Outils et tutoriels")
activity_paths <- c(activite = "Analyser sur son ordinateur", application = "Explorer en ligne",
                    document = "Lire et discuter")

school_levels <- c(secondaire = "Secondaire", cegep = "Cégep", universite = "Université")

activity_authors <- function(metadata, dataset) {
  if (length(metadata$authors)) metadata$authors else dataset$contributor_name
}

activity_author <- function(item) {
  authors <- activity_values(if (length(item$activity_authors)) item$activity_authors else item$authors)
  if (length(authors)) paste(authors, collapse = ", ") else "Auteur à préciser"
}

activity_values <- function(values) {
  values <- trimws(as.character(unlist(values, use.names = FALSE)))
  values[!is.na(values) & nzchar(values)]
}

activity_subjects <- function(x, topics, nav) {
  if (!length(x$related_datasets)) return(catalogue_group(x$themes, "subjects", nav))
  stopifnot(all(x$related_datasets %in% names(topics)))
  unique(unlist(topics[x$related_datasets], use.names = FALSE))
}

pedagogical_activities <- function(catalogue, classifications = catalogue_navigation(resource_root)$activities,
                                   suggestions = catalogue_navigation(resource_root)$suggested_levels) {
  items <- Filter(function(x) x$type != "donnees" && !startsWith(x$id, "billet-"), catalogue)
  lapply(items, function(x) {
    classification <- classifications[[x$id]]
    x$activity_path <- classification$path
    if (is.null(x$activity_path)) x$activity_path <- x$type
    stopifnot(length(x$activity_path) == 1L, x$activity_path %in% names(activity_paths))
    x$school_levels <- as.character(unlist(classification$school_levels))
    x$suggested <- !length(x$school_levels) && length(suggestions[[x$id]]) > 0
    if (x$suggested) x$school_levels <- activity_values(suggestions[[x$id]])
    stopifnot(all(x$school_levels %in% names(school_levels)))
    x
  })
}

home_resource_counts <- function(catalogue) {
  paths <- vapply(pedagogical_activities(catalogue), "[[", character(1), "activity_path")
  c(donnees = sum(vapply(catalogue, function(x) x$type == "donnees", logical(1))),
    setNames(tabulate(match(paths, names(activity_paths)), nbins = length(activity_paths)), names(activity_paths)))
}

render_resource_card <- function(x, filterable) {
  search <- resource_text(c(x$title, x$description, x$subjects, x$themes, x$concepts, x$search_aliases, x$authors, x$activity_authors, x$contributor, x$courses))
  themes <- if (filterable) paste(x$subjects, collapse = '||') else x$themes
  badge <- if (x$type == "donnees" || startsWith(x$id, "billet-")) resource_type_badge(x$type) else {
    path <- if (length(x$activity_path)) x$activity_path else x$type
    resource_type_badge(path, activity_paths[[path]])
  }
  concepts <- if (filterable) paste(catalogue_group(x$concepts, 'concepts'), collapse = '||') else x$concepts
  authors <- if (filterable) paste(x$authors, collapse = '||') else x$authors
  cat('<article class="resource-card"', if (filterable) ' data-catalogue-card' else '',
    ' data-title="', resource_escape(x$title), '" data-type="', x$type, '" data-theme="',
    resource_escape(themes), '" data-concept="', resource_escape(concepts), '" data-author="', resource_escape(authors),
    '" data-course="', resource_escape(x$courses),
    '" data-date-added="', x$date_added, '" data-date-updated="', x$date_updated,
    '" data-search="', resource_escape(search), '">', badge,
    '<h2><a href="', resource_escape(x$url), '">', resource_escape(x$title), '</a></h2>',
    '<p>', resource_escape(x$description), '</p>',
    '<p class="resource-card-author">', resource_escape(x$authors), '</p>', sep = '')
  if (length(x$courses)) cat('<p class="resource-card-courses">Utilisé dans ', resource_escape(editorial_course_label(x$courses)), '.</p>', sep = '')
  cat('</article>')
}

render_resource_cards <- function(type = NULL, filterable = FALSE) {
  items <- resource_catalogue()
  if (!is.null(type)) items <- Filter(function(x) x$type %in% type, items)
  cat('<div class="resource-grid" id="resource-results"',
      if (filterable) ' data-catalogue-results' else '', '>')
  for (x in items) render_resource_card(x, filterable)
  cat('</div>')
}

render_resource_catalogue <- function(type) {
  stopifnot(type %in% c("document", "application"))
  items <- Filter(function(x) x$type == type, resource_catalogue())
  cat('<section class="catalogue-editorial resource-catalogue" data-resource-catalogue="', type, '">', sep = '')
  subjects <- unlist(lapply(items, '[[', 'subjects'))
  concepts <- unlist(lapply(items, function(x) catalogue_group(x$concepts, 'concepts')))
  filters <- catalogue_filter_definitions(subjects, concepts)
  filters[[1]]$values <- sort(unique(subjects))
  catalogue_controls(type, length(items), filters)
  render_resource_cards(type, filterable = TRUE)
  cat('<p class="catalogue-empty" data-empty-catalogue hidden>Aucune ressource ne correspond aux filtres actuels.</p></section>')
}
render_resource_detail <- function(id, root = "..") {
  items <- resource_extra(root)
  x <- items[[match(id, vapply(items, function(x) x$id, character(1)))]]
  cat(resource_identity_html(x, x$type), '<p class="resource-kind">', resource_labels[x$type], ' · ', resource_escape(x$format), '</p>',
    '<p class="resource-intro">', resource_escape(x$description), '</p><dl class="resource-attribution">',
    '<dt>Auteur ou autrice</dt><dd>', resource_escape(x$authors), '</dd>',
    '<dt>Contribution au répertoire</dt><dd>', resource_escape(x$contributor), '</dd>',
    '<dt>Thèmes</dt><dd>', resource_escape(x$themes), '</dd>',
    '<dt>Utilisé dans</dt><dd>', resource_escape(resource_text(x$courses, "Usage en cours non documenté")), '</dd>',
    '<dt>Réutilisation</dt><dd>', resource_escape(x$license), '</dd></dl>',
    '<p><a class="dataset-button" href="', resource_url(x$url), '">',
    if (x$type == "application") 'Ouvrir la ressource' else 'Lire le document', '</a></p>', sep = '')
  if (!is.null(x$code_url)) cat('<p><a href="', resource_url(x$code_url), '">Consulter le code source</a></p>', sep = '')
  cat('<p>', resource_escape(x$note), '</p>')
  for (dataset in x$related_datasets) {
    stopifnot(grepl("^[a-z0-9-]+$", dataset), file.exists(file.path(root, "datasets", dataset, "metadata.yml")))
    cat('<p><a href="../datasets/', dataset, '/fiche.html">Consulter la fiche de données associée</a></p>', sep = '')
  }
  cat('<p><a href="', resource_url(x$evidence_url), '">Source de la notice</a> · <a href="../',
      if (x$type == "application") "applications.html" else "lectures.html",
      '">', if (x$type == "application") "Tous les outils et tutoriels" else "Toutes les lectures et documents", '</a></p>', sep = '')
}

# Shared masthead for authored document and application notices.
render_resource_notice_identity <- function(id, root = if (file.exists("data/metadata/ressources.yml")) "." else "..", show_record_dates = TRUE) {
  items <- resource_extra(root)
  index <- match(id, vapply(items, function(x) x$id, character(1)))
  if (is.na(index)) stop("Notice inconnue : ", id, call. = FALSE)
  item <- items[[index]]
  cat(resource_identity_html(item, item$type, show_dates = FALSE))
  if (show_record_dates) {
    cat('<details class="resource-record-dates"><summary>Dates de la fiche</summary>',
        resource_dates_html(item, compact = TRUE), '</details>')
  }
}
