# Contribuer

## Organisation du code

| Fichier | Rôle |
|----|----|
| `R/config.R` | Configuration ([`configure()`](https://rcadot.github.io/r.apifoncier/reference/configure.md), validateurs, variables d’environnement) |
| `R/conditions.R` | Classes d’erreurs du paquet |
| `R/http.R` | Requêtes httr2 : jeton, nouvelles tentatives, proxy, cache, exécution parallèle |
| `R/query.R` | Plan de requêtes (localisation, lots, tuiles), pagination, assemblage tibble/sf |
| `R/cartofriches.R`, `R/dvf.R`, `R/ff.R`, `R/indicateurs.R`, `R/api.R` | Fonctions publiques |
| `R/params.R` | Documentation partagée des paramètres (`@inheritParams`) |
| `tools/generer_dictionnaire.R` | Génère l’article « Dictionnaire de données » |
| `tools/echapper_non_ascii.py` | Échappe les caractères accentués du code R |

Une fonction de liste se réduit à sa signature et à un appel
`fetch("/endpoint/", capture_params(), ...)` : `capture_params()` relit
les arguments de la fonction appelante, les paramètres de localisation
(`lon_lat`, `in_bbox`, `code_insee`, `code`, `coddep`) sont traités par
`build_plan()`, les options `paginate` et `output` par `fetch()`, tout
le reste part dans la chaîne de requête.

## Ajouter un endpoint

1.  Vérifier le chemin et les paramètres dans le schéma OpenAPI
    (`https://apidf.cerema.dev/schema/?format=json`), puis leur
    comportement réel (codes multiples, taille d’emprise, accès).
2.  Écrire la fonction et sa documentation roxygen, en reprenant les
    paramètres communs par `@inheritParams apifoncier-params`.
3.  L’ajouter au catalogue de `tools/generer_dictionnaire.R` et à
    `_pkgdown.yml`.
4.  Ajouter un test sur réponse simulée dans
    `tests/testthat/test-endpoints.R`.

## Vérifications avant envoi

``` r

roxygen2::roxygenise()
system("python tools/echapper_non_ascii.py")   # chaînes du code en ASCII (R CMD check)
system("Rscript tools/generer_dictionnaire.R")
testthat::test_local()
rcmdcheck::rcmdcheck(args = "--no-manual")
pkgdown::build_site()   # le site publié est le dossier docs/ de master
```

Les tests sont hors ligne : `local_api()`
(`tests/testthat/helper-mock.R`) simule l’API à partir des requêtes
httr2. Les tests sur l’API réelle s’activent avec
`Sys.setenv(APIFONCIER_TESTS_RESEAU = "true")`, et `APIFONCIER_TOKEN`
pour les endpoints restreints.

## Conventions

- Style tidyverse, lignes de 100 caractères au plus.
- Documentation roxygen en français pour toute fonction, y compris
  interne (`@noRd`).
- Messages d’erreur levés par `abort_validation()` ou
  `abort_apifoncier()` avec une classe.
- Commits au format conventional commits, en français (`feat:`, `fix:`,
  `docs:`…).
