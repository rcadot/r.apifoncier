# Indicateurs de prix par échelle géographique

Raccourcis de
[`marche.prix_volume()`](https://rcadot.github.io/r.apifoncier/reference/marche.prix_volume.md)
conservés depuis la version 0.4 : `prix.communes(code_insee = x)`
équivaut à `marche.prix_volume("communes", code = x)`. Les colonnes
renvoyées sont celles de l'endpoint `/indicateurs/dv3f/prix/`, qui
remplace les anciens endpoints par échelle.

## Utilisation

``` r
prix.communes(
  code_insee,
  periode = "annuel",
  annee = NULL,
  ordering = NULL,
  ...,
  paginate = TRUE,
  output = "tibble"
)

prix.epci(
  code_insee,
  periode = "annuel",
  annee = NULL,
  ordering = NULL,
  ...,
  paginate = TRUE,
  output = "tibble"
)

prix.aav(
  code_insee,
  periode = "annuel",
  annee = NULL,
  ordering = NULL,
  ...,
  paginate = TRUE,
  output = "tibble"
)

prix.departements(
  coddep,
  periode = "annuel",
  annee = NULL,
  ordering = NULL,
  ...,
  paginate = TRUE,
  output = "tibble"
)

prix.regions(
  code_insee,
  periode = "annuel",
  annee = NULL,
  ordering = NULL,
  ...,
  paginate = TRUE,
  output = "tibble"
)
```

## Arguments

- code_insee:

  Code(s) des communes, EPCI, AAV ou régions.

- periode:

  `"annuel"` (défaut) ou `"triennal"`.

- annee:

  Année. Pour les indicateurs triennaux, année centrale de la période de
  trois ans (2021 = ventes de 2020 à 2022).

- ordering:

  Champ(s) de tri, préfixé(s) de `-` pour un ordre décroissant.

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

- coddep:

  Code(s) des départements.

## Valeur de retour

Un tibble des indicateurs.

## Voir également

Other indicateurs:
[`conso_enaf.communes()`](https://rcadot.github.io/r.apifoncier/reference/conso_enaf.communes.md),
[`marche.accessibilite()`](https://rcadot.github.io/r.apifoncier/reference/marche.accessibilite.md),
[`marche.activite()`](https://rcadot.github.io/r.apifoncier/reference/marche.activite.md),
[`marche.prix_volume()`](https://rcadot.github.io/r.apifoncier/reference/marche.prix_volume.md),
[`marche.valorisation()`](https://rcadot.github.io/r.apifoncier/reference/marche.valorisation.md)

## Exemples

``` r
if (FALSE) { # \dontrun{
prix.communes(code_insee = c("59350", "59646"), annee = 2020)
prix.departements(coddep = c("59", "62"), periode = "triennal")
} # }
```
