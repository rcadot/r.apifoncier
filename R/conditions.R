# Conditions (erreurs) levées par le paquet.
#
# Toutes héritent de la classe `apifoncier_error`, ce qui permet de les
# intercepter d'un seul bloc :
#
#   tryCatch(ff.parcelles(code_insee = "59350"),
#            apifoncier_error = function(e) conditionMessage(e))
#
# Classes :
#   apifoncier_validation_error     paramètre invalide, détecté avant tout appel
#   apifoncier_token_missing        endpoint restreint appelé sans jeton
#   apifoncier_insecure_transport   refus d'envoyer le jeton hors HTTPS ou hors hôte
#   apifoncier_api_error            réponse HTTP différente de 200 (champs status, detail)
#   apifoncier_auth_error           401, ou 403 lié aux droits (hérite de api_error)
#   apifoncier_network_error        erreur réseau persistante après les tentatives

#' Lève une erreur du paquet
#'
#' @param message Message (syntaxe `cli`, interpolée dans `.envir`).
#' @param class Classe(s) spécifique(s), ajoutée(s) devant `apifoncier_error`.
#' @param ... Champs supplémentaires de la condition.
#' @param call Appel à mentionner dans le message.
#' @param .envir Environnement d'interpolation du message.
#' @return Ne renvoie rien : lève une erreur.
#' @noRd
abort_apifoncier <- function(message, class = NULL, ..., call = rlang::caller_env(),
                             .envir = parent.frame()) {
  cli::cli_abort(
    message,
    class = c(class, "apifoncier_error"),
    ...,
    call = call,
    .envir = .envir
  )
}

#' Lève une erreur de validation de paramètre
#'
#' @inheritParams abort_apifoncier
#' @return Ne renvoie rien : lève une erreur `apifoncier_validation_error`.
#' @noRd
abort_validation <- function(message, ..., call = rlang::caller_env(),
                             .envir = parent.frame()) {
  abort_apifoncier(
    message,
    class = "apifoncier_validation_error",
    ...,
    call = call,
    .envir = .envir
  )
}

#' Lève l'erreur correspondant à une réponse HTTP en erreur
#'
#' Le code 401 et le code 403 accompagné d'un message relatif aux droits
#' donnent une `apifoncier_auth_error` ; tout autre code donne une
#' `apifoncier_api_error`. L'API utilise aussi le code 403 pour signaler un
#' paramètre refusé (emprise trop grande, trop de codes) : le message de
#' l'API est alors repris tel quel.
#'
#' @param status Code HTTP.
#' @param detail Message d'erreur extrait de la réponse.
#' @param url URL interrogée (sans jeton).
#' @param call Appel à mentionner dans le message.
#' @return Ne renvoie rien : lève une erreur.
#' @noRd
abort_http <- function(status, detail, url = NULL, call = rlang::caller_env()) {
  auth <- status == 401L ||
    (status == 403L && grepl("jeton|token|permission|authentifi|droit", detail, ignore.case = TRUE))
  class <- if (auth) c("apifoncier_auth_error", "apifoncier_api_error") else "apifoncier_api_error"
  msg <- c("Erreur {status} renvoy\u00e9e par l'API : {detail}")
  if (!is.null(url)) msg <- c(msg, i = "Requ\u00eate : {.url {url}}")
  if (auth) {
    msg <- c(msg, i = "V\u00e9rifier le jeton : {.code configure(TOKEN = \"...\")} ou la variable {.envvar APIFONCIER_TOKEN}.")
  }
  abort_apifoncier(msg, class = class, status = status, detail = detail, call = call)
}
