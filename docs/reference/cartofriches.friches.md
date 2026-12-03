# Friches de Cartofriches

`cartofriches.friches()` renvoie les friches recensées par
[Cartofriches](https://cartofriches.cerema.fr/) sur le périmètre demandé
; `cartofriches.geofriches()` y ajoute leur géométrie.

## Utilisation

``` r
cartofriches.friches(
  coddep = NULL,
  code_insee = NULL,
  lon_lat = NULL,
  in_bbox = NULL,
  fields = NULL,
  ordering = NULL,
  surface_min = NULL,
  surface_max = NULL,
  urba_zone_type = NULL,
  ...,
  paginate = TRUE,
  output = "tibble"
)

cartofriches.geofriches(
  coddep = NULL,
  code_insee = NULL,
  lon_lat = NULL,
  in_bbox = NULL,
  fields = NULL,
  surface_min = NULL,
  surface_max = NULL,
  urba_zone_type = NULL,
  ...,
  paginate = TRUE,
  output = "tibble"
)
```

## Arguments

- coddep:

  Code(s) INSEE départementaux (vecteur de chaînes).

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

- surface_min, surface_max:

  Surface minimale et maximale de l'unité foncière (m²).

- urba_zone_type:

  Type de zone d'urbanisme (`"U"`, `"AU"`, `"A"`, `"N"`...).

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

Un tibble des friches ; un objet `sf` (EPSG:4326) pour
`cartofriches.geofriches()`.

## Localisation

Un paramètre de localisation au moins est requis. Si plusieurs sont
fournis, seul le plus prioritaire est utilisé, dans l'ordre `lon_lat`,
`in_bbox`, `code_insee`, `code`, `coddep`, et un avertissement est émis.

## Voir également

Other cartofriches:
[`cartofriches.friche()`](https://rcadot.github.io/r.apifoncier/reference/cartofriches.friche.md)

## Exemples

``` r
if (FALSE) { # \dontrun{
cartofriches.friches(code_insee = "59350")
cartofriches.friches(coddep = c("59", "62"), surface_min = 10000)
cartofriches.geofriches(in_bbox = c(3, 50, 3.5, 50.5))
} # }
```
