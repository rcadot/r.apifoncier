# Cartofriches

[Cartofriches](https://cartofriches.cerema.fr/) recense les friches
identifiées par le Cerema et ses partenaires. Les données sont en accès
libre, par commune, département, emprise (1° de côté au plus par
requête, découpage automatique au-delà) ou point.

``` r

library(apifoncier)
library(dplyr)
library(ggplot2)
```

## Fonctions

``` r

cartofriches.friches(coddep = "59", surface_min = 10000)
cartofriches.geofriches(code_insee = c("59350", "59009"))
cartofriches.friche("59350_10190")
```

## Exemple : communes du Nord comptant le plus de friches

``` r

friches <- cartofriches.friches(coddep = "59")

top <- friches |>
  count(comm_nom, sort = TRUE) |>
  slice_head(n = 15)

ggplot(top, aes(n, reorder(comm_nom, n))) +
  geom_col(fill = "#2c7fb8") +
  labs(title = sprintf("%s compte %d des %s friches du Nord", top$comm_nom[1], top$n[1],
                       format(nrow(friches), big.mark = " ")),
       x = "friches", y = NULL, caption = "Source : Cartofriches (Cerema)") +
  theme_minimal()
```

![](Cartofriches_files/figure-html/unnamed-chunk-4-1.png)

## Exemple : friches sur une emprise

``` r

geofriches <- cartofriches.geofriches(in_bbox = c(3, 50.5, 3.3, 50.75))

ggplot(geofriches) +
  geom_sf(data = sf::st_point_on_surface(geofriches), aes(colour = site_statut), size = 1) +
  labs(title = sprintf("%d friches autour de Lille, dont %d %% potentielles", nrow(geofriches),
                       round(100 * mean(geofriches$site_statut == "friche potentielle"))),
       colour = NULL,
       caption = "Source : Cartofriches (Cerema)") +
  theme_void()
```

![](Cartofriches_files/figure-html/unnamed-chunk-5-1.png)
