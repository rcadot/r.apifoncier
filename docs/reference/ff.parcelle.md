# Détail d'une parcelle des Fichiers fonciers

Accès restreint : un jeton est nécessaire (voir
[`configure()`](https://rcadot.github.io/r.apifoncier/reference/configure.md)).

## Utilisation

``` r
ff.parcelle(idpar)
```

## Arguments

- idpar:

  Identifiant de la parcelle (14 caractères).

## Valeur de retour

Un tibble d'une ligne.

## Voir également

Other ff:
[`ff.local()`](https://rcadot.github.io/r.apifoncier/reference/ff.local.md),
[`ff.locaux()`](https://rcadot.github.io/r.apifoncier/reference/ff.locaux.md),
[`ff.parcelles()`](https://rcadot.github.io/r.apifoncier/reference/ff.parcelles.md),
[`ff.proprio()`](https://rcadot.github.io/r.apifoncier/reference/ff.proprio.md),
[`ff.proprios()`](https://rcadot.github.io/r.apifoncier/reference/ff.proprios.md),
[`ff.tup()`](https://rcadot.github.io/r.apifoncier/reference/ff.tup.md),
[`ff.tups()`](https://rcadot.github.io/r.apifoncier/reference/ff.tups.md)

## Exemples

``` r
if (FALSE) { # \dontrun{
ff.parcelle("59350000AB0001")
} # }
```
