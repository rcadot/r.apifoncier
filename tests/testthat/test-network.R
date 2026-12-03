# Tests sur l'API réelle, désactivés par défaut.
# Activation : APIFONCIER_TESTS_RESEAU=true ; endpoints restreints : APIFONCIER_TOKEN.

skip_if_not_network <- function() {
  skip_on_cran()
  skip_if_not(identical(Sys.getenv("APIFONCIER_TESTS_RESEAU"), "true"),
              "APIFONCIER_TESTS_RESEAU n'est pas activé")
}

test_that("les endpoints libres répondent", {
  skip_if_not_network()
  reset()
  configure(PROGRESS_BAR = FALSE)
  expect_gt(nrow(metadonnees.versions()), 0)
  conso <- conso_enaf.communes(c("59350", "62041"))
  expect_setequal(unique(conso$idcom), c("59350", "62041"))
  prix <- prix.communes(c("59350", "62041"), annee = 2020)
  expect_identical(nrow(prix), 2L)
  friches <- cartofriches.friches(code_insee = c("59350", "62041"))
  expect_true(all(friches$comm_insee %in% c("59350", "62041")))
  geo <- cartofriches.geofriches(code_insee = "59350")
  expect_s3_class(geo, "sf")
  mut <- dvf.mutations(lon_lat = c(3.06, 50.63), paginate = FALSE)
  expect_gt(nrow(mut), 0)
})

test_that("les endpoints restreints répondent avec un jeton", {
  skip_if_not_network()
  skip_if(Sys.getenv("APIFONCIER_TOKEN") == "", "APIFONCIER_TOKEN absent")
  reset()
  configure(PROGRESS_BAR = FALSE)
  expect_gt(nrow(ff.parcelles(code_insee = "59350", paginate = FALSE)), 0)
  expect_gt(nrow(dv3f.mutations(code_insee = "59350", paginate = FALSE)), 0)
})
