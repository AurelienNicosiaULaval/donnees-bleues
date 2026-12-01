source(if (file.exists("R/utils_dataset_index.R")) "R/utils_dataset_index.R" else "../../R/utils_dataset_index.R")
source(if (file.exists("R/utils_donnees_quebec.R")) "R/utils_donnees_quebec.R" else "../../R/utils_donnees_quebec.R")
source(if (file.exists("R/utils_editorial.R")) "R/utils_editorial.R" else "../../R/utils_editorial.R")
source(if (file.exists("R/utils_resource_identity.R")) "R/utils_resource_identity.R" else "../../R/utils_resource_identity.R")
`%||%` <- function(x, y) {
  if (is.null(x) || length(x) == 0L || all(is.na(x))) y else x
}

dataset_html_escape <- function(value) {
  value <- as.character(value %||% "")
  value[is.na(value)] <- ""
  value <- gsub("&", "&amp;", value, fixed = TRUE)
  value <- gsub("<", "&lt;", value, fixed = TRUE)
  value <- gsub(">", "&gt;", value, fixed = TRUE)
  value <- gsub('"', "&quot;", value, fixed = TRUE)
  value <- gsub("'", "&#39;", value, fixed = TRUE)
  value
}

dataset_squish <- function(value, fallback = "Je ne sais pas.") {
  value <- trimws(gsub("\\s+", " ", as.character(value %||% "")))
  if (length(value) == 0L || is.na(value) || value == "") fallback else value
}

dataset_collapse <- function(value, sep = "; ") {
  value <- unlist(value %||% character(), use.names = FALSE)
  value <- trimws(as.character(value))
  value <- value[!is.na(value) & value != ""]
  paste(value, collapse = sep)
}

dataset_list <- function(value) {
  value <- unlist(value %||% character(), use.names = FALSE)
  value <- trimws(as.character(value))
  value[!is.na(value) & value != ""]
}

dataset_flag_true <- function(value) {
  value <- value %||% FALSE
  if (is.logical(value)) {
    return(isTRUE(value[[1]]))
  }

  value <- tolower(trimws(as.character(value[[1]])))
  value %in% c("true", "yes", "oui", "1")
}

dataset_find_root <- function(start) {
  start <- normalizePath(start, mustWork = FALSE)
  if (file.exists(start) && !dir.exists(start)) {
    start <- dirname(start)
  }

  current <- start
  repeat {
    if (file.exists(file.path(current, "_quarto.yml"))) {
      return(current)
    }
    parent <- dirname(current)
    if (identical(parent, current)) {
      return(getwd())
    }
    current <- parent
  }
}

dataset_current_context <- function() {
  input <- tryCatch(knitr::current_input(dir = TRUE), error = function(e) NA_character_)
  if (length(input) == 0L || is.na(input) || input == "") {
    input <- getwd()
  }

  input <- normalizePath(input, mustWork = FALSE)
  dataset_dir <- if (dir.exists(input)) input else dirname(input)
  root <- dataset_find_root(dataset_dir)

  if (!file.exists(file.path(dataset_dir, "metadata.yml"))) {
    candidates <- list.dirs(file.path(root, "datasets"), recursive = FALSE, full.names = TRUE)
    candidates <- candidates[file.exists(file.path(candidates, "metadata.yml"))]
    current_name <- basename(dirname(input))
    match <- candidates[basename(candidates) == current_name]
    if (length(match) > 0L) {
      dataset_dir <- match[[1]]
    }
  }

  root_prefix <- paste0(normalizePath(root, mustWork = FALSE), .Platform$file.sep)
  dataset_norm <- normalizePath(dataset_dir, mustWork = FALSE)
  relative_dataset <- if (startsWith(dataset_norm, root_prefix)) {
    substring(dataset_norm, nchar(root_prefix) + 1L)
  } else {
    dataset_norm
  }
  depth <- if (relative_dataset == "" || relative_dataset == ".") {
    0L
  } else {
    length(strsplit(relative_dataset, "/", fixed = TRUE)[[1]])
  }
  relative_root <- if (depth == 0L) "." else paste(rep("..", depth), collapse = "/")

  list(
    root = root,
    dataset_dir = dataset_dir,
    relative_root = relative_root
  )
}

dataset_read_metadata <- function(dataset_dir) {
  if (!requireNamespace("yaml", quietly = TRUE)) {
    stop("Le package yaml est requis.", call. = FALSE)
  }
  yaml::read_yaml(file.path(dataset_dir, "metadata.yml"))
}

dataset_score_total <- function(metadata) {
  values <- suppressWarnings(as.numeric(unlist(metadata$zero_waste %||% numeric(), use.names = FALSE)))
  total <- sum(values, na.rm = TRUE)
  if (length(values) == 0L || is.na(total)) NA_real_ else total
}

dataset_score_segments <- function(total) {
  filled <- if (is.na(total)) 0L else max(0L, min(5L, ceiling(total / 30 * 5)))
  paste(vapply(seq_len(5), function(i) {
    class <- if (i <= filled) "dataset-score-segment is-filled" else "dataset-score-segment"
    paste0('<span class="', class, '"></span>')
  }, character(1)), collapse = "")
}

dataset_image_src <- function(metadata, ctx) {
  id <- dataset_squish(metadata$id, basename(ctx$dataset_dir))
  candidates <- file.path(ctx$root, "assets", "cards", paste0(id, c(".webp", ".jpg", ".jpeg", ".png")))
  existing <- candidates[file.exists(candidates)]
  filename <- if (length(existing) > 0L) basename(existing[[1]]) else "catalogue.png"
  paste(ctx$relative_root, "assets", "cards", filename, sep = "/")
}

dataset_read_activity_items <- function(ctx) {
  activity_files <- list.files(
    ctx$dataset_dir,
    pattern = "^activite-.*[.]yml$",
    full.names = TRUE
  )

  if (length(activity_files) == 0L) {
    return(list())
  }

  lapply(sort(activity_files), yaml::read_yaml)
}

dataset_badge_list <- function(items, class = "dataset-chip", max_items = 6L) {
  items <- head(unique(dataset_list(items)), max_items)
  if (length(items) == 0L) {
    return("")
  }

  paste(vapply(items, function(item) {
    paste0('<span class="', class, '">', dataset_html_escape(item), '</span>')
  }, character(1)), collapse = "")
}

dataset_activity_href <- function(item) {
  url <- dataset_squish(item$activity_url, "")
  if (url == "") {
    return("")
  }

  basename(sub("[.]qmd$", ".html", url))
}

dataset_activity_status_label <- function(item) {
  access_mode <- dataset_squish(item$access_mode, "")
  switch(
    access_mode,
    frozen = "Fichiers inclus",
    documentation = "Documentation incluse",
    source_required = "Acquisition préalable",
    ""
  )
}

dataset_activity_cards <- function(metadata, ctx) {
  activities <- dataset_read_activity_items(ctx)

  if (length(activities) == 0L) {
    return("")
  }

  cards <- vapply(activities, function(item) {
    href <- dataset_activity_href(item)
    status <- dataset_activity_status_label(item)
    meta <- c(item$duration, status[nzchar(status)])
    paste0('<article class="dataset-activity-card"><h3><a href="', dataset_html_escape(href), '">',
      dataset_html_escape(item$title), '</a></h3><p>', dataset_html_escape(paste(meta, collapse = " · ")),
      '</p></article>')
  }, character(1))
  paste(cards, collapse = "\n")
}

dataset_contributor_badge <- function(metadata) {
  name <- dataset_squish(metadata$contributor_name, "")
  if (name == "") {
    return("")
  }

  role <- dataset_squish(metadata$contributor_role, "")
  role_html <- if (role == "") "" else paste0("<small>", dataset_html_escape(role), "</small>")

  paste0(
    '<div class="dataset-contributor-badge">',
    '<span>Contribution à la fiche</span>',
    "<strong>", dataset_html_escape(name), "</strong>",
    role_html,
    paste0("<small>Cours : ", dataset_html_escape(if (length(metadata$courses)) paste(unlist(metadata$courses), collapse = "; ") else "usage non documenté"), "</small>"),
    "</div>"
  )
}

dataset_processed_csv <- function(metadata, ctx) {
  if (!isTRUE(metadata$publication$preview)) return(NA_character_)

  id <- dataset_squish(metadata$id, basename(ctx$dataset_dir))
  preview_declared <- dataset_squish(
    metadata$preview_file,
    file.path("assets", "previews", paste0(id, ".csv"))
  )
  preview_path <- file.path(ctx$root, preview_declared)
  if (file.exists(preview_path)) preview_path else NA_character_
}

dataset_relative_path <- function(path, root) {
  path <- normalizePath(path, mustWork = FALSE)
  root <- normalizePath(root, mustWork = FALSE)
  root_prefix <- paste0(root, .Platform$file.sep)
  if (startsWith(path, root_prefix)) {
    substring(path, nchar(root_prefix) + 1L)
  } else {
    path
  }
}

dataset_read_preview <- function(csv_path, n_max = 500L, col_classes = NA) {
  if (is.na(csv_path) || !file.exists(csv_path)) {
    return(NULL)
  }
  tryCatch({
    data <- utils::read.csv(
      csv_path,
      nrows = n_max,
      stringsAsFactors = FALSE,
      check.names = FALSE,
      colClasses = col_classes
    )
    attr(data, "dataset_preview_n_max") <- n_max
    data
  }, error = function(e) NULL)
}

dataset_type_label <- function(x) {
  if (is.numeric(x)) {
    "num."
  } else if (inherits(x, "Date") || inherits(x, "POSIXt")) {
    "date"
  } else if (is.logical(x)) {
    "logique"
  } else {
    "cat."
  }
}

dataset_preview_table <- function(
  data,
  max_rows = 120L,
  max_cols = 12L,
  table_id = NULL,
  interactive = FALSE,
  toolbar = TRUE
) {
  if (is.null(data) || nrow(data) == 0L || ncol(data) == 0L) {
    return('<p class="dataset-empty-result">Aucun aperçu tabulaire local disponible.</p>')
  }

  data <- as.data.frame(data)
  n_visible_rows <- min(nrow(data), max_rows)
  n_visible_cols <- min(ncol(data), max_cols)
  visible <- data[
    seq_len(n_visible_rows),
    seq_len(n_visible_cols),
    drop = FALSE
  ]

  header <- paste(vapply(seq_along(visible), function(j) {
    label <- dataset_html_escape(names(visible)[[j]])
    if (interactive) {
      paste0(
        '<th scope="col" aria-sort="none"><button type="button" class="dataset-sort-button" data-dataset-sort="',
        j - 1L,
        '">',
        label,
        '<span aria-hidden="true"></span></button></th>'
      )
    } else {
      paste0('<th scope="col">', label, '</th>')
    }
  }, character(1)), collapse = "")

  rows <- vapply(seq_len(nrow(visible)), function(i) {
    values <- vapply(visible[i, , drop = TRUE], function(value) {
      value <- dataset_squish(value, "")
      if (nchar(value) > 80L) paste0(substr(value, 1, 77), "...") else value
    }, character(1))
    paste0("<tr><td>", paste(dataset_html_escape(values), collapse = "</td><td>"), "</td></tr>")
  }, character(1))

  limit_notes <- character()
  if (nrow(data) > nrow(visible)) {
    limit_notes <- c(
      limit_notes,
      paste0(
        "aperçu limité aux ",
        format(nrow(visible), big.mark = " ", scientific = FALSE),
        " premières lignes lues"
      )
    )
  }
  if (ncol(data) > ncol(visible)) {
    limit_notes <- c(
      limit_notes,
      paste0(
        "aperçu limité aux ",
        format(ncol(visible), big.mark = " ", scientific = FALSE),
        " premières colonnes"
      )
    )
  }
  limit_note <- if (length(limit_notes) == 0L) {
    ""
  } else {
    paste0('<p class="dataset-table-note">', dataset_html_escape(paste(limit_notes, collapse = "; ")), '.</p>')
  }

  table_html <- paste0(
    '<div class="dataset-result-table-wrap" tabindex="0" role="region" aria-label="Tableau de données, défilement horizontal"><table class="dataset-result-table">',
    '<thead><tr>', header, '</tr></thead>',
    '<tbody>', paste(rows, collapse = ""), '</tbody>',
    '</table></div>',
    limit_note
  )

  if (!interactive) {
    return(table_html)
  }

  table_id <- dataset_squish(table_id, "dataset-interactive-table")

  paste0(
    '<div class="dataset-datatable" id="', dataset_html_escape(table_id), '">',
    if (toolbar) paste0('<div class="dataset-datatable-toolbar">',
    '<label><span>Recherche</span><input type="search" data-dataset-search placeholder="Filtrer"></label>',
    '<label><span>Lignes</span><select data-dataset-page-size>',
    '<option value="10">10</option>',
    '<option value="25">25</option>',
    '<option value="50">50</option>',
    '<option value="100">100</option>',
    '</select></label>',
    '<span class="dataset-datatable-count" data-dataset-count role="status" aria-live="polite"></span>',
    '</div>'),
    table_html,
    '<div class="dataset-datatable-pager">',
    '<button type="button" data-dataset-prev>Précédent</button>',
    '<span data-dataset-page aria-live="polite"></span>',
    '<button type="button" data-dataset-next>Suivant</button>',
    '</div>',
    '</div>'
  )
}

dataset_result_stats <- function(data, metadata, csv_path, root) {
  if (!is.null(data)) {
    data <- as.data.frame(data)
    n_num <- sum(vapply(data, is.numeric, logical(1)))
    n_cat <- sum(vapply(data, function(x) is.character(x) || is.factor(x), logical(1)))
    missing_pct <- if (nrow(data) * ncol(data) == 0L) 0 else mean(is.na(data)) * 100
    source_label <- if (is.na(csv_path)) "Métadonnées" else basename(csv_path)
    stats <- list(
      "Lignes dans l'aperçu" = format(nrow(data), big.mark = " ", scientific = FALSE),
      "Lignes de la référence documentaire" = dataset_squish(metadata$n_rows),
      "Colonnes dans le CSV" = format(ncol(data), big.mark = " ", scientific = FALSE),
      "Variables num." = n_num,
      "Valeurs manquantes" = paste0(round(missing_pct, 1), " %"),
      "Aperçu" = source_label
    )
  } else {
    stats <- list(
      "Lignes de la référence documentaire" = dataset_squish(metadata$n_rows),
      "Colonnes de la référence documentaire" = dataset_squish(metadata$n_cols),
      "Format" = dataset_squish(metadata$format),
      "Aperçu" = "Métadonnées"
    )
  }

  paste(vapply(names(stats), function(name) {
    paste0(
      '<div class="dataset-r-stat"><span>', dataset_html_escape(name), '</span>',
      '<strong>', dataset_html_escape(stats[[name]]), '</strong></div>'
    )
  }, character(1)), collapse = "")
}

dataset_chart_svg <- function(data, metadata, ctx) {
  if (!isTRUE(metadata$publication$preview)) return("")
  chart_path <- file.path("assets/charts", paste0(metadata$id, ".svg"))
  if (!file.exists(file.path(ctx$root, chart_path))) stop("Graphique déclaré absent : ", metadata$id, call. = FALSE)
  relative_path <- paste(ctx$relative_root, chart_path, sep = "/")
  # La description des axes et la table de données restent accessibles sans l'image.
  description <- paste(metadata$chart$title, metadata$chart$x_label, metadata$chart$y_label, sep = ". ")
  paste0('<figure class="dataset-chart-figure"><img class="dataset-r-chart" src="',
    dataset_html_escape(relative_path), '" alt="', dataset_html_escape(description),
    '" loading="lazy"><figcaption>', dataset_html_escape(description),
    '. Voir la sélection des lignes et la table consultable de cet extrait.</figcaption></figure>')
}

dataset_r_code <- function(metadata, ctx, csv_path) {
  id <- dataset_squish(metadata$id, basename(ctx$dataset_dir))
  if (!is.na(csv_path) && file.exists(csv_path)) {
    relative_csv <- dataset_relative_path(csv_path, ctx$root)
    paste(
      "library(dplyr)",
      "",
      paste0('donnees <- read.csv("', relative_csv, '", check.names = FALSE)'),
      "",
      "glimpse(donnees)",
      "donnees |> summarise(lignes = n(), colonnes = ncol(donnees))",
      sep = "\n"
    )
  } else {
    paste(
      "library(yaml)",
      "",
      paste0('metadata <- yaml::read_yaml("datasets/', id, '/metadata.yml")'),
      "data.frame(",
      "  champ = c(\"theme\", \"territoire\", \"unite\", \"niveau\"),",
      "  valeur = c(metadata$theme, metadata$geography, metadata$unit, metadata$level)",
      ")",
      sep = "\n"
    )
  }
}

dataset_datatable_script <- function() {
  paste(
    "<script>",
    "(function() {",
    "  function normalize(value) {",
    "    return (value || '').toString().toLocaleLowerCase('fr-CA');",
    "  }",
    "  function numericValue(value) {",
    "    var cleaned = (value || '').toString().replace(/\\s/g, '').replace(',', '.');",
    "    if (!/^[-+]?\\d*(\\.\\d+)?$/.test(cleaned) || cleaned === '' || cleaned === '-' || cleaned === '+') {",
    "      return null;",
    "    }",
    "    var parsed = Number(cleaned);",
    "    return Number.isFinite(parsed) ? parsed : null;",
    "  }",
    "  function initDatatable(root) {",
    "    if (root.dataset.enhanced === 'true') return;",
    "    root.dataset.enhanced = 'true';",
    "    var table = root.querySelector('table');",
    "    var tbody = root.querySelector('tbody');",
    "    if (!table || !tbody) return;",
    "    var rows = Array.from(tbody.querySelectorAll('tr'));",
    "    var search = root.querySelector('[data-dataset-search]');",
    "    var pageSize = root.querySelector('[data-dataset-page-size]');",
    "    var count = root.querySelector('[data-dataset-count]');",
    "    var page = root.querySelector('[data-dataset-page]');",
    "    var prev = root.querySelector('[data-dataset-prev]');",
    "    var next = root.querySelector('[data-dataset-next]');",
    "    var sortButtons = Array.from(root.querySelectorAll('[data-dataset-sort]'));",
    "    var state = { query: '', size: 10, page: 1, sortCol: null, sortDir: 1 };",
    "    function filteredRows() {",
    "      var query = normalize(state.query);",
    "      var filtered = query === '' ? rows.slice() : rows.filter(function(row) {",
    "        return normalize(row.textContent).indexOf(query) !== -1;",
    "      });",
    "      if (state.sortCol !== null) {",
    "        filtered.sort(function(a, b) {",
    "          var av = a.children[state.sortCol] ? a.children[state.sortCol].textContent.trim() : '';",
    "          var bv = b.children[state.sortCol] ? b.children[state.sortCol].textContent.trim() : '';",
    "          var an = numericValue(av);",
    "          var bn = numericValue(bv);",
    "          var result;",
    "          if (an !== null && bn !== null) {",
    "            result = an - bn;",
    "          } else {",
    "            result = normalize(av).localeCompare(normalize(bv), 'fr-CA', { numeric: true });",
    "          }",
    "          return result * state.sortDir;",
    "        });",
    "      }",
    "      return filtered;",
    "    }",
    "    function render() {",
    "      var filtered = filteredRows();",
    "      var totalPages = Math.max(1, Math.ceil(filtered.length / state.size));",
    "      state.page = Math.min(Math.max(1, state.page), totalPages);",
    "      var start = (state.page - 1) * state.size;",
    "      var visible = filtered.slice(start, start + state.size);",
    "      filtered.forEach(function(row) { tbody.appendChild(row); });",
    "      rows.filter(function(row) { return filtered.indexOf(row) === -1; }).forEach(function(row) { tbody.appendChild(row); });",
    "      rows.forEach(function(row) { row.hidden = true; });",
    "      visible.forEach(function(row) { row.hidden = false; });",
    "      if (count) count.textContent = filtered.length + ' ligne' + (filtered.length > 1 ? 's' : '');",
    "      if (page) page.textContent = 'Page ' + state.page + ' / ' + totalPages;",
    "      if (prev) prev.disabled = state.page <= 1;",
    "      if (next) next.disabled = state.page >= totalPages;",
    "      sortButtons.forEach(function(button) {",
    "        var indicator = button.querySelector('span');",
    "        if (!indicator) return;",
    "        var col = Number(button.dataset.datasetSort);",
    "        button.closest('th').setAttribute('aria-sort', col === state.sortCol ? (state.sortDir === 1 ? 'ascending' : 'descending') : 'none');",
    "        indicator.textContent = col === state.sortCol ? (state.sortDir === 1 ? ' ↑' : ' ↓') : '';",
    "      });",
    "    }",
    "    if (search) {",
    "      search.addEventListener('input', function(event) {",
    "        state.query = event.target.value;",
    "        state.page = 1;",
    "        render();",
    "      });",
    "    }",
    "    if (pageSize) {",
    "      state.size = Number(pageSize.value) || 10;",
    "      pageSize.addEventListener('change', function(event) {",
    "        state.size = Number(event.target.value) || 10;",
    "        state.page = 1;",
    "        render();",
    "      });",
    "    }",
    "    if (prev) prev.addEventListener('click', function() { state.page -= 1; render(); });",
    "    if (next) next.addEventListener('click', function() { state.page += 1; render(); });",
    "    sortButtons.forEach(function(button) {",
    "      button.addEventListener('click', function() {",
    "        var col = Number(button.dataset.datasetSort);",
    "        if (state.sortCol === col) {",
    "          state.sortDir = state.sortDir * -1;",
    "        } else {",
    "          state.sortCol = col;",
    "          state.sortDir = 1;",
    "        }",
    "        state.page = 1;",
    "        render();",
    "      });",
    "    });",
    "    render();",
    "  }",
    "  function initDocumentationPanel() {",
    "    var panel = document.getElementById('documentation');",
    "    if (!panel) return;",
    "    function openForHash() {",
    "      if (!window.location.hash) return;",
    "      var id = window.location.hash.slice(1);",
    "      if (id === 'documentation') {",
    "        panel.open = true;",
    "        return;",
    "      }",
    "      var target = document.getElementById(decodeURIComponent(id));",
    "      if (!target) return;",
    "      for (var parent = target.parentElement; parent; parent = parent.parentElement) {",
    "        if (parent.tagName === 'DETAILS') parent.open = true;",
    "      }",
    "      target.scrollIntoView();",
    "    }",
    "    window.addEventListener('hashchange', openForHash);",
    "    openForHash();",
    "  }",
    "  function initAll() {",
    "    initDocumentationPanel();",
    "    document.querySelectorAll('.dataset-datatable').forEach(initDatatable);",
    "  }",
    "  if (document.readyState === 'loading') {",
    "    document.addEventListener('DOMContentLoaded', initAll);",
    "  } else {",
    "    initAll();",
    "  }",
    "})();",
    "</script>",
    sep = "\n"
  )
}

dataset_metadata_table <- function(metadata, table_id = NULL, interactive = FALSE) {
  data <- data.frame(
    champ = c("theme", "territoire", "unite", "niveau", "format"),
    valeur = c(
      dataset_squish(metadata$theme),
      dataset_squish(metadata$geography),
      dataset_squish(metadata$unit),
      dataset_squish(metadata$level),
      dataset_squish(metadata$format)
    )
  )
  dataset_preview_table(
    data,
    max_rows = 5L,
    max_cols = 2L,
    table_id = table_id,
    interactive = interactive
  )
}

dataset_preview_unavailable <- function(metadata) {
  source_name <- dataset_squish(metadata$source_name, "la source officielle")
  source_url <- dataset_squish(metadata$source_url, "")
  source_link <- if (source_url == "") {
    dataset_html_escape(source_name)
  } else {
    paste0(
      '<a href="', dataset_html_escape(source_url), '">',
      dataset_html_escape(source_name),
      "</a>"
    )
  }

  paste0(
    '<div class="dataset-preview-unavailable">',
    '<strong>Aperçu tabulaire non publié</strong>',
    '<p>Cette fiche ne contient pas encore d’extrait public de lignes réelles. ',
    'Les métadonnées restent décrites dans la documentation; ',
    'consultez ', source_link, ' pour accéder à la source complète.</p>',
    '</div>'
  )
}

dataset_preview_note <- function(metadata, csv_path, root) {
  note <- dataset_squish(metadata$preview_note, "")
  if (note != "") {
    return(dataset_html_escape(note))
  }

  if (!is.na(csv_path) && file.exists(csv_path)) {
    return(paste0(
      "Extrait public de la table préparée à partir de la source officielle, limité à 120 lignes pour une exploration rapide."
    ))
  }

  "Aucun extrait public de lignes réelles n’est disponible dans cette fiche."
}

render_dataset_minimal_result <- function() {
  # L'aperçu interactif est rendu une seule fois dans l'en-tête de fiche.
  # Les blocs conservés dans les fiches plus bas ne doivent pas répéter ni
  # maquiller des métadonnées comme des observations.
  invisible(NULL)
}

dataset_access_example <- function(m, ctx, receipt) {
  # L’API CKAN décrit les fichiers offerts par le producteur. Ceux-ci peuvent
  # être des flux, des archives ou des CSV et demandent des lecteurs différents.
  api <- m$source_api_url
  sources <- Filter(function(x) identical(x$status, "verified"), dq_sources(m$id))
  if (is.null(api) && length(sources)) {
    api <- paste0("https://www.donneesquebec.ca/recherche/api/3/action/package_show?id=", sources[[1]]$package_id)
  }
  code <- function(r, python) {
    paste0('<details><summary>R</summary><pre><code>', dataset_html_escape(r),
      '</code></pre></details><details><summary>Python</summary><pre><code>',
      dataset_html_escape(python), '</code></pre></details>')
  }
  api_html <- ""
  if (length(api)) {
    r <- paste0('url <- "', api, '"\nfiche <- jsonlite::fromJSON(url)\nstopifnot(isTRUE(fiche$success))\nfiche$result$resources[c("name", "format", "url")]')
    py <- paste0('import json\nfrom urllib.request import urlopen\n\nurl = "', api,
      '"\nwith urlopen(url) as reponse:\n    fiche = json.load(reponse)\nfor fichier in fiche["result"]["resources"]:\n    print(fichier["name"], fichier["format"], fichier["url"])')
    api_html <- paste0('<section class="dataset-code-access"><h2>Accès par API</h2><p>Consulter les fichiers et leurs adresses dans la notice Données Québec. Les résultats suivent les mises à jour de la source.</p>', code(r, py), '</section>')
  }
  if (!dataset_has_python_import(m, receipt)) return(api_html)
  url <- m$download_url
  if (identical(receipt$mode, "frozen")) {
    table <- dataset_primary_kit_table(m, receipt)
    path <- table$path
    url <- paste0("https://donneesbleues.ca/assets/classroom/", m$id, ".zip")
    r <- paste0('archive <- tempfile(fileext = ".zip")\ndownload.file("', url, '", archive, mode = "wb")\n',
      'fichier <- unz(archive, "', path, '")\ndonnees <- read.csv(fichier, check.names = FALSE, colClasses = "character")\nhead(donnees)')
    py <- paste0('import csv, io, zipfile\nfrom urllib.request import urlopen\n\nwith urlopen("', url,
      '") as reponse:\n    archive = zipfile.ZipFile(io.BytesIO(reponse.read()))\nwith archive, archive.open("', path,
      '") as fichier:\n    lignes = csv.DictReader(io.TextIOWrapper(fichier, encoding="utf-8-sig"))\n    print(next(lignes))')
  } else {
    r <- paste0('donnees <- read.csv("', url, '", check.names = FALSE, colClasses = "character")\nhead(donnees)')
    py <- paste0('import csv, io\nfrom urllib.request import urlopen\n\nwith urlopen("', url,
      '") as reponse:\n    lignes = csv.DictReader(io.TextIOWrapper(reponse, encoding="utf-8-sig"))\n    print(next(lignes))')
  }
  paste0('<section class="dataset-code-access"><h2>Importer les données</h2>', code(r, py), '</section>', api_html)
}

dataset_related_links <- function(m, ctx) {
  extra <- yaml::read_yaml(file.path(ctx$root, "data/metadata/ressources.yml"))
  extra <- Filter(function(x) !startsWith(x$id, "billet-") && m$id %in% x$related_datasets, extra)
  if (!length(extra)) return("")
  paste0('<ul class="dataset-related-list">', paste(vapply(extra, function(x)
    paste0('<li><a href="', ctx$relative_root, '/resources/', dataset_html_escape(x$id),
      '.html">', dataset_html_escape(x$title), '</a></li>'), character(1)), collapse = ''), '</ul>')
}

render_dataset_detail_header <- function(related_resource = NULL) {
  if (isTRUE(getOption("knitr.in.progress"))) {
    cat("\n```{=html}\n")
    on.exit(cat("\n```\n\n"))
  }
  ctx <- dataset_current_context()
  m <- dataset_read_metadata(ctx$dataset_dir)
  receipt <- dataset_kit_receipt(m, ctx)
  subjects <- yaml::read_yaml(file.path(ctx$root, 'data/metadata/navigation.yml'))$subjects
  entry <- dataset_index_entry(m, receipt, subjects)
  esc <- dataset_html_escape
  activities <- dataset_activity_cards(m, ctx)
  links <- dataset_related_links(m, ctx)
  frozen <- identical(receipt$mode, "frozen")
  source <- dataset_squish(m$original_data_url, m$source_url)
  kit <- paste0(ctx$relative_root, '/assets/classroom/', m$id, '.zip')
  download <- function(url, text, filename = NULL, primary = TRUE) {
    paste0('<a class="dataset-button', if (!primary) ' secondary', '" href="', esc(url), '"',
      if (length(filename)) paste0(' download="', esc(filename), '" data-download-file="', esc(filename), '"'),
      '>', esc(text), '</a>')
  }
  cat('<section class="dataset-detail-shell dataset-editorial"><header class="dataset-teacher-hero resource-detail-header">',
    '<nav class="dataset-breadcrumb" aria-label="Fil d’Ariane"><a href="', ctx$relative_root, '/catalogue.html">Données</a></nav>',
    '<div class="dataset-intro-grid"><div class="dataset-intro-main">',
    resource_identity_html(m, "donnees", show_dates = FALSE), '<h1>', esc(m$title), '</h1>',
    '<p class="dataset-summary">', esc(m$summary), '</p><div class="dataset-topics" aria-label="Sujets">',
    dataset_topic_links(entry, paste0(ctx$relative_root, '/catalogue.html')), '</div>',
    '<dl class="dataset-key-numbers"><div><dt>Lignes</dt><dd>', dataset_number(entry$rows),
    '</dd></div><div><dt>Colonnes</dt><dd>', dataset_number(entry$columns), '</dd></div><div><dt>Ajout au catalogue</dt><dd><time datetime="',
    esc(m$date_added), '">', resource_date_label(m$date_added), '</time></dd></div></dl>',
    '<p class="dataset-size-scope">', esc(entry$scope), '</p></div>', sep = '')
  if (nzchar(activities) || nzchar(links)) cat('<section class="dataset-relations" id="activites-pedagogiques"><h2>Activités associées</h2>',
    activities, links, '</section>', sep = '')
  cat('</div><dl class="dataset-record-facts">', sep = '')
  facts <- c('Une ligne' = m$unit, Territoire = m$geography, Période = m$observation_period)
  cat(paste0('<div><dt>', esc(names(facts)), '</dt><dd>', esc(facts), '</dd></div>', collapse = ''), '</dl>', sep = '')
  cat('<h2 class="dataset-access-title">Accès aux données</h2><div class="dataset-hero-actions">', sep = '')
  if (frozen) {
    if (length(m$download_url)) cat(download(m$download_url, m$download_label, m$download_filename))
    cat('<a class="dataset-button', if (length(m$download_url)) ' secondary', '" href="', esc(kit),
        '" download>Télécharger les données préparées (ZIP)</a>',
        '<a class="dataset-text-action" href="', esc(source), '">Accéder aux données d’origine</a>', sep = '')
  } else {
    cat(download(if (length(m$download_url)) m$download_url else source, 'Accéder aux données', m$download_filename))
  }
  cat('</div>', sep = '')
  if (frozen) {
    cat('<p class="dataset-version">', if (length(m$data_version)) paste0('Version fixe ', esc(m$data_version), ' · '),
      'Trousse préparée le ', resource_date_label(substr(receipt$prepared_at_utc, 1, 10)), '.</p>',
      '<details class="dataset-preparation"><summary>Préparation des données</summary><p>', esc(receipt$selection),
      '</p><p><a href="https://github.com/AurelienNicosiaULaval/donnees-bleues/tree/main/datasets/', esc(m$id),
      '">Fichiers de préparation sur GitHub</a> · <a href="', esc(paste0(kit,'.json')), '">Contenu et provenance de la trousse</a></p></details>', sep='')
  } else if (!is.null(receipt)) {
    note <- if (receipt$mode == 'source_required') 'Les données doivent être obtenues auprès de la source.' else 'La trousse contient la documentation du jeu.'
    cat('<p class="dataset-access-condition">', note, ' <a href="', esc(kit), '" download>',
      if (receipt$mode == 'source_required') 'Télécharger les scripts d’acquisition (ZIP)' else 'Télécharger les documents (ZIP)', '</a></p>', sep='')
  }
  cat('</header>', sep='')
  if (length(m$feature_link)) cat('<p class="dataset-feature-link"><a href="', esc(m$feature_link$href),
    '">', esc(m$feature_link$label), '</a></p>', sep='')
  if (!is.null(related_resource)) cat('<p id="ressource-complementaire">', esc(related_resource$prefix), '<a href="',
    esc(related_resource$href), '">', esc(related_resource$label), '</a>', esc(related_resource$suffix), '</p>', sep='')
  cat('<section class="dataset-variables-panel" aria-labelledby="fiche-variables"><h2 id="fiche-variables">Variables et fichiers</h2>', sep='')
  if (length(m$table_overview)) cat('<details><summary>Tables du jeu</summary><dl>',
    paste0('<dt>', esc(names(m$table_overview)), '</dt><dd>', esc(unlist(m$table_overview, use.names=FALSE)), '</dd>', collapse=''), '</dl></details>', sep='')
  if (frozen) {
    table <- dataset_primary_kit_table(m, receipt)
    cat('<details><summary>Colonnes du fichier préparé</summary><p><code>', esc(basename(table$path)), '</code></p><ul class="dataset-column-list">',
      paste0('<li><code>', esc(unlist(table$columns)), '</code></li>', collapse=''), '</ul></details>', sep='')
  }
  cat('<details class="dataset-variable-definitions"><summary>Description des variables</summary><div class="dataset-variable-body">', sep='')
  invisible(NULL)
}

render_dataset_after_variables <- function() {
  if (isTRUE(getOption("knitr.in.progress"))) {
    cat("\n```{=html}\n")
    on.exit(cat("\n```\n\n"))
  }
  ctx <- dataset_current_context()
  m <- dataset_read_metadata(ctx$dataset_dir)
  receipt <- dataset_kit_receipt(m, ctx)
  esc <- dataset_html_escape
  cat('</div></details></section>', sep='')
  csv_path <- dataset_processed_csv(m, ctx)
  preview <- dataset_read_preview(csv_path, col_classes = unlist(m$publication$preview_column_classes %||% NA))
  if (isTRUE(m$publication$preview) && is.null(preview)) stop("Aperçu déclaré absent : ", m$id)
  if (!is.null(preview)) {
    cat('<section class="dataset-r-lab" id="apercu-interactif"><h2>Aperçu des lignes</h2>',
      '<p class="dataset-preview-caption">', esc(dataset_squish(m$preview_caption,
        paste0(nrow(preview), ' lignes dans l’extrait publié.'))), '</p>',
      '<details class="dataset-preview-method"><summary>Colonnes et sélection de l’aperçu</summary><p>',
      dataset_preview_note(m, csv_path, ctx$root), '</p></details>',
      '<p class="dataset-scroll-hint">Faire défiler le tableau horizontalement pour voir les autres colonnes.</p>',
      dataset_preview_table(preview, max_rows=120L, max_cols=10L, table_id='dataset-header-result-table', interactive=TRUE),
      '<details><summary>Graphique de l’aperçu</summary>', dataset_chart_svg(preview, m, ctx), '</details></section>', sep='')
  }
  limits <- dataset_list(m$essential_limits %||% m$notes)
  if (length(limits)) cat('<section class="dataset-essential-limits" aria-labelledby="limites-essentielles"><h2 id="limites-essentielles">Remarques importantes sur le jeu de données</h2><ul>',
    paste0('<li>', esc(limits), '</li>', collapse=''), '</ul></section>', sep='')
  cat(dataset_access_example(m, ctx, receipt),
    '<details class="dataset-doc-panel" id="documentation"', if (isTRUE(m$documentation_open)) ' open',
    '><summary>Documentation et compléments</summary><div class="dataset-detail-content">', sep='')
  if (length(m$reference_note)) cat('<p class="dataset-reference-note">', esc(m$reference_note), '</p>', sep='')
  else if (!is.null(receipt) && !length(m$data_version) && substr(receipt$prepared_at_utc,1,10) > m$access_date)
    cat('<p class="dataset-reference-note">Documentation de la source consultée le ', resource_date_label(m$access_date),
      '. Trousse préparée le ', resource_date_label(substr(receipt$prepared_at_utc,1,10)), '.</p>', sep='')
  invisible(NULL)
}

render_dataset_detail_footer <- function() {
  if (isTRUE(getOption("knitr.in.progress"))) {
    cat("\n```{=html}\n")
    on.exit(cat("\n```\n\n"))
  }
  ctx <- dataset_current_context()
  metadata <- dataset_read_metadata(ctx$dataset_dir)
  escape <- dataset_html_escape
  receipt <- dataset_kit_receipt(metadata, ctx)
  cat('</div></details><section class="resource-record" id="sources-et-contributions">',
      '<h2>Sources, contribution et réutilisation</h2>',
      '<p>Source : <a href="', escape(metadata$source_url), '">', escape(metadata$source_name), '</a>.</p>',
      '<p>Conditions : ', escape(metadata$license),
      if (length(metadata$publication$license_url)) paste0(' <a href="', escape(metadata$publication$license_url), '">Consulter les conditions de la source</a>'), '</p>',
      '<p>Contribution à la fiche : ', escape(dataset_squish(metadata$contributor_name, 'Non documentée')),
      '. ', escape(dataset_squish(metadata$contributor_role, '')), '.</p>',
      '<p>', escape(editorial_course_label(metadata$courses)), '.</p>',
      '<p>Documentation de la source : ', escape(dataset_squish(metadata$access_date)), '.</p>',
      resource_dates_html(metadata, compact = TRUE), sep = '')
  if (!is.null(receipt)) cat('<p><a href="', ctx$relative_root, '/assets/classroom/', escape(metadata$id),
    '.zip.json">Fichiers, dates et empreintes de la trousse</a></p>', sep = '')
  cat(dq_sources_html(metadata$id, ctx$relative_root), sep = '')
  cat('</section></section>', dataset_datatable_script(), '\n', sep = '')
  invisible(NULL)
}
