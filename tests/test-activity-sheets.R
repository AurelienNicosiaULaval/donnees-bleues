# Les filtres et les fiches utilisent les mêmes sujets et la même classification.
local({
  source("R/utils_activity_sheet.R")
  source("R/utils_activities.R")
  source("R/utils_catalogue_ui.R")
  nav <- catalogue_navigation()
  items <- pedagogical_activities(resource_catalogue())
  ids <- vapply(items, "[[", "", "id")
  records <- resource_extra()
  names(records) <- vapply(records, "[[", "", "id")
  stopifnot(all(names(nav$suggested_levels) %in% ids))
  all_subjects <- lapply(editorial_dataset_metadata(), dataset_subjects, nav$subjects)
  for (item in items) {
    metadata <- if (item$type == "activite") {
      yaml::read_yaml(sub("[.]html$", ".yml", item$url))
    } else records[[item$id]]
    x <- activity_sheet_item(metadata, ".")
    stopifnot(identical(x$school_levels, item$school_levels), identical(x$activity_path, item$activity_path),
      identical(x$subjects, item$subjects), identical(activity_author(x), activity_author(item)))
    if (length(item$related_datasets)) {
      expected <- unique(unlist(all_subjects[item$related_datasets], use.names = FALSE))
      stopifnot(identical(expected, item$subjects))
    }
    if (item$type == "activite") {
      stopifnot(length(x$steps) > 0L, all(vapply(x$steps, function(step) {
        is.character(step$task) && nzchar(step$task) && is.character(step$result) && nzchar(step$result)
      }, logical(1))))
    }
  }
  model <- list(id = "multi", type = "document")
  suggested <- list(multi = c("secondaire", "cegep"))
  a <- pedagogical_activities(list(model), list(), suggested)[[1L]]
  b <- pedagogical_activities(list(model), list(multi = list(school_levels = "universite")), suggested)[[1L]]
  stopifnot(a$suggested, identical(a$school_levels, suggested$multi), !b$suggested, identical(b$school_levels, "universite"))
  for (model in contribution_models) stopifnot(file.exists(sub("[.]html$", ".qmd", model$url)),
    file.exists(file.path("templates", paste0("modele-", model$file, ".md"))))
  # Les nouveaux gabarits se passent des deux anciennes rubriques.
  m <- yaml::read_yaml("datasets/bixi/activite-courte.yml")
  m$duration <- m$prerequisites <- NULL
  validate_activity_catalogue(activity_metadata_row(m, "test"))
  message(length(items), " fiches d’activité et quatre modèles cohérents.")
})
