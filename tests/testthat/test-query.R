plan <- function(params, ...) apifoncier:::build_plan("/e/", params, ...)

test_that("les codes INSEE sont groupés par département puis par lots de 10", {
  codes <- c(sprintf("59%03d", 1:12), "62041", "2A004", "97105", "97106")
  p <- plan(list(code_insee = codes))
  lots <- vapply(p, function(r) r$params$code_insee, character(1))
  expect_length(p, 5)
  expect_identical(lots[1], paste(sprintf("59%03d", 1:10), collapse = ","))
  expect_true(all(c("62041", "2A004", "97105,97106") %in% lots))
})

test_that("les codes des indicateurs (code) sont groupés par 10 sans contrainte de département", {
  p <- plan(list(code = c(sprintf("%02d", 1:12)), echelle = "departements"))
  expect_length(p, 2)
  expect_identical(p[[2]]$params$code, "11,12")
  expect_identical(p[[1]]$params$echelle, "departements")
})

test_that("path_code met un code par requête dans le chemin", {
  p <- plan(list(code_insee = c("59350", "62041"), annee_min = 2015), path_code = TRUE)
  expect_identical(vapply(p, `[[`, "", "path"), c("/e/59350/", "/e/62041/"))
  expect_identical(p[[1]]$params, list(annee_min = "2015"))
})

test_that("coddep donne une requête par département", {
  p <- plan(list(coddep = c("59", "62")))
  expect_identical(vapply(p, function(r) r$params$coddep, ""), c("59", "62"))
})

test_that("une grande emprise est découpée en tuiles", {
  p <- plan(list(in_bbox = c(3, 50, 3.05, 50.03)), max_bbox = 0.02)
  expect_length(p, 3 * 2)
  expect_identical(p[[1]]$params$in_bbox, "3,50,3.02,50.02")
  expect_identical(p[[6]]$params$in_bbox, "3.04,50.02,3.05,50.03")
  expect_length(plan(list(in_bbox = c(3, 50, 3.02, 50.02))), 1)
  expect_length(plan(list(in_bbox = c(3, 50, 4, 51)), max_bbox = NULL), 1)
})

test_that("MAX_TILES borne le découpage", {
  withr::defer(reset())
  configure(MAX_TILES = 4)
  expect_error(plan(list(in_bbox = c(3, 50, 3.1, 50.1))), class = "apifoncier_validation_error")
})

test_that("les emprises invalides sont refusées", {
  expect_error(plan(list(in_bbox = c(3, 50, 3.01))), class = "apifoncier_validation_error")
  expect_error(plan(list(in_bbox = c(3.01, 50, 3, 50.01))), class = "apifoncier_validation_error")
  expect_error(plan(list(in_bbox = c(179.99, 50, 181, 50.01))), class = "apifoncier_validation_error")
  expect_error(plan(list(lon_lat = c(3, 95))), class = "apifoncier_validation_error")
})

test_that("lon_lat devient une emprise et un filtre contains_geom", {
  p <- plan(list(lon_lat = c(3.06, 50.63)))
  expect_identical(p[[1]]$params$in_bbox, "3.05,50.62,3.07,50.64")
  expect_identical(p[[1]]$params$contains_geom, '{"type":"Point","coordinates":[3.06,50.63]}')
})

test_that("le paramètre de localisation le plus prioritaire l'emporte", {
  expect_warning(
    p <- plan(list(code_insee = "59350", in_bbox = c(3, 50, 3.01, 50.01))),
    "in_bbox"
  )
  expect_identical(p[[1]]$params$in_bbox, "3,50,3.01,50.01")
  expect_null(p[[1]]$params$code_insee)
})

test_that("une localisation est exigée sauf mention contraire", {
  expect_error(plan(list(code_insee = NULL, fields = "all")), class = "apifoncier_validation_error")
  p <- plan(list(fields = "all"), location_required = FALSE)
  expect_identical(p[[1]]$params, list(fields = "all"))
})

test_that("les codes et identifiants dangereux sont refusés", {
  expect_error(plan(list(code_insee = "../ff")), class = "apifoncier_validation_error")
  expect_error(plan(list(code_insee = character())), class = "apifoncier_validation_error")
  expect_error(apifoncier:::path_segment("a/b", "idpar"), class = "apifoncier_validation_error")
  expect_error(apifoncier:::path_segment(c("a", "b"), "idpar"), class = "apifoncier_validation_error")
  expect_identical(apifoncier:::path_segment("59001+0000101", "idprodroit"), "59001%2B0000101")
})

test_that("les valeurs sont sérialisées pour la chaîne de requête", {
  s <- apifoncier:::serialize_value
  expect_identical(s(1e6), "1000000")
  expect_identical(s(c(1, 2)), "1,2")
  expect_identical(s(TRUE), "true")
  expect_identical(s(c("P", "F2")), "P,F2")
  expect_identical(s(list("a", "b")), "a,b")
  expect_identical(apifoncier:::clean_params(list(a = NULL, b = 2015L)), list(b = "2015"))
})

test_that("bind_frames harmonise les types incompatibles", {
  b <- apifoncier:::bind_frames
  r <- b(list(data.frame(x = 1L, y = "a"), data.frame(x = "b", z = 2)))
  expect_identical(r$x, c("1", "b"))
  expect_identical(r$z, c(NA, 2))
  l <- data.frame(v = 1)
  l$v <- list(c("a", "b"))
  r <- b(list(l, data.frame(v = "c")))
  expect_identical(r$v, list(c("a", "b"), "c"))
  expect_identical(nrow(b(list(data.frame(), data.frame()))), 0L)
})
