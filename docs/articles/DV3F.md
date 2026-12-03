# DV3F

DV3F enrichit DVF+ de la typologie des acheteurs et des vendeurs, d’une
typologie fine des biens et de filtres de qualité. L’accès est restreint
: un jeton est nécessaire, délivré aux structures bénéficiaires sur
[ConsultDF](https://consultdf.cerema.fr/consultdf/services/apidf). Le
code de cet article n’est pas exécuté lors de la construction du site.

## Configuration du jeton

Le jeton se place de préférence dans `~/.Renviron` :

    APIFONCIER_TOKEN=mon_jeton

Il est alors lu automatiquement. À défaut :

``` r

library(apifoncier)
configure(TOKEN = Sys.getenv("MON_JETON"))
```

## Fonctions

``` r

# Mutations d'une commune, filtrées sur la valeur et le type d'acheteur
dv3f.mutations(code_insee = "59646", valeurfonc_min = 1e6, codtypproa = "P")

# Mutations avec géométries sur une emprise
dv3f.geomutations(in_bbox = c(3, 50, 3.01, 50.01), fields = "all")

# Détail d'une mutation
dv3f.mutation(18242590)
```

Les filtres propres à DV3F sont `codtypprov` et `codtypproa` (typologie
du vendeur et de l’acheteur), `filtre` (exclusion de transactions
particulières) et `segmtab` (segment du terrain à bâtir). Leur
signification est détaillée sur
[doc-datafoncier.cerema.fr](https://doc-datafoncier.cerema.fr/dv3f/doc/).

## Exemple : ventes de maisons à des personnes physiques

``` r

library(dplyr)

maisons <- dv3f.mutations(code_insee = c("59350", "59646"), codtypbien = "111",
                          codtypproa = "P", anneemut_min = 2020)

maisons |>
  mutate(prix_m2 = as.numeric(valeurfonc) / as.numeric(sbati)) |>
  group_by(anneemut) |>
  summarise(ventes = n(), prix_m2_median = median(prix_m2, na.rm = TRUE))
```
