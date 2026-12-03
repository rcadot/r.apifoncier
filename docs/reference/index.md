# Index du paquet

## Consommation d’espaces

Indicateurs annuels de consommation d’espaces naturels, agricoles et
forestiers.

- [`conso_enaf.communes()`](https://rcadot.github.io/r.apifoncier/reference/conso_enaf.communes.md)
  [`conso_enaf.departements()`](https://rcadot.github.io/r.apifoncier/reference/conso_enaf.communes.md)
  : Consommation d'espaces naturels, agricoles et forestiers

## Marché immobilier

Indicateurs de prix, de volume, d’activité, d’accessibilité et de
valorisation issus de DV3F.

- [`marche.accessibilite()`](https://rcadot.github.io/r.apifoncier/reference/marche.accessibilite.md)
  : Indicateurs d'accessibilité financière
- [`marche.activite()`](https://rcadot.github.io/r.apifoncier/reference/marche.activite.md)
  : Indicateurs d'activité du marché immobilier
- [`marche.prix_volume()`](https://rcadot.github.io/r.apifoncier/reference/marche.prix_volume.md)
  : Indicateurs de prix et de volume des ventes
- [`marche.valorisation()`](https://rcadot.github.io/r.apifoncier/reference/marche.valorisation.md)
  : Indicateurs de valorisation du parc
- [`prix.communes()`](https://rcadot.github.io/r.apifoncier/reference/prix.communes.md)
  [`prix.epci()`](https://rcadot.github.io/r.apifoncier/reference/prix.communes.md)
  [`prix.aav()`](https://rcadot.github.io/r.apifoncier/reference/prix.communes.md)
  [`prix.departements()`](https://rcadot.github.io/r.apifoncier/reference/prix.communes.md)
  [`prix.regions()`](https://rcadot.github.io/r.apifoncier/reference/prix.communes.md)
  : Indicateurs de prix par échelle géographique

## DVF+ open data

Mutations DVF+ en accès libre.

- [`dvf.mutation()`](https://rcadot.github.io/r.apifoncier/reference/dvf.mutation.md)
  : Détail d'une mutation DVF+ open data
- [`dvf.mutations()`](https://rcadot.github.io/r.apifoncier/reference/dvf.mutations.md)
  [`dvf.geomutations()`](https://rcadot.github.io/r.apifoncier/reference/dvf.mutations.md)
  : Mutations DVF+ open data

## Cartofriches

Friches recensées par Cartofriches.

- [`cartofriches.friche()`](https://rcadot.github.io/r.apifoncier/reference/cartofriches.friche.md)
  : Détail d'une friche
- [`cartofriches.friches()`](https://rcadot.github.io/r.apifoncier/reference/cartofriches.friches.md)
  [`cartofriches.geofriches()`](https://rcadot.github.io/r.apifoncier/reference/cartofriches.friches.md)
  : Friches de Cartofriches

## DV3F

Mutations DV3F (accès restreint).

- [`dv3f.mutation()`](https://rcadot.github.io/r.apifoncier/reference/dv3f.mutation.md)
  : Détail d'une mutation DV3F
- [`dv3f.mutations()`](https://rcadot.github.io/r.apifoncier/reference/dv3f.mutations.md)
  [`dv3f.geomutations()`](https://rcadot.github.io/r.apifoncier/reference/dv3f.mutations.md)
  : Mutations DV3F

## Fichiers fonciers

Parcelles, unités foncières, locaux et droits de propriété (accès
restreint).

- [`ff.local()`](https://rcadot.github.io/r.apifoncier/reference/ff.local.md)
  : Détail d'un local des Fichiers fonciers
- [`ff.locaux()`](https://rcadot.github.io/r.apifoncier/reference/ff.locaux.md)
  : Locaux des Fichiers fonciers
- [`ff.parcelle()`](https://rcadot.github.io/r.apifoncier/reference/ff.parcelle.md)
  : Détail d'une parcelle des Fichiers fonciers
- [`ff.parcelles()`](https://rcadot.github.io/r.apifoncier/reference/ff.parcelles.md)
  [`ff.geoparcelles()`](https://rcadot.github.io/r.apifoncier/reference/ff.parcelles.md)
  : Parcelles des Fichiers fonciers
- [`ff.proprio()`](https://rcadot.github.io/r.apifoncier/reference/ff.proprio.md)
  : Détail d'un droit de propriété des Fichiers fonciers
- [`ff.proprios()`](https://rcadot.github.io/r.apifoncier/reference/ff.proprios.md)
  : Droits de propriété des Fichiers fonciers
- [`ff.tup()`](https://rcadot.github.io/r.apifoncier/reference/ff.tup.md)
  : Détail d'une unité foncière (TUP)
- [`ff.tups()`](https://rcadot.github.io/r.apifoncier/reference/ff.tups.md)
  [`ff.geotups()`](https://rcadot.github.io/r.apifoncier/reference/ff.tups.md)
  : Unités foncières (TUP) des Fichiers fonciers

## Accès générique et métadonnées

- [`apifoncier_get()`](https://rcadot.github.io/r.apifoncier/reference/apifoncier_get.md)
  : Interroger librement un endpoint de l'API
- [`metadonnees.versions()`](https://rcadot.github.io/r.apifoncier/reference/metadonnees.versions.md)
  : Millésimes des données servies par l'API

## Configuration

Jeton, proxy, parallélisme, nouvelles tentatives et cache.

- [`configure()`](https://rcadot.github.io/r.apifoncier/reference/configure.md)
  : Configurer le paquet
- [`get_config()`](https://rcadot.github.io/r.apifoncier/reference/get_config.md)
  : Lire la configuration courante
- [`reset()`](https://rcadot.github.io/r.apifoncier/reference/reset.md)
  : Rétablir la configuration par défaut
- [`clear_cache()`](https://rcadot.github.io/r.apifoncier/reference/clear_cache.md)
  : Vider le cache disque

## Interne

- [`apifoncier`](https://rcadot.github.io/r.apifoncier/reference/apifoncier-package.md)
  [`apifoncier-package`](https://rcadot.github.io/r.apifoncier/reference/apifoncier-package.md)
  : apifoncier : client R de l'API Données foncières du Cerema
- [`apifoncier-params`](https://rcadot.github.io/r.apifoncier/reference/apifoncier-params.md)
  : Paramètres communs aux fonctions de l'API
- [`mutations-params`](https://rcadot.github.io/r.apifoncier/reference/mutations-params.md)
  : Paramètres communs aux mutations DVF+ et DV3F
- [`indicateurs-params`](https://rcadot.github.io/r.apifoncier/reference/indicateurs-params.md)
  : Paramètres communs aux indicateurs
- [`` `%>%` ``](https://rcadot.github.io/r.apifoncier/reference/pipe.md)
  : Opérateur pipe
