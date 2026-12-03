# Accès générique à l'API et métadonnées.

ENDPOINT_PATTERN <- "^(/[A-Za-z0-9_-]+)+/?$"

#' Interroger librement un endpoint de l'API
#'
#' Donne accès aux endpoints qui n'ont pas encore de fonction dédiée, avec
#' les mêmes garanties : pagination parallèle, nouvelles tentatives, cache,
#' contrôle et découpage des paramètres de localisation.
#'
#' @param endpoint Chemin de l'endpoint, par exemple `"/cartofriches/friches/"`.
#' @param ... Paramètres de la requête, nommés. `lon_lat`, `in_bbox`,
#'   `code_insee`, `code` et `coddep` sont traités comme paramètres de
#'   localisation (voir [apifoncier-params]).
#' @param geo `TRUE` pour un endpoint GeoJSON (renvoie un objet `sf`).
#' @param use_token `TRUE` pour un endpoint à accès restreint.
#' @param path_code `TRUE` si le code géographique fait partie du chemin
#'   (`/indicateurs/conso_espace/communes/<code>/`).
#' @param max_bbox Côté maximal d'une requête `in_bbox` en degrés ; une
#'   emprise plus grande est découpée en tuiles (`NULL` : jamais).
#' @inheritParams apifoncier-params
#'
#' @return Un tibble, un objet `sf` si `geo = TRUE`, ou une liste brute si
#'   `output = "list"`.
#' @export
#'
#' @examples
#' \dontrun{
#' apifoncier_get("/cartofriches/friches/", code_insee = "59350")
#' apifoncier_get("/ff/geotups/", code_insee = "59350", geo = TRUE, use_token = TRUE)
#' apifoncier_get("/indicateurs/conso_espace/communes/", code_insee = "59350",
#'                path_code = TRUE)
#' }
apifoncier_get <- function(endpoint, ..., geo = FALSE, use_token = FALSE, path_code = FALSE,
                           max_bbox = BBOX_MAX_DEFAULT, paginate = TRUE, output = "tibble") {
  if (!rlang::is_string(endpoint) || !grepl(ENDPOINT_PATTERN, endpoint)) {
    abort_validation("{.arg endpoint} invalide : chemin attendu, par exemple {.val /ff/parcelles/}.")
  }
  if (!endsWith(endpoint, "/")) endpoint <- paste0(endpoint, "/")
  params <- list(...)
  if (length(params) > 0L && any(rlang::names2(params) == "")) {
    abort_validation("Les param\u00e8tres pass\u00e9s par {.arg ...} doivent \u00eatre nomm\u00e9s.")
  }
  params$paginate <- paginate
  params$output <- output
  fetch(endpoint, params, use_token = use_token, geo = geo, path_code = path_code,
        max_bbox = max_bbox, location_required = any(LOCATION_KEYS %in% names(params)))
}

#' Millésimes des données servies par l'API
#'
#' Renvoie, pour chaque source (Fichiers fonciers, DV3F, DVF+, Cartofriches,
#' consommation d'espaces...), la version des données servie par l'API et
#' son mode d'accès.
#'
#' @return Un tibble avec les colonnes `data`, `version`, `doc_url`,
#'   `api_url_endpoint` et `access`.
#' @export
#' @examples
#' \dontrun{
#' metadonnees.versions()
#' }
metadonnees.versions <- function() {
  fetch("/metadonnees/version/", list(), location_required = FALSE)
}
