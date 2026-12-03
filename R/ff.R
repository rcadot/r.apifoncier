# Fichiers fonciers (accès restreint, jeton requis).
#
# Endpoints : /ff/parcelles/, /ff/geoparcelles/, /ff/parcelles/{idpar}/,
# /ff/tups/, /ff/geotups/, /ff/tups/{idtup}/, /ff/locaux/,
# /ff/locaux/{idlocal}/, /ff/proprios/, /ff/proprios/{idprodroit}/.

#' Parcelles des Fichiers fonciers
#'
#' `ff.parcelles()` renvoie les parcelles des Fichiers fonciers sur le
#' périmètre demandé ; `ff.geoparcelles()` y ajoute leur contour. Accès
#' restreint : un jeton est nécessaire (voir [configure()]). Les variables
#' sont décrites sur [doc-datafoncier.cerema.fr](https://doc-datafoncier.cerema.fr/ff/doc_fftp/table/pnb10_parcelle/last/).
#'
#' @inheritParams apifoncier-params
#' @param catpro3 Code(s) de catégorie de propriétaire ; les premiers niveaux
#'   suffisent (`c("P", "F2", "A2c")`).
#' @param ctpdl Type de pdl (type de copropriété).
#' @param dcntarti_min,dcntarti_max Surface artificialisée de la parcelle (m²).
#' @param dcntnaf_min,dcntnaf_max Surface naturelle, agricole ou forestière de
#'   la parcelle (m²).
#' @param dcntpa_min,dcntpa_max Surface de la parcelle (m²).
#' @param idcomtxt Chaîne contenue dans le libellé de la commune.
#' @param idpar Identifiant(s) de parcelle (filtre ; un paramètre de
#'   localisation reste nécessaire).
#' @param jannatmin_min,jannatmin_max Année de construction du local le plus ancien.
#' @param nlocal_min,nlocal_max Nombre de locaux sur la parcelle.
#' @param nlogh_min,nlogh_max Nombre de logements sur la parcelle.
#' @param slocal_min,slocal_max Surface des parties d'évaluation (m²).
#' @param sprincp_min,sprincp_max Surface des pièces principales
#'   professionnelles (m²).
#' @param stoth_min,stoth_max Surface des pièces d'habitation (m²).
#' @inheritSection apifoncier-params Localisation
#'
#' @return Un tibble des parcelles ; un objet `sf` (EPSG:4326) pour
#'   `ff.geoparcelles()`.
#' @family ff
#' @export
#'
#' @examples
#' \dontrun{
#' configure(TOKEN = "mon_jeton")
#' ff.parcelles(code_insee = "59646", catpro3 = "P")
#' ff.geoparcelles(in_bbox = c(3, 50, 3.01, 50.01))
#' }
ff.parcelles <- function(code_insee = NULL, lon_lat = NULL, in_bbox = NULL, fields = NULL,
                         ordering = NULL, catpro3 = NULL, ctpdl = NULL,
                         dcntarti_min = NULL, dcntarti_max = NULL, dcntnaf_min = NULL,
                         dcntnaf_max = NULL, dcntpa_min = NULL, dcntpa_max = NULL,
                         idcomtxt = NULL, idpar = NULL, jannatmin_min = NULL,
                         jannatmin_max = NULL, nlocal_min = NULL, nlocal_max = NULL,
                         nlogh_min = NULL, nlogh_max = NULL, slocal_min = NULL,
                         slocal_max = NULL, sprincp_min = NULL, sprincp_max = NULL,
                         stoth_min = NULL, stoth_max = NULL, ..., paginate = TRUE,
                         output = "tibble") {
  fetch("/ff/parcelles/", capture_params(), use_token = TRUE)
}

#' @rdname ff.parcelles
#' @export
ff.geoparcelles <- function(code_insee = NULL, lon_lat = NULL, in_bbox = NULL,
                            fields = NULL, catpro3 = NULL, ctpdl = NULL,
                            dcntarti_min = NULL, dcntarti_max = NULL, dcntnaf_min = NULL,
                            dcntnaf_max = NULL, dcntpa_min = NULL, dcntpa_max = NULL,
                            idcomtxt = NULL, idpar = NULL, jannatmin_min = NULL,
                            jannatmin_max = NULL, nlocal_min = NULL, nlocal_max = NULL,
                            nlogh_min = NULL, nlogh_max = NULL, slocal_min = NULL,
                            slocal_max = NULL, sprincp_min = NULL, sprincp_max = NULL,
                            stoth_min = NULL, stoth_max = NULL, ..., paginate = TRUE,
                            output = "tibble") {
  fetch("/ff/geoparcelles/", capture_params(), geo = TRUE, use_token = TRUE)
}

#' Détail d'une parcelle des Fichiers fonciers
#'
#' Accès restreint : un jeton est nécessaire (voir [configure()]).
#'
#' @param idpar Identifiant de la parcelle (14 caractères).
#' @return Un tibble d'une ligne.
#' @family ff
#' @export
#' @examples
#' \dontrun{
#' ff.parcelle("59350000AB0001")
#' }
ff.parcelle <- function(idpar) {
  fetch_one(paste0("/ff/parcelles/", path_segment(idpar, "idpar"), "/"), use_token = TRUE)
}

#' Unités foncières (TUP) des Fichiers fonciers
#'
#' `ff.tups()` renvoie les unités foncières (parcelles simples, pdl
#' multiparcellaires, unités foncières) sur le périmètre demandé ;
#' `ff.geotups()` y ajoute leur contour. Accès restreint.
#'
#' @inheritParams apifoncier-params
#' @inheritParams ff.parcelles
#' @param idtup Identifiant(s) de TUP (filtre).
#' @param typetup Type de l'entité : `"SIMPLE"`, `"PDLMP"` ou `"UF"`.
#' @inheritSection apifoncier-params Localisation
#'
#' @return Un tibble des TUP ; un objet `sf` (EPSG:4326) pour `ff.geotups()`.
#' @family ff
#' @export
#'
#' @examples
#' \dontrun{
#' ff.tups(code_insee = "59646", typetup = "UF")
#' ff.geotups(in_bbox = c(3, 50, 3.01, 50.01))
#' }
ff.tups <- function(code_insee = NULL, lon_lat = NULL, in_bbox = NULL, fields = NULL,
                    ordering = NULL, catpro3 = NULL, idtup = NULL, typetup = NULL, ...,
                    paginate = TRUE, output = "tibble") {
  fetch("/ff/tups/", capture_params(), use_token = TRUE)
}

#' @rdname ff.tups
#' @export
ff.geotups <- function(code_insee = NULL, lon_lat = NULL, in_bbox = NULL, fields = NULL,
                       catpro3 = NULL, idtup = NULL, typetup = NULL, ...,
                       paginate = TRUE, output = "tibble") {
  fetch("/ff/geotups/", capture_params(), geo = TRUE, use_token = TRUE)
}

#' Détail d'une unité foncière (TUP)
#'
#' Accès restreint : un jeton est nécessaire (voir [configure()]).
#'
#' @param idtup Identifiant de la TUP.
#' @return Un tibble d'une ligne.
#' @family ff
#' @export
#' @examples
#' \dontrun{
#' ff.tup("59350_U_000001")
#' }
ff.tup <- function(idtup) {
  fetch_one(paste0("/ff/tups/", path_segment(idtup, "idtup"), "/"), use_token = TRUE)
}

#' Locaux des Fichiers fonciers
#'
#' Renvoie les locaux des communes demandées. Accès restreint. L'API
#' n'accepte pour cet endpoint ni emprise ni point : `code_insee` est requis.
#'
#' @inheritParams apifoncier-params
#' @inheritParams ff.parcelles
#' @param dteloc Type(s) de local (`c(1, 2)` : maisons et appartements).
#' @param idpar Identifiant de parcelle.
#' @param idprocpte Identifiant de compte communal.
#' @param idsec Identifiant de section cadastrale.
#' @param locprop Localisation généralisée du propriétaire.
#' @param loghlls Logement social repéré par exonération.
#' @param proba_rprs Probabilité de résidence principale ou secondaire
#'   (`c("AC", "NO")`).
#' @param typeact Code(s) de catégorie de local d'activité ; les premiers
#'   niveaux suffisent (`c("MAG", "SPE3")`).
#'
#' @return Un tibble des locaux.
#' @family ff
#' @export
#'
#' @examples
#' \dontrun{
#' ff.locaux(code_insee = "59646", dteloc = c(1, 2))
#' }
ff.locaux <- function(code_insee = NULL, fields = NULL, ordering = NULL, catpro3 = NULL,
                      dteloc = NULL, idpar = NULL, idprocpte = NULL, idsec = NULL,
                      locprop = NULL, loghlls = NULL, proba_rprs = NULL,
                      slocal_min = NULL, slocal_max = NULL, typeact = NULL, ...,
                      paginate = TRUE, output = "tibble") {
  fetch("/ff/locaux/", capture_params(), use_token = TRUE)
}

#' Détail d'un local des Fichiers fonciers
#'
#' Accès restreint : un jeton est nécessaire (voir [configure()]).
#'
#' @param idlocal Identifiant du local.
#' @return Un tibble d'une ligne.
#' @family ff
#' @export
#' @examples
#' \dontrun{
#' ff.local("590010000001")
#' }
ff.local <- function(idlocal) {
  fetch_one(paste0("/ff/locaux/", path_segment(idlocal, "idlocal"), "/"), use_token = TRUE)
}

#' Droits de propriété des Fichiers fonciers
#'
#' Renvoie les droits de propriété des communes demandées. Accès restreint.
#' L'API n'accepte pour cet endpoint ni emprise ni point : `code_insee` est
#' requis.
#'
#' @inheritParams apifoncier-params
#' @inheritParams ff.locaux
#' @param ccodro Code(s) du droit réel ou particulier (`c("A", "B")`).
#' @param gtoper Indicateur de personne physique ou morale.
#' @param typedroit Type de droit : propriétaire ou gestionnaire.
#'
#' @return Un tibble des droits de propriété.
#' @family ff
#' @export
#'
#' @examples
#' \dontrun{
#' ff.proprios(code_insee = "59646", catpro3 = "F")
#' }
ff.proprios <- function(code_insee = NULL, fields = NULL, ordering = NULL, catpro3 = NULL,
                        ccodro = NULL, gtoper = NULL, idprocpte = NULL, locprop = NULL,
                        typedroit = NULL, ..., paginate = TRUE, output = "tibble") {
  fetch("/ff/proprios/", capture_params(), use_token = TRUE)
}

#' Détail d'un droit de propriété des Fichiers fonciers
#'
#' Accès restreint : un jeton est nécessaire (voir [configure()]).
#'
#' @param idprodroit Identifiant du droit de propriété.
#' @return Un tibble d'une ligne.
#' @family ff
#' @export
#' @examples
#' \dontrun{
#' ff.proprio("59001+0000101")
#' }
ff.proprio <- function(idprodroit) {
  fetch_one(paste0("/ff/proprios/", path_segment(idprodroit, "idprodroit"), "/"),
            use_token = TRUE)
}
