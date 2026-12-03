# Détail d'un local des Fichiers fonciers

Accès restreint : un jeton est nécessaire (voir
[`configure()`](https://rcadot.github.io/r.apifoncier/reference/configure.md)).

## Utilisation

``` r
ff.local(idlocal)
```

## Arguments

- idlocal:

  Identifiant du local.

## Valeur de retour

Un tibble d'une ligne.

## Voir également

Other ff:
[`ff.locaux()`](https://rcadot.github.io/r.apifoncier/reference/ff.locaux.md),
[`ff.parcelle()`](https://rcadot.github.io/r.apifoncier/reference/ff.parcelle.md),
[`ff.parcelles()`](https://rcadot.github.io/r.apifoncier/reference/ff.parcelles.md),
[`ff.proprio()`](https://rcadot.github.io/r.apifoncier/reference/ff.proprio.md),
[`ff.proprios()`](https://rcadot.github.io/r.apifoncier/reference/ff.proprios.md),
[`ff.tup()`](https://rcadot.github.io/r.apifoncier/reference/ff.tup.md),
[`ff.tups()`](https://rcadot.github.io/r.apifoncier/reference/ff.tups.md)

## Exemples

``` r
if (FALSE) { # \dontrun{
ff.local("590010000001")
} # }
```
