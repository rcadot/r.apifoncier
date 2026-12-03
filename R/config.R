# Configuration globale du paquet.
#
# La configuration est une liste nommée stockée dans `the$config`. Elle se
# modifie par configure(), se lit par get_config() et se réinitialise par
# reset(). Chaque clé est contrôlée par un validateur.

CONFIG_INIT <- list(
  BASE_URL = "https://apidf.cerema.dev",
  TOKEN = NULL,
  PROXY = NULL,
  PROGRESS_BAR = TRUE,
  MAX_ATTEMPTS = 3L,
  BACKOFF_FACTOR = 0.5,
  TIMEOUT = 60,
  PAGE_SIZE = 500L,
  MAX_TILES = 100L,
  MAX_WORKERS = 8L,
  CACHE = FALSE,
  CACHE_EXPIRE = 86400,
  CACHE_PATH = NULL
)

ENV_TOKEN <- "APIFONCIER_TOKEN"
ENV_BASE_URL <- "APIFONCIER_BASE_URL"

# Taille de page maximale servie par l'API : au-delà, elle renvoie 500
# enregistrements sans le signaler.
PAGE_SIZE_MAX <- 500L

# Validateurs -----------------------------------------------------------------

#' Contrôle une URL HTTP(S) absolue et retire la barre oblique finale
#' @param x Valeur à contrôler.
#' @param key Nom du paramètre.
#' @return L'URL normalisée.
#' @noRd
check_url <- function(x, key) {
  if (!rlang::is_string(x) || !grepl("^https?://[^/?#]+", x)) {
    abort_validation("{.field {key}} doit \u00eatre une URL http(s):// absolue, re\u00e7u {.val {format(x)}}.")
  }
  sub("/+$", "", x)
}

#' Contrôle une valeur facultative avec un validateur
#' @param validator Validateur appliqué si la valeur n'est pas `NULL`.
#' @return Un validateur qui accepte `NULL`.
#' @noRd
optional <- function(validator) {
  force(validator)
  function(x, key) if (is.null(x)) NULL else validator(x, key)
}

#' Contrôle une chaîne non vide
#' @inheritParams check_url
#' @return La chaîne sans espaces superflus.
#' @noRd
check_string <- function(x, key) {
  if (!rlang::is_string(x) || !nzchar(trimws(x))) {
    abort_validation("{.field {key}} doit \u00eatre une cha\u00eene de caract\u00e8res non vide.")
  }
  trimws(x)
}

#' Contrôle un booléen
#' @inheritParams check_url
#' @return Le booléen.
#' @noRd
check_flag <- function(x, key) {
  if (!rlang::is_bool(x)) {
    abort_validation("{.field {key}} doit valoir TRUE ou FALSE, re\u00e7u {.val {format(x)}}.")
  }
  x
}

#' Contrôle un entier strictement positif
#' @inheritParams check_url
#' @return L'entier.
#' @noRd
check_count <- function(x, key) {
  if (!is.numeric(x) || length(x) != 1L || is.na(x) || x < 1 || x != round(x)) {
    abort_validation("{.field {key}} doit \u00eatre un entier strictement positif, re\u00e7u {.val {format(x)}}.")
  }
  as.integer(x)
}

#' Contrôle un nombre positif ou nul
#' @inheritParams check_url
#' @return Le nombre.
#' @noRd
check_positive <- function(x, key) {
  if (!is.numeric(x) || length(x) != 1L || is.na(x) || x < 0) {
    abort_validation("{.field {key}} doit \u00eatre un nombre positif, re\u00e7u {.val {format(x)}}.")
  }
  as.numeric(x)
}

#' Contrôle la taille de page (500 au plus)
#' @inheritParams check_url
#' @return L'entier.
#' @noRd
check_page_size <- function(x, key) {
  x <- check_count(x, key)
  if (x > PAGE_SIZE_MAX) {
    abort_validation("{.field {key}} ne peut d\u00e9passer {PAGE_SIZE_MAX} : l'API ne sert pas de page plus grande.")
  }
  x
}

VALIDATORS <- list(
  BASE_URL = check_url,
  TOKEN = optional(check_string),
  PROXY = optional(check_url),
  PROGRESS_BAR = check_flag,
  MAX_ATTEMPTS = check_count,
  BACKOFF_FACTOR = check_positive,
  TIMEOUT = check_positive,
  PAGE_SIZE = check_page_size,
  MAX_TILES = check_count,
  MAX_WORKERS = check_count,
  CACHE = check_flag,
  CACHE_EXPIRE = check_positive,
  CACHE_PATH = optional(check_string)
)

# Configuration ---------------------------------------------------------------

#' Construit la configuration initiale, URL de l'environnement comprise
#' @return Une copie de `CONFIG_INIT`, avec `BASE_URL` surchargée par
#'   `APIFONCIER_BASE_URL` si cette variable est définie.
#' @noRd
initial_config <- function() {
  config <- CONFIG_INIT
  env_url <- Sys.getenv(ENV_BASE_URL)
  if (nzchar(env_url)) config$BASE_URL <- check_url(env_url, ENV_BASE_URL)
  config
}

#' Configurer le paquet
#'
#' Modifie la configuration globale : jeton d'accès, proxy, parallélisme,
#' nouvelles tentatives, cache. Les noms sont insensibles à la casse et chaque
#' valeur est contrôlée ; une clé inconnue ou une valeur invalide lève une
#' erreur `apifoncier_validation_error`.
#'
#' | Clé | Rôle | Défaut |
#' |---|---|---|
#' | `BASE_URL` | URL racine de l'API | `"https://apidf.cerema.dev"` |
#' | `TOKEN` | Jeton d'accès aux données restreintes | `NULL` |
#' | `PROXY` | URL du proxy HTTP(S) | `NULL` |
#' | `PROGRESS_BAR` | Barre de progression des téléchargements | `TRUE` |
#' | `MAX_ATTEMPTS` | Tentatives par requête, la première comprise | `3` |
#' | `BACKOFF_FACTOR` | Facteur de l'attente exponentielle (s) | `0.5` |
#' | `TIMEOUT` | Délai maximal d'une réponse (s) | `60` |
#' | `PAGE_SIZE` | Enregistrements par page (500 au plus) | `500` |
#' | `MAX_TILES` | Tuiles au plus pour une emprise `in_bbox` | `100` |
#' | `MAX_WORKERS` | Requêtes simultanées | `8` |
#' | `CACHE` | Cache disque des réponses | `FALSE` |
#' | `CACHE_EXPIRE` | Durée de validité du cache (s) | `86400` |
#' | `CACHE_PATH` | Dossier du cache | `NULL` (dossier utilisateur) |
#'
#' Les variables d'environnement `APIFONCIER_TOKEN` et `APIFONCIER_BASE_URL`
#' sont lues lorsque `TOKEN` et `BASE_URL` ne sont pas configurés : elles
#' évitent d'écrire le jeton en clair dans un script (par exemple dans
#' `~/.Renviron`).
#'
#' @param ... Paires `CLE = valeur` (voir le tableau).
#'
#' @return Les valeurs précédentes des clés modifiées, invisiblement, ce qui
#'   permet de les rétablir : `ancien <- configure(TIMEOUT = 120)` puis
#'   `do.call(configure, ancien)`.
#' @seealso [get_config()], [reset()], `vignette("configuration")`.
#' @export
#'
#' @examples
#' ancien <- configure(TIMEOUT = 120, MAX_WORKERS = 4)
#' get_config()$TIMEOUT
#' do.call(configure, ancien)
#' \dontrun{
#' configure(TOKEN = "mon_jeton")
#' configure(PROXY = "http://proxy.exemple.fr:3128")
#' }
configure <- function(...) {
  args <- list(...)
  if (length(args) == 0L) return(invisible(list()))
  keys <- toupper(rlang::names2(args))
  unknown <- setdiff(keys, names(VALIDATORS))
  if ("" %in% keys || length(unknown) > 0L) {
    abort_validation(c(
      "Param\u00e8tre de configuration inconnu ou non nomm\u00e9 : {.val {unknown}}.",
      i = "Param\u00e8tres disponibles : {.field {names(VALIDATORS)}}."
    ))
  }
  values <- Map(function(value, key) VALIDATORS[[key]](value, key), args, keys)
  old <- the$config[keys]
  names(old) <- keys
  for (i in seq_along(keys)) the$config[keys[i]] <- list(values[[i]])
  invisible(old)
}

#' Lire la configuration courante
#'
#' @return Une liste nommée des paramètres de configuration, jeton masqué.
#' @seealso [configure()], [reset()].
#' @export
#' @examples
#' str(get_config())
get_config <- function() {
  config <- the$config
  if (!is.null(get_token())) config$TOKEN <- "***"
  config
}

#' Rétablir la configuration par défaut
#'
#' @return `NULL`, invisiblement.
#' @seealso [configure()].
#' @export
#' @examples
#' reset()
reset <- function() {
  the$config <- initial_config()
  invisible(NULL)
}

#' Lit un paramètre de configuration
#' @param key Nom du paramètre (insensible à la casse).
#' @return La valeur configurée.
#' @noRd
get_param <- function(key) {
  the$config[[toupper(key)]]
}

#' Renvoie le jeton configuré, à défaut celui de l'environnement
#' @return Le jeton, ou `NULL`.
#' @noRd
get_token <- function() {
  token <- the$config$TOKEN
  if (!is.null(token)) return(token)
  env_token <- trimws(Sys.getenv(ENV_TOKEN))
  if (nzchar(env_token)) env_token else NULL
}
