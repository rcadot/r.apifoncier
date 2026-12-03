# Lire la configuration courante

Lire la configuration courante

## Utilisation

``` r
get_config()
```

## Valeur de retour

Une liste nommée des paramètres de configuration, jeton masqué.

## Voir également

[`configure()`](https://rcadot.github.io/r.apifoncier/reference/configure.md),
[`reset()`](https://rcadot.github.io/r.apifoncier/reference/reset.md).

## Exemples

``` r
str(get_config())
#> List of 13
#>  $ BASE_URL      : chr "https://apidf.cerema.dev"
#>  $ TOKEN         : NULL
#>  $ PROXY         : NULL
#>  $ PROGRESS_BAR  : logi TRUE
#>  $ MAX_ATTEMPTS  : int 3
#>  $ BACKOFF_FACTOR: num 0.5
#>  $ TIMEOUT       : num 60
#>  $ PAGE_SIZE     : int 500
#>  $ MAX_TILES     : int 100
#>  $ MAX_WORKERS   : int 8
#>  $ CACHE         : logi FALSE
#>  $ CACHE_EXPIRE  : num 86400
#>  $ CACHE_PATH    : NULL
```
