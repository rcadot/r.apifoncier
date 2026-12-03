test_that("configure() contrôle les clés et les valeurs", {
  withr::defer(reset())
  expect_error(configure(INCONNU = 1), class = "apifoncier_validation_error")
  expect_error(configure(1), class = "apifoncier_validation_error")
  expect_error(configure(TIMEOUT = -1), class = "apifoncier_validation_error")
  expect_error(configure(MAX_WORKERS = 0), class = "apifoncier_validation_error")
  expect_error(configure(MAX_WORKERS = 1.5), class = "apifoncier_validation_error")
  expect_error(configure(PROGRESS_BAR = "oui"), class = "apifoncier_validation_error")
  expect_error(configure(BASE_URL = "apidf.cerema.dev"), class = "apifoncier_validation_error")
  expect_error(configure(TOKEN = ""), class = "apifoncier_validation_error")
  expect_error(configure(PAGE_SIZE = 1000), class = "apifoncier_validation_error")
})

test_that("configure() est insensible à la casse et renvoie les anciennes valeurs", {
  withr::defer(reset())
  old <- configure(timeout = 120, max_workers = 2)
  expect_equal(get_config()$TIMEOUT, 120)
  expect_identical(get_config()$MAX_WORKERS, 2L)
  expect_equal(old, list(TIMEOUT = 60, MAX_WORKERS = 8L))
  do.call(configure, old)
  expect_equal(get_config()$TIMEOUT, 60)
})

test_that("configure() normalise les URL et accepte NULL pour les clés facultatives", {
  withr::defer(reset())
  configure(BASE_URL = "https://exemple.fr/", PROXY = "http://proxy:3128")
  expect_identical(get_config()$BASE_URL, "https://exemple.fr")
  configure(PROXY = NULL)
  expect_null(get_config()$PROXY)
  expect_true("PROXY" %in% names(get_config()))
})

test_that("get_config() masque le jeton", {
  withr::defer(reset())
  configure(TOKEN = "secret")
  expect_identical(get_config()$TOKEN, "***")
  expect_identical(apifoncier:::get_token(), "secret")
})

test_that("les variables d'environnement sont lues", {
  withr::defer(reset())
  withr::local_envvar(APIFONCIER_TOKEN = " jeton_env ", APIFONCIER_BASE_URL = "https://env.test/")
  reset()
  expect_identical(apifoncier:::get_token(), "jeton_env")
  expect_identical(get_config()$BASE_URL, "https://env.test")
  configure(TOKEN = "explicite")
  expect_identical(apifoncier:::get_token(), "explicite")
})

test_that("reset() rétablit les valeurs par défaut", {
  configure(TIMEOUT = 5, CACHE = TRUE)
  reset()
  expect_equal(get_config()$TIMEOUT, 60)
  expect_false(get_config()$CACHE)
})
