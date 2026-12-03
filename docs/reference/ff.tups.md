# Unités foncières (TUP) des Fichiers fonciers

`ff.tups()` renvoie les unités foncières (parcelles simples, pdl
multiparcellaires, unités foncières) sur le périmètre demandé ;
`ff.geotups()` y ajoute leur contour. Accès restreint.

## Utilisation

``` r
ff.tups(
  code_insee = NULL,
  lon_lat = NULL,
  in_bbox = NULL,
  fields = NULL,
  ordering = NULL,
  catpro3 = NULL,
  idtup = NULL,
  typetup = NULL,
  ...,
  paginate = TRUE,
  output = "tibble"
)

ff.geotups(
  code_insee = NULL,
  lon_lat = NULL,
  in_bbox = NULL,
  fields = NULL,
  catpro3 = NULL,
  idtup = NULL,
  typetup = NULL,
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

- catpro3:

  Code(s) de catégorie de propriétaire ; les premiers niveaux suffisent
  (`c("P", "F2", "A2c")`).

- idtup:

  Identifiant(s) de TUP (filtre).

- typetup:

  Type de l'entité : `"SIMPLE"`, `"PDLMP"` ou `"UF"`.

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

Un tibble des TUP ; un objet `sf` (EPSG:4326) pour `ff.geotups()`.

## Localisation

Un paramètre de localisation au moins est requis. Si plusieurs sont
fournis, seul le plus prioritaire est utilisé, dans l'ordre `lon_lat`,
`in_bbox`, `code_insee`, `code`, `coddep`, et un avertissement est émis.

## Voir également

Other ff:
[`ff.local()`](https://rcadot.github.io/r.apifoncier/reference/ff.local.md),
[`ff.locaux()`](https://rcadot.github.io/r.apifoncier/reference/ff.locaux.md),
[`ff.parcelle()`](https://rcadot.github.io/r.apifoncier/reference/ff.parcelle.md),
[`ff.parcelles()`](https://rcadot.github.io/r.apifoncier/reference/ff.parcelles.md),
[`ff.proprio()`](https://rcadot.github.io/r.apifoncier/reference/ff.proprio.md),
[`ff.proprios()`](https://rcadot.github.io/r.apifoncier/reference/ff.proprios.md),
[`ff.tup()`](https://rcadot.github.io/r.apifoncier/reference/ff.tup.md)

## Exemples

``` r
if (FALSE) { # \dontrun{
ff.tups(code_insee = "59646", typetup = "UF")
ff.geotups(in_bbox = c(3, 50, 3.01, 50.01))
} # }
```
