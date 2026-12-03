# DVF+ open data

DVF+ open data est la version structurée par le Cerema des Demandes de
valeurs foncières publiées par la DGFiP. Elle est en accès libre ; sa
version enrichie, DV3F, est à accès restreint (voir l’article
[DV3F](https://rcadot.github.io/r.apifoncier/articles/DV3F.md)).

``` r

library(apifoncier)
library(dplyr)
library(ggplot2)
```

## Fonctions

``` r

dvf.mutations(code_insee = "59350", anneemut_min = 2020, codtypbien = "121")
dvf.geomutations(in_bbox = c(3.05, 50.62, 3.10, 50.64))
dvf.mutation(18242590)
```

Une commune comme Lille compte plusieurs dizaines de milliers de
mutations : les pages sont téléchargées en parallèle, et
`paginate = FALSE` donne un aperçu de la première page. Une emprise plus
grande que 0,02° de côté est découpée en tuiles. Les valeurs et surfaces
(`valeurfonc`, `sbati`, `sterr`) sont renvoyées en texte par l’API : les
convertir avec [`as.numeric()`](https://rdrr.io/r/base/numeric.html).

## Exemple : ventes par type de bien à Wasquehal

``` r

mutations <- dvf.mutations(code_insee = "59646", idnatmut = 1)

ventes <- mutations |>
  mutate(type = case_when(
    startsWith(codtypbien, "11") ~ "maisons",
    startsWith(codtypbien, "12") ~ "appartements",
    TRUE ~ "autres biens"
  )) |>
  count(anneemut, type)

dernier <- max(mutations$anneemut)
titre <- sprintf("Wasquehal : %s ventes de %d à %d",
                 format(nrow(mutations), big.mark = " "), min(mutations$anneemut), dernier)

ggplot(ventes, aes(anneemut, n, fill = type)) +
  geom_col() +
  labs(title = titre, subtitle = sprintf("L'année %d est incomplète", dernier),
       x = NULL, y = "ventes", fill = NULL,
       caption = "Source : DGFiP, DVF+ open data (Cerema)") +
  theme_minimal()
```

![](DVF_files/figure-html/unnamed-chunk-4-1.png)

## Exemple : mutations géolocalisées sur une emprise

``` r

emprise <- c(3.055, 50.630, 3.065, 50.636)
geo <- dvf.geomutations(in_bbox = emprise, anneemut_min = 2022, codtypbien = "121") |>
  filter(nblocmut <= 2) |>   # ventes d'un appartement (et de sa dépendance)
  mutate(prix_m2 = as.numeric(valeurfonc) / as.numeric(sbati)) |>
  filter(is.finite(prix_m2))

ggplot(geo) +
  geom_sf(aes(fill = prix_m2), colour = "grey40", linewidth = 0.1) +
  scale_fill_viridis_c(name = "€/m²", limits = c(2000, 6000), oob = scales::squish) +
  coord_sf(xlim = emprise[c(1, 3)], ylim = emprise[c(2, 4)]) +
  labs(title = sprintf("Lille centre : prix médian de %s €/m² sur %d ventes",
                       format(round(median(geo$prix_m2)), big.mark = " "), nrow(geo)),
       subtitle = "Appartements vendus depuis 2022, parcelles des mutations",
       caption = "Source : DGFiP, DVF+ open data (Cerema)") +
  theme_void()
```

![](DVF_files/figure-html/unnamed-chunk-5-1.png)
