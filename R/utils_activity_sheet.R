# En-tête et actions des trois parcours. Les notices et les activités R partagent
# les règles de classement du catalogue, y compris les exceptions de navigation.yml.
source(if (file.exists("R/utils_resources.R")) "R/utils_resources.R" else if (file.exists("../R/utils_resources.R")) "../R/utils_resources.R" else "../../R/utils_resources.R")
source(file.path(resource_root, "R/utils_contribution_models.R"))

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
    x$description <- x$datasets[[1L]]$summary
    if (x$id == "rapports-accident-permutation") x$summary <- paste(
      "À partir des rapports de la SAAQ de 2022, la classe compare la proportion d’accidents avec victimes en semaine et la fin de semaine.",
      "Elle simule ensuite des permutations et confronte la p-valeur obtenue à une référence exacte.")
    x$note <- sub("^Durée indicative[^.]*[.] *", "", x$teacher_notes)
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
    h$a(href = file.path(root, "datasets", m$id, "fiche.html"),
      h$i(class = "bi bi-table", `aria-hidden` = "true"), " ", m$title)
  })
  note <- if (length(x$personal_note)) x$personal_note else x$note
  htmltools::tagList(
    model_banner(path, x$id, root),
    h$nav(class = "activity-back", `aria-label` = "Retour au catalogue",
      h$a(href = file.path(root, "activites.html"), h$i(class = "bi bi-arrow-left", `aria-hidden` = "true"), " Activités pédagogiques")),
    h$header(class = "resource-detail-header lesson-heading", `data-resource-type` = x$type,
      `data-resource-id` = x$id, `data-activity-path` = path,
      h$div(class = "lesson-title",
        h$h1(x$title),
        h$div(class = "lesson-links", htmltools::HTML(resource_type_badge(path, activity_paths[[path]])), datasets)),
      h$p(class = "lesson-intro", if (length(x$summary)) x$summary else x$description,
          if (x$type == "activite" && !length(x$summary)) htmltools::tagList(" ", h$strong("À produire"), " ", x$expected_output)),
      h$dl(class = "lesson-facts",
        info(if (x$suggested) "Niveaux suggérés" else "Niveau d’enseignement", school_levels[x$school_levels]),
        info(if (length(x$subjects) > 1L) "Sujets" else "Sujet", x$subjects),
        info("Notions", activity_values(x$concepts)),
        if (length(x$courses)) info("Utilisation en classe", editorial_course_label(x$courses))),
      h$div(class = "lesson-creator", h$strong(activity_author(x)),
        if (length(note)) h$p(h$span(if (length(x$personal_note)) "Note personnelle" else "Note pédagogique"), " ", note)),
      htmltools::HTML(resource_dates_html(x, compact = TRUE))))
}

lesson_actions <- function(labels, hrefs, downloads = rep(FALSE, length(labels))) {
  stopifnot(length(labels) == length(hrefs), length(hrefs) == length(downloads), all(nzchar(hrefs)))
  h <- htmltools::tags
  h$div(class = "lesson-actions", lapply(seq_along(labels), function(i) {
    icon <- if (downloads[i]) "download" else if (startsWith(hrefs[i], "#")) "arrow-down" else "box-arrow-up-right"
    h$a(href = hrefs[i], download = if (downloads[i]) NA, h$i(class = paste0("bi bi-", icon), `aria-hidden` = "true"), " ", labels[i])
  }))
}

analysis_plan <- function(question, objectives, steps, downloads, details = NULL) {
  stopifnot(length(question) == 1L, length(objectives) > 0L, length(steps) > 0L)
  h <- htmltools::tags
  h$div(class = "analysis-plan",
    h$section(h$h2("Question scientifique"), h$p(question),
      h$h2("Objectifs de l’activité"), h$ul(lapply(activity_values(objectives), h$li))),
    h$section(h$h2("Étapes proposées"), h$ol(lapply(steps, function(step) {
      stopifnot(nzchar(step$task), nzchar(step$result))
      h$li(h$strong(step$task), h$ul(h$li(step$result)))
    }))),
    h$section(class = "lesson-downloads", h$h2("Dossiers à télécharger"),
      lesson_actions(paste("Télécharger pour", names(downloads)), unname(downloads), rep(TRUE, length(downloads))),
      if (length(details)) h$p(details)))
}

render_lesson <- function(...) {
  cat("\n```{=html}\n", as.character(htmltools::tagList(...)), "\n```\n\n", sep = "")
}

render_notice_activity <- function(id, root = resource_root) {
  records <- resource_extra(root)
  x <- activity_sheet_item(records[[match(id, vapply(records, "[[", "", "id"))]], root)
  spec <- read_yaml(file.path(root, "data/metadata/fiches-activites.yml"))[[id]]
  x$summary <- spec$summary
  if (length(spec$note)) x$note <- spec$note
  actions <- switch(x$activity_path,
    application = lesson_actions(c("Ouvrir", "Guide pour l’enseignement"), c(x$url, "#guide-enseignement")),
    document = lesson_actions(c("Lire l’article", "Télécharger la discussion"),
      c(if (isTRUE(spec$internal)) "#lecture" else if (length(x$article_url)) x$article_url else x$evidence_url,
        file.path(root, "assets/documents", id, paste0(id, ".qmd"))), c(FALSE, TRUE)),
    activite = analysis_plan(spec$question, spec$objectives, spec$steps, c(R = file.path(root, spec$kit)), spec$details))
  render_lesson(activity_heading(x, root), actions)
}
