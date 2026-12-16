# En-tête et actions des trois parcours. Les notices et les activités R partagent
# les règles de classement du catalogue, y compris les exceptions de navigation.yml.
source(if (file.exists("R/utils_resources.R")) "R/utils_resources.R" else if (file.exists("../R/utils_resources.R")) "../R/utils_resources.R" else "../../R/utils_resources.R")
source(file.path(resource_root, "R/utils_donnees_quebec.R"))

activity_sheet_item <- function(metadata, root) {
  nav <- catalogue_navigation(root)
  x <- metadata
  if (is.null(x$type)) {
    x$type <- "activite"
    x$related_datasets <- x$dataset_id
  }
  x <- pedagogical_activities(list(x), nav$activities, nav$suggested_levels)[[1L]]
  ids <- activity_values(x$related_datasets)
  x$datasets <- setNames(lapply(ids, function(id) read_yaml(file.path(root, "datasets", id, "metadata.yml"))), ids)
  x$subjects <- activity_subjects(x, lapply(x$datasets, dataset_subjects, nav$subjects), nav)
  if (x$type == "activite") {
    x$authors <- activity_authors(x, x$datasets[[1L]])
    x$steps <- read_yaml(file.path(root, "data/metadata/etapes.yml"))[[x$id]]
    if (!length(x$summary)) x$summary <- read_yaml(file.path(root, "data/metadata/fiches-activites.yml"))[[x$id]]$summary
  }
  x
}

activity_heading <- function(x, root) {
  h <- htmltools::tags
  path <- x$activity_path
  info <- function(label, values) {
    if (length(values)) h$div(h$dt(label), h$dd(paste(values, collapse = ", ")))
  }
  datasets <- lapply(x$datasets, function(m) {
    illustration <- file.path(root, "assets", "illustrations", "datasets", paste0(m$id, ".webp"))
    h$a(class = "sheet-activities lesson-dataset", href = file.path(root, "datasets", m$id, "fiche.html"),
      `aria-label` = paste("Ouvrir le jeu de données", m$title),
      h$img(src = illustration, alt = "", width = 960, height = 540),
      h$span(m$title))
  })
  # Les dates et les références restent disponibles sans ajouter de rubriques.
  citations <- dq_sources(if (x$type == "activite") x$dataset_id else x$id)
  stopifnot(length(x$summary) == 1L, nzchar(trimws(x$summary)))
  htmltools::tagList(
    h$nav(class = "activity-back", `aria-label` = "Retour au catalogue",
      h$a(href = file.path(root, "activites.html"), h$i(class = "bi bi-arrow-left", `aria-hidden` = "true"), " Activités pédagogiques")),
    h$header(class = "resource-detail-header lesson-heading", `data-resource-type` = x$type,
      `data-resource-id` = x$id, `data-activity-path` = path,
      `data-date-added` = x$date_added, `data-date-updated` = x$date_updated,
      lapply(citations, function(entry) h$meta(itemprop = "citation", content = entry$citation)),
      h$div(class = "lesson-title",
        h$div(class = "lesson-copy", h$h1(x$title), h$p(class = "lesson-intro", x$summary)),
        h$div(class = "lesson-links", htmltools::HTML(resource_type_badge(path, activity_paths[[path]])), datasets)),
      h$dl(class = "lesson-facts",
        info(if (x$suggested) "Niveaux suggérés" else "Niveau d’enseignement", school_levels[x$school_levels]),
        info(if (length(x$subjects) > 1L) "Sujets" else "Sujet", x$subjects),
        info("Notions", activity_values(x$concepts))),
      h$div(class = "lesson-creator", h$strong(activity_author(x)),
        if (length(x$personal_note)) h$p(h$span("Note personnelle"), " ", x$personal_note))))
}

lesson_actions <- function(labels, hrefs, downloads = rep(FALSE, length(labels)), hints = rep(list(NULL), length(labels))) {
  stopifnot(length(labels) == length(hrefs), length(hrefs) == length(downloads), all(nzchar(hrefs)))
  h <- htmltools::tags
  h$div(class = "lesson-actions", lapply(seq_along(labels), function(i) {
    icon <- if (downloads[i]) "download" else if (startsWith(hrefs[i], "#")) "arrow-down" else "box-arrow-up-right"
    h$a(href = hrefs[i], title = hints[[i]], download = if (downloads[i]) NA, h$i(class = paste0("bi bi-", icon), `aria-hidden` = "true"), " ", labels[i])
  }))
}

analysis_plan <- function(question, objectives, steps, downloads, details = NULL, qualifier = "") {
  stopifnot(length(question) == 1L, length(objectives) > 0L, length(steps) > 0L)
  h <- htmltools::tags
  hints <- lapply(names(downloads), function(tool) {
    if (tool == "R") details else paste("Dossier de démarrage", tool)
  })
  h$div(class = "analysis-plan",
    h$section(h$h2("Question scientifique"), h$p(question),
      h$h2("Objectifs de l’activité"), h$ul(lapply(activity_values(objectives), h$li))),
    h$section(h$h2("Étapes proposées"), h$ol(lapply(steps, function(step) {
      stopifnot(nzchar(step$task), nzchar(step$result))
      h$li(h$strong(step$task), h$ul(h$li(step$result)))
    }))),
    h$div(class = "lesson-downloads",
      lesson_actions(paste0("Télécharger pour ", names(downloads), qualifier),
        unname(downloads), rep(TRUE, length(downloads)), hints)))
}

render_lesson <- function(...) {
  cat("\n```{=html}\n", as.character(htmltools::tagList(...)), "\n```\n\n", sep = "")
}

render_notice_activity <- function(id, root = resource_root) {
  records <- resource_extra(root)
  x <- activity_sheet_item(records[[match(id, vapply(records, "[[", "", "id"))]], root)
  spec <- read_yaml(file.path(root, "data/metadata/fiches-activites.yml"))[[id]]
  x$summary <- spec$summary
  actions <- switch(x$activity_path,
    application = lesson_actions(c("Ouvrir", "Guide pour l’enseignement"), c(x$url, paste0("guide-", id, ".html"))),
    document = lesson_actions(c("Lire l’article", "Télécharger la discussion"),
      c(if (isTRUE(spec$internal)) paste0("article-", id, ".html") else if (length(x$article_url)) x$article_url else x$evidence_url,
        file.path(root, "assets/documents", id, paste0(id, ".qmd"))), c(FALSE, TRUE)),
    activite = analysis_plan(spec$question, spec$objectives, spec$steps, c(R = file.path(root, spec$kit)), spec$details))
  render_lesson(activity_heading(x, root), actions)
  if (x$activity_path == "activite" && knitr::is_html_output()) knitr::knit_exit()
}
