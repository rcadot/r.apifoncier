test_that("le dictionnaire de données est à jour", {
  racine <- testthat::test_path("..", "..")
  script <- file.path(racine, "tools", "generer_dictionnaire.R")
  cible <- file.path(racine, "vignettes", "articles", "dictionnaire-donnees.Rmd")
  # Les dossiers tools/ et vignettes/articles/ n'existent que dans le dépôt.
  skip_if_not(file.exists(script) && file.exists(cible) && dir.exists(file.path(racine, "man")))
  env <- new.env()
  sys.source(script, envir = env, keep.source = FALSE)
  attendu <- env$generer_dictionnaire(racine)
  expect_identical(readLines(cible, encoding = "UTF-8"), attendu,
                   label = "Relancer Rscript tools/generer_dictionnaire.R")
})
