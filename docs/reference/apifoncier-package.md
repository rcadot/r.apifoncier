# apifoncier : client R de l'API Données foncières du Cerema

Le paquet interroge l'[API Données foncières](https://apidf.cerema.dev/)
et renvoie les résultats sous forme de `tibble` ou d'objets `sf`.

## Détails

Familles de fonctions :

- `cartofriches.*` : friches (accès libre) ;

- `dvf.*` : mutations DVF+ open data (accès libre) ;

- `dv3f.*` : mutations DV3F (accès restreint) ;

- `ff.*` : Fichiers fonciers (accès restreint) ;

- `conso_enaf.*` : consommation d'espaces naturels, agricoles et
  forestiers (accès libre) ;

- `marche.*` et `prix.*` : indicateurs de marché immobilier issus de
  DV3F (accès libre) ;

- [`apifoncier_get()`](https://rcadot.github.io/r.apifoncier/reference/apifoncier_get.md)
  : interrogation libre d'un endpoint ;

- [`configure()`](https://rcadot.github.io/r.apifoncier/reference/configure.md),
  [`get_config()`](https://rcadot.github.io/r.apifoncier/reference/get_config.md),
  [`reset()`](https://rcadot.github.io/r.apifoncier/reference/reset.md),
  [`clear_cache()`](https://rcadot.github.io/r.apifoncier/reference/clear_cache.md)
  : configuration.

Les requêtes sont exécutées en parallèle (pages d'un même résultat, lots
de codes, tuiles d'une emprise), avec nouvelles tentatives sur les
erreurs transitoires et cache disque facultatif : voir
[`vignette("configuration", package = "apifoncier")`](https://rcadot.github.io/r.apifoncier/articles/configuration.md).

## Voir également

Useful links:

- <https://github.com/rcadot/r.apifoncier>

- <https://rcadot.github.io/r.apifoncier/>

- Report bugs at <https://github.com/rcadot/r.apifoncier/issues>

## Auteur·rice

**Maintainer**: Romain Cadot <romain.cadot@cerema.fr>

Authors:

- Romain Cadot <romain.cadot@cerema.fr>
