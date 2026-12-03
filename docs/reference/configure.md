# Configurer le paquet

Modifie la configuration globale : jeton d'accès, proxy, parallélisme,
nouvelles tentatives, cache. Les noms sont insensibles à la casse et
chaque valeur est contrôlée ; une clé inconnue ou une valeur invalide
lève une erreur `apifoncier_validation_error`.

## Utilisation

``` r
configure(...)
```

## Arguments

- ...:

  Paires `CLE = valeur` (voir le tableau).

## Valeur de retour

Les valeurs précédentes des clés modifiées, invisiblement, ce qui permet
de les rétablir : `ancien <- configure(TIMEOUT = 120)` puis
`do.call(configure, ancien)`.

## Détails

|  |  |  |
|----|----|----|
| Clé | Rôle | Défaut |
| `BASE_URL` | URL racine de l'API | `"https://apidf.cerema.dev"` |
| `TOKEN` | Jeton d'accès aux données restreintes | `NULL` |
| `PROXY` | URL du proxy HTTP(S) | `NULL` |
| `PROGRESS_BAR` | Barre de progression des téléchargements | `TRUE` |
| `MAX_ATTEMPTS` | Tentatives par requête, la première comprise | `3` |
| `BACKOFF_FACTOR` | Facteur de l'attente exponentielle (s) | `0.5` |
| `TIMEOUT` | Délai maximal d'une réponse (s) | `60` |
| `PAGE_SIZE` | Enregistrements par page (500 au plus) | `500` |
| `MAX_TILES` | Tuiles au plus pour une emprise `in_bbox` | `100` |
| `MAX_WORKERS` | Requêtes simultanées | `8` |
| `CACHE` | Cache disque des réponses | `FALSE` |
| `CACHE_EXPIRE` | Durée de validité du cache (s) | `86400` |
| `CACHE_PATH` | Dossier du cache | `NULL` (dossier utilisateur) |

Les variables d'environnement `APIFONCIER_TOKEN` et
`APIFONCIER_BASE_URL` sont lues lorsque `TOKEN` et `BASE_URL` ne sont
pas configurés : elles évitent d'écrire le jeton en clair dans un script
(par exemple dans `~/.Renviron`).

## Voir également

[`get_config()`](https://rcadot.github.io/r.apifoncier/reference/get_config.md),
[`reset()`](https://rcadot.github.io/r.apifoncier/reference/reset.md),
[`vignette("configuration")`](https://rcadot.github.io/r.apifoncier/articles/configuration.md).

## Exemples

``` r
ancien <- configure(TIMEOUT = 120, MAX_WORKERS = 4)
get_config()$TIMEOUT
#> [1] 120
do.call(configure, ancien)
if (FALSE) { # \dontrun{
configure(TOKEN = "mon_jeton")
configure(PROXY = "http://proxy.exemple.fr:3128")
} # }
```
