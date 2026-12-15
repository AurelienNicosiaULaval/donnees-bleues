# Les dimensions et les catégories proviennent du même index que le catalogue.
dataset_sheet_preview <- function(m, ctx, table, receipt) {
  if (!isTRUE(m$publication$preview)) return(NULL)
  sheet <- m$sheet
  full <- length(sheet$public_csv) > 0L
  if (full) {
    path <- file.path(ctx$root, sheet$public_csv)
    hashes <- c(table$sha256, table$prepared_table_sha256)
    columns <- unlist(table$columns)
    rows <- table$rows
    classes <- rep(NA_character_, length(columns))
    classes[columns %in% sheet$text_columns] <- "character"
    labels <- unlist(sheet$column_labels)
  } else {
    path <- dataset_processed_csv(m, ctx)
    proof <- jsonlite::read_json(paste0(path, ".json"))
    stopifnot(identical(proof$dataset_id, m$id))
    hashes <- proof$preview_sha256
    columns <- unlist(proof$columns)
    rows <- proof$rows
    # Conserver les codes et la précision tels qu’ils figurent dans l’extrait public.
    classes <- "character"
    labels <- stats::setNames(columns, columns)
  }
  stopifnot(digest::digest(file = path, algo = "sha256") %in% hashes)
  data <- utils::read.csv(path, check.names = FALSE, fileEncoding = "UTF-8", colClasses = classes,
                          na.strings = if (full) c("", "NA") else "", stringsAsFactors = FALSE)
  stopifnot(nrow(data) == rows, identical(names(data), unname(columns)),
            !anyDuplicated(names(labels)), setequal(names(labels), names(data)))
  if (!full) {
    matches <- Filter(function(t) identical(basename(t$path), proof$prepared_file), receipt$tables)
    stopifnot(length(matches) == 1L)
    shown <- matches[[1L]]
    allowed <- intersect(names(data), unlist(shown$columns))
    stopifnot(length(allowed) > 0L)
    caption_detail <- m$preview_caption %||% m$preview_note %||% proof$selection
    preview_date <- substr(proof$prepared_at_utc, 1L, 10L)
    if (!proof$prepared_sha256 %in% c(shown$sha256, shown$prepared_table_sha256)) {
      # Une nouvelle édition peut garder le même nom de fichier. Reprendre les
      # colonnes déjà autorisées dans la table effectivement téléchargeable.
      out <- tempfile("extrait-fiche-")
      dir.create(out)
      on.exit(unlink(out, recursive = TRUE), add = TRUE)
      archived <- unzip(file.path(ctx$root, "assets/classroom", paste0(m$id, ".zip")), files = shown$path, exdir = out)
      stopifnot(identical(digest::digest(file = archived, algo = "sha256"), shown$sha256))
      distributed <- readr::read_csv(archived, col_types = readr::cols(.default = "c"),
                             na = "", progress = FALSE)[allowed]
      stopifnot(nrow(distributed) == shown$rows)
      positions <- unique(round(seq(1L, nrow(distributed), length.out = min(rows, nrow(distributed)))))
      data <- as.data.frame(distributed[positions, , drop = FALSE])
      rows <- nrow(data)
      preview_date <- substr(receipt$prepared_at_utc, 1L, 10L)
      caption_detail <- "Lignes régulièrement espacées dans le fichier téléchargeable, dans son ordre d’origine."
    } else if (length(allowed) != ncol(data)) {
      data <- data[allowed]
      caption_detail <- proof$selection
    }
    labels <- labels[names(data)]
  }
  counts <- paste(dataset_number(rows), "lignes ·", ncol(data), "colonnes")
  caption <- if (full) counts else if (length(m$sheet$preview_unit)) {
    paste(dataset_number(rows), m$sheet$preview_unit, "sur", dataset_number(table$rows), "·", ncol(data), "colonnes")
  } else paste("Extrait de", counts)
  if (length(m$sheet$preview_context)) caption <- paste(caption, m$sheet$preview_context, sep = " · ")
  list(data = data[names(labels)], labels = labels, caption = caption,
       detail = if (!full) caption_detail,
       file = if (!full) proof$prepared_file,
       date = if (!full) preview_date)
}

dataset_sheet_readme <- function(m, ctx) {
  if (length(m$readme_url)) return(m$readme_url)
  paths <- c("README.md", "docs/README.md", "source/README.md")
  present <- paths[file.exists(file.path(ctx$dataset_dir, paths))]
  target <- if (length(present)) paste0("datasets/", m$id, "/", present[1L]) else "README.md"
  paste0("https://github.com/AurelienNicosiaULaval/donnees-bleues/blob/main/", target)
}

dataset_sheet_guide <- function(ctx, title) {
  dict <- file.path(ctx$dataset_dir, "DICTIONNAIRE.md")
  path <- if (file.exists(dict)) dict else file.path(ctx$dataset_dir, "_variables.md")
  if (!file.exists(path)) return(NULL)
  lines <- readLines(path, warn = FALSE, encoding = "UTF-8")
  if (startsWith(lines[1L], "#")) lines <- lines[-1L]
  content <- commonmark::markdown_html(paste(lines, collapse = "\n"), extensions = "table")
  # Les tableaux de définitions se lisent une variable à la fois, même sur téléphone.
  doc <- xml2::read_html(paste0("<main>", content, "</main>"), encoding = "UTF-8")
  for (tab in xml2::xml_find_all(doc, "//main//table")) {
    headers <- xml2::xml_text(xml2::xml_find_all(tab, "./thead/tr/th"))
    group <- xml2::xml_add_sibling(tab, "div", class = "sheet-guide-fields", .where = "before")
    for (row in xml2::xml_find_all(tab, "./tbody/tr")) {
      cells <- xml2::xml_find_all(row, "./td")
      stopifnot(length(headers) == length(cells))
      item <- xml2::xml_add_child(group, "details")
      summary <- xml2::xml_add_child(item, "summary")
      for (node in xml2::xml_contents(cells[[1L]])) xml2::xml_add_child(summary, node)
      details <- xml2::xml_add_child(item, "dl")
      for (j in seq_along(cells)[-1L]) {
        field <- xml2::xml_add_child(details, "div")
        xml2::xml_add_child(field, "dt", headers[j])
        definition <- xml2::xml_add_child(field, "dd")
        for (node in xml2::xml_contents(cells[[j]])) xml2::xml_add_child(definition, node)
      }
    }
    xml2::xml_remove(tab)
  }
  content <- paste(as.character(xml2::xml_children(xml2::xml_find_first(doc, "//main"))), collapse = "\n")
  h <- htmltools::tags
  h$dialog(id = "dictionnaire-variables", class = "sheet-dictionary-dialog",
    `aria-labelledby` = "titre-dictionnaire", onclick = "if (event.target === this) this.close()",
    h$div(class = "sheet-dictionary-head", h$h2(id = "titre-dictionnaire", title),
      h$form(method = "dialog", h$button(type = "submit", autofocus = NA, "Fermer"))),
    h$div(class = "sheet-variable-guide", htmltools::HTML(content)))
}

dataset_sheet_api <- function(m, ctx) {
  h <- htmltools::tags
  api <- m$sheet$api_import
  if (length(api)) {
    examples <- lapply(names(api$examples), function(label) {
      code <- readLines(file.path(ctx$dataset_dir, api$examples[[label]]), encoding = "UTF-8")
      h$details(h$summary(label), h$pre(h$code(paste(code, collapse = "\n"))))
    })
    return(h$details(class = "sheet-api", h$summary("API Données Québec"), h$p(api$description), examples))
  }
  sources <- dq_sources(m$id)
  if (!length(sources)) return(NULL)
  urls <- vapply(sources, function(s) paste0("https://www.donneesquebec.ca/recherche/api/3/action/package_show?id=", s$package_id), "")
  code <- paste0("notices <- c(\n  ", paste(encodeString(urls, quote = '"'), collapse = ",\n  "),
    "\n)\nfichiers <- lapply(notices, function(url) {\n  fiche <- jsonlite::fromJSON(url)\n  stopifnot(isTRUE(fiche$success))\n  fiche$result$resources[c(\"name\", \"format\", \"url\")]\n})\nfichiers")
  script <- file.path("datasets", m$id, "actualiser-api.R")
  h$details(class = "sheet-api", h$summary("API Données Québec"),
    if (file.exists(file.path(ctx$root, script))) h$div(
      h$p("Pour acquérir les données à jour, exécuter ce script depuis la racine de la trousse décompressée."),
      h$pre(h$code(paste0('source("', script, '")')))),
    h$details(h$summary("Repérer les fichiers du producteur avec R"), h$pre(h$code(code))))
}

render_dataset_sheet <- function(related_resource = NULL) {
  ctx <- dataset_current_context()
  m <- dataset_read_metadata(ctx$dataset_dir)
  sheet <- m$sheet
  receipt <- dataset_kit_receipt(m, ctx)
  mode <- m$publication$classroom$mode
  stopifnot(identical(mode, "external") || identical(mode, receipt$mode))
  subjects <- yaml::read_yaml(file.path(ctx$root, "data/metadata/navigation.yml"))$subjects
  entry <- dataset_index_entry(m, receipt, subjects)
  table <- dataset_primary_kit_table(m, receipt)
  preview <- dataset_sheet_preview(m, ctx, table, receipt)
  h <- htmltools::tags
  raw <- htmltools::HTML
  relative <- function(path) paste(ctx$relative_root, path, sep = "/")
  kit <- if (length(receipt)) relative(paste0("assets/classroom/", m$id, ".zip"))
  catalogue <- relative("catalogue.html")
  readme <- dataset_sheet_readme(m, ctx)
  original <- dataset_squish(m$original_data_url, m$source_url)
  feature_labels <- names(dataset_feature_choices)[match(entry$feature, dataset_feature_choices)]
  features <- Map(function(value, label) {
    h$a(class = "sheet-feature", href = paste0(catalogue, "?feature=", utils::URLencode(value, reserved = TRUE)), label)
  }, entry$feature, feature_labels)
  activity_links <- lapply(dataset_read_activity_items(ctx), function(item) {
    h$li(h$a(href = dataset_activity_href(item), item$title))
  })
  related_links <- dataset_related_links(m, ctx)
  illustration <- paste0("assets/illustrations/datasets/", m$id, ".webp")
  icon <- function(name) h$i(class = paste("bi", paste0("bi-", name)), `aria-hidden` = "true")
  stat <- function(label, value) h$div(h$dt(label), h$dd(value))
  title <- m$title
  prefix <- paste0(m$short_title, " : ")
  if (startsWith(title, prefix)) {
    title <- htmltools::tagList(h$span(paste0(m$short_title, " :")), " ",
      h$span(substring(title, nchar(prefix) + 1L)))
  }
  hero <- h$header(class = "resource-detail-header sheet-header", `data-resource-type` = "donnees",
    `data-resource-id` = m$id,
    h$div(class = "sheet-intro",
      h$h1(title), h$p(class = "sheet-summary", m$summary),
      h$div(class = "sheet-tags", raw(dataset_topic_links(entry, catalogue)), features),
      h$dl(class = "dataset-key-numbers", stat("Lignes", dataset_number(entry$rows)),
        stat("Colonnes", dataset_number(entry$columns)),
        stat("Ajout au catalogue", h$time(datetime = m$date_added, resource_date_label(m$date_added)))),
      if (mode %in% c("external", "source_required")) h$p(class = "sheet-scope", entry$scope)),
    if (length(activity_links) || nzchar(related_links)) h$section(class = "sheet-activities", id = "activites-pedagogiques",
      if (file.exists(file.path(ctx$root, illustration))) h$img(src = relative(illustration), alt = ""),
      h$div(h$h2("Activités associées"), h$ul(activity_links), raw(related_links))))
  tabular <- mode %in% c("frozen", "documentation") && length(table) > 0L
  direct <- if (length(sheet$public_csv)) relative(sheet$public_csv) else if (tabular)
    relative(file.path("assets", "tables", m$id, basename(table$path))) else m$download_url %||% original
  action <- if (identical(mode, "documentation")) "Télécharger l’index (CSV)" else if (tabular)
    "Télécharger le CSV" else m$download_label %||% "Obtenir le fichier à la source"
  access <- h$section(class = "sheet-access", h$h2("Accès aux données"),
    if (mode == "source_required") h$p(class = "dataset-access-condition", m$publication$classroom$reason),
    if (mode == "documentation") h$p("La trousse contient l’index de téléchargement et le répertoire des ressources géographiques."),
    h$div(class = "sheet-actions",
      h$a(class = "sheet-primary", href = direct, download = if (tabular) basename(table$path) else m$download_filename,
          `data-download-file` = if (!tabular && length(m$download_url)) m$download_filename,
          icon(if (tabular || length(m$download_url)) "download" else "box-arrow-up-right"), action),
      h$a(href = readme, icon("github"), "Lire le README sur GitHub"),
      if (direct != original) h$a(href = original, icon("box-arrow-up-right"), "Données d’origine")),
    if (length(m$feature_link)) h$p(h$a(href = m$feature_link$href, m$feature_link$label)),
    if (!is.null(related_resource)) h$p(id = "ressource-complementaire", related_resource$prefix,
      h$a(href = related_resource$href, related_resource$label), related_resource$suffix),
    if (mode == "source_required") h$a(href = kit, download = NA, "Télécharger les scripts d’acquisition (ZIP)"))
  dictionary_title <- if (length(m$dictionary_preview_file) || length(m$dictionary_page_url)) paste("Dictionnaire des", entry$columns, "variables") else
    if (file.exists(file.path(ctx$dataset_dir, "DICTIONNAIRE.md"))) "Dictionnaire des données" else
      if (identical(mode, "documentation")) "Guide des ressources" else "Guide des variables"
  dialog <- if (length(m$dictionary_preview_file)) {
    dataset_dictionary_dialog(file.path(ctx$dataset_dir, m$dictionary_preview_file),
      names(sheet$column_labels) %||% unlist(table$columns) %||% unlist(m$variables_principales), dictionary_title, m$dictionary_page_url)
  } else dataset_sheet_guide(ctx, dictionary_title)
  dictionary <- if (!is.null(dialog)) {
    h$button(type = "button", class = "sheet-dictionary", `aria-haspopup` = "dialog",
      `aria-controls` = "dictionnaire-variables",
      onclick = "document.getElementById('dictionnaire-variables').showModal()",
      icon("book"), h$strong(dictionary_title))
  } else if (length(m$dictionary_page_url)) {
    h$a(class = "sheet-dictionary", href = m$dictionary_page_url, icon("book"), h$strong(dictionary_title))
  }
  overview <- if (!is.null(preview)) h$section(class = "sheet-preview", id = "apercu-interactif",
    h$div(class = "sheet-preview-title", h$div(h$h2("Aperçu des données"), h$p(preview$caption)), dictionary), dialog,
    dataset_sheet_table(preview$data, preview$labels)) else
      h$section(class = "sheet-preview", h$div(class = "sheet-preview-title", h$h2("Variables du jeu"), dictionary), dialog)
  limits <- dataset_list(m$essential_limits %||% m$notes)
  notes <- if (length(limits)) h$section(class = "sheet-notes", h$h2(id = "limites-essentielles", "Remarques importantes"),
    h$ul(lapply(limits, h$li)))
  api_option <- dataset_sheet_api(m, ctx)
  imports <- dataset_sheet_imports(m, table, mode, api_option, readme, kit)
  official <- lapply(dq_citation_records(m$id), function(entry) {
    url <- entry$page_url
    linked <- sub(dq_escape(url), as.character(h$a(href = url, url)), dq_escape(entry$citation), fixed = TRUE)
    h$div(h$dt("Données Québec"), h$dd(h$p(raw(linked)), h$a(class = "sheet-terms", href = entry$license_url, entry$license_title)))
  })
  credits <- lapply(m$source_credits, function(credit) {
    h$div(h$dt(credit$role), h$dd(h$p(h$a(href = credit$url, credit$reference)),
      if (length(credit$note)) h$p(credit$note), h$a(class = "sheet-terms", href = credit$terms_url, credit$terms)))
  })
  if (!length(credits)) credits <- htmltools::tagList(
    h$div(h$dt("Source"), h$dd(h$a(href = m$source_url, m$source_name))),
    h$div(h$dt("Réutilisation"), h$dd(h$p(m$license),
      if (length(m$publication$license_url)) h$a(class = "sheet-terms", href = m$publication$license_url, "Conditions de la source"))),
    if (length(m$contributor_name)) h$div(h$dt("Contribution"), h$dd(m$contributor_name, " · ", m$contributor_role)),
    if (length(m$courses)) h$div(h$dt("Utilisation en cours"), h$dd(editorial_course_label(m$courses))))
  sources <- h$section(class = "sheet-sources", id = "sources-et-contributions", h$h2("Sources et licences"),
    h$dl(class = "sheet-credits", official, credits), if (length(m$reference_note)) h$p(m$reference_note), raw(resource_dates_html(m, compact = TRUE)))
  source(file.path(ctx$root, "R/utils_contribution_models.R"))
  content <- htmltools::renderTags(h$section(class = "dataset-editorial dataset-sheet",
    model_banner("donnees", m$id, ctx$relative_root),
    hero, access, overview, notes, imports, sources))
  knitr::asis_output(paste0("\n```{=html}\n", content$html, "\n```\n\n"), meta = content$dependencies)
}

dataset_sheet_imports <- function(m, table, mode, api_option, readme, kit) {
  h <- htmltools::tags
  sheet <- m$sheet
  id_cols <- unlist(sheet$text_columns)
  if (mode == "frozen" && !length(sheet$public_csv)) {
    sheet$archive_url <- sheet$archive_url %||% paste0("https://donneesbleues.ca/assets/classroom/", m$id, ".zip")
    if (!length(id_cols)) id_cols <- grep("(^[iI][dD]_|_[iI][dD]$|^code_|_code$|^CD_)", unlist(table$columns), value = TRUE)
  }
  csv_url <- m$download_url
  r_types <- if (length(id_cols)) paste0(',\n  colClasses = c(', paste0(encodeString(id_cols, quote = '"'), ' = "character"', collapse = ', '), ')')
  py_types <- if (length(id_cols)) paste0(',\n    dtype={', paste0('"', id_cols, '": "string"', collapse = ', '), '}')
  r_code <- paste0('url <- "', csv_url, '"\ndonnees <- read.csv(url', r_types, ')\nhead(donnees)')
  py_code <- paste0('import pandas as pd\n\nurl = "', csv_url, '"\ndonnees = pd.read_csv(url', py_types, ')\nprint(donnees.head())')
  if (length(sheet$archive_url)) {
    r_code <- paste0('archive <- tempfile(fileext = ".zip")\ndownload.file("', sheet$archive_url,
      '", archive, mode = "wb")\nfichier <- unz(archive, "', table$path,
      '")\ndonnees <- read.csv(fichier', r_types, ')\nhead(donnees)')
    py_code <- paste0('from io import BytesIO\nfrom urllib.request import urlopen\nfrom zipfile import ZipFile\nimport pandas as pd\n\nurl = "',
      sheet$archive_url, '"\nwith urlopen(url) as reponse, ZipFile(BytesIO(reponse.read())) as archive:\n    with archive.open("',
      table$path, '") as fichier:\n        donnees = pd.read_csv(fichier',
      if (length(id_cols)) paste0(', dtype={', paste0('"', id_cols, '": "string"', collapse = ', '), '}'),
      ')\nprint(donnees.head())')
  }
  available <- mode == "frozen" || (length(m$download_url) && grepl("[.]csv($|[?])", m$download_url, ignore.case = TRUE))
  acquire <- mode == "source_required"
  if (!available && !acquire && is.null(api_option)) return(NULL)
  h$section(class = "sheet-imports", id = "importer-les-donnees", h$h2("Importer les données"),
    h$div(class = "sheet-import-options",
      if (acquire) h$details(h$summary("R"), h$p("Depuis la racine de la trousse décompressée, avec un accès à la source de l’ISQ."),
        h$pre(h$code(paste0("source(\"preparer-donnees.R\")\ndonnees <- read.csv(\"", m$processed_file, "\", check.names = FALSE)\nhead(donnees)")))),
      if (available) h$details(h$summary("R"), h$pre(h$code(r_code)),
        if (length(kit) && !length(sheet$public_csv)) h$p(id = "fichiers-et-reproductibilite",
          h$a(href = kit, download = NA, "Télécharger la trousse complète (ZIP)"), " · ",
          h$a(href = paste0(kit, ".json"), "Provenance des fichiers"),
          if (length(m$download_url)) htmltools::tagList(" · ", h$a(href = m$download_url, m$download_label)))),
      if (available) h$details(h$summary("Python"), h$pre(h$code(py_code))),
      api_option, h$a(href = readme, "GitHub")))
}

dataset_dictionary_dialog <- function(path, columns, title, source_url) {
  h <- htmltools::tags
  variables <- utils::read.csv(path, colClasses = "character", fileEncoding = "UTF-8",
    na.strings = character(), check.names = FALSE)
  fields <- c(description_fr = "Définition", unit = "Unité", type = "Type", notes = "Notes", transformation = "Transformation",
    allowed_values = "Valeurs possibles", missing_semantics = "Valeurs manquantes",
    source_table = "Table source", source_field = "Champ source", role = "Rôle", quality_rule = "Contrôle de qualité")
  fields <- fields[names(fields) %in% names(variables)]
  stopifnot(all(c("variable", "label_fr") %in% names(variables)), length(fields) > 0L,
    !anyDuplicated(variables$variable), setequal(variables$variable, columns))
  entries <- lapply(match(columns, variables$variable), function(i) {
    row <- variables[i, ]
    values <- lapply(names(fields), function(field) {
      if (nzchar(row[[field]])) h$div(h$dt(fields[[field]]), h$dd(row[[field]]))
    })
    h$details(name = "variable-du-dictionnaire",
      h$summary(h$span(h$code(row$variable), h$span(row$label_fr))), h$dl(values))
  })
  h$dialog(id = "dictionnaire-variables", class = "sheet-dictionary-dialog",
    `aria-labelledby` = "titre-dictionnaire", onclick = "if (event.target === this) this.close()",
    h$div(class = "sheet-dictionary-head", h$h2(id = "titre-dictionnaire", title),
      h$form(method = "dialog", h$button(type = "submit", autofocus = NA, "Fermer"))),
    h$div(class = "sheet-dictionary-entries", entries),
    if (nzchar(dataset_squish(source_url, ""))) h$div(class = "sheet-dictionary-source",
      h$a(href = source_url, "Consulter le fichier source")))
}

dataset_sheet_table <- function(data, labels) {
  h <- htmltools::tags
  headers <- Map(function(label, name) {
    h$th(scope = "col", h$span(label), if (label != name) h$small(name))
  }, unname(labels), names(data))
  container <- h$table(class = "display stripe hover", h$thead(h$tr(headers)))
  language <- list(search = "Rechercher", searchPlaceholder = "Dans le tableau",
    info = "_START_ à _END_ sur _TOTAL_", infoEmpty = "0 ligne",
    infoFiltered = "(sur _MAX_ au total)", zeroRecords = "Aucune ligne ne correspond à la recherche.",
    emptyTable = "Aucune ligne", thousands = " ",
    paginate = list(previous = "Précédent", `next` = "Suivant"))
  navigation <- DT::JS("
    const wrapper = table.table().container();
    const scroller = wrapper.querySelector('.dataTables_scrollBody');
    scroller.tabIndex = 0;
    scroller.setAttribute('role', 'region');
    scroller.setAttribute('aria-label', 'Tableau de données à défilement horizontal');
    const label = document.createElement('label');
    label.append('Aller à la colonne ');
    const select = document.createElement('select');
    const prompt = new Option('Choisir une colonne', '', true, true);
    prompt.disabled = true;
    select.add(prompt);
    table.columns().every(function (index) {
      select.add(new Option(this.header().querySelector('span').textContent, index));
    });
    label.append(select);
    wrapper.querySelector('.sheet-column-jump').append(label);
    select.addEventListener('change', function () {
      const header = table.column(Number(select.value)).header();
      const head = wrapper.querySelector('.dataTables_scrollHead');
      scroller.scrollLeft = head.scrollLeft + header.getBoundingClientRect().left - head.getBoundingClientRect().left;
      select.selectedIndex = 0;
    });
  ")
  options <- list(scrollX = TRUE, searchDelay = 0L, pageLength = 10L, ordering = FALSE, pagingType = "simple",
    dom = "<'sheet-table-tools'<'sheet-column-jump'>f>t<'sheet-table-footer'ip>",
    language = language,
    columnDefs = list(list(targets = "_all", defaultContent = "Non disponible",
      render = DT::JS("function(value, type) {
        if (value == null || value === '') return type === 'display' ? 'Non disponible' : '';
        if (typeof value === 'number' && (type === 'display' || type === 'filter'))
          return String(value).replace('.', ',');
        return value;
      }"))))
  DT::datatable(data, container = container, rownames = FALSE, selection = "none",
    elementId = "table-apercu", width = "100%", options = options, callback = navigation)
}
