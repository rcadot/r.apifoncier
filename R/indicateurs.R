# Indicateurs (accès libre) : consommation d'espaces NAF et marché immobilier.
#
# Endpoints :
# * /indicateurs/conso_espace/{communes,departements}/{code}/ ;
# * /indicateurs/dv3f/prix/{annuel,triennal}/?echelle=&code= ;
# * /indicateurs/dv3f/activite/, /indicateurs/dv3f/accessibilite/ ;
# * /indicateurs/dv3f/valorisation/{aav,epci}/{code}/.
#
# Les anciens endpoints /indicateurs/dv3f/{echelle}/{periode}/{code}/,
# interrogés par prix.* jusqu'à la version 0.4, n'existent plus : prix.*
# s'appuient désormais sur /indicateurs/dv3f/prix/{periode}/.

ECHELLES <- c("communes", "epci", "aav", "departements", "regions", "france")
ECHELLES_VALORISATION <- c("aav", "epci")
PERIODES <- c("annuel", "triennal")

# Consommation d'espaces -------------------------------------------------------

#' Consommation d'espaces naturels, agricoles et forestiers
#'
#' Indicateurs annuels de consommation d'espaces NAF des communes ou des
#' départements, produits par le Cerema à partir des Fichiers fonciers. Une
#' requête est envoyée par code, en parallèle. L'année N désigne le flux du
#' 1er janvier N au 1er janvier N+1 ; `naf_arti` est le total et les champs
#' `conso_*` en sont le détail par destination (m²).
#'
#' @inheritParams apifoncier-params
#' @inheritParams indicateurs-params
#' @param annee_min,annee_max Années minimale et maximale (incluses).
#'
#' @return Un tibble des indicateurs annuels.
#' @family indicateurs
#' @export
#'
#' @examples
#' \dontrun{
#' conso_enaf.communes(code_insee = "59350")
#' conso_enaf.communes(code_insee = c("59350", "62041"), annee_min = 2015)
#' conso_enaf.departements(coddep = c("59", "62"), annee_max = 2015)
#' }
conso_enaf.communes <- function(code_insee, annee_min = NULL, annee_max = NULL,
                                ordering = NULL, annee = NULL, ..., paginate = TRUE,
                                output = "tibble") {
  fetch("/indicateurs/conso_espace/communes/", capture_params(), path_code = TRUE)
}

#' @rdname conso_enaf.communes
#' @export
conso_enaf.departements <- function(coddep, annee_min = NULL, annee_max = NULL,
                                    ordering = NULL, annee = NULL, ..., paginate = TRUE,
                                    output = "tibble") {
  fetch("/indicateurs/conso_espace/departements/", capture_params(), path_code = TRUE)
}

# Marché immobilier --------------------------------------------------------------

#' Indicateurs de prix et de volume des ventes
#'
#' Indicateurs annuels ou triennaux de prix et de nombre de ventes issus de
#' DV3F, à l'échelle des communes, EPCI, aires d'attraction des villes (AAV),
#' départements, régions ou de la France. Les codes sont envoyés par lots de
#' 10, en parallèle.
#'
#' Un indicateur vaut `NA` lorsqu'il repose sur moins de 11 ventes : préférer
#' alors la période triennale ou une échelle plus large. Les dernières années
#' sont incomplètes.
#'
#' @inheritParams apifoncier-params
#' @inheritParams indicateurs-params
#' @param echelle Échelle géographique parmi `"communes"`, `"epci"`, `"aav"`,
#'   `"departements"`, `"regions"` et `"france"`.
#' @param code Code(s) des territoires (INSEE, SIREN pour les EPCI, code AAV ;
#'   `"90010"` pour la France selon la documentation de l'API).
#'
#' @return Un tibble des indicateurs.
#' @family indicateurs
#' @export
#'
#' @examples
#' \dontrun{
#' marche.prix_volume("communes", code = "59350")
#' marche.prix_volume("departements", code = c("59", "62"), annee = 2020)
#' marche.prix_volume("aav", code = c("001", "002"), periode = "triennal")
#' }
marche.prix_volume <- function(echelle, code, periode = "annuel", annee = NULL,
                               ordering = NULL, fields = NULL, ..., paginate = TRUE,
                               output = "tibble") {
  params <- capture_params()
  check_choice(echelle, ECHELLES, "echelle")
  check_choice(periode, PERIODES, "periode")
  params$periode <- NULL
  fetch(paste0("/indicateurs/dv3f/prix/", periode, "/"), params)
}

#' Indicateurs d'activité du marché immobilier
#'
#' Indicateurs triennaux d'activité du marché (taux de rotation, part des
#' différents acteurs) issus de DV3F. `annee` est l'année centrale de la
#' période de trois ans.
#'
#' @inheritParams marche.prix_volume
#' @return Un tibble des indicateurs.
#' @family indicateurs
#' @export
#' @examples
#' \dontrun{
#' marche.activite("communes", code = "59350")
#' marche.activite("departements", code = c("59", "62"), annee = 2020)
#' }
marche.activite <- function(echelle, code, annee = NULL, ordering = NULL, ...,
                            paginate = TRUE, output = "tibble") {
  params <- capture_params()
  check_choice(echelle, ECHELLES, "echelle")
  fetch("/indicateurs/dv3f/activite/", params)
}

#' Indicateurs d'accessibilité financière
#'
#' Indicateurs d'accessibilité financière au logement des communes des aires
#' d'attraction des villes (AAV) demandées, issus de DV3F.
#'
#' @inheritParams marche.prix_volume
#' @param code Code(s) des aires d'attraction des villes (`"001"` pour Paris).
#' @return Un tibble des indicateurs.
#' @family indicateurs
#' @export
#' @examples
#' \dontrun{
#' marche.accessibilite(code = c("001", "002"))
#' }
marche.accessibilite <- function(code, annee = NULL, ordering = NULL, ...,
                                 paginate = TRUE, output = "tibble") {
  fetch("/indicateurs/dv3f/accessibilite/", capture_params())
}

#' Indicateurs de valorisation du parc
#'
#' Indicateurs triennaux de valorisation des communes au sein de leur aire
#' d'attraction des villes (AAV) ou de leur EPCI, issus de DV3F. Une requête
#' est envoyée par code, en parallèle.
#'
#' @inheritParams marche.prix_volume
#' @param echelle `"aav"` ou `"epci"`.
#' @param code Code(s) des AAV ou des EPCI (SIREN).
#' @return Un tibble des indicateurs.
#' @family indicateurs
#' @export
#' @examples
#' \dontrun{
#' marche.valorisation("aav", code = "001", annee = 2020)
#' marche.valorisation("epci", code = "200093201")
#' }
marche.valorisation <- function(echelle, code, annee = NULL, ordering = NULL, ...,
                                paginate = TRUE, output = "tibble") {
  params <- capture_params()
  check_choice(echelle, ECHELLES_VALORISATION, "echelle")
  params$echelle <- NULL
  fetch(paste0("/indicateurs/dv3f/valorisation/", echelle, "/"), params, path_code = TRUE)
}

# Indicateurs de prix (interface de la version 0.4) ----------------------------

#' Indicateurs de prix par échelle géographique
#'
#' Raccourcis de [marche.prix_volume()] conservés depuis la version 0.4 :
#' `prix.communes(code_insee = x)` équivaut à
#' `marche.prix_volume("communes", code = x)`. Les colonnes renvoyées sont
#' celles de l'endpoint `/indicateurs/dv3f/prix/`, qui remplace les anciens
#' endpoints par échelle.
#'
#' @inheritParams marche.prix_volume
#' @param code_insee Code(s) des communes, EPCI, AAV ou régions.
#' @param coddep Code(s) des départements.
#' @return Un tibble des indicateurs.
#' @family indicateurs
#' @export
#' @examples
#' \dontrun{
#' prix.communes(code_insee = c("59350", "59646"), annee = 2020)
#' prix.departements(coddep = c("59", "62"), periode = "triennal")
#' }
prix.communes <- function(code_insee, periode = "annuel", annee = NULL, ordering = NULL, ...,
                          paginate = TRUE, output = "tibble") {
  marche.prix_volume("communes", code_insee, periode = periode, annee = annee,
                     ordering = ordering, ..., paginate = paginate, output = output)
}

#' @rdname prix.communes
#' @export
prix.epci <- function(code_insee, periode = "annuel", annee = NULL, ordering = NULL, ...,
                      paginate = TRUE, output = "tibble") {
  marche.prix_volume("epci", code_insee, periode = periode, annee = annee,
                     ordering = ordering, ..., paginate = paginate, output = output)
}

#' @rdname prix.communes
#' @export
prix.aav <- function(code_insee, periode = "annuel", annee = NULL, ordering = NULL, ...,
                     paginate = TRUE, output = "tibble") {
  marche.prix_volume("aav", code_insee, periode = periode, annee = annee,
                     ordering = ordering, ..., paginate = paginate, output = output)
}

#' @rdname prix.communes
#' @export
prix.departements <- function(coddep, periode = "annuel", annee = NULL, ordering = NULL, ...,
                              paginate = TRUE, output = "tibble") {
  marche.prix_volume("departements", coddep, periode = periode, annee = annee,
                     ordering = ordering, ..., paginate = paginate, output = output)
}

#' @rdname prix.communes
#' @export
prix.regions <- function(code_insee, periode = "annuel", annee = NULL, ordering = NULL, ...,
                         paginate = TRUE, output = "tibble") {
  marche.prix_volume("regions", code_insee, periode = periode, annee = annee,
                     ordering = ordering, ..., paginate = paginate, output = output)
}
