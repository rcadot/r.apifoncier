# Friches issues de Cartofriches (accès libre).
#
# Endpoints : /cartofriches/friches/, /cartofriches/geofriches/,
# /cartofriches/friches/{site_id}/.

#' Friches de Cartofriches
#'
#' `cartofriches.friches()` renvoie les friches recensées par
#' [Cartofriches](https://cartofriches.cerema.fr/) sur le périmètre demandé ;
#' `cartofriches.geofriches()` y ajoute leur géométrie.
#'
#' @inheritParams apifoncier-params
#' @param surface_min,surface_max Surface minimale et maximale de l'unité
#'   foncière (m²).
#' @param urba_zone_type Type de zone d'urbanisme (`"U"`, `"AU"`, `"A"`, `"N"`...).
#' @inheritSection apifoncier-params Localisation
#'
#' @return Un tibble des friches ; un objet `sf` (EPSG:4326) pour
#'   `cartofriches.geofriches()`.
#' @family cartofriches
#' @export
#'
#' @examples
#' \dontrun{
#' cartofriches.friches(code_insee = "59350")
#' cartofriches.friches(coddep = c("59", "62"), surface_min = 10000)
#' cartofriches.geofriches(in_bbox = c(3, 50, 3.5, 50.5))
#' }
cartofriches.friches <- function(coddep = NULL, code_insee = NULL, lon_lat = NULL,
                                 in_bbox = NULL, fields = NULL, ordering = NULL,
                                 surface_min = NULL, surface_max = NULL,
                                 urba_zone_type = NULL, ..., paginate = TRUE,
                                 output = "tibble") {
  fetch("/cartofriches/friches/", capture_params(), max_bbox = BBOX_MAX_CARTOFRICHES)
}

#' @rdname cartofriches.friches
#' @export
cartofriches.geofriches <- function(coddep = NULL, code_insee = NULL, lon_lat = NULL,
                                    in_bbox = NULL, fields = NULL, surface_min = NULL,
                                    surface_max = NULL, urba_zone_type = NULL, ...,
                                    paginate = TRUE, output = "tibble") {
  fetch("/cartofriches/geofriches/", capture_params(), geo = TRUE,
        max_bbox = BBOX_MAX_CARTOFRICHES)
}

#' Détail d'une friche
#'
#' @param site_id Identifiant du site (champ `site_id`, par exemple
#'   `"59350_10190"`).
#' @param id_site Ancien nom de `site_id`, conservé pour compatibilité.
#'
#' @return Un tibble d'une ligne.
#' @family cartofriches
#' @export
#'
#' @examples
#' \dontrun{
#' cartofriches.friche("59350_10190")
#' }
cartofriches.friche <- function(site_id = NULL, id_site = NULL) {
  if (is.null(site_id) && !is.null(id_site)) {
    cli::cli_warn("{.arg id_site} est remplac\u00e9 par {.arg site_id}.", .frequency = "once",
                  .frequency_id = "apifoncier_id_site")
    site_id <- id_site
  }
  fetch_one(paste0("/cartofriches/friches/", path_segment(site_id, "site_id"), "/"))
}
