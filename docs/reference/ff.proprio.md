# Détail d'un droit de propriété des Fichiers fonciers

Accès restreint : un jeton est nécessaire (voir
[`configure()`](https://rcadot.github.io/r.apifoncier/reference/configure.md)).

## Utilisation

``` r
ff.proprio(idprodroit)
```

## Arguments

- idprodroit:

  Identifiant du droit de propriété.

## Valeur de retour

Un tibble d'une ligne.

## Voir également

Other ff:
[`ff.local()`](https://rcadot.github.io/r.apifoncier/reference/ff.local.md),
[`ff.locaux()`](https://rcadot.github.io/r.apifoncier/reference/ff.locaux.md),
[`ff.parcelle()`](https://rcadot.github.io/r.apifoncier/reference/ff.parcelle.md),
[`ff.parcelles()`](https://rcadot.github.io/r.apifoncier/reference/ff.parcelles.md),
[`ff.proprios()`](https://rcadot.github.io/r.apifoncier/reference/ff.proprios.md),
[`ff.tup()`](https://rcadot.github.io/r.apifoncier/reference/ff.tup.md),
[`ff.tups()`](https://rcadot.github.io/r.apifoncier/reference/ff.tups.md)

## Exemples

``` r
if (FALSE) { # \dontrun{
ff.proprio("59001+0000101")
} # }
```
