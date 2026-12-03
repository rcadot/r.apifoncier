# Consommation d'espaces naturels, agricoles et forestiers

Indicateurs annuels de consommation d'espaces NAF des communes ou des
départements, produits par le Cerema à partir des Fichiers fonciers. Une
requête est envoyée par code, en parallèle. L'année N désigne le flux du
1er janvier N au 1er janvier N+1 ; `naf_arti` est le total et les champs
`conso_*` en sont le détail par destination (m²).

## Utilisation

``` r
conso_enaf.communes(
  code_insee,
  annee_min = NULL,
  annee_max = NULL,
  ordering = NULL,
  annee = NULL,
  ...,
  paginate = TRUE,
  output = "tibble"
)

conso_enaf.departements(
  coddep,
  annee_min = NULL,
  annee_max = NULL,
  ordering = NULL,
  annee = NULL,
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

- annee_min, annee_max:

  Années minimale et maximale (incluses).

- ordering:

  Champ(s) de tri, préfixé(s) de `-` pour un ordre décroissant.

- annee:

  Année. Pour les indicateurs triennaux, année centrale de la période de
  trois ans (2021 = ventes de 2020 à 2022).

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

  Code(s) INSEE départementaux (vecteur de chaînes).

## Valeur de retour

Un tibble des indicateurs annuels.

## Voir également

Other indicateurs:
[`marche.accessibilite()`](https://rcadot.github.io/r.apifoncier/reference/marche.accessibilite.md),
[`marche.activite()`](https://rcadot.github.io/r.apifoncier/reference/marche.activite.md),
[`marche.prix_volume()`](https://rcadot.github.io/r.apifoncier/reference/marche.prix_volume.md),
[`marche.valorisation()`](https://rcadot.github.io/r.apifoncier/reference/marche.valorisation.md),
[`prix.communes()`](https://rcadot.github.io/r.apifoncier/reference/prix.communes.md)

## Exemples

``` r
if (FALSE) { # \dontrun{
conso_enaf.communes(code_insee = "59350")
conso_enaf.communes(code_insee = c("59350", "62041"), annee_min = 2015)
conso_enaf.departements(coddep = c("59", "62"), annee_max = 2015)
} # }
```
