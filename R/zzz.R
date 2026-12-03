#' Initialise la configuration au chargement du paquet
#' @param libname,pkgname Arguments imposés par R.
#' @return `NULL`, invisiblement.
#' @noRd
.onLoad <- function(libname, pkgname) {
  the$config <- initial_config()
  invisible(NULL)
}
