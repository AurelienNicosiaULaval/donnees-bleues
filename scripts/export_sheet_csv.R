# Rendre téléchargeable le CSV principal déjà distribué dans chaque trousse.
# Quarto fournit les pages rendues. Sans cette liste, reconstruire les CSV du catalogue.
source("R/utils_dataset_page.R")
output <- Sys.getenv("QUARTO_PROJECT_OUTPUT_DIR", "docs")
pages <- Sys.getenv("QUARTO_PROJECT_OUTPUT_FILES", "")
if (nzchar(pages)) pages <- strsplit(pages, "\n", fixed = TRUE)[[1L]]
for (m in editorial_dataset_metadata()) {
  page <- file.path("datasets", m$id, "fiche.html")
  if (length(pages) && any(nzchar(pages)) && !any(endsWith(pages, page))) next
  if (length(m$sheet$public_csv) || !m$publication$classroom$mode %in% c("frozen", "documentation")) next
  receipt <- dataset_kit_receipt(m, list(root = "."))
  table <- dataset_primary_kit_table(m, receipt)
  stopifnot(!is.null(table), identical(receipt$mode, m$publication$classroom$mode))
  directory <- file.path(output, "assets", "tables", m$id)
  dir.create(directory, recursive = TRUE, showWarnings = FALSE)
  target <- file.path(directory, basename(table$path))
  sha <- function(path) digest::digest(file = path, algo = "sha256")
  if (file.exists(target) && identical(sha(target), table$sha256)) next
  staging <- tempfile("table-", tmpdir = directory)
  dir.create(staging)
  tryCatch({
    extracted <- unzip(file.path("assets", "classroom", paste0(m$id, ".zip")), files = table$path, exdir = staging)
    stopifnot(length(extracted) == 1L, identical(sha(extracted), table$sha256), file.rename(extracted, target))
  }, finally = unlink(staging, recursive = TRUE))
}
