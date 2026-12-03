# apifoncier

`apifoncier` interroge depuis R l’[API Données
foncières](https://apidf.cerema.dev/) du Cerema : Fichiers fonciers,
DV3F, DVF+ open data, Cartofriches, consommation d’espaces naturels,
agricoles et forestiers et indicateurs de marché immobilier. Les
résultats sont renvoyés sous forme de `tibble` ou d’objets `sf`.

Les pages d’un résultat, les lots de codes et les tuiles d’une emprise
sont téléchargés en parallèle : les 66 969 mutations DVF+ de Lille
arrivent en 51 secondes, contre environ cinq minutes en lecture page à
page. Les erreurs transitoires sont retentées et un cache disque peut
être activé.

> Les Fichiers fonciers et DV3F sont à accès restreint : ils nécessitent
> un jeton, délivré aux structures bénéficiaires sur
> [ConsultDF](https://consultdf.cerema.fr/consultdf/services/apidf).

## Installation

``` r

# install.packages("pak")
pak::pak("rcadot/r.apifoncier")
```

## Accès libre

``` r

library(apifoncier)

# Consommation d'espaces NAF (m²) : naf_arti est le total, conso_* son détail
conso <- conso_enaf.communes(code_insee = c("59350", "62041"), annee_min = 2011)

# Prix et volumes de ventes (DV3F)
prix <- marche.prix_volume("communes", code = c("59350", "59646"), periode = "triennal")

# Mutations DVF+ d'une commune, puis avec géométries sur une emprise
mutations <- dvf.mutations(code_insee = "59350", anneemut_min = 2020)
geomutations <- dvf.geomutations(in_bbox = c(3.05, 50.62, 3.10, 50.64))

# Friches d'un département, et avec contours sur une commune
friches <- cartofriches.friches(coddep = "59")
geofriches <- cartofriches.geofriches(code_insee = "59350")
```

## Accès restreint

Le jeton se place de préférence dans `~/.Renviron`
(`APIFONCIER_TOKEN=...`, à éditer avec `usethis::edit_r_environ()`)
plutôt qu’en clair dans un script.

``` r

configure(TOKEN = Sys.getenv("MON_JETON"))   # inutile si APIFONCIER_TOKEN est défini

parcelles <- ff.parcelles(code_insee = "59646", catpro3 = "P")
geoparcelles <- ff.geoparcelles(in_bbox = c(3, 50, 3.01, 50.01))
dv3f <- dv3f.mutations(code_insee = "59646", valeurfonc_min = 1e6)
```

## Fonctions

| Famille | Fonctions | Accès |
|----|----|----|
| Cartofriches | [`cartofriches.friches()`](https://rcadot.github.io/r.apifoncier/reference/cartofriches.friches.md), [`cartofriches.geofriches()`](https://rcadot.github.io/r.apifoncier/reference/cartofriches.friches.md), [`cartofriches.friche()`](https://rcadot.github.io/r.apifoncier/reference/cartofriches.friche.md) | libre |
| DVF+ open data | [`dvf.mutations()`](https://rcadot.github.io/r.apifoncier/reference/dvf.mutations.md), [`dvf.geomutations()`](https://rcadot.github.io/r.apifoncier/reference/dvf.mutations.md), [`dvf.mutation()`](https://rcadot.github.io/r.apifoncier/reference/dvf.mutation.md) | libre |
| DV3F | [`dv3f.mutations()`](https://rcadot.github.io/r.apifoncier/reference/dv3f.mutations.md), [`dv3f.geomutations()`](https://rcadot.github.io/r.apifoncier/reference/dv3f.mutations.md), [`dv3f.mutation()`](https://rcadot.github.io/r.apifoncier/reference/dv3f.mutation.md) | jeton |
| Fichiers fonciers | [`ff.parcelles()`](https://rcadot.github.io/r.apifoncier/reference/ff.parcelles.md), [`ff.geoparcelles()`](https://rcadot.github.io/r.apifoncier/reference/ff.parcelles.md), [`ff.tups()`](https://rcadot.github.io/r.apifoncier/reference/ff.tups.md), [`ff.geotups()`](https://rcadot.github.io/r.apifoncier/reference/ff.tups.md), [`ff.locaux()`](https://rcadot.github.io/r.apifoncier/reference/ff.locaux.md), [`ff.proprios()`](https://rcadot.github.io/r.apifoncier/reference/ff.proprios.md) et leurs fonctions de détail | jeton |
| Consommation d’espaces | [`conso_enaf.communes()`](https://rcadot.github.io/r.apifoncier/reference/conso_enaf.communes.md), [`conso_enaf.departements()`](https://rcadot.github.io/r.apifoncier/reference/conso_enaf.communes.md) | libre |
| Marché immobilier | [`marche.prix_volume()`](https://rcadot.github.io/r.apifoncier/reference/marche.prix_volume.md), [`marche.activite()`](https://rcadot.github.io/r.apifoncier/reference/marche.activite.md), [`marche.accessibilite()`](https://rcadot.github.io/r.apifoncier/reference/marche.accessibilite.md), [`marche.valorisation()`](https://rcadot.github.io/r.apifoncier/reference/marche.valorisation.md), `prix.*()` | libre |
| Divers | [`metadonnees.versions()`](https://rcadot.github.io/r.apifoncier/reference/metadonnees.versions.md), [`apifoncier_get()`](https://rcadot.github.io/r.apifoncier/reference/apifoncier_get.md), [`configure()`](https://rcadot.github.io/r.apifoncier/reference/configure.md), [`get_config()`](https://rcadot.github.io/r.apifoncier/reference/get_config.md), [`reset()`](https://rcadot.github.io/r.apifoncier/reference/reset.md), [`clear_cache()`](https://rcadot.github.io/r.apifoncier/reference/clear_cache.md) |  |

Toutes les fonctions de liste acceptent `paginate = FALSE` (aperçu de la
première page), `output = "list"` (enregistrements bruts) et des
paramètres d’API supplémentaires nommés.

## Documentation

- [Site du paquet](https://rcadot.github.io/r.apifoncier/) : référence
  des fonctions, articles thématiques et [dictionnaire de
  données](https://rcadot.github.io/r.apifoncier/articles/dictionnaire-donnees.html).
- [`vignette("apifoncier")`](https://rcadot.github.io/r.apifoncier/articles/apifoncier.md)
  : prise en main ;
  [`vignette("configuration")`](https://rcadot.github.io/r.apifoncier/articles/configuration.md)
  : configuration, performances, cache et sécurité.
- [doc-datafoncier.cerema.fr](https://doc-datafoncier.cerema.fr) :
  signification des variables ;
  [datafoncier.cerema.fr](https://datafoncier.cerema.fr) : présentation
  des données.

Un client Python équivalent existe :
[py.apifoncier](https://github.com/rcadot/py.apifoncier).
