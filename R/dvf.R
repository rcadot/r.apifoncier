# Mutations DVF+ open data (accès libre) et DV3F (accès restreint).
#
# Endpoints : /dvf_opendata/mutations/, /dvf_opendata/geomutations/,
# /dvf_opendata/mutations/{idmutation}/, et leurs équivalents /dv3f/.

#' Mutations DVF+ open data
#'
#' `dvf.mutations()` renvoie les mutations (ventes) issues de DVF+ open data
#' sur le périmètre demandé ; `dvf.geomutations()` y ajoute la géométrie des
#' parcelles mutées. Accès libre.
#'
#' @inheritParams apifoncier-params
#' @inheritParams mutations-params
#' @inheritSection apifoncier-params Localisation
#'
#' @return Un tibble des mutations ; un objet `sf` (EPSG:4326) pour
#'   `dvf.geomutations()`.
#' @family dvf
#' @export
#'
#' @examples
#' \dontrun{
#' dvf.mutations(code_insee = "59350", anneemut_min = 2020)
#' dvf.mutations(code_insee = c("59350", "59646"), codtypbien = "121")
#' dvf.geomutations(in_bbox = c(3, 50, 3.01, 50.01))
#' }
dvf.mutations <- function(code_insee = NULL, lon_lat = NULL, in_bbox = NULL,
                          fields = NULL, ordering = NULL, anneemut = NULL,
                          anneemut_min = NULL, anneemut_max = NULL, codtypbien = NULL,
                          idnatmut = NULL, sbati_min = NULL, sbati_max = NULL,
                          sterr_min = NULL, sterr_max = NULL, valeurfonc_min = NULL,
                          valeurfonc_max = NULL, vefa = NULL, ..., paginate = TRUE,
                          output = "tibble") {
  fetch("/dvf_opendata/mutations/", capture_params())
}

#' @rdname dvf.mutations
#' @export
dvf.geomutations <- function(code_insee = NULL, lon_lat = NULL, in_bbox = NULL,
                             fields = NULL, anneemut = NULL, anneemut_min = NULL,
                             anneemut_max = NULL, codtypbien = NULL, idnatmut = NULL,
                             sbati_min = NULL, sbati_max = NULL, sterr_min = NULL,
                             sterr_max = NULL, valeurfonc_min = NULL,
                             valeurfonc_max = NULL, vefa = NULL, ..., paginate = TRUE,
                             output = "tibble") {
  fetch("/dvf_opendata/geomutations/", capture_params(), geo = TRUE)
}

#' Détail d'une mutation DVF+ open data
#'
#' @param idmutation Identifiant de la mutation.
#' @return Un tibble d'une ligne.
#' @family dvf
#' @export
#' @examples
#' \dontrun{
#' dvf.mutation(18242590)
#' }
dvf.mutation <- function(idmutation) {
  fetch_one(paste0("/dvf_opendata/mutations/", path_segment(idmutation, "idmutation"), "/"))
}

#' Mutations DV3F
#'
#' `dv3f.mutations()` renvoie les mutations issues de DV3F sur le périmètre
#' demandé ; `dv3f.geomutations()` y ajoute leur géométrie. Accès restreint :
#' un jeton est nécessaire (voir [configure()]).
#'
#' @inheritParams apifoncier-params
#' @inheritParams mutations-params
#' @param codtypprov,codtypproa Code(s) de typologie du vendeur et de
#'   l'acheteur ; les premiers niveaux suffisent (`c("P", "F7")`).
#' @param filtre Code alphanumérique excluant des transactions particulières.
#' @param segmtab Note(s) de segment du terrain à bâtir.
#' @inheritSection apifoncier-params Localisation
#'
#' @return Un tibble des mutations ; un objet `sf` (EPSG:4326) pour
#'   `dv3f.geomutations()`.
#' @family dv3f
#' @export
#'
#' @examples
#' \dontrun{
#' configure(TOKEN = "mon_jeton")
#' dv3f.mutations(code_insee = "59001")
#' dv3f.mutations(code_insee = c("59350", "59646"), valeurfonc_min = 1e6)
#' dv3f.geomutations(in_bbox = c(3, 50, 3.01, 50.01), fields = "all")
#' }
dv3f.mutations <- function(code_insee = NULL, lon_lat = NULL, in_bbox = NULL,
                           fields = NULL, ordering = NULL, anneemut = NULL,
                           anneemut_min = NULL, anneemut_max = NULL, codtypbien = NULL,
                           idnatmut = NULL, sbati_min = NULL, sbati_max = NULL,
                           sterr_min = NULL, sterr_max = NULL, valeurfonc_min = NULL,
                           valeurfonc_max = NULL, vefa = NULL, codtypprov = NULL,
                           codtypproa = NULL, filtre = NULL, segmtab = NULL, ...,
                           paginate = TRUE, output = "tibble") {
  fetch("/dv3f/mutations/", capture_params(), use_token = TRUE)
}

#' @rdname dv3f.mutations
#' @export
dv3f.geomutations <- function(code_insee = NULL, lon_lat = NULL, in_bbox = NULL,
                              fields = NULL, anneemut = NULL, anneemut_min = NULL,
                              anneemut_max = NULL, codtypbien = NULL, idnatmut = NULL,
                              sbati_min = NULL, sbati_max = NULL, sterr_min = NULL,
                              sterr_max = NULL, valeurfonc_min = NULL,
                              valeurfonc_max = NULL, vefa = NULL, codtypprov = NULL,
                              codtypproa = NULL, filtre = NULL, segmtab = NULL, ...,
                              paginate = TRUE, output = "tibble") {
  fetch("/dv3f/geomutations/", capture_params(), geo = TRUE, use_token = TRUE)
}

#' Détail d'une mutation DV3F
#'
#' Accès restreint : un jeton est nécessaire (voir [configure()]).
#'
#' @param idmutation Identifiant de la mutation.
#' @return Un tibble d'une ligne.
#' @family dv3f
#' @export
#' @examples
#' \dontrun{
#' dv3f.mutation(18242590)
#' }
dv3f.mutation <- function(idmutation) {
  fetch_one(paste0("/dv3f/mutations/", path_segment(idmutation, "idmutation"), "/"),
            use_token = TRUE)
}
