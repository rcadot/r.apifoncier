# Interroger librement un endpoint de l'API

Donne accès aux endpoints qui n'ont pas encore de fonction dédiée, avec
les mêmes garanties : pagination parallèle, nouvelles tentatives, cache,
contrôle et découpage des paramètres de localisation.

## Utilisation

``` r
apifoncier_get(
  endpoint,
  ...,
  geo = FALSE,
  use_token = FALSE,
  path_code = FALSE,
  max_bbox = BBOX_MAX_DEFAULT,
  paginate = TRUE,
  output = "tibble"
)
```

## Arguments

- endpoint:

  Chemin de l'endpoint, par exemple `"/cartofriches/friches/"`.

- ...:

  Paramètres de la requête, nommés. `lon_lat`, `in_bbox`, `code_insee`,
  `code` et `coddep` sont traités comme paramètres de localisation (voir
  [apifoncier-params](https://rcadot.github.io/r.apifoncier/reference/apifoncier-params.md)).

- geo:

  `TRUE` pour un endpoint GeoJSON (renvoie un objet `sf`).

- use_token:

  `TRUE` pour un endpoint à accès restreint.

- path_code:

  `TRUE` si le code géographique fait partie du chemin
  (`/indicateurs/conso_espace/communes/<code>/`).

- max_bbox:

  Côté maximal d'une requête `in_bbox` en degrés ; une emprise plus
  grande est découpée en tuiles (`NULL` : jamais).

- paginate:

  `FALSE` pour ne récupérer que la première page de chaque requête
  (aperçu rapide).

- output:

  `"tibble"` (défaut : `tibble`, ou objet `sf` pour les fonctions
  `geo*`) ou `"list"` (enregistrements bruts, FeatureCollection pour les
  fonctions `geo*`).

## Valeur de retour

Un tibble, un objet `sf` si `geo = TRUE`, ou une liste brute si
`output = "list"`.

## Exemples

``` r
if (FALSE) { # \dontrun{
apifoncier_get("/cartofriches/friches/", code_insee = "59350")
apifoncier_get("/ff/geotups/", code_insee = "59350", geo = TRUE, use_token = TRUE)
apifoncier_get("/indicateurs/conso_espace/communes/", code_insee = "59350",
               path_code = TRUE)
} # }
```
