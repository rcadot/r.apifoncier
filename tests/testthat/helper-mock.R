# Outils de simulation de l'API pour les tests hors ligne.
#
# local_api() installe un gestionnaire qui reçoit chaque requête httr2 et
# renvoie une réponse simulée ; les requêtes reçues sont enregistrées dans
# l'environnement renvoyé (champ `requests`) pour vérification.

BASE <- "https://api.test"

#' Réponse JSON simulée
json_response <- function(body, status = 200L) {
  if (!is.character(body)) body <- jsonlite::toJSON(body, auto_unbox = TRUE, null = "null")
  httr2::response(
    status_code = status,
    headers = list(`Content-Type` = "application/json"),
    body = charToRaw(enc2utf8(as.character(body)))
  )
}

#' Page paginée simulée
page_json <- function(results, count = length(results), has_next = FALSE) {
  list(
    count = count,
    `next` = if (has_next) "http://api.test/suivante/" else NULL,
    previous = NULL,
    results = results
  )
}

#' Paramètres de requête d'une URL, sous forme de liste nommée
query_of <- function(url) {
  httr2::url_parse(url)$query %||% list()
}

#' Chemin d'une URL
path_of <- function(url) {
  httr2::url_parse(url)$path
}

#' Installe une API simulée pour la durée du test
#'
#' @param handler Fonction `function(req, path, query)` renvoyant une réponse
#'   httr2 (voir json_response()).
#' @param env Environnement du test.
#' @return Un environnement dont le champ `requests` liste les requêtes reçues.
local_api <- function(handler, ..., env = parent.frame()) {
  log <- new.env()
  log$requests <- list()
  reset()
  configure(BASE_URL = BASE, PROGRESS_BAR = FALSE, MAX_ATTEMPTS = 1, ...)
  withr::defer(reset(), envir = env)
  httr2::local_mocked_responses(function(req) {
    log$requests[[length(log$requests) + 1L]] <- req
    handler(req, path_of(req$url), query_of(req$url))
  }, env = env)
  log
}

#' Feature GeoJSON simulée (point)
feature <- function(id, props, x = 3, y = 50) {
  list(
    id = id,
    type = "Feature",
    geometry = list(type = "Point", coordinates = c(x, y)),
    properties = props
  )
}

#' FeatureCollection paginée simulée, sérialisée en JSON
geo_json <- function(features, count = length(features), has_next = FALSE) {
  jsonlite::toJSON(
    list(
      type = "FeatureCollection",
      count = count,
      `next` = if (has_next) "http://api.test/suivante/" else NULL,
      previous = NULL,
      features = features
    ),
    auto_unbox = TRUE, null = "null", digits = NA
  )
}
