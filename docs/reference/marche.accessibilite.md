# Indicateurs d'accessibilité financière

Indicateurs d'accessibilité financière au logement des communes des
aires d'attraction des villes (AAV) demandées, issus de DV3F.

## Utilisation

``` r
marche.accessibilite(
  code,
  annee = NULL,
  ordering = NULL,
  ...,
  paginate = TRUE,
  output = "tibble"
)
```

## Arguments

- code:

  Code(s) des aires d'attraction des villes (`"001"` pour Paris).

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
[`marche.activite()`](https://rcadot.github.io/r.apifoncier/reference/marche.activite.md),
[`marche.prix_volume()`](https://rcadot.github.io/r.apifoncier/reference/marche.prix_volume.md),
[`marche.valorisation()`](https://rcadot.github.io/r.apifoncier/reference/marche.valorisation.md),
[`prix.communes()`](https://rcadot.github.io/r.apifoncier/reference/prix.communes.md)

## Exemples

``` r
if (FALSE) { # \dontrun{
marche.accessibilite(code = c("001", "002"))
} # }
```
