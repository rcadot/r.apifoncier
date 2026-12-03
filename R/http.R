# Couche de transport HTTP (httr2).
#
# Ce fichier centralise :
# * la construction des requêtes (en-têtes, délai, proxy, nouvelles tentatives
#   avec attente exponentielle sur les erreurs réseau et les codes 429, 500,
#   502, 503 et 504) ;
# * l'authentification par jeton, envoyé uniquement en HTTPS et uniquement
#   vers l'hôte configuré dans BASE_URL ;
# * le cache disque facultatif (l'API n'envoie aucun en-tête de cache) ;
# * l'exécution parallèle d'un lot de requêtes et la conversion des erreurs.
#
# Une réponse est représentée par une liste `list(status, body, url)`, que la
# réponse vienne du réseau ou du cache.

RETRY_STATUS <- c(429L, 500L, 502L, 503L, 504L)
MAX_DETAIL_LENGTH <- 300L

#' Construit l'en-tête User-Agent
#' @return Une chaîne `apifoncier-r/<version>`.
#' @noRd
user_agent <- function() {
  paste0("apifoncier-r/", utils::packageVersion("apifoncier"))
}

#' Construit l'URL absolue d'un chemin d'API
#' @param path Chemin commençant par `/`, ou URL déjà absolue.
#' @return L'URL absolue.
#' @noRd
api_url <- function(path) {
  if (grepl("^https?://", path)) path else paste0(get_param("BASE_URL"), path)
}

#' Extrait l'hôte (et le port) d'une URL
#' @param url URL.
#' @return L'hôte en minuscules.
#' @noRd
url_host <- function(url) {
  tolower(sub("^[a-zA-Z]+://([^/?#]+).*$", "\\1", url))
}

#' Construit l'en-tête d'authentification après contrôles de sécurité
#'
#' @param url URL complète de la requête.
#' @param call Appel à mentionner dans les messages d'erreur.
#' @return La valeur de l'en-tête `Authorization`.
#' @noRd
auth_header <- function(url, call = rlang::caller_env()) {
  token <- get_token()
  if (is.null(token)) {
    abort_apifoncier(
      c(
        "Cet endpoint est \u00e0 acc\u00e8s restreint et aucun jeton n'est configur\u00e9.",
        i = "Utiliser {.code configure(TOKEN = \"jeton\")} ou d\u00e9finir la variable {.envvar APIFONCIER_TOKEN}.",
        i = "Jeton \u00e0 demander sur {.url https://consultdf.cerema.fr/consultdf/services/apidf}."
      ),
      class = "apifoncier_token_missing",
      call = call
    )
  }
  if (!startsWith(tolower(url), "https://")) {
    abort_apifoncier(
      "Le jeton n'est transmis qu'en HTTPS : utiliser une {.field BASE_URL} en https://.",
      class = "apifoncier_insecure_transport",
      call = call
    )
  }
  if (url_host(url) != url_host(get_param("BASE_URL"))) {
    abort_apifoncier(
      "Le jeton n'est transmis qu'\u00e0 l'h\u00f4te configur\u00e9 ({.url {get_param('BASE_URL')}}).",
      class = "apifoncier_insecure_transport",
      call = call
    )
  }
  paste("Token", token)
}

#' Construit une requête httr2 configurée
#'
#' @param path Chemin de l'endpoint ou URL absolue.
#' @param params Paramètres de requête déjà sérialisés (liste de chaînes).
#' @param use_token `TRUE` pour un endpoint à accès restreint.
#' @param call Appel à mentionner dans les messages d'erreur.
#' @return Un objet `httr2_request`.
#' @noRd
build_request <- function(path, params = list(), use_token = FALSE,
                          call = rlang::caller_env()) {
  url <- api_url(path)
  backoff <- get_param("BACKOFF_FACTOR")
  req <- httr2::request(url)
  req <- httr2::req_url_query(req, !!!params)
  req <- httr2::req_user_agent(req, user_agent())
  req <- httr2::req_headers(req, Accept = "application/json")
  req <- httr2::req_timeout(req, get_param("TIMEOUT"))
  req <- httr2::req_retry(
    req,
    max_tries = get_param("MAX_ATTEMPTS"),
    retry_on_failure = TRUE,
    is_transient = function(resp) httr2::resp_status(resp) %in% RETRY_STATUS,
    backoff = function(i) backoff * 2^(i - 1)
  )
  # Les codes d'erreur sont convertis par check_response() : httr2 ne lève rien.
  req <- httr2::req_error(req, is_error = function(resp) FALSE)
  proxy <- get_param("PROXY")
  if (!is.null(proxy)) req <- httr2::req_proxy(req, proxy)
  if (use_token) {
    req <- httr2::req_headers_redacted(req, Authorization = auth_header(url, call = call))
  }
  req
}

# Cache -----------------------------------------------------------------------

#' Dossier du cache disque
#' @return Le chemin du dossier (créé au besoin).
#' @noRd
cache_dir <- function() {
  path <- get_param("CACHE_PATH") %||% tools::R_user_dir("apifoncier", "cache")
  if (!dir.exists(path)) dir.create(path, recursive = TRUE, showWarnings = FALSE)
  path
}

#' Chemin du fichier de cache d'une requête
#'
#' La clé est l'URL complète (paramètres compris) : le jeton, transmis en
#' en-tête, n'en fait pas partie et n'est jamais écrit sur disque.
#'
#' @param req Requête httr2.
#' @return Le chemin du fichier.
#' @noRd
cache_file <- function(req) {
  file.path(cache_dir(), paste0(rlang::hash(req$url), ".json"))
}

#' Lit une réponse en cache si elle est encore valide
#' @param req Requête httr2.
#' @return Une réponse `list(status, body, url)` ou `NULL`.
#' @noRd
cache_get <- function(req) {
  path <- cache_file(req)
  info <- file.info(path)
  if (is.na(info$size)) return(NULL)
  age <- as.numeric(difftime(Sys.time(), info$mtime, units = "secs"))
  if (age > get_param("CACHE_EXPIRE")) return(NULL)
  body <- readChar(path, info$size, useBytes = TRUE)
  Encoding(body) <- "UTF-8"
  list(status = 200L, body = body, url = req$url)
}

#' Écrit une réponse réussie dans le cache
#' @param req Requête httr2.
#' @param resp Réponse `list(status, body, url)`.
#' @return `NULL`, invisiblement.
#' @noRd
cache_set <- function(req, resp) {
  if (resp$status == 200L) writeChar(resp$body, cache_file(req), eos = NULL, useBytes = TRUE)
  invisible(NULL)
}

#' Vider le cache disque
#'
#' Supprime les réponses enregistrées par le cache (voir `CACHE` dans
#' [configure()]). Sans effet si le dossier de cache n'existe pas.
#'
#' @return Le nombre de fichiers supprimés, invisiblement.
#' @export
#' @examples
#' \dontrun{
#' clear_cache()
#' }
clear_cache <- function() {
  path <- get_param("CACHE_PATH") %||% tools::R_user_dir("apifoncier", "cache")
  files <- list.files(path, pattern = "\\.json$", full.names = TRUE)
  unlink(files)
  invisible(length(files))
}

# Exécution -------------------------------------------------------------------

#' Exécute un lot de requêtes en parallèle
#'
#' Les requêtes présentes dans le cache ne sont pas envoyées. Les autres sont
#' exécutées par [httr2::req_perform_parallel()] avec au plus `MAX_WORKERS`
#' connexions simultanées. Une erreur réseau persistante interrompt le lot.
#'
#' @param reqs Liste de requêtes httr2.
#' @param progress Libellé de la barre de progression, ou `FALSE`.
#' @param call Appel à mentionner dans les messages d'erreur.
#' @return La liste des réponses `list(status, body, url)`, dans l'ordre de `reqs`.
#' @noRd
perform_all <- function(reqs, progress = FALSE, call = rlang::caller_env()) {
  out <- vector("list", length(reqs))
  use_cache <- isTRUE(get_param("CACHE"))
  if (use_cache) out <- lapply(reqs, cache_get)
  todo <- which(vapply(out, is.null, logical(1)))
  if (length(todo) == 0L) return(out)

  show <- !isFALSE(progress) && isTRUE(get_param("PROGRESS_BAR")) && length(todo) > 1L
  resps <- if (length(todo) == 1L) {
    list(tryCatch(httr2::req_perform(reqs[[todo]]), error = identity))
  } else {
    httr2::req_perform_parallel(
      reqs[todo],
      on_error = "continue",
      progress = if (show) progress else FALSE,
      max_active = get_param("MAX_WORKERS")
    )
  }
  for (k in seq_along(todo)) {
    resp <- resps[[k]]
    if (inherits(resp, "error")) {
      abort_apifoncier(
        c("Erreur r\u00e9seau persistante apr\u00e8s {get_param('MAX_ATTEMPTS')} tentative(s).",
          i = "Requ\u00eate : {.url {reqs[[todo[k]]]$url}}"),
        class = "apifoncier_network_error",
        parent = resp,
        call = call
      )
    }
    res <- list(
      status = httr2::resp_status(resp),
      body = if (httr2::resp_has_body(resp)) httr2::resp_body_string(resp, encoding = "UTF-8") else "",
      url = reqs[[todo[k]]]$url
    )
    if (use_cache) cache_set(reqs[[todo[k]]], res)
    out[[todo[k]]] <- res
  }
  out
}

#' Extrait un message d'erreur lisible d'une réponse
#' @param resp Réponse `list(status, body, url)`.
#' @return Le champ `detail` du JSON s'il existe, sinon un extrait du corps.
#' @noRd
error_detail <- function(resp) {
  payload <- tryCatch(jsonlite::fromJSON(resp$body, simplifyVector = TRUE), error = function(e) NULL)
  if (is.list(payload) && !is.null(payload[["detail"]])) return(paste(payload[["detail"]], collapse = " "))
  if (!is.null(payload) && length(payload) > 0L) {
    return(substr(paste(utils::capture.output(utils::str(payload)), collapse = " "), 1L, MAX_DETAIL_LENGTH))
  }
  text <- trimws(gsub("<[^>]+>", " ", resp$body))
  text <- gsub("\\s+", " ", text)
  if (nzchar(text)) substr(text, 1L, MAX_DETAIL_LENGTH) else "r\u00e9ponse vide"
}

#' Lève une erreur si la réponse n'a pas le code 200
#' @param resp Réponse `list(status, body, url)`.
#' @param call Appel à mentionner dans les messages d'erreur.
#' @return `resp`, invisiblement.
#' @noRd
check_response <- function(resp, call = rlang::caller_env()) {
  if (resp$status != 200L) abort_http(resp$status, error_detail(resp), url = resp$url, call = call)
  invisible(resp)
}
