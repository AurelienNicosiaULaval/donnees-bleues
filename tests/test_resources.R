# Each existing resource remains indexed; course use must be explicit.
source("R/utils_resources.R")
resource_test_items <- resource_catalogue()
resource_test_ids <- vapply(resource_test_items, function(x) x$id, character(1))
stopifnot(!anyDuplicated(resource_test_ids))
dataset_paths <- readr::read_csv("data/metadata/catalogue.csv", show_col_types = FALSE)$fiche
activity_pages <- readr::read_csv("data/metadata/catalogue_activites.csv", show_col_types = FALSE)$activity_url
stopifnot(length(resource_test_items) == sum(site_page_is_published(c(dataset_paths, activity_pages))) + length(resource_extra()))
stopifnot(all(vapply(resource_test_items, function(x) file.exists(sub("[.]html$", ".qmd", x$url)), logical(1))))
resource_test_bixi <- Filter(function(x) x$id == "tutoriel-bixi", resource_test_items)[[1]]
stopifnot(length(resource_test_bixi$courses) == 2,
  any(grepl("STT-4230", resource_test_bixi$courses)), any(grepl("STT-6230", resource_test_bixi$courses)))
stopifnot(resource_escape('<script>"&') == '&lt;script&gt;&quot;&amp;')
local({
  sample <- list(
    list(id = "jeu", type = "donnees"),
    list(id = "billet-exemple", type = "document"),
    list(id = "texte", type = "document"),
    list(id = "tutoriel-maisons-quebec", type = "application"),
    list(id = "outil", type = "application"))
  expected <- c(donnees = 1L, activite = 1L, application = 1L, document = 1L)
  stopifnot(identical(home_resource_counts(sample), expected))
  sample <- c(sample, list(list(id = "lecture-ajoutee", type = "document")))
  expected["document"] <- 2L
  items <- pedagogical_activities(sample, list(outil = list(school_levels = c("cegep", "universite"))))
  stopifnot(identical(home_resource_counts(sample), expected),
    identical(items[[3]]$school_levels, c("cegep", "universite")),
    identical(items[[4]]$school_levels, character()))
})
stopifnot(all(names(read_yaml("data/metadata/navigation.yml")$activities) %in%
  vapply(pedagogical_activities(resource_test_items), "[[", character(1), "id")))
rm(resource_test_items, resource_test_ids, resource_test_bixi, dataset_paths, activity_pages)
