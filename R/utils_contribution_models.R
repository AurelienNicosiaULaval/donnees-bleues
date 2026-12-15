# Une même fiche sert d’exemple et de ressource. Le bandeau n’apparaît qu’avec #modele.
contribution_models <- list(
  donnees = list(id = "rapports-accident", url = "datasets/rapports-accident/fiche.html",
    label = "Jeu de données", file = "donnees",
    fields = "Titre, résumé, unité d’observation, période, variables, fichiers, sources, licence et limites."),
  application = list(id = "permutations-accidents-quebec", url = "resources/permutations-accidents-quebec.html",
    label = "Explorer en ligne", file = "explorer",
    fields = "Lien vers l’outil, guide pour l’enseignement et provenance des données."),
  activite = list(id = "rapports-accident-permutation", url = "datasets/rapports-accident/activite-permutation.html",
    label = "Analyser sur son ordinateur", file = "analyser",
    fields = "Question scientifique, objectifs, étapes, résultats attendus et dossiers par logiciel."),
  document = list(id = "collecte-chant", url = "resources/collecte-chant.html",
    label = "Lire et discuter", file = "lire",
    fields = "Article à lire, questions, pistes de réponse et document de discussion.")
)

model_download <- function(model, root = ".") {
  htmltools::tags$a(href = file.path(root, "templates", paste0("modele-", model$file, ".md")),
    download = NA, "Télécharger le gabarit", htmltools::tags$span(class = "visually-hidden", paste("pour", model$label)))
}

model_banner <- function(type, id, root) {
  model <- contribution_models[[type]]
  if (!identical(model$id, id)) return(NULL)
  h <- htmltools::tags
  h$aside(id = "modele", class = "model-example",
    h$div(h$strong(paste("Fiche modèle ·", model$label)), h$p(model$fields)),
    h$div(model_download(model, root), h$a(href = file.path(root, "contribuer.html#modeles"), "Tous les modèles")))
}
