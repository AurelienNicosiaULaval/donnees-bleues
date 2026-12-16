contribution_models <- list(
  donnees = list(url = "modeles/donnees.html",
    label = "Jeu de données", file = "donnees",
    fields = "Titre, image, description des données, fichiers, dictionnaire des variables, sources et licence."),
  application = list(url = "modeles/explorer.html",
    label = "Explorer en ligne", file = "explorer",
    fields = "Lien vers l’outil, guide pour l’enseignement et provenance des données."),
  activite = list(url = "modeles/analyser.html",
    label = "Analyser sur son ordinateur", file = "analyser",
    fields = "Question scientifique, objectifs, étapes, résultats attendus et dossiers par logiciel."),
  document = list(url = "modeles/lire.html",
    label = "Lire et discuter", file = "lire",
    fields = "Article à lire, questions, pistes de réponse et document de discussion.")
)

model_download <- function(model, root = ".") {
  htmltools::tags$a(href = file.path(root, "templates", paste0("modele-", model$file, ".md")),
    download = NA, "Télécharger le gabarit", htmltools::tags$span(class = "visually-hidden", paste("pour", model$label)))
}

# Les consignes affichées viennent du gabarit que la personne télécharge.
model_fields <- function(model, root = ".") {
  path <- file.path(root, "templates", paste0("modele-", model$file, ".md"))
  lines <- readLines(path, encoding = "UTF-8")
  fields <- grep("^## ", lines)
  ends <- which(lines == "[À compléter]")
  stopifnot(identical(lines[1], paste("#", model$label)), length(fields) > 0,
    length(fields) == length(ends), all(fields < ends), all(ends < c(fields[-1], Inf)))
  values <- vapply(seq_along(fields), function(i) {
    trimws(paste(lines[(fields[i] + 1):(ends[i] - 1)], collapse = " "))
  }, character(1))
  stopifnot(all(nzchar(values)))
  setNames(values, sub("^## ", "", lines[fields]))
}

render_contribution_model <- function(slug, root = "..") {
  model <- contribution_models[[match(slug, vapply(contribution_models, function(m) m$file, ""))]]
  fields <- model_fields(model, root)
  h <- htmltools::tags
  block <- function(i, class = NULL, icon = NULL) {
    h$section(class = class, h$h2(if (length(icon)) h$i(class = paste("bi", icon), `aria-hidden` = "true"),
      names(fields)[i]), h$p(fields[[i]]))
  }
  data <- slug == "donnees"
  icons <- c(explorer = "bi-globe2", analyser = "bi-laptop", lire = "bi-book")
  path <- file.path(root, "contribuer.html")
  page <- h$article(class = "model-guide",
    h$nav(`aria-label` = "Modèles de fiches",
      h$a(href = paste0(path, "#modeles"), "← Tous les modèles"), model_download(model, root)),
    h$h1(paste("Modèle de fiche ·", model$label)),
    h$div(class = "model-header",
      h$div(class = "model-main", block(1, "model-title"), block(3)),
      if (data) block(2, "model-image", "bi-image") else
        h$div(class = "model-related", h$strong(h$i(class = paste("bi", icons[[slug]]), `aria-hidden` = "true"), model$label), block(2)),
      h$div(class = "model-facts", lapply(4:6, block)),
      if (!data) h$div(class = "model-author", block(7), block(8))),
    h$div(class = "model-parts", lapply(seq.int(if (data) 7 else 9, length(fields)), block)),
    h$a(class = "model-submit", href = paste0(path, "#proposition"), "Accéder au formulaire de proposition"))
  cat("\n```{=html}\n", as.character(page), "\n```\n\n", sep = "")
}
