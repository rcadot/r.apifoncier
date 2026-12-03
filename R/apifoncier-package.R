#' apifoncier : client R de l'API Données foncières du Cerema
#'
#' Le paquet interroge l'[API Données foncières](https://apidf.cerema.dev/) et
#' renvoie les résultats sous forme de `tibble` ou d'objets `sf`.
#'
#' Familles de fonctions :
#'
#' * `cartofriches.*` : friches (accès libre) ;
#' * `dvf.*` : mutations DVF+ open data (accès libre) ;
#' * `dv3f.*` : mutations DV3F (accès restreint) ;
#' * `ff.*` : Fichiers fonciers (accès restreint) ;
#' * `conso_enaf.*` : consommation d'espaces naturels, agricoles et forestiers
#'   (accès libre) ;
#' * `marche.*` et `prix.*` : indicateurs de marché immobilier issus de DV3F
#'   (accès libre) ;
#' * [apifoncier_get()] : interrogation libre d'un endpoint ;
#' * [configure()], [get_config()], [reset()], [clear_cache()] : configuration.
#'
#' Les requêtes sont exécutées en parallèle (pages d'un même résultat, lots de
#' codes, tuiles d'une emprise), avec nouvelles tentatives sur les erreurs
#' transitoires et cache disque facultatif : voir
#' `vignette("configuration", package = "apifoncier")`.
#'
#' @keywords internal
#' @importFrom rlang %||%
"_PACKAGE"

# Environnement d'état du paquet (configuration courante).
the <- new.env(parent = emptyenv())
