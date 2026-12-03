# Droits de propriété des Fichiers fonciers

Renvoie les droits de propriété des communes demandées. Accès restreint.
L'API n'accepte pour cet endpoint ni emprise ni point : `code_insee` est
requis.

## Utilisation

``` r
ff.proprios(
  code_insee = NULL,
  fields = NULL,
  ordering = NULL,
  catpro3 = NULL,
  ccodro = NULL,
  gtoper = NULL,
  idprocpte = NULL,
  locprop = NULL,
  typedroit = NULL,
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

- ccodro:

  Code(s) du droit réel ou particulier (`c("A", "B")`).

- gtoper:

  Indicateur de personne physique ou morale.

- idprocpte:

  Identifiant de compte communal.

- locprop:

  Localisation généralisée du propriétaire.

- typedroit:

  Type de droit : propriétaire ou gestionnaire.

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

Un tibble des droits de propriété.

## Voir également

Other ff:
[`ff.local()`](https://rcadot.github.io/r.apifoncier/reference/ff.local.md),
[`ff.locaux()`](https://rcadot.github.io/r.apifoncier/reference/ff.locaux.md),
[`ff.parcelle()`](https://rcadot.github.io/r.apifoncier/reference/ff.parcelle.md),
[`ff.parcelles()`](https://rcadot.github.io/r.apifoncier/reference/ff.parcelles.md),
[`ff.proprio()`](https://rcadot.github.io/r.apifoncier/reference/ff.proprio.md),
[`ff.tup()`](https://rcadot.github.io/r.apifoncier/reference/ff.tup.md),
[`ff.tups()`](https://rcadot.github.io/r.apifoncier/reference/ff.tups.md)

## Exemples

``` r
if (FALSE) { # \dontrun{
ff.proprios(code_insee = "59646", catpro3 = "F")
} # }
```
