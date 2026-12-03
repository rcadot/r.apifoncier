# Locaux des Fichiers fonciers

Renvoie les locaux des communes demandées. Accès restreint. L'API
n'accepte pour cet endpoint ni emprise ni point : `code_insee` est
requis.

## Utilisation

``` r
ff.locaux(
  code_insee = NULL,
  fields = NULL,
  ordering = NULL,
  catpro3 = NULL,
  dteloc = NULL,
  idpar = NULL,
  idprocpte = NULL,
  idsec = NULL,
  locprop = NULL,
  loghlls = NULL,
  proba_rprs = NULL,
  slocal_min = NULL,
  slocal_max = NULL,
  typeact = NULL,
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

- fields:

  `"all"` pour obtenir tous les champs, sinon une sélection.

- ordering:

  Champ(s) de tri, préfixé(s) de `-` pour un ordre décroissant.

- catpro3:

  Code(s) de catégorie de propriétaire ; les premiers niveaux suffisent
  (`c("P", "F2", "A2c")`).

- dteloc:

  Type(s) de local (`c(1, 2)` : maisons et appartements).

- idpar:

  Identifiant de parcelle.

- idprocpte:

  Identifiant de compte communal.

- idsec:

  Identifiant de section cadastrale.

- locprop:

  Localisation généralisée du propriétaire.

- loghlls:

  Logement social repéré par exonération.

- proba_rprs:

  Probabilité de résidence principale ou secondaire (`c("AC", "NO")`).

- slocal_min, slocal_max:

  Surface des parties d'évaluation (m²).

- typeact:

  Code(s) de catégorie de local d'activité ; les premiers niveaux
  suffisent (`c("MAG", "SPE3")`).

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

Un tibble des locaux.

## Voir également

Other ff:
[`ff.local()`](https://rcadot.github.io/r.apifoncier/reference/ff.local.md),
[`ff.parcelle()`](https://rcadot.github.io/r.apifoncier/reference/ff.parcelle.md),
[`ff.parcelles()`](https://rcadot.github.io/r.apifoncier/reference/ff.parcelles.md),
[`ff.proprio()`](https://rcadot.github.io/r.apifoncier/reference/ff.proprio.md),
[`ff.proprios()`](https://rcadot.github.io/r.apifoncier/reference/ff.proprios.md),
[`ff.tup()`](https://rcadot.github.io/r.apifoncier/reference/ff.tup.md),
[`ff.tups()`](https://rcadot.github.io/r.apifoncier/reference/ff.tups.md)

## Exemples

``` r
if (FALSE) { # \dontrun{
ff.locaux(code_insee = "59646", dteloc = c(1, 2))
} # }
```
