# Verify the generated artifact, including every internal link and download.
source('R/utils_site_validation.R')
source('R/utils_editorial.R')
validate_rendered_headings('docs')
root <- normalizePath('docs')
pages <- list.files(root, pattern = '[.]html$', recursive = TRUE, full.names = TRUE)
documents <- setNames(lapply(pages, xml2::read_html), pages)
errors <- character()
search_index <- jsonlite::read_json(file.path(root, 'search.json'))
indexed_pages <- unique(vapply(search_index, function(entry) sub('[?#].*$', '', entry$href), character(1)))
relative_pages <- substring(pages, nchar(root) + 2L)
stopifnot(all(site_page_is_published(c(relative_pages, indexed_pages))))
if (!all(relative_pages %in% indexed_pages)) errors <- c(errors, 'Certaines pages sont absentes de la recherche générale.')
for (page in pages) {
  doc <- documents[[page]]
  first_link <- xml2::xml_find_first(doc, '(//body//a)[1]')
  if (xml2::xml_attr(first_link, 'class') != 'skip-to-content') errors <- c(errors, paste(page, 'lien de contournement absent en première position.'))
  if (length(xml2::xml_find_all(doc, '//main')) != 1L) errors <- c(errors, paste(page, 'doit avoir un main unique.'))
  if (length(xml2::xml_find_all(doc, '//img[not(@alt)]'))) errors <- c(errors, paste(page, 'image sans attribut alt.'))
  ids <- xml2::xml_attr(xml2::xml_find_all(doc, '//*[@id]'), 'id')
  if (anyDuplicated(ids)) errors <- c(errors, paste(page, 'identifiants HTML dupliqués.'))
  links <- unique(c(xml2::xml_attr(xml2::xml_find_all(doc, '//*[@href]'), 'href'),
                    xml2::xml_attr(xml2::xml_find_all(doc, '//img[@src]|//script[@src]'), 'src')))
  for (link in links[!is.na(links) & nzchar(links)]) {
    if (grepl('^([A-Za-z][A-Za-z0-9+.-]*:|//)', link)) next
    parts <- strsplit(link, '#', fixed = TRUE)[[1]]
    target <- utils::URLdecode(sub('[?].*$', '', parts[[1]]))
    if (startsWith(target, '/donnees-bleues/')) target <- substring(target, nchar('/donnees-bleues/') + 1L)
    candidate <- if (!nzchar(target)) page else if (startsWith(link, '/')) file.path(root, sub('^/', '', target)) else file.path(dirname(page), target)
    if (dir.exists(candidate)) candidate <- file.path(candidate, 'index.html')
    candidate <- normalizePath(candidate, mustWork = FALSE)
    if (!file.exists(candidate)) {errors <- c(errors, paste(page, 'lien absent :', link)); next}
    if (length(parts) > 1L && nzchar(parts[[2]]) && grepl('[.]html$', candidate)) {
      destination <- documents[[candidate]]
      if (is.null(destination)) destination <- xml2::read_html(candidate)
      anchors <- c(xml2::xml_attr(xml2::xml_find_all(destination, '//*[@id]'), 'id'),
                   xml2::xml_attr(xml2::xml_find_all(destination, '//a[@name]'), 'name'))
      if (!utils::URLdecode(parts[[2]]) %in% anchors) errors <- c(errors, paste(page, 'ancre absente :', link))
    }
  }
}
# Vérifier les références complètes, après la typographie automatique de Quarto.
source('R/utils_donnees_quebec.R')
registry <- dq_read_registry()
dq_validate_registry(registry)
normalize_citation <- function(x) trimws(gsub('[[:space:]]+', ' ', chartr('’‘“”', '\'\'""', x)))
citation_pages <- 0L
for (page in pages) {
  relative <- substring(page, nchar(root) + 2L)
  id <- if (startsWith(relative, 'datasets/')) strsplit(relative, '/', fixed = TRUE)[[1]][[2]] else
    if (startsWith(relative, 'resources/')) dq_notice_id(relative) else
      if (identical(relative, 'demonstrations/01-ilots-chaleur.html')) 'demonstration-ilots-chaleur' else ''
  entries <- dq_sources(id, registry)
  if (!length(entries)) next
  refs <- xml2::xml_attr(xml2::xml_find_all(documents[[page]], '//header[@data-activity-path]/meta[@itemprop="citation"]'), 'content')
  text <- normalize_citation(paste(c(xml2::xml_text(documents[[page]]), refs), collapse = ' '))
  for (entry in entries) if (!grepl(normalize_citation(entry$citation), text, fixed = TRUE))
    errors <- c(errors, paste(page, 'citation Données Québec absente :', entry$page_url))
  citation_pages <- citation_pages + 1L
}
cat(citation_pages, 'pages : références Données Québec contrôlées.\n')

# Exact archive and receipt bytes must be the ones that passed the classroom checks.
for (source in list.files('assets/classroom', pattern = '[.]zip([.]json)?$', full.names = TRUE)) {
  dest <- file.path('docs', source)
  kit_id <- sub('[.].*$', '', basename(source))
  if (!site_page_is_published(file.path("datasets", kit_id, "fiche.qmd"))) {
    stopifnot(!file.exists(dest))
    next
  }
  if (!file.exists(dest) || digest::digest(file = source, algo = 'sha256') != digest::digest(file = dest, algo = 'sha256')) {
    errors <- c(errors, paste('Archive rendue différente :', source))
  }
}
# Une fiche par jeu. Les étiquettes, les dimensions et les filtres viennent de la même référence.
source('R/utils_dataset_page.R')
source('R/utils_dataset_sheet.R')
metadata <- editorial_dataset_metadata()
subjects <- yaml::read_yaml('data/metadata/navigation.yml')$subjects
hub <- documents[[file.path(root, 'catalogue.html')]]
cards <- xml2::xml_find_all(hub, '//article[@data-catalogue-card]')
hrefs <- xml2::xml_attr(xml2::xml_find_first(cards, './/h2/a'), 'href')
filter_names <- xml2::xml_attr(xml2::xml_find_all(hub, '//*[@data-facet]'), 'data-facet')
stopifnot(identical(filter_names,c("keyword","attribute","theme","rows","columns","feature","added")))
choices <- xml2::xml_find_all(hub, '//*[@data-facet]//option | //*[@data-facet]//label[input[@type="checkbox"]]')
choice_labels <- trimws(c(xml2::xml_text(choices), xml2::xml_attr(choices, "value")))
stopifnot(!any(grepl("^(non déterminé|indéterminé)(e?s?)$", choice_labels, ignore.case = TRUE)))
for (key in c("rows","columns")) {
  panel <- xml2::xml_find_first(hub, paste0('//*[@data-range="',key,'"]'))
  stops <- as.numeric(strsplit(xml2::xml_attr(panel,"data-stops"),",",fixed=TRUE)[[1]])
  sizes <- as.numeric(xml2::xml_attr(cards,paste0("data-",key,"-count")))
  stopifnot(identical(stops,sort(unique(c(0,sizes)),na.last=NA)),
    identical(xml2::xml_attr(xml2::xml_find_all(panel,'.//input[@type="range"]'),"data-thumb"),c("min","max")))
}
type_choices <- xml2::xml_attr(xml2::xml_find_all(hub,'//*[@data-facet="feature" and @open]//input[@data-feature-type and @type="checkbox"]'),"value")
feature_group <- xml2::xml_find_first(hub,'//*[@data-facet="feature"]')
stopifnot(identical(type_choices, c("Numériques","Catégorielles","Dates")),
  identical(trimws(xml2::xml_text(xml2::xml_find_first(feature_group,'./summary'))), "Variables présentes dans le jeu de données"),
  identical(trimws(xml2::xml_text(xml2::xml_find_all(feature_group,'.//label'))),c("Numériques","Catégoriques","Dates et temps")),
  length(xml2::xml_find_all(feature_group,'.//select|.//input[@type="radio"]')) == 0L)
suggestions <- function(field) xml2::xml_attr(xml2::xml_find_all(hub,
  paste0('//datalist[@id="donnees-',field,'-suggestions"]/option')), 'value')
keyword_choices <- suggestions("keyword")
variable_choices <- suggestions("attribute")
if (anyDuplicated(hrefs) || length(hrefs) != length(metadata)) stop('Nombre ou unicité des fiches du catalogue.')
for (m in metadata) {
  href <- paste0('datasets/', m$id, '/fiche.html')
  card <- cards[match(href, hrefs)]
  doc <- documents[[file.path(root,href)]]
  stopifnot(!length(xml2::xml_find_all(doc,
    '//main//details[starts-with(normalize-space(summary),"Fichiers de la trousse") or normalize-space(summary)="Sélection de l’aperçu"]')))
  if (m$id == "tarifs-douaniers-quebec") {
    stopifnot(!length(xml2::xml_find_all(doc, '//main//details[@id="documentation"]')))
  }
  ctx <- list(root = '.', dataset_dir = file.path('datasets',m$id), relative_root = '../..')
  receipt <- dataset_kit_receipt(m,ctx)
  table <- dataset_primary_kit_table(m,receipt)
  entry <- dataset_index_entry(m,receipt,subjects)
  tags <- xml2::xml_text(xml2::xml_find_all(doc, '//a[@class="dataset-topic"]'))
  nums <- xml2::xml_text(xml2::xml_find_all(doc, '//dl[@class="dataset-key-numbers"]/div[position() < 3]/dd'))
  if (nzchar(dataset_squish(m$dictionary_preview_file, ""))) {
    dict <- xml2::xml_find_first(doc, '//section[@class="sheet-preview"]//button[@aria-controls="dictionnaire-variables"]')
    dialog <- xml2::xml_find_first(doc, '//dialog[@id="dictionnaire-variables"]')
    stopifnot(identical(xml2::xml_find_chr(dict, "normalize-space(.)"), paste("Dictionnaire des", entry$columns, "variables")),
      identical(xml2::xml_text(xml2::xml_find_all(dialog, ".//summary//code")), unname(names(m$sheet$column_labels) %||% unlist(table$columns) %||% unlist(m$variables_principales))),
      length(xml2::xml_find_all(dialog, ".//details/summary")) == entry$columns)
    if (length(m$dictionary_page_url)) stopifnot(
      identical(xml2::xml_attr(xml2::xml_find_first(dialog, ".//a"), "href"), m$dictionary_page_url))
  } else if (nzchar(dataset_squish(m$dictionary_page_url, ""))) {
    dict <- xml2::xml_find_first(doc, '//*[@id="apercu-interactif"]/*[@class="sheet-preview-title"]/a[@class="sheet-dictionary"]')
    stopifnot(identical(xml2::xml_attr(dict, "href"), m$dictionary_page_url),
      identical(xml2::xml_find_chr(dict, "normalize-space(.)"), paste("Dictionnaire des", entry$columns, "variables")))
  } else {
    opener <- xml2::xml_find_first(doc, '//section[@class="sheet-preview"]//button[@aria-controls="dictionnaire-variables"]')
    dict <- xml2::xml_find_first(doc, '//dialog[@id="dictionnaire-variables"]//*[@class="sheet-variable-guide"]')
    stopifnot(!inherits(opener, "xml_missing"), nzchar(xml2::xml_text(dict)))
  }
  stopifnot(length(xml2::xml_find_all(doc, '//section[contains(@class,"dataset-sheet")]')) == 1L,
    identical(xml2::xml_attr(xml2::xml_find_first(doc, '//div[@class="sheet-actions"]/a[contains(.,"README")]'), 'href'),
              dataset_sheet_readme(m, ctx)))
  if (length(table) && !length(m$sheet$public_csv)) {
    csv <- file.path("assets","tables",m$id,basename(table$path))
    stopifnot(identical(xml2::xml_attr(xml2::xml_find_first(doc, '//a[@class="sheet-primary"]'), "href"),
                        paste0("../../",csv)),
      identical(digest::digest(file=file.path(root,csv),algo="sha256"),table$sha256))
  }
  if (isTRUE(m$publication$preview)) {
    preview <- dataset_sheet_preview(m, ctx, table, receipt)
    widget <- xml2::xml_find_first(doc,'//*[@id="apercu-interactif"]//script[@data-for="table-apercu"]')
    stopifnot(!inherits(widget,"xml_missing"))
    model <- jsonlite::fromJSON(xml2::xml_text(widget), simplifyVector=FALSE)$x
    headers <- xml2::read_html(model$container)
    stopifnot(identical(xml2::xml_text(xml2::xml_find_all(headers,"//th/span")),unname(preview$labels)),
      length(model$data) == ncol(preview$data), all(lengths(model$data) == nrow(preview$data)))
  }
  facets <- c(theme = paste(entry$subjects,collapse='||'), added = entry$month)
  stopifnot(identical(xml2::xml_attr(card,'data-feature'),paste(entry$feature,collapse='||')), all(entry$feature %in% type_choices))
  for (name in names(facets)) {
    values <- xml2::xml_attr(xml2::xml_find_all(hub, paste0('//select[@data-filter="',name,'"]/option')), 'value')
    stopifnot(identical(xml2::xml_attr(card,paste0('data-',name)),unname(facets[name])),
              all(strsplit(facets[[name]],'||',fixed=TRUE)[[1]] %in% values))
  }
  has_import <- length(xml2::xml_find_all(doc, '//section[h2[normalize-space(.)="Importer les données"]]//details[summary="Python"]')) > 0L
  for (field in c("rows","columns")) {
    value <- entry[[field]]
    expected <- if (is.na(value)) "" else as.character(value)
    stopifnot(identical(xml2::xml_attr(card,paste0("data-",field,"-count")), expected))
  }
  stopifnot(length(entry$attribute)>0L, length(entry$keyword)>0L,
    all(entry$attribute %in% variable_choices), all(entry$keyword %in% keyword_choices),
    identical(xml2::xml_attr(card,"data-attribute"),paste(entry$attribute,collapse="||")),
    identical(xml2::xml_attr(card,"data-keyword"),paste(entry$keyword,collapse="||")),
    identical(has_import, dataset_has_python_import(m, dataset_kit_receipt(m,list(root=".")))),
    identical(tags,entry$subjects), identical(nums,c(dataset_number(entry$rows),dataset_number(entry$columns))),
    xml2::xml_attr(xml2::xml_find_first(doc,'//dl[@class="dataset-key-numbers"]//time'),'datetime') == m$date_added,
    !inherits(dict,'xml_missing'), nzchar(trimws(xml2::xml_text(dict))),
    length(xml2::xml_find_all(doc,'//*[@id="apercu-interactif"]')) == as.integer(isTRUE(m$publication$preview)),
    length(xml2::xml_find_all(doc,'//*[@id="limites-essentielles"]')) == 1L)
}
cat(length(metadata), 'fiches : catégories, filtres, dimensions, variables et aperçus concordants.\n')

# Check the rendered identity on every canonical resource page.
source('R/utils_resources.R')
resources <- resource_catalogue()
activities <- pedagogical_activities(resources)
activity_hub <- documents[[file.path(root, 'activites.html')]]
cards <- xml2::xml_find_all(activity_hub, '//article[@data-catalogue-card]')
targets <- xml2::xml_attr(xml2::xml_find_first(cards, './/h2/a'), 'href')
levels <- xml2::xml_attr(xml2::xml_find_all(activity_hub, '//fieldset[@data-choices="level"]//input'), 'value')
stopifnot(!anyDuplicated(targets), setequal(targets, vapply(activities, '[[', '', 'url')),
          identical(levels[nzchar(levels)], names(school_levels)))
for (doc in documents) stopifnot(!length(xml2::xml_find_all(doc, '//*[@data-sort]')))
for (field in c("level", "theme", "concept")) {
  group <- xml2::xml_find_first(activity_hub, sprintf('//fieldset[@data-choices="%s"]', field))
  toggle <- xml2::xml_find_first(group, '../button')
  stopifnot(!is.na(xml2::xml_attr(group, 'hidden')),
            identical(xml2::xml_attr(toggle, 'aria-expanded'), 'false'),
            identical(xml2::xml_attr(toggle, 'aria-controls'), xml2::xml_attr(group, 'id')),
            identical(xml2::xml_text(toggle), 'Tous'),
            identical(xml2::xml_attr(group, 'data-match'), if (field == 'concept') 'all' else 'any'),
            length(xml2::xml_find_all(group, './/input[@type="checkbox"]')) > 1L)
}
source('R/utils_contribution_models.R')
models <- documents[[file.path(root, 'contribuer.html')]]
model_links <- sub('^[.]/', '', xml2::xml_attr(xml2::xml_find_all(models, '//div[@class="model-list"]//a'), 'href'))
stopifnot(length(model_links) == 8L, length(contribution_models) == 4L)
for (model in contribution_models) {
  template <- paste0('templates/modele-', model$file, '.md')
  stopifnot(model$url %in% model_links, startsWith(model$url, 'modeles/'), template %in% model_links)
  guide <- documents[[file.path(root, model$url)]]
  fields <- model_fields(model)
  labels <- trimws(xml2::xml_text(xml2::xml_find_all(guide, '//article[@class="model-guide"]//h2')))
  tips <- trimws(xml2::xml_text(xml2::xml_find_all(guide, '//article[@class="model-guide"]//section/p')))
  stopifnot(setequal(labels, names(fields)), identical(tips, unname(fields[labels])),
    !length(xml2::xml_find_all(guide, '//*[@data-resource-id]')),
    identical(xml2::xml_attr(xml2::xml_find_all(guide, '//main//a[@download]'), 'href'), paste0('../', template)),
    identical(unname(tools::md5sum(template)), unname(tools::md5sum(file.path(root, template)))))
}
site_url <- 'https://donneesbleues.ca/'
page_links <- function(path, xpath) {
  hrefs <- xml2::xml_attr(xml2::xml_find_all(documents[[file.path(root, path)]], xpath), 'href')
  sub('[?#].*$', '', xml2::url_absolute(hrefs, paste0(site_url, path)))
}
for (item in activities) {
  card <- cards[match(item$url, targets)]
  doc <- documents[[file.path(root, item$url)]]
  heading <- xml2::xml_find_first(doc, '//header[@data-activity-path]')
  label <- function(node, query) trimws(xml2::xml_text(xml2::xml_find_all(node, query)))
  actions <- label(doc, '//div[@class="lesson-actions"]/a')
  headings <- label(doc, '//main//h2')
  title <- label(heading, './/h1')
  if (!identical(label(card, './h2/a'), title) ||
      length(label(card, './p[@class="act-author"]')) ||
      !identical(label(card, './span[contains(@class,"resource-badge")]/span'), activity_paths[[item$activity_path]]) ||
      !identical(label(card, './p[@class="act-card-question"]'), item$description) ||
      !identical(any(startsWith(label(card, './div[@class="act-card-meta"]/span'), 'Niveaux suggérés')), item$suggested) ||
      !identical(label(heading, './/div[@class="lesson-creator"]/strong'), activity_author(item)) ||
      !identical(label(heading, './/span[contains(@class,"resource-badge")]'), activity_paths[[item$activity_path]]) ||
      !identical(xml2::xml_attr(heading, 'data-activity-path'), item$activity_path) ||
      !identical(xml2::xml_attr(card, 'data-theme'), paste(item$subjects, collapse = '||')) ||
      !identical('Niveaux suggérés' %in% label(heading, './/dt'), item$suggested) ||
      !nzchar(label(heading, './/p[@class="lesson-intro"]')) ||
      length(xml2::xml_find_all(doc, '//main//details | //main//pre | //main//h3 | //main//*[@id="modele"]')) ||
      !switch(item$activity_path,
        application = identical(actions, c('Ouvrir', 'Guide pour l’enseignement')) && identical(headings, 'Source') &&
          identical(xml2::xml_attr(xml2::xml_find_all(doc, '//div[@class="lesson-actions"]/a[2]'), 'href'),
                    paste0('guide-', item$id, '.html')),
        document = identical(actions, c('Lire l’article', 'Télécharger la discussion')) &&
          identical(headings, c('La lecture à faire', 'Les questions à se poser', 'Les pistes de réponse')),
        activite = length(actions) > 0L && startsWith(actions[1], 'Télécharger pour R') &&
          all(startsWith(actions, 'Télécharger pour ')) &&
          identical(headings, c('Question scientifique', 'Objectifs de l’activité', 'Étapes proposées')) &&
          !length(xml2::xml_find_all(doc, '//main//div[@class="analysis-plan"]/following-sibling::*[not(self::script)]')) &&
          length(label(doc, '//div[@class="analysis-plan"]//ol/li/ul/li')) > 0L)) {
    errors <- c(errors, paste(item$url, 'fiche, actions ou carte incohérentes.'))
  }
  stopifnot(identical(xml2::xml_attr(card, 'data-type'), item$activity_path),
    identical(xml2::xml_attr(card, 'data-level'), paste(item$school_levels, collapse = '||')))
  linked <- xml2::xml_find_all(heading, './/a[contains(@class,"lesson-dataset")]')
  stopifnot(length(linked) == length(item$related_datasets))
  for (id in item$related_datasets) {
    sheet <- file.path('datasets', id, 'fiche.html')
    target <- xml2::url_absolute(xml2::xml_attr(linked, 'href'), paste0(site_url, item$url))
    link <- linked[target == paste0(site_url, sheet)]
    image <- xml2::xml_attr(xml2::xml_find_all(link, './img'), 'src')
    original <- file.path('assets', 'illustrations', 'datasets', paste0(id, '.webp'))
    stopifnot(length(link) == 1L, length(image) == 1L, startsWith(image, "data:image/webp;base64,"),
      identical(jsonlite::base64_dec(sub('^[^,]+,', '', image)), readBin(original, "raw", n = file.size(original))),
      identical(label(link, './span'), read_yaml(file.path('datasets', id, 'metadata.yml'))$title))
    if (!paste0(site_url, sheet) %in% page_links(item$url, '//main//a[@href]') ||
        !paste0(site_url, item$url) %in% page_links(sheet, '//*[@id="activites-pedagogiques"]//a[@href]'))
      errors <- c(errors, paste('Lien manquant entre', item$url, 'et', sheet))
  }
}
for (item in resources) {
  page <- file.path(root, item$url)
  doc <- documents[[page]]
  identity <- xml2::xml_find_all(doc, paste0('//*[@data-resource-type="', item$type, '"]'))
  dates <- xml2::xml_attr(xml2::xml_find_all(doc, '//main//dl[contains(@class,"resource-dates")]//time'), 'datetime')
  if (startsWith(item$id, 'billet-')) {
    # Un billet porte sa date éditoriale; les dates du répertoire restent dans les métadonnées.
    lines <- readLines(sub('[.]html$', '.qmd', item$url), warn = FALSE, encoding = 'UTF-8')
    borders <- which(trimws(lines) == '---')
    metadata <- yaml::yaml.load(paste(lines[2:(borders[2] - 1L)], collapse = '\n'))
    article_dates <- xml2::xml_attr(xml2::xml_find_all(doc, '//main//*[contains(concat(" ", normalize-space(@class), " "), " news-byline ")]//time'), 'datetime')
    dates_valid <- length(dates) == 0L && identical(article_dates, metadata$date)
  } else if (length(xml2::xml_find_all(doc, '//header[@data-activity-path]'))) {
    heading <- xml2::xml_find_first(doc, '//header[@data-activity-path]')
    dates_valid <- !length(dates) && identical(xml2::xml_attr(heading, 'data-date-added'), item$date_added) &&
      identical(xml2::xml_attr(heading, 'data-date-updated'), item$date_updated)
  } else {
    dates_valid <- identical(dates, c(item$date_added, item$date_updated))
  }
  title <- xml2::xml_find_all(doc, '//*[contains(concat(" ", normalize-space(@class), " "), " resource-detail-header ")]//h1')
  if (length(identity) != 1L || length(title) != 1L ||
      !dates_valid) {
    errors <- c(errors, paste(item$url, 'en-tête ou dates de ressource incohérents.'))
  }
}
if (length(errors)) stop(paste(unique(errors), collapse = '\n'), call. = FALSE)
source('scripts/check_demonstrations.R', local = TRUE)
source('scripts/check_seo.R', local = TRUE)
cat(length(pages), 'pages : titres, structure, attributs alt, liens, ancres et téléchargements vérifiés.\n')
