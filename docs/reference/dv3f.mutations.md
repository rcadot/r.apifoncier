# Mutations DV3F

`dv3f.mutations()` renvoie les mutations issues de DV3F sur le périmètre
demandé ; `dv3f.geomutations()` y ajoute leur géométrie. Accès restreint
: un jeton est nécessaire (voir
[`configure()`](https://rcadot.github.io/r.apifoncier/reference/configure.md)).

## Utilisation

``` r
dv3f.mutations(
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
  codtypprov = NULL,
  codtypproa = NULL,
  filtre = NULL,
  segmtab = NULL,
  ...,
  paginate = TRUE,
  output = "tibble"
)

dv3f.geomutations(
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
  codtypprov = NULL,
  codtypproa = NULL,
  filtre = NULL,
  segmtab = NULL,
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

- codtypprov, codtypproa:

  Code(s) de typologie du vendeur et de l'acheteur ; les premiers
  niveaux suffisent (`c("P", "F7")`).

- filtre:

  Code alphanumérique excluant des transactions particulières.

- segmtab:

  Note(s) de segment du terrain à bâtir.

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
`dv3f.geomutations()`.

## Localisation

Un paramètre de localisation au moins est requis. Si plusieurs sont
fournis, seul le plus prioritaire est utilisé, dans l'ordre `lon_lat`,
`in_bbox`, `code_insee`, `code`, `coddep`, et un avertissement est émis.

## Voir également

Other dv3f:
[`dv3f.mutation()`](https://rcadot.github.io/r.apifoncier/reference/dv3f.mutation.md)

## Exemples

``` r
if (FALSE) { # \dontrun{
configure(TOKEN = "mon_jeton")
dv3f.mutations(code_insee = "59001")
dv3f.mutations(code_insee = c("59350", "59646"), valeurfonc_min = 1e6)
dv3f.geomutations(in_bbox = c(3, 50, 3.01, 50.01), fields = "all")
} # }
```
