# Indicateurs de prix et de volume des ventes

Indicateurs annuels ou triennaux de prix et de nombre de ventes issus de
DV3F, à l'échelle des communes, EPCI, aires d'attraction des villes
(AAV), départements, régions ou de la France. Les codes sont envoyés par
lots de 10, en parallèle.

## Utilisation

``` r
marche.prix_volume(
  echelle,
  code,
  periode = "annuel",
  annee = NULL,
  ordering = NULL,
  fields = NULL,
  ...,
  paginate = TRUE,
  output = "tibble"
)
```

## Arguments

- echelle:

  Échelle géographique parmi `"communes"`, `"epci"`, `"aav"`,
  `"departements"`, `"regions"` et `"france"`.

- code:

  Code(s) des territoires (INSEE, SIREN pour les EPCI, code AAV ;
  `"90010"` pour la France selon la documentation de l'API).

- periode:

  `"annuel"` (défaut) ou `"triennal"`.

- annee:

  Année. Pour les indicateurs triennaux, année centrale de la période de
  trois ans (2021 = ventes de 2020 à 2022).

- ordering:

  Champ(s) de tri, préfixé(s) de `-` pour un ordre décroissant.

- fields:

  `"all"` pour obtenir tous les champs, sinon une sélection.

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

Un tibble des indicateurs.

## Détails

Un indicateur vaut `NA` lorsqu'il repose sur moins de 11 ventes :
préférer alors la période triennale ou une échelle plus large. Les
dernières années sont incomplètes.

## Voir également

Other indicateurs:
[`conso_enaf.communes()`](https://rcadot.github.io/r.apifoncier/reference/conso_enaf.communes.md),
[`marche.accessibilite()`](https://rcadot.github.io/r.apifoncier/reference/marche.accessibilite.md),
[`marche.activite()`](https://rcadot.github.io/r.apifoncier/reference/marche.activite.md),
[`marche.valorisation()`](https://rcadot.github.io/r.apifoncier/reference/marche.valorisation.md),
[`prix.communes()`](https://rcadot.github.io/r.apifoncier/reference/prix.communes.md)

## Exemples

``` r
if (FALSE) { # \dontrun{
marche.prix_volume("communes", code = "59350")
marche.prix_volume("departements", code = c("59", "62"), annee = 2020)
marche.prix_volume("aav", code = c("001", "002"), periode = "triennal")
} # }
```
