# Fichiers fonciers

Les Fichiers fonciers sont produits par le Cerema à partir des fichiers
fiscaux MAJIC de la DGFiP. L’accès est restreint : un jeton est
nécessaire (voir l’article
[DV3F](https://rcadot.github.io/r.apifoncier/articles/DV3F.md) pour sa
configuration). Le code de cet article n’est pas exécuté lors de la
construction du site.

## Fonctions

| Objet | Liste | Avec géométries | Détail |
|----|----|----|----|
| Parcelles | [`ff.parcelles()`](https://rcadot.github.io/r.apifoncier/reference/ff.parcelles.md) | [`ff.geoparcelles()`](https://rcadot.github.io/r.apifoncier/reference/ff.parcelles.md) | `ff.parcelle(idpar)` |
| Unités foncières (TUP) | [`ff.tups()`](https://rcadot.github.io/r.apifoncier/reference/ff.tups.md) | [`ff.geotups()`](https://rcadot.github.io/r.apifoncier/reference/ff.tups.md) | `ff.tup(idtup)` |
| Locaux | [`ff.locaux()`](https://rcadot.github.io/r.apifoncier/reference/ff.locaux.md) |  | `ff.local(idlocal)` |
| Droits de propriété | [`ff.proprios()`](https://rcadot.github.io/r.apifoncier/reference/ff.proprios.md) |  | `ff.proprio(idprodroit)` |

Les parcelles et les TUP se demandent par commune, emprise (0,02° de
côté au plus par requête, découpage automatique au-delà) ou point. Les
locaux et les droits de propriété ne se demandent que par commune
(`code_insee`).

``` r

library(apifoncier)

# Parcelles d'une commune appartenant à des personnes morales publiques
ff.parcelles(code_insee = "59646", catpro3 = c("P", "F2"))

# Parcelles bâties avec leurs contours, sur une emprise
ff.geoparcelles(in_bbox = c(3, 50, 3.01, 50.01), nlocal_min = 1)

# Unités foncières de type UF
ff.tups(code_insee = "59646", typetup = "UF")

# Maisons et appartements, logements sociaux repérés
ff.locaux(code_insee = "59646", dteloc = c(1, 2), loghlls = "OUI")

# Droits de propriété des personnes morales
ff.proprios(code_insee = "59646", gtoper = 2)
```

La signification des variables (`catpro3`, `dteloc`, `ccodro`,
`typetup`…) est documentée sur
[doc-datafoncier.cerema.fr](https://doc-datafoncier.cerema.fr/ff/doc_fftp/).
