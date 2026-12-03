# Indicateurs d'activité du marché immobilier

Indicateurs triennaux d'activité du marché (taux de rotation, part des
différents acteurs) issus de DV3F. `annee` est l'année centrale de la
période de trois ans.

## Utilisation

``` r
marche.activite(
  echelle,
  code,
  annee = NULL,
  ordering = NULL,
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

## Valeur de retour

Un tibble des indicateurs.

## Voir également

Other indicateurs:
[`conso_enaf.communes()`](https://rcadot.github.io/r.apifoncier/reference/conso_enaf.communes.md),
[`marche.accessibilite()`](https://rcadot.github.io/r.apifoncier/reference/marche.accessibilite.md),
[`marche.prix_volume()`](https://rcadot.github.io/r.apifoncier/reference/marche.prix_volume.md),
[`marche.valorisation()`](https://rcadot.github.io/r.apifoncier/reference/marche.valorisation.md),
[`prix.communes()`](https://rcadot.github.io/r.apifoncier/reference/prix.communes.md)

## Exemples

``` r
if (FALSE) { # \dontrun{
marche.activite("communes", code = "59350")
marche.activite("departements", code = c("59", "62"), annee = 2020)
} # }
```
