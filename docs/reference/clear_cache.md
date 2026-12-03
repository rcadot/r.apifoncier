# Vider le cache disque

Supprime les réponses enregistrées par le cache (voir `CACHE` dans
[`configure()`](https://rcadot.github.io/r.apifoncier/reference/configure.md)).
Sans effet si le dossier de cache n'existe pas.

## Utilisation

``` r
clear_cache()
```

## Valeur de retour

Le nombre de fichiers supprimés, invisiblement.

## Exemples

``` r
if (FALSE) { # \dontrun{
clear_cache()
} # }
```
