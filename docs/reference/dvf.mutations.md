# Mutations DVF+ open data

`dvf.mutations()` renvoie les mutations (ventes) issues de DVF+ open
data sur le périmètre demandé ; `dvf.geomutations()` y ajoute la
géométrie des parcelles mutées. Accès libre.

## Utilisation

``` r
dvf.mutations(
  code_insee = NULL,
  lon_lat = NULL,
  in_bbox = NULL,
  fields = NULL,
  ordering = NULL,
  anneemut = NULL,
  anneemut_min = NULL,
  anneemut_max = NULL,
  codtypbien = NULL,
  idnatmut = NULL,
  sbati_min = NULL,
  sbati_max = NULL,
  sterr_min = NULL,
  sterr_max = NULL,
  valeurfonc_min = NULL,
  valeurfonc_max = NULL,
  vefa = NULL,
  ...,
  paginate = TRUE,
  output = "tibble"
)

dvf.geomutations(
  code_insee = NULL,
  lon_lat = NULL,
  in_bbox = NULL,
  fields = NULL,
  anneemut = NULL,
  anneemut_min = NULL,
  anneemut_max = NULL,
  codtypbien = NULL,
  idnatmut = NULL,
  sbati_min = NULL,
  sbati_max = NULL,
  sterr_min = NULL,
  sterr_max = NULL,
  valeurfonc_min = NULL,
  valeurfonc_max = NULL,
  vefa = NULL,
  ...,
  paginate = TRUE,
  output = "tibble"
)
```

## Arguments

- code_insee:

  Code(s) INSEE communaux ou d'arrondissements municipaux (vecteur de
  chaînes, sans limite de nombre). Les codes sont regroupés par lots de
  10 d'un même département, comme l'exige l'API, et les lots sont
  interrogés en parallèle.

- lon_lat:

  Point `c(longitude, latitude)` contenu dans les objets renvoyés.

- in_bbox:

  Emprise `c(lon_min, lat_min, lon_max, lat_max)` en degrés (WGS84). Une
  emprise plus grande que la limite de l'endpoint (0,02° pour les
  Fichiers fonciers, DVF+ et DV3F, 1° pour Cartofriches) est découpée en
  tuiles, dans la limite de `MAX_TILES` (voir
  [`configure()`](https://rcadot.github.io/r.apifoncier/reference/configure.md)).

- fields:

  `"all"` pour obtenir tous les champs, sinon une sélection.

- ordering:

  Champ(s) de tri, préfixé(s) de `-` pour un ordre décroissant.

- anneemut:

  Année de mutation (2010 ou après).

- anneemut_min, anneemut_max:

  Années de mutation minimale et maximale.

- codtypbien:

  Code(s) de typologie de bien ; les premiers niveaux suffisent
  (`c("11", "121")`).

- idnatmut:

  Code(s) de nature de mutation (`c(1, 2)`).

- sbati_min, sbati_max:

  Surface bâtie vendue minimale et maximale (m²).

- sterr_min, sterr_max:

  Surface de terrain vendue minimale et maximale (m²).

- valeurfonc_min, valeurfonc_max:

  Valeur foncière minimale et maximale (€).

- vefa:

  Vente en l'état futur d'achèvement (`TRUE` ou `FALSE`).

- ...:

  Paramètres d'API supplémentaires, nommés, transmis tels quels (filtres
  ajoutés à l'API après cette version du paquet).

- paginate:

  `FALSE` pour ne récupérer que la première page de chaque requête
  (aperçu rapide).

- output:

  `"tibble"` (défaut : `tibble`, ou objet `sf` pour les fonctions
  `geo*`) ou `"list"` (enregistrements bruts, FeatureCollection pour les
  fonctions `geo*`).

## Valeur de retour

Un tibble des mutations ; un objet `sf` (EPSG:4326) pour
`dvf.geomutations()`.

## Localisation

Un paramètre de localisation au moins est requis. Si plusieurs sont
fournis, seul le plus prioritaire est utilisé, dans l'ordre `lon_lat`,
`in_bbox`, `code_insee`, `code`, `coddep`, et un avertissement est émis.

## Voir également

Other dvf:
[`dvf.mutation()`](https://rcadot.github.io/r.apifoncier/reference/dvf.mutation.md)

## Exemples

``` r
if (FALSE) { # \dontrun{
dvf.mutations(code_insee = "59350", anneemut_min = 2020)
dvf.mutations(code_insee = c("59350", "59646"), codtypbien = "121")
dvf.geomutations(in_bbox = c(3, 50, 3.01, 50.01))
} # }
```
