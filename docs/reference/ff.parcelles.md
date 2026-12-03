# Parcelles des Fichiers fonciers

`ff.parcelles()` renvoie les parcelles des Fichiers fonciers sur le
périmètre demandé ; `ff.geoparcelles()` y ajoute leur contour. Accès
restreint : un jeton est nécessaire (voir
[`configure()`](https://rcadot.github.io/r.apifoncier/reference/configure.md)).
Les variables sont décrites sur
[doc-datafoncier.cerema.fr](https://doc-datafoncier.cerema.fr/ff/doc_fftp/table/pnb10_parcelle/last/).

## Utilisation

``` r
ff.parcelles(
  code_insee = NULL,
  lon_lat = NULL,
  in_bbox = NULL,
  fields = NULL,
  ordering = NULL,
  catpro3 = NULL,
  ctpdl = NULL,
  dcntarti_min = NULL,
  dcntarti_max = NULL,
  dcntnaf_min = NULL,
  dcntnaf_max = NULL,
  dcntpa_min = NULL,
  dcntpa_max = NULL,
  idcomtxt = NULL,
  idpar = NULL,
  jannatmin_min = NULL,
  jannatmin_max = NULL,
  nlocal_min = NULL,
  nlocal_max = NULL,
  nlogh_min = NULL,
  nlogh_max = NULL,
  slocal_min = NULL,
  slocal_max = NULL,
  sprincp_min = NULL,
  sprincp_max = NULL,
  stoth_min = NULL,
  stoth_max = NULL,
  ...,
  paginate = TRUE,
  output = "tibble"
)

ff.geoparcelles(
  code_insee = NULL,
  lon_lat = NULL,
  in_bbox = NULL,
  fields = NULL,
  catpro3 = NULL,
  ctpdl = NULL,
  dcntarti_min = NULL,
  dcntarti_max = NULL,
  dcntnaf_min = NULL,
  dcntnaf_max = NULL,
  dcntpa_min = NULL,
  dcntpa_max = NULL,
  idcomtxt = NULL,
  idpar = NULL,
  jannatmin_min = NULL,
  jannatmin_max = NULL,
  nlocal_min = NULL,
  nlocal_max = NULL,
  nlogh_min = NULL,
  nlogh_max = NULL,
  slocal_min = NULL,
  slocal_max = NULL,
  sprincp_min = NULL,
  sprincp_max = NULL,
  stoth_min = NULL,
  stoth_max = NULL,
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

- ctpdl:

  Type de pdl (type de copropriété).

- dcntarti_min, dcntarti_max:

  Surface artificialisée de la parcelle (m²).

- dcntnaf_min, dcntnaf_max:

  Surface naturelle, agricole ou forestière de la parcelle (m²).

- dcntpa_min, dcntpa_max:

  Surface de la parcelle (m²).

- idcomtxt:

  Chaîne contenue dans le libellé de la commune.

- idpar:

  Identifiant(s) de parcelle (filtre ; un paramètre de localisation
  reste nécessaire).

- jannatmin_min, jannatmin_max:

  Année de construction du local le plus ancien.

- nlocal_min, nlocal_max:

  Nombre de locaux sur la parcelle.

- nlogh_min, nlogh_max:

  Nombre de logements sur la parcelle.

- slocal_min, slocal_max:

  Surface des parties d'évaluation (m²).

- sprincp_min, sprincp_max:

  Surface des pièces principales professionnelles (m²).

- stoth_min, stoth_max:

  Surface des pièces d'habitation (m²).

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

Un tibble des parcelles ; un objet `sf` (EPSG:4326) pour
`ff.geoparcelles()`.

## Localisation

Un paramètre de localisation au moins est requis. Si plusieurs sont
fournis, seul le plus prioritaire est utilisé, dans l'ordre `lon_lat`,
`in_bbox`, `code_insee`, `code`, `coddep`, et un avertissement est émis.

## Voir également

Other ff:
[`ff.local()`](https://rcadot.github.io/r.apifoncier/reference/ff.local.md),
[`ff.locaux()`](https://rcadot.github.io/r.apifoncier/reference/ff.locaux.md),
[`ff.parcelle()`](https://rcadot.github.io/r.apifoncier/reference/ff.parcelle.md),
[`ff.proprio()`](https://rcadot.github.io/r.apifoncier/reference/ff.proprio.md),
[`ff.proprios()`](https://rcadot.github.io/r.apifoncier/reference/ff.proprios.md),
[`ff.tup()`](https://rcadot.github.io/r.apifoncier/reference/ff.tup.md),
[`ff.tups()`](https://rcadot.github.io/r.apifoncier/reference/ff.tups.md)

## Exemples

``` r
if (FALSE) { # \dontrun{
configure(TOKEN = "mon_jeton")
ff.parcelles(code_insee = "59646", catpro3 = "P")
ff.geoparcelles(in_bbox = c(3, 50, 3.01, 50.01))
} # }
```
