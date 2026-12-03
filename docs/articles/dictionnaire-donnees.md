# Dictionnaire de données

Ce dictionnaire recense, pour chaque fonction publique du paquet,
l’endpoint de l’API interrogé, le mode d’accès, l’objet renvoyé et les
paramètres acceptés. La signification des champs renvoyés par l’API est
documentée sur
[doc-datafoncier.cerema.fr](https://doc-datafoncier.cerema.fr).

## Conventions communes

- Un paramètre de localisation au moins est requis pour les endpoints de
  liste ; par ordre de priorité `lon_lat`, `in_bbox`, `code_insee`,
  `code`, `coddep`.
- Les vecteurs de valeurs sont transmis séparés par des virgules ; les
  booléens valent `true` ou `false` ; les nombres sont écrits sans
  notation scientifique.
- `code_insee` est envoyé par lots de 10 codes d’un même département ;
  `code` par lots de 10 ; les codes placés dans le chemin de l’URL, un
  par requête.
- `page_size` vaut `PAGE_SIZE` (500 au plus) et toutes les pages sont
  lues, en parallèle, sauf `paginate = FALSE`.
- Les fonctions `geo*` renvoient un objet `sf` en EPSG:4326 dont la
  colonne `id` porte l’identifiant des entités ; les champs tableaux y
  sont des colonnes-listes.
- `...` transmet tels quels des paramètres d’API supplémentaires,
  nommés.

## Cartofriches

Accès : libre.

### `cartofriches.friches()`

- Endpoint : `GET /cartofriches/friches/`
- Renvoie : tibble

| Paramètre | Défaut | Description |
|----|----|----|
| `coddep` | `NULL` | Code(s) INSEE départementaux (vecteur de chaînes). |
| `code_insee` | `NULL` | Code(s) INSEE communaux ou d’arrondissements municipaux (vecteur de chaînes, sans limite de nombre). Les codes sont regroupés par lots de 10 d’un même département, comme l’exige l’API, et les lots sont interrogés en parallèle. |
| `lon_lat` | `NULL` | Point `c(longitude, latitude)` contenu dans les objets renvoyés. |
| `in_bbox` | `NULL` | Emprise `c(lon_min, lat_min, lon_max, lat_max)` en degrés (WGS84). Une emprise plus grande que la limite de l’endpoint (0,02° pour les Fichiers fonciers, DVF+ et DV3F, 1° pour Cartofriches) est découpée en tuiles, dans la limite de `MAX_TILES` (voir [`configure()`](https://rcadot.github.io/r.apifoncier/reference/configure.md)). |
| `fields` | `NULL` | `"all"` pour obtenir tous les champs, sinon une sélection. |
| `ordering` | `NULL` | Champ(s) de tri, préfixé(s) de `-` pour un ordre décroissant. |
| `surface_min` | `NULL` | Surface minimale et maximale de l’unité foncière (m²). |
| `surface_max` | `NULL` | Surface minimale et maximale de l’unité foncière (m²). |
| `urba_zone_type` | `NULL` | Type de zone d’urbanisme (`"U"`, `"AU"`, `"A"`, `"N"`…). |
| `...` |  | Paramètres d’API supplémentaires, nommés, transmis tels quels (filtres ajoutés à l’API après cette version du paquet). |
| `paginate` | `TRUE` | `FALSE` pour ne récupérer que la première page de chaque requête (aperçu rapide). |
| `output` | `"tibble"` | `"tibble"` (défaut : `tibble`, ou objet `sf` pour les fonctions geo*) ou `"list"` (enregistrements bruts, FeatureCollection pour les fonctions geo*). |

### `cartofriches.geofriches()`

- Endpoint : `GET /cartofriches/geofriches/`
- Renvoie : sf

| Paramètre | Défaut | Description |
|----|----|----|
| `coddep` | `NULL` | Code(s) INSEE départementaux (vecteur de chaînes). |
| `code_insee` | `NULL` | Code(s) INSEE communaux ou d’arrondissements municipaux (vecteur de chaînes, sans limite de nombre). Les codes sont regroupés par lots de 10 d’un même département, comme l’exige l’API, et les lots sont interrogés en parallèle. |
| `lon_lat` | `NULL` | Point `c(longitude, latitude)` contenu dans les objets renvoyés. |
| `in_bbox` | `NULL` | Emprise `c(lon_min, lat_min, lon_max, lat_max)` en degrés (WGS84). Une emprise plus grande que la limite de l’endpoint (0,02° pour les Fichiers fonciers, DVF+ et DV3F, 1° pour Cartofriches) est découpée en tuiles, dans la limite de `MAX_TILES` (voir [`configure()`](https://rcadot.github.io/r.apifoncier/reference/configure.md)). |
| `fields` | `NULL` | `"all"` pour obtenir tous les champs, sinon une sélection. |
| `surface_min` | `NULL` | Surface minimale et maximale de l’unité foncière (m²). |
| `surface_max` | `NULL` | Surface minimale et maximale de l’unité foncière (m²). |
| `urba_zone_type` | `NULL` | Type de zone d’urbanisme (`"U"`, `"AU"`, `"A"`, `"N"`…). |
| `...` |  | Paramètres d’API supplémentaires, nommés, transmis tels quels (filtres ajoutés à l’API après cette version du paquet). |
| `paginate` | `TRUE` | `FALSE` pour ne récupérer que la première page de chaque requête (aperçu rapide). |
| `output` | `"tibble"` | `"tibble"` (défaut : `tibble`, ou objet `sf` pour les fonctions geo*) ou `"list"` (enregistrements bruts, FeatureCollection pour les fonctions geo*). |

### `cartofriches.friche()`

- Endpoint : `GET /cartofriches/friches/{site_id}/`
- Renvoie : tibble d’une ligne

| Paramètre | Défaut | Description |
|----|----|----|
| `site_id` | `NULL` | Identifiant du site (champ `site_id`, par exemple `"59350_10190"`). |
| `id_site` | `NULL` | Ancien nom de `site_id`, conservé pour compatibilité. |

## DVF+ open data

Accès : libre.

### `dvf.mutations()`

- Endpoint : `GET /dvf_opendata/mutations/`
- Renvoie : tibble

| Paramètre | Défaut | Description |
|----|----|----|
| `code_insee` | `NULL` | Code(s) INSEE communaux ou d’arrondissements municipaux (vecteur de chaînes, sans limite de nombre). Les codes sont regroupés par lots de 10 d’un même département, comme l’exige l’API, et les lots sont interrogés en parallèle. |
| `lon_lat` | `NULL` | Point `c(longitude, latitude)` contenu dans les objets renvoyés. |
| `in_bbox` | `NULL` | Emprise `c(lon_min, lat_min, lon_max, lat_max)` en degrés (WGS84). Une emprise plus grande que la limite de l’endpoint (0,02° pour les Fichiers fonciers, DVF+ et DV3F, 1° pour Cartofriches) est découpée en tuiles, dans la limite de `MAX_TILES` (voir [`configure()`](https://rcadot.github.io/r.apifoncier/reference/configure.md)). |
| `fields` | `NULL` | `"all"` pour obtenir tous les champs, sinon une sélection. |
| `ordering` | `NULL` | Champ(s) de tri, préfixé(s) de `-` pour un ordre décroissant. |
| `anneemut` | `NULL` | Année de mutation (2010 ou après). |
| `anneemut_min` | `NULL` | Années de mutation minimale et maximale. |
| `anneemut_max` | `NULL` | Années de mutation minimale et maximale. |
| `codtypbien` | `NULL` | Code(s) de typologie de bien ; les premiers niveaux suffisent (`c("11", "121")`). |
| `idnatmut` | `NULL` | Code(s) de nature de mutation (`c(1, 2)`). |
| `sbati_min` | `NULL` | Surface bâtie vendue minimale et maximale (m²). |
| `sbati_max` | `NULL` | Surface bâtie vendue minimale et maximale (m²). |
| `sterr_min` | `NULL` | Surface de terrain vendue minimale et maximale (m²). |
| `sterr_max` | `NULL` | Surface de terrain vendue minimale et maximale (m²). |
| `valeurfonc_min` | `NULL` | Valeur foncière minimale et maximale (€). |
| `valeurfonc_max` | `NULL` | Valeur foncière minimale et maximale (€). |
| `vefa` | `NULL` | Vente en l’état futur d’achèvement (`TRUE` ou `FALSE`). |
| `...` |  | Paramètres d’API supplémentaires, nommés, transmis tels quels (filtres ajoutés à l’API après cette version du paquet). |
| `paginate` | `TRUE` | `FALSE` pour ne récupérer que la première page de chaque requête (aperçu rapide). |
| `output` | `"tibble"` | `"tibble"` (défaut : `tibble`, ou objet `sf` pour les fonctions geo*) ou `"list"` (enregistrements bruts, FeatureCollection pour les fonctions geo*). |

### `dvf.geomutations()`

- Endpoint : `GET /dvf_opendata/geomutations/`
- Renvoie : sf

| Paramètre | Défaut | Description |
|----|----|----|
| `code_insee` | `NULL` | Code(s) INSEE communaux ou d’arrondissements municipaux (vecteur de chaînes, sans limite de nombre). Les codes sont regroupés par lots de 10 d’un même département, comme l’exige l’API, et les lots sont interrogés en parallèle. |
| `lon_lat` | `NULL` | Point `c(longitude, latitude)` contenu dans les objets renvoyés. |
| `in_bbox` | `NULL` | Emprise `c(lon_min, lat_min, lon_max, lat_max)` en degrés (WGS84). Une emprise plus grande que la limite de l’endpoint (0,02° pour les Fichiers fonciers, DVF+ et DV3F, 1° pour Cartofriches) est découpée en tuiles, dans la limite de `MAX_TILES` (voir [`configure()`](https://rcadot.github.io/r.apifoncier/reference/configure.md)). |
| `fields` | `NULL` | `"all"` pour obtenir tous les champs, sinon une sélection. |
| `anneemut` | `NULL` | Année de mutation (2010 ou après). |
| `anneemut_min` | `NULL` | Années de mutation minimale et maximale. |
| `anneemut_max` | `NULL` | Années de mutation minimale et maximale. |
| `codtypbien` | `NULL` | Code(s) de typologie de bien ; les premiers niveaux suffisent (`c("11", "121")`). |
| `idnatmut` | `NULL` | Code(s) de nature de mutation (`c(1, 2)`). |
| `sbati_min` | `NULL` | Surface bâtie vendue minimale et maximale (m²). |
| `sbati_max` | `NULL` | Surface bâtie vendue minimale et maximale (m²). |
| `sterr_min` | `NULL` | Surface de terrain vendue minimale et maximale (m²). |
| `sterr_max` | `NULL` | Surface de terrain vendue minimale et maximale (m²). |
| `valeurfonc_min` | `NULL` | Valeur foncière minimale et maximale (€). |
| `valeurfonc_max` | `NULL` | Valeur foncière minimale et maximale (€). |
| `vefa` | `NULL` | Vente en l’état futur d’achèvement (`TRUE` ou `FALSE`). |
| `...` |  | Paramètres d’API supplémentaires, nommés, transmis tels quels (filtres ajoutés à l’API après cette version du paquet). |
| `paginate` | `TRUE` | `FALSE` pour ne récupérer que la première page de chaque requête (aperçu rapide). |
| `output` | `"tibble"` | `"tibble"` (défaut : `tibble`, ou objet `sf` pour les fonctions geo*) ou `"list"` (enregistrements bruts, FeatureCollection pour les fonctions geo*). |

### `dvf.mutation()`

- Endpoint : `GET /dvf_opendata/mutations/{idmutation}/`
- Renvoie : tibble d’une ligne

| Paramètre    | Défaut | Description                 |
|--------------|--------|-----------------------------|
| `idmutation` | requis | Identifiant de la mutation. |

## DV3F

Accès : restreint (jeton).

### `dv3f.mutations()`

- Endpoint : `GET /dv3f/mutations/`
- Renvoie : tibble

| Paramètre | Défaut | Description |
|----|----|----|
| `code_insee` | `NULL` | Code(s) INSEE communaux ou d’arrondissements municipaux (vecteur de chaînes, sans limite de nombre). Les codes sont regroupés par lots de 10 d’un même département, comme l’exige l’API, et les lots sont interrogés en parallèle. |
| `lon_lat` | `NULL` | Point `c(longitude, latitude)` contenu dans les objets renvoyés. |
| `in_bbox` | `NULL` | Emprise `c(lon_min, lat_min, lon_max, lat_max)` en degrés (WGS84). Une emprise plus grande que la limite de l’endpoint (0,02° pour les Fichiers fonciers, DVF+ et DV3F, 1° pour Cartofriches) est découpée en tuiles, dans la limite de `MAX_TILES` (voir [`configure()`](https://rcadot.github.io/r.apifoncier/reference/configure.md)). |
| `fields` | `NULL` | `"all"` pour obtenir tous les champs, sinon une sélection. |
| `ordering` | `NULL` | Champ(s) de tri, préfixé(s) de `-` pour un ordre décroissant. |
| `anneemut` | `NULL` | Année de mutation (2010 ou après). |
| `anneemut_min` | `NULL` | Années de mutation minimale et maximale. |
| `anneemut_max` | `NULL` | Années de mutation minimale et maximale. |
| `codtypbien` | `NULL` | Code(s) de typologie de bien ; les premiers niveaux suffisent (`c("11", "121")`). |
| `idnatmut` | `NULL` | Code(s) de nature de mutation (`c(1, 2)`). |
| `sbati_min` | `NULL` | Surface bâtie vendue minimale et maximale (m²). |
| `sbati_max` | `NULL` | Surface bâtie vendue minimale et maximale (m²). |
| `sterr_min` | `NULL` | Surface de terrain vendue minimale et maximale (m²). |
| `sterr_max` | `NULL` | Surface de terrain vendue minimale et maximale (m²). |
| `valeurfonc_min` | `NULL` | Valeur foncière minimale et maximale (€). |
| `valeurfonc_max` | `NULL` | Valeur foncière minimale et maximale (€). |
| `vefa` | `NULL` | Vente en l’état futur d’achèvement (`TRUE` ou `FALSE`). |
| `codtypprov` | `NULL` | Code(s) de typologie du vendeur et de l’acheteur ; les premiers niveaux suffisent (`c("P", "F7")`). |
| `codtypproa` | `NULL` | Code(s) de typologie du vendeur et de l’acheteur ; les premiers niveaux suffisent (`c("P", "F7")`). |
| `filtre` | `NULL` | Code alphanumérique excluant des transactions particulières. |
| `segmtab` | `NULL` | Note(s) de segment du terrain à bâtir. |
| `...` |  | Paramètres d’API supplémentaires, nommés, transmis tels quels (filtres ajoutés à l’API après cette version du paquet). |
| `paginate` | `TRUE` | `FALSE` pour ne récupérer que la première page de chaque requête (aperçu rapide). |
| `output` | `"tibble"` | `"tibble"` (défaut : `tibble`, ou objet `sf` pour les fonctions geo*) ou `"list"` (enregistrements bruts, FeatureCollection pour les fonctions geo*). |

### `dv3f.geomutations()`

- Endpoint : `GET /dv3f/geomutations/`
- Renvoie : sf

| Paramètre | Défaut | Description |
|----|----|----|
| `code_insee` | `NULL` | Code(s) INSEE communaux ou d’arrondissements municipaux (vecteur de chaînes, sans limite de nombre). Les codes sont regroupés par lots de 10 d’un même département, comme l’exige l’API, et les lots sont interrogés en parallèle. |
| `lon_lat` | `NULL` | Point `c(longitude, latitude)` contenu dans les objets renvoyés. |
| `in_bbox` | `NULL` | Emprise `c(lon_min, lat_min, lon_max, lat_max)` en degrés (WGS84). Une emprise plus grande que la limite de l’endpoint (0,02° pour les Fichiers fonciers, DVF+ et DV3F, 1° pour Cartofriches) est découpée en tuiles, dans la limite de `MAX_TILES` (voir [`configure()`](https://rcadot.github.io/r.apifoncier/reference/configure.md)). |
| `fields` | `NULL` | `"all"` pour obtenir tous les champs, sinon une sélection. |
| `anneemut` | `NULL` | Année de mutation (2010 ou après). |
| `anneemut_min` | `NULL` | Années de mutation minimale et maximale. |
| `anneemut_max` | `NULL` | Années de mutation minimale et maximale. |
| `codtypbien` | `NULL` | Code(s) de typologie de bien ; les premiers niveaux suffisent (`c("11", "121")`). |
| `idnatmut` | `NULL` | Code(s) de nature de mutation (`c(1, 2)`). |
| `sbati_min` | `NULL` | Surface bâtie vendue minimale et maximale (m²). |
| `sbati_max` | `NULL` | Surface bâtie vendue minimale et maximale (m²). |
| `sterr_min` | `NULL` | Surface de terrain vendue minimale et maximale (m²). |
| `sterr_max` | `NULL` | Surface de terrain vendue minimale et maximale (m²). |
| `valeurfonc_min` | `NULL` | Valeur foncière minimale et maximale (€). |
| `valeurfonc_max` | `NULL` | Valeur foncière minimale et maximale (€). |
| `vefa` | `NULL` | Vente en l’état futur d’achèvement (`TRUE` ou `FALSE`). |
| `codtypprov` | `NULL` | Code(s) de typologie du vendeur et de l’acheteur ; les premiers niveaux suffisent (`c("P", "F7")`). |
| `codtypproa` | `NULL` | Code(s) de typologie du vendeur et de l’acheteur ; les premiers niveaux suffisent (`c("P", "F7")`). |
| `filtre` | `NULL` | Code alphanumérique excluant des transactions particulières. |
| `segmtab` | `NULL` | Note(s) de segment du terrain à bâtir. |
| `...` |  | Paramètres d’API supplémentaires, nommés, transmis tels quels (filtres ajoutés à l’API après cette version du paquet). |
| `paginate` | `TRUE` | `FALSE` pour ne récupérer que la première page de chaque requête (aperçu rapide). |
| `output` | `"tibble"` | `"tibble"` (défaut : `tibble`, ou objet `sf` pour les fonctions geo*) ou `"list"` (enregistrements bruts, FeatureCollection pour les fonctions geo*). |

### `dv3f.mutation()`

- Endpoint : `GET /dv3f/mutations/{idmutation}/`
- Renvoie : tibble d’une ligne

| Paramètre    | Défaut | Description                 |
|--------------|--------|-----------------------------|
| `idmutation` | requis | Identifiant de la mutation. |

## Fichiers fonciers

Accès : restreint (jeton).

### `ff.parcelles()`

- Endpoint : `GET /ff/parcelles/`
- Renvoie : tibble

| Paramètre | Défaut | Description |
|----|----|----|
| `code_insee` | `NULL` | Code(s) INSEE communaux ou d’arrondissements municipaux (vecteur de chaînes, sans limite de nombre). Les codes sont regroupés par lots de 10 d’un même département, comme l’exige l’API, et les lots sont interrogés en parallèle. |
| `lon_lat` | `NULL` | Point `c(longitude, latitude)` contenu dans les objets renvoyés. |
| `in_bbox` | `NULL` | Emprise `c(lon_min, lat_min, lon_max, lat_max)` en degrés (WGS84). Une emprise plus grande que la limite de l’endpoint (0,02° pour les Fichiers fonciers, DVF+ et DV3F, 1° pour Cartofriches) est découpée en tuiles, dans la limite de `MAX_TILES` (voir [`configure()`](https://rcadot.github.io/r.apifoncier/reference/configure.md)). |
| `fields` | `NULL` | `"all"` pour obtenir tous les champs, sinon une sélection. |
| `ordering` | `NULL` | Champ(s) de tri, préfixé(s) de `-` pour un ordre décroissant. |
| `catpro3` | `NULL` | Code(s) de catégorie de propriétaire ; les premiers niveaux suffisent (`c("P", "F2", "A2c")`). |
| `ctpdl` | `NULL` | Type de pdl (type de copropriété). |
| `dcntarti_min` | `NULL` | Surface artificialisée de la parcelle (m²). |
| `dcntarti_max` | `NULL` | Surface artificialisée de la parcelle (m²). |
| `dcntnaf_min` | `NULL` | Surface naturelle, agricole ou forestière de la parcelle (m²). |
| `dcntnaf_max` | `NULL` | Surface naturelle, agricole ou forestière de la parcelle (m²). |
| `dcntpa_min` | `NULL` | Surface de la parcelle (m²). |
| `dcntpa_max` | `NULL` | Surface de la parcelle (m²). |
| `idcomtxt` | `NULL` | Chaîne contenue dans le libellé de la commune. |
| `idpar` | `NULL` | Identifiant(s) de parcelle (filtre ; un paramètre de localisation reste nécessaire). |
| `jannatmin_min` | `NULL` | Année de construction du local le plus ancien. |
| `jannatmin_max` | `NULL` | Année de construction du local le plus ancien. |
| `nlocal_min` | `NULL` | Nombre de locaux sur la parcelle. |
| `nlocal_max` | `NULL` | Nombre de locaux sur la parcelle. |
| `nlogh_min` | `NULL` | Nombre de logements sur la parcelle. |
| `nlogh_max` | `NULL` | Nombre de logements sur la parcelle. |
| `slocal_min` | `NULL` | Surface des parties d’évaluation (m²). |
| `slocal_max` | `NULL` | Surface des parties d’évaluation (m²). |
| `sprincp_min` | `NULL` | Surface des pièces principales professionnelles (m²). |
| `sprincp_max` | `NULL` | Surface des pièces principales professionnelles (m²). |
| `stoth_min` | `NULL` | Surface des pièces d’habitation (m²). |
| `stoth_max` | `NULL` | Surface des pièces d’habitation (m²). |
| `...` |  | Paramètres d’API supplémentaires, nommés, transmis tels quels (filtres ajoutés à l’API après cette version du paquet). |
| `paginate` | `TRUE` | `FALSE` pour ne récupérer que la première page de chaque requête (aperçu rapide). |
| `output` | `"tibble"` | `"tibble"` (défaut : `tibble`, ou objet `sf` pour les fonctions geo*) ou `"list"` (enregistrements bruts, FeatureCollection pour les fonctions geo*). |

### `ff.geoparcelles()`

- Endpoint : `GET /ff/geoparcelles/`
- Renvoie : sf

| Paramètre | Défaut | Description |
|----|----|----|
| `code_insee` | `NULL` | Code(s) INSEE communaux ou d’arrondissements municipaux (vecteur de chaînes, sans limite de nombre). Les codes sont regroupés par lots de 10 d’un même département, comme l’exige l’API, et les lots sont interrogés en parallèle. |
| `lon_lat` | `NULL` | Point `c(longitude, latitude)` contenu dans les objets renvoyés. |
| `in_bbox` | `NULL` | Emprise `c(lon_min, lat_min, lon_max, lat_max)` en degrés (WGS84). Une emprise plus grande que la limite de l’endpoint (0,02° pour les Fichiers fonciers, DVF+ et DV3F, 1° pour Cartofriches) est découpée en tuiles, dans la limite de `MAX_TILES` (voir [`configure()`](https://rcadot.github.io/r.apifoncier/reference/configure.md)). |
| `fields` | `NULL` | `"all"` pour obtenir tous les champs, sinon une sélection. |
| `catpro3` | `NULL` | Code(s) de catégorie de propriétaire ; les premiers niveaux suffisent (`c("P", "F2", "A2c")`). |
| `ctpdl` | `NULL` | Type de pdl (type de copropriété). |
| `dcntarti_min` | `NULL` | Surface artificialisée de la parcelle (m²). |
| `dcntarti_max` | `NULL` | Surface artificialisée de la parcelle (m²). |
| `dcntnaf_min` | `NULL` | Surface naturelle, agricole ou forestière de la parcelle (m²). |
| `dcntnaf_max` | `NULL` | Surface naturelle, agricole ou forestière de la parcelle (m²). |
| `dcntpa_min` | `NULL` | Surface de la parcelle (m²). |
| `dcntpa_max` | `NULL` | Surface de la parcelle (m²). |
| `idcomtxt` | `NULL` | Chaîne contenue dans le libellé de la commune. |
| `idpar` | `NULL` | Identifiant(s) de parcelle (filtre ; un paramètre de localisation reste nécessaire). |
| `jannatmin_min` | `NULL` | Année de construction du local le plus ancien. |
| `jannatmin_max` | `NULL` | Année de construction du local le plus ancien. |
| `nlocal_min` | `NULL` | Nombre de locaux sur la parcelle. |
| `nlocal_max` | `NULL` | Nombre de locaux sur la parcelle. |
| `nlogh_min` | `NULL` | Nombre de logements sur la parcelle. |
| `nlogh_max` | `NULL` | Nombre de logements sur la parcelle. |
| `slocal_min` | `NULL` | Surface des parties d’évaluation (m²). |
| `slocal_max` | `NULL` | Surface des parties d’évaluation (m²). |
| `sprincp_min` | `NULL` | Surface des pièces principales professionnelles (m²). |
| `sprincp_max` | `NULL` | Surface des pièces principales professionnelles (m²). |
| `stoth_min` | `NULL` | Surface des pièces d’habitation (m²). |
| `stoth_max` | `NULL` | Surface des pièces d’habitation (m²). |
| `...` |  | Paramètres d’API supplémentaires, nommés, transmis tels quels (filtres ajoutés à l’API après cette version du paquet). |
| `paginate` | `TRUE` | `FALSE` pour ne récupérer que la première page de chaque requête (aperçu rapide). |
| `output` | `"tibble"` | `"tibble"` (défaut : `tibble`, ou objet `sf` pour les fonctions geo*) ou `"list"` (enregistrements bruts, FeatureCollection pour les fonctions geo*). |

### `ff.parcelle()`

- Endpoint : `GET /ff/parcelles/{idpar}/`
- Renvoie : tibble d’une ligne

| Paramètre | Défaut | Description                                 |
|-----------|--------|---------------------------------------------|
| `idpar`   | requis | Identifiant de la parcelle (14 caractères). |

### `ff.tups()`

- Endpoint : `GET /ff/tups/`
- Renvoie : tibble

| Paramètre | Défaut | Description |
|----|----|----|
| `code_insee` | `NULL` | Code(s) INSEE communaux ou d’arrondissements municipaux (vecteur de chaînes, sans limite de nombre). Les codes sont regroupés par lots de 10 d’un même département, comme l’exige l’API, et les lots sont interrogés en parallèle. |
| `lon_lat` | `NULL` | Point `c(longitude, latitude)` contenu dans les objets renvoyés. |
| `in_bbox` | `NULL` | Emprise `c(lon_min, lat_min, lon_max, lat_max)` en degrés (WGS84). Une emprise plus grande que la limite de l’endpoint (0,02° pour les Fichiers fonciers, DVF+ et DV3F, 1° pour Cartofriches) est découpée en tuiles, dans la limite de `MAX_TILES` (voir [`configure()`](https://rcadot.github.io/r.apifoncier/reference/configure.md)). |
| `fields` | `NULL` | `"all"` pour obtenir tous les champs, sinon une sélection. |
| `ordering` | `NULL` | Champ(s) de tri, préfixé(s) de `-` pour un ordre décroissant. |
| `catpro3` | `NULL` | Code(s) de catégorie de propriétaire ; les premiers niveaux suffisent (`c("P", "F2", "A2c")`). |
| `idtup` | `NULL` | Identifiant(s) de TUP (filtre). |
| `typetup` | `NULL` | Type de l’entité : `"SIMPLE"`, `"PDLMP"` ou `"UF"`. |
| `...` |  | Paramètres d’API supplémentaires, nommés, transmis tels quels (filtres ajoutés à l’API après cette version du paquet). |
| `paginate` | `TRUE` | `FALSE` pour ne récupérer que la première page de chaque requête (aperçu rapide). |
| `output` | `"tibble"` | `"tibble"` (défaut : `tibble`, ou objet `sf` pour les fonctions geo*) ou `"list"` (enregistrements bruts, FeatureCollection pour les fonctions geo*). |

### `ff.geotups()`

- Endpoint : `GET /ff/geotups/`
- Renvoie : sf

| Paramètre | Défaut | Description |
|----|----|----|
| `code_insee` | `NULL` | Code(s) INSEE communaux ou d’arrondissements municipaux (vecteur de chaînes, sans limite de nombre). Les codes sont regroupés par lots de 10 d’un même département, comme l’exige l’API, et les lots sont interrogés en parallèle. |
| `lon_lat` | `NULL` | Point `c(longitude, latitude)` contenu dans les objets renvoyés. |
| `in_bbox` | `NULL` | Emprise `c(lon_min, lat_min, lon_max, lat_max)` en degrés (WGS84). Une emprise plus grande que la limite de l’endpoint (0,02° pour les Fichiers fonciers, DVF+ et DV3F, 1° pour Cartofriches) est découpée en tuiles, dans la limite de `MAX_TILES` (voir [`configure()`](https://rcadot.github.io/r.apifoncier/reference/configure.md)). |
| `fields` | `NULL` | `"all"` pour obtenir tous les champs, sinon une sélection. |
| `catpro3` | `NULL` | Code(s) de catégorie de propriétaire ; les premiers niveaux suffisent (`c("P", "F2", "A2c")`). |
| `idtup` | `NULL` | Identifiant(s) de TUP (filtre). |
| `typetup` | `NULL` | Type de l’entité : `"SIMPLE"`, `"PDLMP"` ou `"UF"`. |
| `...` |  | Paramètres d’API supplémentaires, nommés, transmis tels quels (filtres ajoutés à l’API après cette version du paquet). |
| `paginate` | `TRUE` | `FALSE` pour ne récupérer que la première page de chaque requête (aperçu rapide). |
| `output` | `"tibble"` | `"tibble"` (défaut : `tibble`, ou objet `sf` pour les fonctions geo*) ou `"list"` (enregistrements bruts, FeatureCollection pour les fonctions geo*). |

### `ff.tup()`

- Endpoint : `GET /ff/tups/{idtup}/`
- Renvoie : tibble d’une ligne

| Paramètre | Défaut | Description            |
|-----------|--------|------------------------|
| `idtup`   | requis | Identifiant de la TUP. |

### `ff.locaux()`

- Endpoint : `GET /ff/locaux/`
- Renvoie : tibble

| Paramètre | Défaut | Description |
|----|----|----|
| `code_insee` | `NULL` | Code(s) INSEE communaux ou d’arrondissements municipaux (vecteur de chaînes, sans limite de nombre). Les codes sont regroupés par lots de 10 d’un même département, comme l’exige l’API, et les lots sont interrogés en parallèle. |
| `fields` | `NULL` | `"all"` pour obtenir tous les champs, sinon une sélection. |
| `ordering` | `NULL` | Champ(s) de tri, préfixé(s) de `-` pour un ordre décroissant. |
| `catpro3` | `NULL` | Code(s) de catégorie de propriétaire ; les premiers niveaux suffisent (`c("P", "F2", "A2c")`). |
| `dteloc` | `NULL` | Type(s) de local (`c(1, 2)` : maisons et appartements). |
| `idpar` | `NULL` | Identifiant de parcelle. |
| `idprocpte` | `NULL` | Identifiant de compte communal. |
| `idsec` | `NULL` | Identifiant de section cadastrale. |
| `locprop` | `NULL` | Localisation généralisée du propriétaire. |
| `loghlls` | `NULL` | Logement social repéré par exonération. |
| `proba_rprs` | `NULL` | Probabilité de résidence principale ou secondaire (`c("AC", "NO")`). |
| `slocal_min` | `NULL` | Surface des parties d’évaluation (m²). |
| `slocal_max` | `NULL` | Surface des parties d’évaluation (m²). |
| `typeact` | `NULL` | Code(s) de catégorie de local d’activité ; les premiers niveaux suffisent (`c("MAG", "SPE3")`). |
| `...` |  | Paramètres d’API supplémentaires, nommés, transmis tels quels (filtres ajoutés à l’API après cette version du paquet). |
| `paginate` | `TRUE` | `FALSE` pour ne récupérer que la première page de chaque requête (aperçu rapide). |
| `output` | `"tibble"` | `"tibble"` (défaut : `tibble`, ou objet `sf` pour les fonctions geo*) ou `"list"` (enregistrements bruts, FeatureCollection pour les fonctions geo*). |

### `ff.local()`

- Endpoint : `GET /ff/locaux/{idlocal}/`
- Renvoie : tibble d’une ligne

| Paramètre | Défaut | Description           |
|-----------|--------|-----------------------|
| `idlocal` | requis | Identifiant du local. |

### `ff.proprios()`

- Endpoint : `GET /ff/proprios/`
- Renvoie : tibble

| Paramètre | Défaut | Description |
|----|----|----|
| `code_insee` | `NULL` | Code(s) INSEE communaux ou d’arrondissements municipaux (vecteur de chaînes, sans limite de nombre). Les codes sont regroupés par lots de 10 d’un même département, comme l’exige l’API, et les lots sont interrogés en parallèle. |
| `fields` | `NULL` | `"all"` pour obtenir tous les champs, sinon une sélection. |
| `ordering` | `NULL` | Champ(s) de tri, préfixé(s) de `-` pour un ordre décroissant. |
| `catpro3` | `NULL` | Code(s) de catégorie de propriétaire ; les premiers niveaux suffisent (`c("P", "F2", "A2c")`). |
| `ccodro` | `NULL` | Code(s) du droit réel ou particulier (`c("A", "B")`). |
| `gtoper` | `NULL` | Indicateur de personne physique ou morale. |
| `idprocpte` | `NULL` | Identifiant de compte communal. |
| `locprop` | `NULL` | Localisation généralisée du propriétaire. |
| `typedroit` | `NULL` | Type de droit : propriétaire ou gestionnaire. |
| `...` |  | Paramètres d’API supplémentaires, nommés, transmis tels quels (filtres ajoutés à l’API après cette version du paquet). |
| `paginate` | `TRUE` | `FALSE` pour ne récupérer que la première page de chaque requête (aperçu rapide). |
| `output` | `"tibble"` | `"tibble"` (défaut : `tibble`, ou objet `sf` pour les fonctions geo*) ou `"list"` (enregistrements bruts, FeatureCollection pour les fonctions geo*). |

### `ff.proprio()`

- Endpoint : `GET /ff/proprios/{idprodroit}/`
- Renvoie : tibble d’une ligne

| Paramètre    | Défaut | Description                        |
|--------------|--------|------------------------------------|
| `idprodroit` | requis | Identifiant du droit de propriété. |

## Consommation d’espaces

Accès : libre.

### `conso_enaf.communes()`

- Endpoint : `GET /indicateurs/conso_espace/communes/{code_insee}/`
- Renvoie : tibble

| Paramètre | Défaut | Description |
|----|----|----|
| `code_insee` | requis | Code(s) INSEE communaux ou d’arrondissements municipaux (vecteur de chaînes, sans limite de nombre). Les codes sont regroupés par lots de 10 d’un même département, comme l’exige l’API, et les lots sont interrogés en parallèle. |
| `annee_min` | `NULL` | Années minimale et maximale (incluses). |
| `annee_max` | `NULL` | Années minimale et maximale (incluses). |
| `ordering` | `NULL` | Champ(s) de tri, préfixé(s) de `-` pour un ordre décroissant. |
| `annee` | `NULL` | Année. Pour les indicateurs triennaux, année centrale de la période de trois ans (2021 = ventes de 2020 à 2022). |
| `...` |  | Paramètres d’API supplémentaires, nommés, transmis tels quels (filtres ajoutés à l’API après cette version du paquet). |
| `paginate` | `TRUE` | `FALSE` pour ne récupérer que la première page de chaque requête (aperçu rapide). |
| `output` | `"tibble"` | `"tibble"` (défaut : `tibble`, ou objet `sf` pour les fonctions geo*) ou `"list"` (enregistrements bruts, FeatureCollection pour les fonctions geo*). |

### `conso_enaf.departements()`

- Endpoint : `GET /indicateurs/conso_espace/departements/{coddep}/`
- Renvoie : tibble

| Paramètre | Défaut | Description |
|----|----|----|
| `coddep` | requis | Code(s) INSEE départementaux (vecteur de chaînes). |
| `annee_min` | `NULL` | Années minimale et maximale (incluses). |
| `annee_max` | `NULL` | Années minimale et maximale (incluses). |
| `ordering` | `NULL` | Champ(s) de tri, préfixé(s) de `-` pour un ordre décroissant. |
| `annee` | `NULL` | Année. Pour les indicateurs triennaux, année centrale de la période de trois ans (2021 = ventes de 2020 à 2022). |
| `...` |  | Paramètres d’API supplémentaires, nommés, transmis tels quels (filtres ajoutés à l’API après cette version du paquet). |
| `paginate` | `TRUE` | `FALSE` pour ne récupérer que la première page de chaque requête (aperçu rapide). |
| `output` | `"tibble"` | `"tibble"` (défaut : `tibble`, ou objet `sf` pour les fonctions geo*) ou `"list"` (enregistrements bruts, FeatureCollection pour les fonctions geo*). |

## Marché immobilier

Accès : libre.

### `marche.prix_volume()`

- Endpoint : `GET /indicateurs/dv3f/prix/{periode}/`
- Renvoie : tibble

| Paramètre | Défaut | Description |
|----|----|----|
| `echelle` | requis | Échelle géographique parmi `"communes"`, `"epci"`, `"aav"`, `"departements"`, `"regions"` et `"france"`. |
| `code` | requis | Code(s) des territoires (INSEE, SIREN pour les EPCI, code AAV ; `"90010"` pour la France selon la documentation de l’API). |
| `periode` | `"annuel"` | `"annuel"` (défaut) ou `"triennal"`. |
| `annee` | `NULL` | Année. Pour les indicateurs triennaux, année centrale de la période de trois ans (2021 = ventes de 2020 à 2022). |
| `ordering` | `NULL` | Champ(s) de tri, préfixé(s) de `-` pour un ordre décroissant. |
| `fields` | `NULL` | `"all"` pour obtenir tous les champs, sinon une sélection. |
| `...` |  | Paramètres d’API supplémentaires, nommés, transmis tels quels (filtres ajoutés à l’API après cette version du paquet). |
| `paginate` | `TRUE` | `FALSE` pour ne récupérer que la première page de chaque requête (aperçu rapide). |
| `output` | `"tibble"` | `"tibble"` (défaut : `tibble`, ou objet `sf` pour les fonctions geo*) ou `"list"` (enregistrements bruts, FeatureCollection pour les fonctions geo*). |

### `marche.activite()`

- Endpoint : `GET /indicateurs/dv3f/activite/`
- Renvoie : tibble

| Paramètre | Défaut | Description |
|----|----|----|
| `echelle` | requis | Échelle géographique parmi `"communes"`, `"epci"`, `"aav"`, `"departements"`, `"regions"` et `"france"`. |
| `code` | requis | Code(s) des territoires (INSEE, SIREN pour les EPCI, code AAV ; `"90010"` pour la France selon la documentation de l’API). |
| `annee` | `NULL` | Année. Pour les indicateurs triennaux, année centrale de la période de trois ans (2021 = ventes de 2020 à 2022). |
| `ordering` | `NULL` | Champ(s) de tri, préfixé(s) de `-` pour un ordre décroissant. |
| `...` |  | Paramètres d’API supplémentaires, nommés, transmis tels quels (filtres ajoutés à l’API après cette version du paquet). |
| `paginate` | `TRUE` | `FALSE` pour ne récupérer que la première page de chaque requête (aperçu rapide). |
| `output` | `"tibble"` | `"tibble"` (défaut : `tibble`, ou objet `sf` pour les fonctions geo*) ou `"list"` (enregistrements bruts, FeatureCollection pour les fonctions geo*). |

### `marche.accessibilite()`

- Endpoint : `GET /indicateurs/dv3f/accessibilite/`
- Renvoie : tibble

| Paramètre | Défaut | Description |
|----|----|----|
| `code` | requis | Code(s) des aires d’attraction des villes (`"001"` pour Paris). |
| `annee` | `NULL` | Année. Pour les indicateurs triennaux, année centrale de la période de trois ans (2021 = ventes de 2020 à 2022). |
| `ordering` | `NULL` | Champ(s) de tri, préfixé(s) de `-` pour un ordre décroissant. |
| `...` |  | Paramètres d’API supplémentaires, nommés, transmis tels quels (filtres ajoutés à l’API après cette version du paquet). |
| `paginate` | `TRUE` | `FALSE` pour ne récupérer que la première page de chaque requête (aperçu rapide). |
| `output` | `"tibble"` | `"tibble"` (défaut : `tibble`, ou objet `sf` pour les fonctions geo*) ou `"list"` (enregistrements bruts, FeatureCollection pour les fonctions geo*). |

### `marche.valorisation()`

- Endpoint : `GET /indicateurs/dv3f/valorisation/{echelle}/{code}/`
- Renvoie : tibble

| Paramètre | Défaut | Description |
|----|----|----|
| `echelle` | requis | `"aav"` ou `"epci"`. |
| `code` | requis | Code(s) des AAV ou des EPCI (SIREN). |
| `annee` | `NULL` | Année. Pour les indicateurs triennaux, année centrale de la période de trois ans (2021 = ventes de 2020 à 2022). |
| `ordering` | `NULL` | Champ(s) de tri, préfixé(s) de `-` pour un ordre décroissant. |
| `...` |  | Paramètres d’API supplémentaires, nommés, transmis tels quels (filtres ajoutés à l’API après cette version du paquet). |
| `paginate` | `TRUE` | `FALSE` pour ne récupérer que la première page de chaque requête (aperçu rapide). |
| `output` | `"tibble"` | `"tibble"` (défaut : `tibble`, ou objet `sf` pour les fonctions geo*) ou `"list"` (enregistrements bruts, FeatureCollection pour les fonctions geo*). |

### `prix.communes()`

- Endpoint : `GET /indicateurs/dv3f/prix/{periode}/ (echelle=communes)`
- Renvoie : tibble

| Paramètre | Défaut | Description |
|----|----|----|
| `code_insee` | requis | Code(s) des communes, EPCI, AAV ou régions. |
| `periode` | `"annuel"` | `"annuel"` (défaut) ou `"triennal"`. |
| `annee` | `NULL` | Année. Pour les indicateurs triennaux, année centrale de la période de trois ans (2021 = ventes de 2020 à 2022). |
| `ordering` | `NULL` | Champ(s) de tri, préfixé(s) de `-` pour un ordre décroissant. |
| `...` |  | Paramètres d’API supplémentaires, nommés, transmis tels quels (filtres ajoutés à l’API après cette version du paquet). |
| `paginate` | `TRUE` | `FALSE` pour ne récupérer que la première page de chaque requête (aperçu rapide). |
| `output` | `"tibble"` | `"tibble"` (défaut : `tibble`, ou objet `sf` pour les fonctions geo*) ou `"list"` (enregistrements bruts, FeatureCollection pour les fonctions geo*). |

### `prix.epci()`

- Endpoint : `GET /indicateurs/dv3f/prix/{periode}/ (echelle=epci)`
- Renvoie : tibble

| Paramètre | Défaut | Description |
|----|----|----|
| `code_insee` | requis | Code(s) des communes, EPCI, AAV ou régions. |
| `periode` | `"annuel"` | `"annuel"` (défaut) ou `"triennal"`. |
| `annee` | `NULL` | Année. Pour les indicateurs triennaux, année centrale de la période de trois ans (2021 = ventes de 2020 à 2022). |
| `ordering` | `NULL` | Champ(s) de tri, préfixé(s) de `-` pour un ordre décroissant. |
| `...` |  | Paramètres d’API supplémentaires, nommés, transmis tels quels (filtres ajoutés à l’API après cette version du paquet). |
| `paginate` | `TRUE` | `FALSE` pour ne récupérer que la première page de chaque requête (aperçu rapide). |
| `output` | `"tibble"` | `"tibble"` (défaut : `tibble`, ou objet `sf` pour les fonctions geo*) ou `"list"` (enregistrements bruts, FeatureCollection pour les fonctions geo*). |

### `prix.aav()`

- Endpoint : `GET /indicateurs/dv3f/prix/{periode}/ (echelle=aav)`
- Renvoie : tibble

| Paramètre | Défaut | Description |
|----|----|----|
| `code_insee` | requis | Code(s) des communes, EPCI, AAV ou régions. |
| `periode` | `"annuel"` | `"annuel"` (défaut) ou `"triennal"`. |
| `annee` | `NULL` | Année. Pour les indicateurs triennaux, année centrale de la période de trois ans (2021 = ventes de 2020 à 2022). |
| `ordering` | `NULL` | Champ(s) de tri, préfixé(s) de `-` pour un ordre décroissant. |
| `...` |  | Paramètres d’API supplémentaires, nommés, transmis tels quels (filtres ajoutés à l’API après cette version du paquet). |
| `paginate` | `TRUE` | `FALSE` pour ne récupérer que la première page de chaque requête (aperçu rapide). |
| `output` | `"tibble"` | `"tibble"` (défaut : `tibble`, ou objet `sf` pour les fonctions geo*) ou `"list"` (enregistrements bruts, FeatureCollection pour les fonctions geo*). |

### `prix.departements()`

- Endpoint :
  `GET /indicateurs/dv3f/prix/{periode}/ (echelle=departements)`
- Renvoie : tibble

| Paramètre | Défaut | Description |
|----|----|----|
| `coddep` | requis | Code(s) des départements. |
| `periode` | `"annuel"` | `"annuel"` (défaut) ou `"triennal"`. |
| `annee` | `NULL` | Année. Pour les indicateurs triennaux, année centrale de la période de trois ans (2021 = ventes de 2020 à 2022). |
| `ordering` | `NULL` | Champ(s) de tri, préfixé(s) de `-` pour un ordre décroissant. |
| `...` |  | Paramètres d’API supplémentaires, nommés, transmis tels quels (filtres ajoutés à l’API après cette version du paquet). |
| `paginate` | `TRUE` | `FALSE` pour ne récupérer que la première page de chaque requête (aperçu rapide). |
| `output` | `"tibble"` | `"tibble"` (défaut : `tibble`, ou objet `sf` pour les fonctions geo*) ou `"list"` (enregistrements bruts, FeatureCollection pour les fonctions geo*). |

### `prix.regions()`

- Endpoint : `GET /indicateurs/dv3f/prix/{periode}/ (echelle=regions)`
- Renvoie : tibble

| Paramètre | Défaut | Description |
|----|----|----|
| `code_insee` | requis | Code(s) des communes, EPCI, AAV ou régions. |
| `periode` | `"annuel"` | `"annuel"` (défaut) ou `"triennal"`. |
| `annee` | `NULL` | Année. Pour les indicateurs triennaux, année centrale de la période de trois ans (2021 = ventes de 2020 à 2022). |
| `ordering` | `NULL` | Champ(s) de tri, préfixé(s) de `-` pour un ordre décroissant. |
| `...` |  | Paramètres d’API supplémentaires, nommés, transmis tels quels (filtres ajoutés à l’API après cette version du paquet). |
| `paginate` | `TRUE` | `FALSE` pour ne récupérer que la première page de chaque requête (aperçu rapide). |
| `output` | `"tibble"` | `"tibble"` (défaut : `tibble`, ou objet `sf` pour les fonctions geo*) ou `"list"` (enregistrements bruts, FeatureCollection pour les fonctions geo*). |

## Métadonnées et accès générique

Accès : libre.

### `metadonnees.versions()`

- Endpoint : `GET /metadonnees/version/`
- Renvoie : tibble

| Paramètre | Défaut | Description |
|-----------|--------|-------------|

### `apifoncier_get()`

- Endpoint : `GET tout endpoint`
- Renvoie : tibble, sf ou liste

| Paramètre | Défaut | Description |
|----|----|----|
| `endpoint` | requis | Chemin de l’endpoint, par exemple `"/cartofriches/friches/"`. |
| `...` |  | Paramètres de la requête, nommés. `lon_lat`, `in_bbox`, `code_insee`, `code` et `coddep` sont traités comme paramètres de localisation (voir apifoncier-params). |
| `geo` | `FALSE` | `TRUE` pour un endpoint GeoJSON (renvoie un objet `sf`). |
| `use_token` | `FALSE` | `TRUE` pour un endpoint à accès restreint. |
| `path_code` | `FALSE` | `TRUE` si le code géographique fait partie du chemin (/indicateurs/conso_espace/communes/`/).` |
| `max_bbox` | `BBOX_MAX_DEFAULT` | Côté maximal d’une requête `in_bbox` en degrés ; une emprise plus grande est découpée en tuiles (`NULL` : jamais). |
| `paginate` | `TRUE` | `FALSE` pour ne récupérer que la première page de chaque requête (aperçu rapide). |
| `output` | `"tibble"` | `"tibble"` (défaut : `tibble`, ou objet `sf` pour les fonctions geo*) ou `"list"` (enregistrements bruts, FeatureCollection pour les fonctions geo*). |

## Champs des indicateurs de consommation d’espaces

Surfaces en m², flux de l’année `annee` (du 1er janvier `annee` au 1er
janvier suivant). `naf_arti` est le total ; les champs `conso_*` en sont
le détail par destination et ne s’y ajoutent pas.

| Champ | Type | Description |
|----|----|----|
| `annee` | entier | Année du flux |
| `idcom` | texte | Code INSEE de la commune ([`conso_enaf.communes()`](https://rcadot.github.io/r.apifoncier/reference/conso_enaf.communes.md)) |
| `idcomtxt` | texte | Nom de la commune ([`conso_enaf.communes()`](https://rcadot.github.io/r.apifoncier/reference/conso_enaf.communes.md)) |
| `iddep` | texte | Code du département ([`conso_enaf.departements()`](https://rcadot.github.io/r.apifoncier/reference/conso_enaf.communes.md)) |
| `naf_arti` | entier | Consommation totale d’espaces NAF (m²) |
| `conso_hab` | entier | dont destination habitat (m²) |
| `conso_act` | entier | dont destination activité (m²) |
| `conso_mix` | entier | dont destination mixte (m²) |
| `conso_infra` | entier | dont infrastructures (m²) |
| `conso_inc` | entier | dont destination inconnue (m², peut être négatif) |

## Champs de `metadonnees.versions()`

| Champ              | Type  | Description                               |
|--------------------|-------|-------------------------------------------|
| `data`             | texte | Source de données                         |
| `version`          | texte | Millésime ou version servi par l’API      |
| `doc_url`          | texte | Lien vers la documentation (souvent vide) |
| `api_url_endpoint` | texte | Préfixe des endpoints de la source        |
| `access`           | texte | `open` (libre) ou `restricted` (jeton)    |
