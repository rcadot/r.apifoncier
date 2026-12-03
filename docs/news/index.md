# Changements

## apifoncier 1.0.0

Refonte complète du paquet, alignée sur la version Python (py.apifoncier
0.1.0).

### Changements incompatibles

- Les fonctions `prix.*()` interrogeaient les endpoints
  `/indicateurs/dv3f/{echelle}/{periode}/{code}/`, qui n’existent plus
  (erreur 404). Elles s’appuient désormais sur
  `/indicateurs/dv3f/prix/{periode}/` : les colonnes renvoyées sont
  celles de ce nouvel endpoint.
- L’URL par défaut devient `https://apidf.cerema.dev` (modifiable par
  `configure(BASE_URL = ...)` ou la variable `APIFONCIER_BASE_URL`).
- Les paramètres absents du schéma de l’API ne figurent plus dans les
  signatures : `segmtab` de `dvf.*()`, `ordering` des fonctions
  `geo*()`, `lon_lat` et `in_bbox` de
  [`ff.locaux()`](https://rcadot.github.io/r.apifoncier/reference/ff.locaux.md)
  et
  [`ff.proprios()`](https://rcadot.github.io/r.apifoncier/reference/ff.proprios.md).
  Passés par `...`, ils restent transmis à l’API.
- Les fonctions `geo*()` renvoient l’identifiant des entités dans une
  colonne `id` et les champs tableaux en colonnes-listes ; les entiers
  ne sont plus convertis en réels.
- Les erreurs sont des conditions typées (`apifoncier_error` et ses
  sous-classes) au lieu de messages `cli` génériques.
- [`configure()`](https://rcadot.github.io/r.apifoncier/reference/configure.md)
  contrôle les clés et les valeurs, et n’affiche plus de message.
- Dépendances retirées : httr, dplyr, purrr, glue.

### Nouveautés

- Téléchargement parallèle (`MAX_WORKERS`, 8 par défaut) : premières
  pages, puis pages restantes demandées par numéro, lots de codes et
  tuiles d’emprise. Les 66 969 mutations DVF+ de Lille arrivent en 51 s,
  contre environ 5 minutes page à page.
- Lots de `code_insee` par département, comme l’exige l’API (une requête
  mêlant deux départements est refusée).
- Découpage automatique des grandes emprises `in_bbox` en tuiles
  (`MAX_TILES`) et dédoublonnage des objets communs à plusieurs tuiles.
- Nouvelles tentatives avec attente exponentielle sur les erreurs réseau
  et les codes 429 et 5xx (`MAX_ATTEMPTS`, `BACKOFF_FACTOR`), délai
  `TIMEOUT`.
- Cache disque facultatif (`CACHE`, `CACHE_EXPIRE`, `CACHE_PATH`) et
  [`clear_cache()`](https://rcadot.github.io/r.apifoncier/reference/clear_cache.md).
- Jeton lu dans la variable `APIFONCIER_TOKEN`, envoyé uniquement en
  HTTPS vers l’hôte configuré ;
  [`get_config()`](https://rcadot.github.io/r.apifoncier/reference/get_config.md)
  le masque.
- Nouvelles fonctions :
  [`marche.prix_volume()`](https://rcadot.github.io/r.apifoncier/reference/marche.prix_volume.md),
  [`marche.activite()`](https://rcadot.github.io/r.apifoncier/reference/marche.activite.md),
  [`marche.accessibilite()`](https://rcadot.github.io/r.apifoncier/reference/marche.accessibilite.md),
  [`marche.valorisation()`](https://rcadot.github.io/r.apifoncier/reference/marche.valorisation.md),
  [`metadonnees.versions()`](https://rcadot.github.io/r.apifoncier/reference/metadonnees.versions.md),
  [`apifoncier_get()`](https://rcadot.github.io/r.apifoncier/reference/apifoncier_get.md),
  [`get_config()`](https://rcadot.github.io/r.apifoncier/reference/get_config.md),
  [`clear_cache()`](https://rcadot.github.io/r.apifoncier/reference/clear_cache.md).
- Options par appel `paginate` et `output`, paramètres d’API
  supplémentaires par `...`.
- Paramètres ajoutés : `idpar`
  ([`ff.parcelles()`](https://rcadot.github.io/r.apifoncier/reference/ff.parcelles.md)),
  `idtup`
  ([`ff.tups()`](https://rcadot.github.io/r.apifoncier/reference/ff.tups.md)),
  `annee` (`conso_enaf.*()`), `fields`
  ([`marche.prix_volume()`](https://rcadot.github.io/r.apifoncier/reference/marche.prix_volume.md)).

### Corrections

- [`ff.tup()`](https://rcadot.github.io/r.apifoncier/reference/ff.tup.md)
  interrogeait `/ff/parcelles/{idtup}/` au lieu de `/ff/tups/{idtup}/`.
- [`cartofriches.friche()`](https://rcadot.github.io/r.apifoncier/reference/cartofriches.friche.md)
  accepte `site_id` (l’ancien `id_site` reste admis).
- Les liens de pagination renvoyés par l’API, en `http://`, ne sont plus
  suivis : la version 0.4 y envoyait le jeton, donc en clair, pour les
  pages suivantes des endpoints restreints.
- Les nombres ne sont plus envoyés en notation scientifique (`1e+06`).
- Les identifiants insérés dans les URL sont contrôlés puis encodés.

### Documentation

- Documentation reprise : référence, vignettes « Prise en main » et «
  Configuration et performances », articles thématiques, dictionnaire de
  données généré depuis le code.
- Tests hors ligne sur réponses simulées ; tests sur l’API réelle
  activés par `APIFONCIER_TESTS_RESEAU=true`.

## r.apifoncier 0.4

- Reprise totale du code
- Reprise totale de la documentation
- Fonctions identiques avec le module python

## r.apifoncier 0.3

- Ajout de fonctionnalités de visualisation des données (graphiques et
  cartes et tableaux)

## r.apifoncier 0.2

- L’ensemble des fonctions ayant un code insee (AAV, commune, epci,
  département, région) en argument peuvent désormais prendre en argument
  un vecteur ou une liste des codes sans limite de taille afin d’avoir
  le résultat sur plusieurs périmètres en une seule fois.

## r.apifoncier 0.1

- Version en cours de développement
