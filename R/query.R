# Construction des requêtes et assemblage des résultats.
#
# Les arguments d'une fonction publique deviennent un « plan » : une liste de
# requêtes `list(path, params)`. Paramètres de localisation, par ordre de
# priorité :
#
# 1. lon_lat    : point contenu dans les objets renvoyés ;
# 2. in_bbox    : emprise c(lon_min, lat_min, lon_max, lat_max), découpée en
#                 tuiles si elle dépasse la taille admise par l'endpoint ;
# 3. code_insee : codes communaux, par lots de 10 d'un même département
#                 (contrainte de l'API), ou un par requête s'ils vont dans le
#                 chemin de l'URL ;
# 4. code       : codes des indicateurs de marché, par lots de 10 ;
# 5. coddep     : codes départementaux, un par requête.
#
# Si plusieurs paramètres de localisation sont fournis, seul le plus
# prioritaire est utilisé et un avertissement est émis.
#
# Exécution d'un plan : les premières pages de toutes les requêtes partent en
# parallèle ; le total annoncé par chacune donne le nombre de pages restantes,
# qui partent à leur tour en parallèle (paramètre `page`), au lieu d'être
# lues une à une en suivant les liens `next`.

LOCATION_KEYS <- c("lon_lat", "in_bbox", "code_insee", "code", "coddep")
OPTION_KEYS <- c("paginate", "output")
MAX_CODES_PER_REQUEST <- 10L
LON_LAT_HALF_SIZE <- 0.01
CRS <- 4326L
CODE_PATTERN <- "^[0-9A-Za-z+*_-]+$"

# Emprise maximale admise par l'API (degrés), selon la famille d'endpoints.
BBOX_MAX_DEFAULT <- 0.02
BBOX_MAX_CARTOFRICHES <- 1

# Paramètres ------------------------------------------------------------------

#' Capture les arguments de la fonction appelante
#'
#' Renvoie les arguments formels de la fonction publique qui appelle `fetch()`
#' (valeurs par défaut comprises), complétés des paramètres supplémentaires
#' passés par `...`, qui doivent être nommés.
#'
#' @param env Environnement d'exécution de la fonction appelante.
#' @param fn Fonction appelante.
#' @return Une liste nommée de paramètres.
#' @noRd
capture_params <- function(env = rlang::caller_env(), fn = rlang::caller_fn()) {
  formals_names <- names(formals(fn))
  params <- mget(setdiff(formals_names, "..."), envir = env)
  if ("..." %in% formals_names) {
    dots <- eval(quote(list(...)), env)
    if (length(dots) > 0L) {
      if (any(rlang::names2(dots) == "")) {
        abort_validation(
          "Les param\u00e8tres suppl\u00e9mentaires pass\u00e9s par {.arg ...} doivent \u00eatre nomm\u00e9s.",
          call = env
        )
      }
      params <- c(params, dots)
    }
  }
  params
}

#' Sérialise une valeur de paramètre pour la chaîne de requête
#'
#' Les vecteurs sont joints par des virgules, les booléens écrits `true` ou
#' `false` et les nombres sans notation scientifique.
#'
#' @param x Valeur.
#' @return Une chaîne.
#' @noRd
serialize_value <- function(x) {
  if (is.logical(x)) {
    x <- tolower(as.character(x))
  } else if (is.numeric(x)) {
    # formatC() formate chaque élément séparément (format() alignerait les
    # décimales du vecteur : 3 deviendrait "3.00").
    x <- trimws(formatC(x, digits = 15, format = "fg"))
  } else {
    x <- trimws(as.character(unlist(x)))
  }
  paste(x, collapse = ",")
}

#' Retire les valeurs `NULL` et sérialise les autres
#' @param params Liste nommée de paramètres.
#' @return Une liste nommée de chaînes.
#' @noRd
clean_params <- function(params) {
  params <- params[!vapply(params, is.null, logical(1))]
  lapply(params, serialize_value)
}

#' Contrôle une liste de codes ou d'identifiants
#'
#' Seuls les caractères alphanumériques et `+ * _ -` sont admis : un
#' identifiant inséré dans le chemin d'une URL ne peut ainsi pas détourner la
#' requête vers une autre ressource.
#'
#' @param codes Vecteur de codes.
#' @param name Nom du paramètre, pour les messages.
#' @param call Appel à mentionner dans les messages d'erreur.
#' @return Le vecteur de codes (caractère, sans doublon).
#' @noRd
check_codes <- function(codes, name, call = rlang::caller_env()) {
  if (is.numeric(codes)) {
    codes <- trimws(formatC(codes, digits = 15, format = "fg"))
  }
  codes <- trimws(as.character(unlist(codes)))
  if (length(codes) == 0L) abort_validation("{.arg {name}} ne peut pas \u00eatre vide.", call = call)
  bad <- codes[is.na(codes) | !grepl(CODE_PATTERN, codes)]
  if (length(bad) > 0L) {
    abort_validation(
      "{.arg {name}} invalide : {.val {bad}} (caract\u00e8res admis : lettres, chiffres, + * _ -).",
      call = call
    )
  }
  unique(codes)
}

#' Prépare un identifiant pour son insertion dans un chemin d'URL
#' @param value Identifiant.
#' @param name Nom du paramètre.
#' @param call Appel à mentionner dans les messages d'erreur.
#' @return L'identifiant contrôlé et encodé.
#' @noRd
path_segment <- function(value, name, call = rlang::caller_env()) {
  if (is.null(value) || length(value) != 1L) {
    abort_validation("{.arg {name}} doit \u00eatre un identifiant unique.", call = call)
  }
  utils::URLencode(check_codes(value, name, call = call), reserved = TRUE)
}

#' Contrôle qu'une valeur appartient à une liste de choix
#' @param value Valeur fournie.
#' @param choices Valeurs admises.
#' @param name Nom du paramètre.
#' @param call Appel à mentionner dans les messages d'erreur.
#' @return La valeur contrôlée.
#' @noRd
check_choice <- function(value, choices, name, call = rlang::caller_env()) {
  if (!rlang::is_string(value) || !value %in% choices) {
    abort_validation("{.arg {name}} doit valoir {.or {.val {choices}}}.", call = call)
  }
  value
}

#' Département d'un code commune
#'
#' Deux caractères en métropole (2A et 2B compris), trois outre-mer (97x, 98x).
#'
#' @param codes Codes INSEE communaux ou d'arrondissements municipaux.
#' @return Le code département de chaque commune.
#' @noRd
departement <- function(codes) {
  ifelse(substr(codes, 1L, 2L) %in% c("97", "98"), substr(codes, 1L, 3L), substr(codes, 1L, 2L))
}

#' Découpe un vecteur en lots de taille bornée
#' @param x Vecteur.
#' @param size Taille maximale d'un lot.
#' @return Une liste de lots.
#' @noRd
chunk <- function(x, size) {
  unname(split(x, ceiling(seq_along(x) / size)))
}

# Localisation ----------------------------------------------------------------

#' Contrôle un vecteur numérique de longueur donnée
#' @param value Valeur.
#' @param n Longueur attendue.
#' @param name Nom du paramètre.
#' @param call Appel à mentionner dans les messages d'erreur.
#' @return Le vecteur numérique.
#' @noRd
check_numbers <- function(value, n, name, call = rlang::caller_env()) {
  value <- unlist(value)
  if (!is.numeric(value) || length(value) != n || any(!is.finite(value))) {
    abort_validation("{.arg {name}} doit \u00eatre un vecteur de {n} nombres.", call = call)
  }
  as.numeric(value)
}

#' Valide une emprise rectangulaire
#' @param value Vecteur `c(lon_min, lat_min, lon_max, lat_max)`.
#' @param call Appel à mentionner dans les messages d'erreur.
#' @return L'emprise contrôlée.
#' @noRd
check_bbox <- function(value, call = rlang::caller_env()) {
  b <- check_numbers(value, 4L, "in_bbox", call = call)
  if (b[1] >= b[3] || b[2] >= b[4]) {
    abort_validation("{.arg in_bbox} doit respecter lon_min < lon_max et lat_min < lat_max.", call = call)
  }
  if (b[1] < -180 || b[3] > 180 || b[2] < -90 || b[4] > 90) {
    abort_validation("{.arg in_bbox} sort des bornes g\u00e9ographiques.", call = call)
  }
  b
}

#' Découpe un intervalle en segments de longueur au plus `step`
#' @param start,stop Bornes.
#' @param step Longueur maximale d'un segment.
#' @return Une matrice à deux colonnes (début, fin).
#' @noRd
edges <- function(start, stop, step) {
  n <- max(1L, ceiling((stop - start) / step - 1e-9))
  bounds <- c(start, round(start + seq_len(n - 1L) * step, 6), stop)
  cbind(bounds[-length(bounds)], bounds[-1L])
}

#' Valide une emprise et la découpe en tuiles de taille admise
#'
#' @param value Vecteur `c(lon_min, lat_min, lon_max, lat_max)`.
#' @param max_size Côté maximal d'une tuile en degrés (`NULL` : pas de découpage).
#' @param call Appel à mentionner dans les messages d'erreur.
#' @return Les tuiles au format `"lon_min,lat_min,lon_max,lat_max"`.
#' @noRd
tile_bbox <- function(value, max_size, call = rlang::caller_env()) {
  b <- check_bbox(value, call = call)
  if (is.null(max_size) || (b[3] - b[1] <= max_size + 1e-9 && b[4] - b[2] <= max_size + 1e-9)) {
    return(serialize_value(b))
  }
  lons <- edges(b[1], b[3], max_size)
  lats <- edges(b[2], b[4], max_size)
  n <- nrow(lons) * nrow(lats)
  if (n > get_param("MAX_TILES")) {
    abort_validation(c(
      "L'emprise {.arg in_bbox} demanderait {n} tuiles de {max_size}\u00b0 ({.field MAX_TILES} = {get_param('MAX_TILES')}).",
      i = "R\u00e9duire l'emprise ou relever {.code configure(MAX_TILES = ...)}."
    ), call = call)
  }
  grid <- expand.grid(i = seq_len(nrow(lons)), j = seq_len(nrow(lats)))
  vapply(seq_len(n), function(k) {
    serialize_value(c(lons[grid$i[k], 1], lats[grid$j[k], 1], lons[grid$i[k], 2], lats[grid$j[k], 2]))
  }, character(1))
}

#' Traduit un point en paramètres `in_bbox` et `contains_geom`
#' @param value Vecteur `c(longitude, latitude)`.
#' @param call Appel à mentionner dans les messages d'erreur.
#' @return Une liste de deux paramètres.
#' @noRd
lon_lat_params <- function(value, call = rlang::caller_env()) {
  p <- check_numbers(value, 2L, "lon_lat", call = call)
  if (abs(p[1]) > 180 || abs(p[2]) > 90) {
    abort_validation("{.arg lon_lat} sort des bornes g\u00e9ographiques.", call = call)
  }
  h <- LON_LAT_HALF_SIZE
  list(
    in_bbox = serialize_value(c(p[1] - h, p[2] - h, p[1] + h, p[2] + h)),
    contains_geom = sprintf('{"type":"Point","coordinates":[%s]}', serialize_value(p))
  )
}

#' Traduit les paramètres d'un appel en plan de requêtes
#'
#' @param endpoint Chemin de l'endpoint, terminé par `/`.
#' @param params Paramètres de l'appel (localisation comprise, options exclues).
#' @param path_code `TRUE` si le code géographique fait partie du chemin.
#' @param max_bbox Côté maximal d'une requête `in_bbox` en degrés.
#' @param location_required `FALSE` pour un endpoint sans localisation.
#' @param call Appel à mentionner dans les messages d'erreur.
#' @return Une liste de requêtes `list(path, params)`.
#' @noRd
build_plan <- function(endpoint, params, path_code = FALSE, max_bbox = BBOX_MAX_DEFAULT,
                       location_required = TRUE, call = rlang::caller_env()) {
  provided <- intersect(LOCATION_KEYS, names(params)[!vapply(params, is.null, logical(1))])
  base <- clean_params(params[setdiff(names(params), LOCATION_KEYS)])
  if (length(provided) == 0L) {
    if (!location_required) return(list(list(path = endpoint, params = base)))
    present <- intersect(LOCATION_KEYS, names(params))
    abort_validation(
      "Pr\u00e9ciser au moins un param\u00e8tre de localisation parmi {.arg {present}}.",
      call = call
    )
  }
  key <- provided[1]
  if (length(provided) > 1L) {
    cli::cli_warn(
      "Les param\u00e8tres {.arg {provided}} ont \u00e9t\u00e9 pr\u00e9cis\u00e9s : seul {.arg {key}} est utilis\u00e9.",
      call = call
    )
  }
  value <- params[[key]]
  request <- function(path, extra = list()) list(path = path, params = c(base, extra))

  if (key == "lon_lat") return(list(request(endpoint, lon_lat_params(value, call = call))))
  if (key == "in_bbox") {
    return(lapply(tile_bbox(value, max_bbox, call = call), function(t) request(endpoint, list(in_bbox = t))))
  }
  codes <- check_codes(value, key, call = call)
  if (path_code) {
    return(lapply(codes, function(code) request(paste0(endpoint, utils::URLencode(code, reserved = TRUE), "/"))))
  }
  if (key == "coddep") return(lapply(codes, function(code) request(endpoint, list(coddep = code))))
  groups <- if (key == "code_insee") {
    deps <- departement(codes)
    unname(split(codes, factor(deps, levels = unique(deps))))
  } else {
    list(codes)
  }
  batches <- unlist(lapply(groups, chunk, size = MAX_CODES_PER_REQUEST), recursive = FALSE)
  lapply(batches, function(batch) request(endpoint, stats::setNames(list(paste(batch, collapse = ",")), key)))
}

# Pages -----------------------------------------------------------------------

#' Lit le total et la présence d'une page suivante sans décoder la page
#'
#' Utilisé pour le GeoJSON, que GDAL décode ensuite : les clés `count` et
#' `next` figurent en tête du document.
#'
#' @param body Corps JSON de la réponse.
#' @return Une liste `list(count, has_next)`.
#' @noRd
page_meta <- function(body) {
  head <- substr(body, 1L, 2000L)
  count <- regmatches(head, regexec('"count"\\s*:\\s*([0-9]+)', head))[[1]]
  has_next <- grepl('"next"\\s*:\\s*"', head)
  if (length(count) < 2L && !grepl('"count"', head)) {
    return(list(count = NULL, has_next = FALSE))
  }
  list(count = as.numeric(count[2]), has_next = has_next)
}

#' Décode une page de résultats
#'
#' @param body Corps JSON de la réponse.
#' @param geo `TRUE` pour du GeoJSON.
#' @param output `"tibble"` ou `"list"`.
#' @return Une liste `list(records, n, count, has_next)` où `records` est un
#'   `data.frame` (tableau), un objet `sf` (GeoJSON) ou une liste brute.
#' @noRd
parse_page <- function(body, geo = FALSE, output = "tibble") {
  if (geo && output == "tibble") {
    meta <- page_meta(body)
    records <- read_geojson(body)
    return(list(records = records, n = nrow(records), count = meta$count, has_next = meta$has_next))
  }
  simplify <- output == "tibble"
  payload <- jsonlite::fromJSON(body, simplifyVector = simplify, flatten = simplify)
  if (is.data.frame(payload) || (is.list(payload) && is.null(names(payload)))) {
    # Liste non paginée.
    return(list(records = payload, n = NROW(payload), count = NULL, has_next = FALSE))
  }
  key <- if ("results" %in% names(payload)) {
    "results"
  } else if ("features" %in% names(payload)) {
    "features"
  } else {
    NULL
  }
  if (is.null(key)) {
    # Objet unique (endpoint de détail).
    records <- if (simplify) one_row(payload) else list(payload)
    return(list(records = records, n = 1L, count = 1, has_next = FALSE))
  }
  records <- payload[[key]]
  n <- if (is.data.frame(records)) nrow(records) else length(records)
  list(records = records, n = n, count = payload[["count"]], has_next = !is.null(payload[["next"]]))
}

#' Met un objet JSON décodé sous forme de tableau d'une ligne
#' @param x Liste nommée.
#' @return Un `data.frame` d'une ligne ; les valeurs non scalaires deviennent
#'   des colonnes-listes.
#' @noRd
one_row <- function(x) {
  x <- lapply(x, function(v) {
    if (is.null(v)) NA else if (is.atomic(v) && length(v) == 1L) v else list(v)
  })
  vctrs::new_data_frame(x, n = 1L)
}

#' Décode une FeatureCollection GeoJSON
#'
#' Les propriétés et l'identifiant des entités sont décodés par jsonlite,
#' comme les pages des endpoints tabulaires : les colonnes ont ainsi les mêmes
#' noms et les mêmes types quelle que soit la version de GDAL (les versions
#' de GDAL diffèrent sur les champs tableaux, lus en liste ou en texte JSON,
#' et sur l'identifiant entier, réservé au FID). GDAL ne lit que les
#' géométries. Les textes au format `AAAA-MM-JJ` sont convertis en dates,
#' comme le faisait la lecture par GDAL de la version 0.4.
#'
#' @param body Texte GeoJSON.
#' @return Un objet `sf` en EPSG:4326, colonne `id` en tête si les entités
#'   en portent un.
#' @noRd
read_geojson <- function(body) {
  if (!grepl('"features"\\s*:\\s*\\[\\s*\\{', body)) return(empty_sf())
  feats <- jsonlite::fromJSON(body, simplifyVector = TRUE, flatten = TRUE)[["features"]]
  is_prop <- startsWith(names(feats), "properties.")
  props <- feats[is_prop]
  names(props) <- substring(names(props), nchar("properties.") + 1L)
  if ("id" %in% names(feats) && !"id" %in% names(props)) {
    id <- feats[["id"]]
    props <- c(list(id = if (is.numeric(id)) as.numeric(id) else id), props)
  }
  props <- lapply(props, as_date_if_iso)
  geometry <- sf::st_geometry(sf::read_sf(body, quiet = TRUE))
  if (length(geometry) != nrow(feats)) {
    abort_apifoncier("GDAL n'a pas lu autant de g\u00e9om\u00e9tries que d'entit\u00e9s.")
  }
  df <- tibble::as_tibble(props, .rows = nrow(feats))
  df$geometry <- geometry
  x <- sf::st_sf(df, sf_column_name = "geometry")
  sf::st_crs(x) <- CRS
  x
}

#' Convertit en dates un texte au format AAAA-MM-JJ
#' @param x Vecteur.
#' @return `x` converti en `Date` si toutes ses valeurs renseignées sont des
#'   dates ISO, `x` inchangé sinon.
#' @noRd
as_date_if_iso <- function(x) {
  if (!is.character(x)) return(x)
  filled <- x[!is.na(x)]
  if (length(filled) == 0L || !all(grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}$", filled))) return(x)
  as.Date(x)
}

#' Objet `sf` vide en EPSG:4326
#' @return Un `sf` sans ligne.
#' @noRd
empty_sf <- function() {
  sf::st_sf(geometry = sf::st_sfc(crs = CRS))
}

#' Exécute un plan de requêtes et renvoie les pages décodées
#'
#' @param plan Liste de requêtes `list(path, params)`.
#' @param use_token `TRUE` pour un endpoint à accès restreint.
#' @param paginate `FALSE` pour ne lire que la première page de chaque requête.
#' @param geo `TRUE` pour un endpoint GeoJSON.
#' @param output `"tibble"` ou `"list"`.
#' @param call Appel à mentionner dans les messages d'erreur.
#' @return La liste des pages décodées, dans l'ordre du plan puis des pages.
#' @noRd
collect <- function(plan, use_token = FALSE, paginate = TRUE, geo = FALSE,
                    output = "tibble", call = rlang::caller_env()) {
  page_size <- get_param("PAGE_SIZE")
  make <- function(item, page = NULL) {
    params <- c(item$params, list(page_size = as.character(page_size)))
    if (!is.null(page)) params$page <- as.character(page)
    build_request(item$path, params, use_token = use_token, call = call)
  }
  firsts <- perform_all(lapply(plan, make), progress = "Requ\u00eates", call = call)
  pages <- lapply(firsts, function(resp) {
    check_response(resp, call = call)
    parse_page(resp$body, geo = geo, output = output)
  })
  if (!paginate) return(pages)

  # Pages restantes : le nombre se déduit du total et de la taille réellement
  # servie par la première page.
  rest <- list()
  owner <- integer()
  for (i in seq_along(pages)) {
    p <- pages[[i]]
    if (isTRUE(p$has_next) && !is.null(p$count) && p$n > 0L) {
      n_pages <- ceiling(p$count / p$n)
      if (n_pages >= 2L) {
        rest <- c(rest, lapply(2:n_pages, function(k) make(plan[[i]], page = k)))
        owner <- c(owner, rep(i, n_pages - 1L))
      }
    }
  }
  if (length(rest) == 0L) return(pages)
  resps <- perform_all(rest, progress = "Pages", call = call)
  more <- lapply(resps, function(resp) {
    # Une page au-delà de la fin (total modifié entre deux appels) est ignorée.
    if (resp$status == 404L) return(NULL)
    check_response(resp, call = call)
    parse_page(resp$body, geo = geo, output = output)
  })
  ordered <- vector("list", length(pages))
  for (i in seq_along(pages)) ordered[[i]] <- c(list(pages[[i]]), more[owner == i])
  Filter(Negate(is.null), unlist(ordered, recursive = FALSE))
}

# Assemblage ------------------------------------------------------------------

#' Assemble des tableaux de colonnes hétérogènes
#'
#' Les colonnes absentes d'une page sont complétées par `NA`. Lorsque deux
#' pages donnent à une même colonne des types incompatibles, la colonne est
#' harmonisée dans toutes les pages : en colonne-liste si l'une des pages en
#' fait une liste (champ tableau lu comme texte quand il n'a qu'une valeur),
#' en texte sinon (entier d'un côté, texte de l'autre).
#'
#' @param dfs Liste de `data.frame`.
#' @return Un `data.frame` unique.
#' @noRd
bind_frames <- function(dfs) {
  dfs <- Filter(function(d) NROW(d) > 0L, dfs)
  if (length(dfs) == 0L) return(data.frame())
  if (length(dfs) == 1L) return(dfs[[1]])
  tryCatch(
    vctrs::vec_rbind(!!!dfs),
    vctrs_error_incompatible_type = function(e) vctrs::vec_rbind(!!!harmonise_types(dfs))
  )
}

#' Harmonise les types des colonnes incompatibles entre tableaux
#' @param dfs Liste de `data.frame`.
#' @return La liste de `data.frame`, colonnes incompatibles converties.
#' @noRd
harmonise_types <- function(dfs) {
  cols <- unique(unlist(lapply(dfs, names)))
  for (col in cols) {
    values <- Filter(Negate(is.null), lapply(dfs, `[[`, col))
    compatible <- tryCatch({
      vctrs::vec_ptype_common(!!!values)
      TRUE
    }, error = function(e) FALSE)
    if (compatible) next
    to_list <- any(vapply(values, is.list, logical(1)))
    dfs <- lapply(dfs, function(d) {
      x <- d[[col]]
      if (is.null(x) || is.list(x)) return(d)
      d[[col]] <- if (to_list) as.list(x) else as.character(x)
      d
    })
  }
  dfs
}

#' Assemble les pages d'un endpoint tabulaire en tibble
#' @param pages Pages décodées.
#' @param dedup `TRUE` pour retirer les lignes strictement identiques.
#' @return Un tibble.
#' @noRd
pages_to_tibble <- function(pages, dedup = FALSE) {
  df <- bind_frames(lapply(pages, `[[`, "records"))
  if (dedup && nrow(df) > 1L) df <- df[!duplicated(vctrs::vec_group_id(df)), , drop = FALSE]
  tibble::as_tibble(df)
}

#' Assemble les pages d'un endpoint GeoJSON en objet sf
#' @param pages Pages décodées (objets `sf`).
#' @param dedup `TRUE` pour retirer les entités strictement identiques.
#' @return Un objet `sf` en EPSG:4326.
#' @noRd
pages_to_sf <- function(pages, dedup = FALSE) {
  parts <- Filter(function(x) nrow(x) > 0L, lapply(pages, `[[`, "records"))
  if (length(parts) == 0L) return(empty_sf())
  if (length(parts) == 1L && !dedup) return(sf::st_as_sf(tibble::as_tibble(parts[[1]])))
  geoms <- do.call(c, lapply(parts, sf::st_geometry))
  attrs <- bind_frames(lapply(parts, sf::st_drop_geometry))
  if (dedup) {
    # L'identifiant d'entité suffit s'il existe ; sinon attributs et géométrie.
    if ("id" %in% names(attrs)) {
      keep <- !duplicated(attrs$id)
    } else {
      key <- attrs
      key$.wkb <- unclass(sf::st_as_binary(geoms))
      keep <- !duplicated(vctrs::vec_group_id(key))
    }
    attrs <- attrs[keep, , drop = FALSE]
    geoms <- geoms[keep]
  }
  sf::st_sf(tibble::as_tibble(attrs), geometry = sf::st_set_crs(geoms, CRS))
}

#' Interroge un endpoint de liste et assemble le résultat
#'
#' @param endpoint Chemin de l'endpoint, terminé par `/`.
#' @param params Paramètres de l'appel ; `paginate` et `output` sont des
#'   options du paquet, non transmises à l'API.
#' @param use_token `TRUE` pour un endpoint à accès restreint.
#' @param geo `TRUE` pour un endpoint GeoJSON.
#' @param path_code `TRUE` si le code géographique fait partie du chemin.
#' @param max_bbox Côté maximal d'une requête `in_bbox` en degrés.
#' @param location_required `FALSE` pour un endpoint sans localisation.
#' @param call Appel à mentionner dans les messages d'erreur.
#' @return Un tibble, un objet `sf` ou une liste brute (`output = "list"`).
#' @noRd
fetch <- function(endpoint, params, use_token = FALSE, geo = FALSE, path_code = FALSE,
                  max_bbox = BBOX_MAX_DEFAULT, location_required = TRUE,
                  call = rlang::caller_env()) {
  paginate <- params[["paginate"]] %||% TRUE
  output <- params[["output"]] %||% "tibble"
  params <- params[setdiff(names(params), OPTION_KEYS)]
  check_flag(paginate, "paginate")
  check_choice(output, c("tibble", "list"), "output", call = call)

  plan <- build_plan(endpoint, params, path_code = path_code, max_bbox = max_bbox,
                     location_required = location_required, call = call)
  pages <- collect(plan, use_token = use_token, paginate = paginate, geo = geo,
                   output = output, call = call)
  # Seules les tuiles d'une emprise peuvent renvoyer deux fois le même objet.
  dedup <- length(plan) > 1L && !is.null(plan[[1]]$params$in_bbox)

  if (output == "list") {
    records <- unlist(lapply(pages, `[[`, "records"), recursive = FALSE)
    if (dedup) records <- records[!duplicated(records)]
    if (geo) return(list(type = "FeatureCollection", features = records))
    return(records)
  }
  if (geo) pages_to_sf(pages, dedup = dedup) else pages_to_tibble(pages, dedup = dedup)
}

#' Interroge un endpoint de détail et renvoie un tableau d'une ligne
#'
#' @param path Chemin complet de la ressource, identifiant compris.
#' @param use_token `TRUE` pour un endpoint à accès restreint.
#' @param call Appel à mentionner dans les messages d'erreur.
#' @return Un tibble d'une ligne.
#' @noRd
fetch_one <- function(path, use_token = FALSE, call = rlang::caller_env()) {
  resp <- perform_all(list(build_request(path, use_token = use_token, call = call)), call = call)[[1]]
  check_response(resp, call = call)
  tibble::as_tibble(parse_page(resp$body)$records)
}
