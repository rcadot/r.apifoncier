# Génère vignettes/articles/dictionnaire-donnees.Rmd à partir du code du paquet.
#
# Le dictionnaire décrit, pour chaque fonction publique, l'endpoint interrogé,
# le mode d'accès, l'objet renvoyé et chacun des paramètres (valeur par défaut
# tirée de la signature, description tirée de la documentation roxygen).
#
# Usage, depuis la racine du dépôt, après roxygen2::roxygenise() :
#   Rscript tools/generer_dictionnaire.R           # écrit le fichier
#   Rscript tools/generer_dictionnaire.R --check   # échoue s'il est obsolète

CIBLE <- file.path("vignettes", "articles", "dictionnaire-donnees.Rmd")

# Catalogue : famille, accès, puis (fonction, endpoint, objet renvoyé).
CATALOGUE <- list(
  list("Cartofriches", "libre", list(
    c("cartofriches.friches", "/cartofriches/friches/", "tibble"),
    c("cartofriches.geofriches", "/cartofriches/geofriches/", "sf"),
    c("cartofriches.friche", "/cartofriches/friches/{site_id}/", "tibble d'une ligne")
  )),
  list("DVF+ open data", "libre", list(
    c("dvf.mutations", "/dvf_opendata/mutations/", "tibble"),
    c("dvf.geomutations", "/dvf_opendata/geomutations/", "sf"),
    c("dvf.mutation", "/dvf_opendata/mutations/{idmutation}/", "tibble d'une ligne")
  )),
  list("DV3F", "restreint (jeton)", list(
    c("dv3f.mutations", "/dv3f/mutations/", "tibble"),
    c("dv3f.geomutations", "/dv3f/geomutations/", "sf"),
    c("dv3f.mutation", "/dv3f/mutations/{idmutation}/", "tibble d'une ligne")
  )),
  list("Fichiers fonciers", "restreint (jeton)", list(
    c("ff.parcelles", "/ff/parcelles/", "tibble"),
    c("ff.geoparcelles", "/ff/geoparcelles/", "sf"),
    c("ff.parcelle", "/ff/parcelles/{idpar}/", "tibble d'une ligne"),
    c("ff.tups", "/ff/tups/", "tibble"),
    c("ff.geotups", "/ff/geotups/", "sf"),
    c("ff.tup", "/ff/tups/{idtup}/", "tibble d'une ligne"),
    c("ff.locaux", "/ff/locaux/", "tibble"),
    c("ff.local", "/ff/locaux/{idlocal}/", "tibble d'une ligne"),
    c("ff.proprios", "/ff/proprios/", "tibble"),
    c("ff.proprio", "/ff/proprios/{idprodroit}/", "tibble d'une ligne")
  )),
  list("Consommation d'espaces", "libre", list(
    c("conso_enaf.communes", "/indicateurs/conso_espace/communes/{code_insee}/", "tibble"),
    c("conso_enaf.departements", "/indicateurs/conso_espace/departements/{coddep}/", "tibble")
  )),
  list("Marché immobilier", "libre", list(
    c("marche.prix_volume", "/indicateurs/dv3f/prix/{periode}/", "tibble"),
    c("marche.activite", "/indicateurs/dv3f/activite/", "tibble"),
    c("marche.accessibilite", "/indicateurs/dv3f/accessibilite/", "tibble"),
    c("marche.valorisation", "/indicateurs/dv3f/valorisation/{echelle}/{code}/", "tibble"),
    c("prix.communes", "/indicateurs/dv3f/prix/{periode}/ (echelle=communes)", "tibble"),
    c("prix.epci", "/indicateurs/dv3f/prix/{periode}/ (echelle=epci)", "tibble"),
    c("prix.aav", "/indicateurs/dv3f/prix/{periode}/ (echelle=aav)", "tibble"),
    c("prix.departements", "/indicateurs/dv3f/prix/{periode}/ (echelle=departements)", "tibble"),
    c("prix.regions", "/indicateurs/dv3f/prix/{periode}/ (echelle=regions)", "tibble")
  )),
  list("Métadonnées et accès générique", "libre", list(
    c("metadonnees.versions", "/metadonnees/version/", "tibble"),
    c("apifoncier_get", "tout endpoint", "tibble, sf ou liste")
  ))
)

ENTETE <- c(
  "---",
  'title: "Dictionnaire de données"',
  "---",
  "",
  "<!-- Fichier généré par tools/generer_dictionnaire.R : ne pas modifier à la main. -->",
  "",
  "Ce dictionnaire recense, pour chaque fonction publique du paquet, l'endpoint de l'API",
  "interrogé, le mode d'accès, l'objet renvoyé et les paramètres acceptés. La signification",
  "des champs renvoyés par l'API est documentée sur",
  "[doc-datafoncier.cerema.fr](https://doc-datafoncier.cerema.fr).",
  "",
  "## Conventions communes",
  "",
  "- Un paramètre de localisation au moins est requis pour les endpoints de liste ; par ordre",
  "  de priorité `lon_lat`, `in_bbox`, `code_insee`, `code`, `coddep`.",
  "- Les vecteurs de valeurs sont transmis séparés par des virgules ; les booléens valent",
  "  `true` ou `false` ; les nombres sont écrits sans notation scientifique.",
  "- `code_insee` est envoyé par lots de 10 codes d'un même département ; `code` par lots de",
  "  10 ; les codes placés dans le chemin de l'URL, un par requête.",
  "- `page_size` vaut `PAGE_SIZE` (500 au plus) et toutes les pages sont lues, en parallèle,",
  "  sauf `paginate = FALSE`.",
  "- Les fonctions `geo*` renvoient un objet `sf` en EPSG:4326 dont la colonne `id` porte",
  "  l'identifiant des entités ; les champs tableaux y sont des colonnes-listes.",
  "- `...` transmet tels quels des paramètres d'API supplémentaires, nommés.",
  ""
)

CHAMPS <- c(
  "## Champs des indicateurs de consommation d'espaces",
  "",
  "Surfaces en m², flux de l'année `annee` (du 1er janvier `annee` au 1er janvier suivant).",
  "`naf_arti` est le total ; les champs `conso_*` en sont le détail par destination et ne",
  "s'y ajoutent pas.",
  "",
  "| Champ | Type | Description |",
  "|---|---|---|",
  "| `annee` | entier | Année du flux |",
  "| `idcom` | texte | Code INSEE de la commune (`conso_enaf.communes()`) |",
  "| `idcomtxt` | texte | Nom de la commune (`conso_enaf.communes()`) |",
  "| `iddep` | texte | Code du département (`conso_enaf.departements()`) |",
  "| `naf_arti` | entier | Consommation totale d'espaces NAF (m²) |",
  "| `conso_hab` | entier | dont destination habitat (m²) |",
  "| `conso_act` | entier | dont destination activité (m²) |",
  "| `conso_mix` | entier | dont destination mixte (m²) |",
  "| `conso_infra` | entier | dont infrastructures (m²) |",
  "| `conso_inc` | entier | dont destination inconnue (m², peut être négatif) |",
  "",
  "## Champs de `metadonnees.versions()`",
  "",
  "| Champ | Type | Description |",
  "|---|---|---|",
  "| `data` | texte | Source de données |",
  "| `version` | texte | Millésime ou version servi par l'API |",
  "| `doc_url` | texte | Lien vers la documentation (souvent vide) |",
  "| `api_url_endpoint` | texte | Préfixe des endpoints de la source |",
  "| `access` | texte | `open` (libre) ou `restricted` (jeton) |",
  ""
)

#' Convertit un fragment Rd en texte Markdown sur une ligne
#' @param x Fragment Rd (liste de nœuds).
#' @return Une chaîne.
rd_texte <- function(x) {
  noeud <- function(n) {
    tag <- attr(n, "Rd_tag")
    if (is.null(tag) || tag %in% c("TEXT", "VERB", "RCODE")) return(paste(unlist(n), collapse = ""))
    contenu <- paste(vapply(n, noeud, ""), collapse = "")
    switch(tag,
      "\\code" = paste0("`", contenu, "`"),
      "\\link" = contenu,
      "\\href" = paste0("[", noeud(n[[2]]), "](", noeud(n[[1]]), ")"),
      "\\url" = contenu,
      "\\emph" = paste0("*", contenu, "*"),
      "\\strong" = paste0("**", contenu, "**"),
      contenu
    )
  }
  texte <- paste(vapply(x, noeud, ""), collapse = "")
  texte <- gsub("\\s+", " ", trimws(texte))
  gsub("|", "\\|", texte, fixed = TRUE)
}

#' Lit les descriptions des paramètres dans les fichiers Rd du dossier man/
#' @param racine Racine du dépôt.
#' @return Une liste nommée : pour chaque alias, un vecteur nommé de descriptions.
lire_parametres <- function(racine) {
  fichiers <- list.files(file.path(racine, "man"), pattern = "\\.Rd$", full.names = TRUE)
  res <- list()
  for (f in fichiers) {
    rd <- tools::parse_Rd(f, encoding = "UTF-8")
    tags <- vapply(rd, function(n) attr(n, "Rd_tag"), "")
    alias <- unlist(lapply(rd[tags == "\\alias"], function(n) unlist(n)))
    args <- c()
    for (section in rd[tags == "\\arguments"]) {
      for (item in section) {
        if (!identical(attr(item, "Rd_tag"), "\\item")) next
        noms <- trimws(strsplit(rd_texte(item[[1]]), ",")[[1]])
        noms <- gsub("`", "", noms)
        args[noms] <- rd_texte(item[[2]])
      }
    }
    for (a in alias) res[[a]] <- args
  }
  res
}

#' Écrit la valeur par défaut d'un argument formel
#' @param valeur Valeur de `formals()`.
#' @return Une chaîne Markdown.
defaut <- function(valeur) {
  if (identical(valeur, quote(expr = ))) return("requis")
  paste0("`", paste(deparse(valeur), collapse = ""), "`")
}

#' Construit le texte complet du dictionnaire
#' @param racine Racine du dépôt.
#' @return Un vecteur de lignes.
generer_dictionnaire <- function(racine = ".") {
  ns <- asNamespace("apifoncier")
  params <- lire_parametres(racine)
  lignes <- ENTETE
  for (famille in CATALOGUE) {
    lignes <- c(lignes, paste("##", famille[[1]]), "", paste0("Accès : ", famille[[2]], "."), "")
    for (f in famille[[3]]) {
      fmls <- formals(get(f[1], envir = ns))
      desc <- params[[f[1]]]
      lignes <- c(
        lignes,
        paste0("### `", f[1], "()`"),
        "",
        paste0("- Endpoint : `GET ", f[2], "`"),
        paste0("- Renvoie : ", f[3]),
        "",
        "| Paramètre | Défaut | Description |",
        "|---|---|---|"
      )
      for (nom in names(fmls)) {
        texte <- if (nom %in% names(desc)) desc[[nom]] else ""
        valeur <- if (nom == "...") "" else defaut(fmls[[nom]])
        lignes <- c(lignes, paste0("| `", nom, "` | ", valeur, " | ", texte, " |"))
      }
      lignes <- c(lignes, "")
    }
  }
  c(lignes, CHAMPS)
}

if (sys.nframe() == 0L) {
  pkgload::load_all(".", quiet = TRUE, export_all = FALSE)
  texte <- generer_dictionnaire(".")
  if ("--check" %in% commandArgs(trailingOnly = TRUE)) {
    actuel <- if (file.exists(CIBLE)) readLines(CIBLE, encoding = "UTF-8") else character()
    if (!identical(actuel, texte)) {
      stop(CIBLE, " est obsolète : relancer Rscript tools/generer_dictionnaire.R")
    }
    message(CIBLE, " est à jour.")
  } else {
    con <- file(CIBLE, open = "w", encoding = "UTF-8")
    writeLines(texte, con)
    close(con)
    message("Écrit : ", CIBLE)
  }
}
