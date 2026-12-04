test_that("les pages restantes sont demandées par numéro et assemblées dans l'ordre", {
  api <- local_api(function(req, path, query) {
    page <- as.integer(query[["page"]] %||% 1L)
    size <- 2L
    ids <- seq((page - 1L) * size + 1L, length.out = if (page < 3L) size else 1L)
    json_response(page_json(lapply(ids, function(i) list(id = i, v = letters[i])),
                            count = 5, has_next = page < 3L))
  })
  r <- dvf.mutations(code_insee = "59350")
  expect_s3_class(r, "tbl_df")
  expect_identical(r$id, 1:5)
  pages <- vapply(api$requests, function(q) query_of(q$url)[["page"]] %||% "1", "")
  expect_setequal(pages, c("1", "2", "3"))
  expect_identical(query_of(api$requests[[1]]$url)$page_size, "500")
})

test_that("paginate = FALSE ne lit que la première page", {
  api <- local_api(function(req, path, query) {
    json_response(page_json(list(list(id = 1)), count = 10, has_next = TRUE))
  })
  r <- dvf.mutations(code_insee = "59350", paginate = FALSE)
  expect_identical(nrow(r), 1L)
  expect_length(api$requests, 1)
})

test_that("une page disparue entre deux appels (404) est ignorée", {
  local_api(function(req, path, query) {
    if (identical(query[["page"]], "2")) return(json_response(list(detail = "Page non valide."), 404L))
    json_response(page_json(list(list(id = 1)), count = 2, has_next = TRUE))
  })
  expect_identical(nrow(dvf.mutations(code_insee = "59350")), 1L)
})

test_that("les paramètres sont transmis à l'API, options et localisation à part", {
  api <- local_api(function(req, path, query) json_response(page_json(list())))
  configure(TOKEN = "t")
  dv3f.mutations(code_insee = c("59350", "59646"), codtypbien = c("11", "121"),
                 valeurfonc_min = 1e6, vefa = FALSE, extra = "x", output = "tibble")
  q <- query_of(api$requests[[1]]$url)
  expect_identical(path_of(api$requests[[1]]$url), "/dv3f/mutations/")
  expect_identical(q$code_insee, "59350,59646")
  expect_identical(q$codtypbien, "11,121")
  expect_identical(q$valeurfonc_min, "1000000")
  expect_identical(q$vefa, "false")
  expect_identical(q$extra, "x")
  expect_null(q[["output"]])
  expect_null(q[["paginate"]])
})

test_that("les paramètres supplémentaires doivent être nommés", {
  local_api(function(req, path, query) json_response(page_json(list())))
  expect_error(dvf.mutations("59350", NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL,
                             NULL, NULL, NULL, NULL, NULL, NULL, NULL, "anonyme"),
               class = "apifoncier_validation_error")
})

test_that("un résultat vide donne un tibble vide", {
  local_api(function(req, path, query) json_response(page_json(list(), count = 0)))
  r <- cartofriches.friches(coddep = "59")
  expect_s3_class(r, "tbl_df")
  expect_identical(nrow(r), 0L)
})

test_that("output = 'list' renvoie les enregistrements bruts", {
  local_api(function(req, path, query) {
    json_response(page_json(list(list(id = 1, l = I(c("a", "b"))))))
  })
  r <- cartofriches.friches(code_insee = "59350", output = "list")
  expect_type(r, "list")
  expect_identical(r[[1]]$l, list("a", "b"))
  expect_error(cartofriches.friches(code_insee = "59350", output = "polars"),
               class = "apifoncier_validation_error")
})

test_that("les endpoints de détail renvoient une ligne", {
  api <- local_api(function(req, path, query) {
    json_response(list(idmutation = 12, l_idpar = I(c("a", "b")), vide = NULL))
  })
  r <- dvf.mutation(12)
  expect_identical(nrow(r), 1L)
  expect_identical(r$l_idpar, list(c("a", "b")))
  expect_true(is.na(r$vide))
  expect_identical(path_of(api$requests[[1]]$url), "/dvf_opendata/mutations/12/")
})

test_that("chaque fonction de détail interroge le bon chemin", {
  api <- local_api(function(req, path, query) json_response(list(id = 1)), TOKEN = "t")
  ff.parcelle("59350000AB0001")
  ff.tup("59350_U_1")
  ff.local("590010000001")
  ff.proprio("59001+0000101")
  dv3f.mutation(5)
  cartofriches.friche("59350_10190")
  # Selon la version de libcurl, httr2 normalise `%2B` en `+` dans le chemin ;
  # les deux formes désignent le même chemin (RFC 3986) : on compare décodé.
  expect_identical(
    vapply(api$requests, function(r) utils::URLdecode(sub("^https://api.test", "", r$url)), ""),
    c("/ff/parcelles/59350000AB0001/", "/ff/tups/59350_U_1/", "/ff/locaux/590010000001/",
      "/ff/proprios/59001+0000101/", "/dv3f/mutations/5/", "/cartofriches/friches/59350_10190/")
  )
  expect_warning(cartofriches.friche(id_site = "59350_1"), "site_id")
})

test_that("les indicateurs interrogent les endpoints actuels", {
  api <- local_api(function(req, path, query) json_response(page_json(list(list(annee = "2020")))))
  prix.communes(c("59350", "62041"), annee = 2020)
  prix.departements("59", periode = "triennal")
  marche.activite("epci", "200093201")
  marche.accessibilite(c("001", "002"))
  marche.valorisation("aav", c("001", "002"))
  conso_enaf.communes(c("59350", "62041"))
  conso_enaf.departements("59")
  urls <- vapply(api$requests, function(r) r$url, "")
  expect_true(any(grepl("/indicateurs/dv3f/prix/annuel/\\?.*echelle=communes", urls)))
  expect_true(any(grepl("code=59350%2C62041|code=59350,62041", urls)))
  expect_true(any(grepl("/indicateurs/dv3f/prix/triennal/\\?.*echelle=departements", urls)))
  expect_false(any(grepl("periode=", urls)))
  expect_true(any(grepl("/indicateurs/dv3f/activite/\\?.*echelle=epci", urls)))
  expect_true(any(grepl("/indicateurs/dv3f/accessibilite/\\?.*code=001", urls)))
  expect_true(all(c("/indicateurs/dv3f/valorisation/aav/001/", "/indicateurs/dv3f/valorisation/aav/002/",
                    "/indicateurs/conso_espace/communes/59350/", "/indicateurs/conso_espace/communes/62041/",
                    "/indicateurs/conso_espace/departements/59/") %in%
                    vapply(urls, path_of, "", USE.NAMES = FALSE)))
  expect_error(marche.prix_volume("pays", "1"), class = "apifoncier_validation_error")
  expect_error(prix.communes("59350", periode = "mensuel"), class = "apifoncier_validation_error")
  expect_error(marche.valorisation("communes", "59350"), class = "apifoncier_validation_error")
})

test_that("les fonctions geo* renvoient un sf avec identifiant et champs tableaux", {
  local_api(function(req, path, query) {
    page <- as.integer(query[["page"]] %||% 1L)
    feats <- if (page == 1L) {
      list(feature(11, list(nom = "a", l_idpar = I(c("x", "y")), refcad = "['x']")),
           feature(12, list(nom = "b", l_idpar = I("z"))))
    } else {
      list(feature(13, list(nom = "c", l_idpar = NULL)))
    }
    json_response(geo_json(feats, count = 3, has_next = page == 1L))
  })
  configure(PAGE_SIZE = 2)
  g <- dvf.geomutations(code_insee = "59350")
  expect_s3_class(g, "sf")
  expect_identical(names(g)[1], "id")
  expect_identical(g$id, c(11, 12, 13))
  expect_identical(g$nom, c("a", "b", "c"))
  expect_identical(g$l_idpar[[1]], c("x", "y"))
  expect_identical(g$refcad, c("['x']", NA, NA))
  expect_identical(sf::st_crs(g)$epsg, 4326L)
})

test_that("les tuiles d'une emprise sont dédoublonnées", {
  local_api(function(req, path, query) {
    json_response(geo_json(list(feature("s1", list(nom = "commune")),
                                feature(paste0("s", query$in_bbox), list(nom = "propre")))))
  })
  g <- cartofriches.geofriches(in_bbox = c(3, 50, 5, 51))
  expect_identical(nrow(g), 3L)
  expect_identical(sum(g$id == "s1"), 1L)
})

test_that("une FeatureCollection vide donne un sf vide géoréférencé", {
  local_api(function(req, path, query) json_response(geo_json(list(), count = 0)))
  g <- cartofriches.geofriches(coddep = "59")
  expect_s3_class(g, "sf")
  expect_identical(nrow(g), 0L)
  expect_identical(sf::st_crs(g)$epsg, 4326L)
})

test_that("apifoncier_get() contrôle l'endpoint et transmet les options", {
  api <- local_api(function(req, path, query) json_response(page_json(list(list(a = 1)))))
  expect_error(apifoncier_get("https://autre.test/x/"), class = "apifoncier_validation_error")
  expect_error(apifoncier_get("/x/", 1), class = "apifoncier_validation_error")
  r <- apifoncier_get("/cartofriches/friches", code_insee = "59350", paginate = FALSE)
  expect_identical(path_of(api$requests[[1]]$url), "/cartofriches/friches/")
  expect_identical(nrow(r), 1L)
  apifoncier_get("/metadonnees/version/")
  expect_identical(path_of(api$requests[[2]]$url), "/metadonnees/version/")
})

test_that("metadonnees.versions() lit une liste non paginée", {
  local_api(function(req, path, query) {
    json_response(list(list(data = "FF", version = "2024"), list(data = "DV3F", version = "8")))
  })
  r <- metadonnees.versions()
  expect_identical(r$data, c("FF", "DV3F"))
})
