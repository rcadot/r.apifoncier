# Consommation d'espaces naturels, agricoles et forestiers

Les indicateurs annuels de consommation d’espaces naturels, agricoles et
forestiers (NAF) sont produits par le Cerema à partir des Fichiers
fonciers, à l’échelle des communes et des départements. Plus de détails
sur le [portail de
l’artificialisation](https://artificialisation.developpement-durable.gouv.fr/).

``` r

library(apifoncier)
library(dplyr)
library(ggplot2)
```

## Fonctions

``` r

conso_enaf.communes(code_insee = c("59350", "62041"), annee_min = 2011)
conso_enaf.departements(coddep = c("59", "62"), annee_max = 2020)
```

Une requête est envoyée par code, en parallèle. L’année N désigne le
flux du 1er janvier N au 1er janvier N+1. Les surfaces sont en m² :
`naf_arti` est le total, les champs `conso_*` en sont le détail par
destination et ne s’y ajoutent pas (voir le [dictionnaire de
données](https://rcadot.github.io/r.apifoncier/articles/dictionnaire-donnees.md)).

## Exemple : consommation annuelle du Nord par destination

``` r

nord <- conso_enaf.departements(coddep = "59", annee_min = 2011)

par_destination <- nord |>
  transmute(annee, habitat = conso_hab, `activité` = conso_act,
            infrastructures = conso_infra, `mixte ou inconnue` = conso_mix + conso_inc) |>
  tidyr::pivot_longer(-annee, names_to = "destination", values_to = "m2") |>
  mutate(ha = m2 / 1e4)

total <- nord |> mutate(ha = naf_arti / 1e4)
debut <- total |> slice_min(annee)
fin <- total |> slice_max(annee)
titre <- sprintf("Nord : %s ha consommés en %d, %s ha en %d",
                 format(round(debut$ha), big.mark = " "), debut$annee,
                 format(round(fin$ha), big.mark = " "), fin$annee)

ggplot(par_destination, aes(annee, ha, fill = destination)) +
  geom_col() +
  labs(title = titre, x = NULL, y = "hectares", fill = NULL,
       caption = "Source : Cerema, API Données foncières") +
  theme_minimal()
```

![](Consommation-ENAF_files/figure-html/unnamed-chunk-4-1.png)
