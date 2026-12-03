#' Paramètres communs aux fonctions de l'API
#'
#' Documentation partagée des paramètres de localisation, de tri et des
#' options du paquet, reprise par chaque fonction.
#'
#' @param code_insee Code(s) INSEE communaux ou d'arrondissements municipaux
#'   (vecteur de chaînes, sans limite de nombre). Les codes sont regroupés par
#'   lots de 10 d'un même département, comme l'exige l'API, et les lots sont
#'   interrogés en parallèle.
#' @param coddep Code(s) INSEE départementaux (vecteur de chaînes).
#' @param in_bbox Emprise `c(lon_min, lat_min, lon_max, lat_max)` en degrés
#'   (WGS84). Une emprise plus grande que la limite de l'endpoint (0,02° pour
#'   les Fichiers fonciers, DVF+ et DV3F, 1° pour Cartofriches) est découpée
#'   en tuiles, dans la limite de `MAX_TILES` (voir [configure()]).
#' @param lon_lat Point `c(longitude, latitude)` contenu dans les objets renvoyés.
#' @param fields `"all"` pour obtenir tous les champs, sinon une sélection.
#' @param ordering Champ(s) de tri, préfixé(s) de `-` pour un ordre décroissant.
#' @param paginate `FALSE` pour ne récupérer que la première page de chaque
#'   requête (aperçu rapide).
#' @param output `"tibble"` (défaut : `tibble`, ou objet `sf` pour les
#'   fonctions `geo*`) ou `"list"` (enregistrements bruts, FeatureCollection
#'   pour les fonctions `geo*`).
#' @param ... Paramètres d'API supplémentaires, nommés, transmis tels quels
#'   (filtres ajoutés à l'API après cette version du paquet).
#'
#' @section Localisation:
#' Un paramètre de localisation au moins est requis. Si plusieurs sont
#' fournis, seul le plus prioritaire est utilisé, dans l'ordre `lon_lat`,
#' `in_bbox`, `code_insee`, `code`, `coddep`, et un avertissement est émis.
#'
#' @name apifoncier-params
#' @keywords internal
NULL

#' Paramètres communs aux mutations DVF+ et DV3F
#'
#' @param anneemut Année de mutation (2010 ou après).
#' @param anneemut_min,anneemut_max Années de mutation minimale et maximale.
#' @param codtypbien Code(s) de typologie de bien ; les premiers niveaux
#'   suffisent (`c("11", "121")`).
#' @param idnatmut Code(s) de nature de mutation (`c(1, 2)`).
#' @param sbati_min,sbati_max Surface bâtie vendue minimale et maximale (m²).
#' @param sterr_min,sterr_max Surface de terrain vendue minimale et maximale (m²).
#' @param valeurfonc_min,valeurfonc_max Valeur foncière minimale et maximale (€).
#' @param vefa Vente en l'état futur d'achèvement (`TRUE` ou `FALSE`).
#'
#' @name mutations-params
#' @keywords internal
NULL

#' Paramètres communs aux indicateurs
#'
#' @param annee Année. Pour les indicateurs triennaux, année centrale de la
#'   période de trois ans (2021 = ventes de 2020 à 2022).
#' @param periode `"annuel"` (défaut) ou `"triennal"`.
#'
#' @name indicateurs-params
#' @keywords internal
NULL
