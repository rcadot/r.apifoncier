# Paramètres communs aux fonctions de l'API

Documentation partagée des paramètres de localisation, de tri et des
options du paquet, reprise par chaque fonction.

## Arguments

- code_insee:

  Code(s) INSEE communaux ou d'arrondissements municipaux (vecteur de
  chaînes, sans limite de nombre). Les codes sont regroupés par lots de
  10 d'un même département, comme l'exige l'API, et les lots sont
  interrogés en parallèle.

- coddep:

  Code(s) INSEE départementaux (vecteur de chaînes).

- in_bbox:

  Emprise `c(lon_min, lat_min, lon_max, lat_max)` en degrés (WGS84). Une
  emprise plus grande que la limite de l'endpoint (0,02° pour les
  Fichiers fonciers, DVF+ et DV3F, 1° pour Cartofriches) est découpée en
  tuiles, dans la limite de `MAX_TILES` (voir
  [`configure()`](https://rcadot.github.io/r.apifoncier/reference/configure.md)).

- lon_lat:

  Point `c(longitude, latitude)` contenu dans les objets renvoyés.

- fields:

  `"all"` pour obtenir tous les champs, sinon une sélection.

- ordering:

  Champ(s) de tri, préfixé(s) de `-` pour un ordre décroissant.

- paginate:

  `FALSE` pour ne récupérer que la première page de chaque requête
  (aperçu rapide).

- output:

  `"tibble"` (défaut : `tibble`, ou objet `sf` pour les fonctions
  `geo*`) ou `"list"` (enregistrements bruts, FeatureCollection pour les
  fonctions `geo*`).

- ...:

  Paramètres d'API supplémentaires, nommés, transmis tels quels (filtres
  ajoutés à l'API après cette version du paquet).

## Localisation

Un paramètre de localisation au moins est requis. Si plusieurs sont
fournis, seul le plus prioritaire est utilisé, dans l'ordre `lon_lat`,
`in_bbox`, `code_insee`, `code`, `coddep`, et un avertissement est émis.
