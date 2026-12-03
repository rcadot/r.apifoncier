#' Opérateur pipe
#'
#' Réexporté depuis magrittr pour compatibilité avec la version 0.4. Le pipe
#' natif `|>` (R >= 4.1) le remplace avantageusement.
#'
#' @name %>%
#' @rdname pipe
#' @keywords internal
#' @export
#' @importFrom magrittr %>%
#' @usage lhs \%>\% rhs
#' @param lhs Valeur ou résultat d'un appel.
#' @param rhs Appel de fonction utilisant `lhs`.
#' @return Le résultat de `rhs(lhs)`.
NULL
