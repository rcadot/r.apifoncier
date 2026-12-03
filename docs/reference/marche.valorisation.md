# Indicateurs de valorisation du parc

Indicateurs triennaux de valorisation des communes au sein de leur aire
d'attraction des villes (AAV) ou de leur EPCI, issus de DV3F. Une
requête est envoyée par code, en parallèle.

## Utilisation

``` r
marche.valorisation(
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

  `"aav"` ou `"epci"`.

- code:

  Code(s) des AAV ou des EPCI (SIREN).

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
[`marche.activite()`](https://rcadot.github.io/r.apifoncier/reference/marche.activite.md),
[`marche.prix_volume()`](https://rcadot.github.io/r.apifoncier/reference/marche.prix_volume.md),
[`prix.communes()`](https://rcadot.github.io/r.apifoncier/reference/prix.communes.md)

## Exemples

``` r
if (FALSE) { # \dontrun{
marche.valorisation("aav", code = "001", annee = 2020)
marche.valorisation("epci", code = "200093201")
} # }
```
