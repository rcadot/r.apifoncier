test_that("un endpoint restreint sans jeton lève apifoncier_token_missing", {
  withr::local_envvar(APIFONCIER_TOKEN = NA)
  api <- local_api(function(req, path, query) json_response(page_json(list())))
  expect_error(ff.parcelles(code_insee = "59350"), class = "apifoncier_token_missing")
  expect_length(api$requests, 0)
})

test_that("le jeton est envoyé en en-tête, uniquement en HTTPS vers l'hôte configuré", {
  api <- local_api(function(req, path, query) json_response(page_json(list())), TOKEN = "secret")
  ff.parcelles(code_insee = "59350")
  headers <- httr2::req_get_headers(api$requests[[1]], redacted = "reveal")
  expect_identical(headers$Authorization, "Token secret")
  expect_false(grepl("secret", api$requests[[1]]$url))

  configure(BASE_URL = "http://api.test")
  expect_error(ff.parcelles(code_insee = "59350"), class = "apifoncier_insecure_transport")
  configure(BASE_URL = BASE)
  expect_error(
    apifoncier_get("/ff/parcelles/", code_insee = "59350", use_token = TRUE, path_code = FALSE),
    NA
  )
  expect_error(
    apifoncier:::build_request("https://autre.test/ff/", use_token = TRUE),
    class = "apifoncier_insecure_transport"
  )
})

test_that("les endpoints libres n'envoient pas le jeton", {
  api <- local_api(function(req, path, query) json_response(page_json(list())), TOKEN = "secret")
  dvf.mutations(code_insee = "59350")
  expect_null(httr2::req_get_headers(api$requests[[1]])$Authorization)
})

test_that("les erreurs HTTP sont converties en conditions typées", {
  status <- 401L
  detail <- "Entête invalide : absence de jeton."
  local_api(function(req, path, query) json_response(list(detail = detail), status = status))
  err <- expect_error(dvf.mutations(code_insee = "59350"), class = "apifoncier_auth_error")
  expect_identical(err$status, 401L)
  expect_identical(err$detail, detail)

  status <- 403L
  detail <- "Emprise demandée trop importante."
  err <- expect_error(dvf.mutations(code_insee = "59350"), class = "apifoncier_api_error")
  expect_false(inherits(err, "apifoncier_auth_error"))
  expect_match(conditionMessage(err), "Emprise")

  detail <- "Vous n'avez pas la permission d'effectuer cette action."
  expect_error(dvf.mutations(code_insee = "59350"), class = "apifoncier_auth_error")
})

test_that("le message d'erreur est extrait d'une réponse non JSON", {
  local_api(function(req, path, query) {
    httr2::response(status_code = 500L, body = charToRaw("<h1>Server Error</h1>"))
  })
  expect_error(dvf.mutations(code_insee = "59350"), "Server Error", class = "apifoncier_api_error")
})

test_that("la requête porte délai, nouvelles tentatives, en-têtes et proxy", {
  withr::defer(reset())
  configure(MAX_ATTEMPTS = 4, TIMEOUT = 12, PROXY = "http://proxy.test:3128")
  req <- apifoncier:::build_request("/x/", list(a = "1"))
  expect_identical(req$policies$retry_max_tries, 4L)
  expect_true(req$policies$retry_on_failure)
  expect_true(req$policies$retry_is_transient(httr2::response(503L)))
  expect_false(req$policies$retry_is_transient(httr2::response(404L)))
  expect_identical(req$options$proxy, "http://proxy.test:3128")
  expect_match(req$headers$`User-Agent` %||% req$options$useragent, "^apifoncier-r/")
  expect_identical(req$url, "https://apidf.cerema.dev/x/?a=1")
})

test_that("le cache évite de renvoyer une requête déjà servie", {
  dir <- withr::local_tempdir()
  api <- local_api(
    function(req, path, query) json_response(page_json(list(list(a = 1)))),
    CACHE = TRUE, CACHE_PATH = dir
  )
  r1 <- cartofriches.friches(code_insee = "59350")
  r2 <- cartofriches.friches(code_insee = "59350")
  expect_length(api$requests, 1)
  expect_identical(r1, r2)
  expect_length(list.files(dir), 1)
  expect_false(any(grepl("secret", readLines(list.files(dir, full.names = TRUE), warn = FALSE))))
  expect_identical(clear_cache(), 1L)
  cartofriches.friches(code_insee = "59350")
  expect_length(api$requests, 2)
})

test_that("une réponse en erreur n'est pas mise en cache", {
  dir <- withr::local_tempdir()
  local_api(function(req, path, query) json_response(list(detail = "x"), status = 503L),
            CACHE = TRUE, CACHE_PATH = dir)
  expect_error(cartofriches.friches(code_insee = "59350"), class = "apifoncier_api_error")
  expect_length(list.files(dir), 0)
})
