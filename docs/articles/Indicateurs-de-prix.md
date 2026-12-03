# Indicateurs de marché immobilier

Les indicateurs de marché sont calculés par le Cerema à partir de DV3F,
en accès libre, à l’échelle des communes, des EPCI, des aires
d’attraction des villes (AAV), des départements et des régions.

``` r

library(apifoncier)
library(dplyr)
library(ggplot2)
```

## Fonctions

| Fonction | Contenu |
|----|----|
| [`marche.prix_volume()`](https://rcadot.github.io/r.apifoncier/reference/marche.prix_volume.md) | Prix et nombre de ventes, annuels ou triennaux, par type de bien |
| [`marche.activite()`](https://rcadot.github.io/r.apifoncier/reference/marche.activite.md) | Activité du marché (part du parc vendue), triennale |
| [`marche.accessibilite()`](https://rcadot.github.io/r.apifoncier/reference/marche.accessibilite.md) | Accessibilité financière des communes d’une AAV |
| [`marche.valorisation()`](https://rcadot.github.io/r.apifoncier/reference/marche.valorisation.md) | Valorisation des communes dans leur AAV ou leur EPCI |
| [`prix.communes()`](https://rcadot.github.io/r.apifoncier/reference/prix.communes.md), [`prix.epci()`](https://rcadot.github.io/r.apifoncier/reference/prix.communes.md), [`prix.aav()`](https://rcadot.github.io/r.apifoncier/reference/prix.communes.md), [`prix.departements()`](https://rcadot.github.io/r.apifoncier/reference/prix.communes.md), [`prix.regions()`](https://rcadot.github.io/r.apifoncier/reference/prix.communes.md) | Raccourcis de [`marche.prix_volume()`](https://rcadot.github.io/r.apifoncier/reference/marche.prix_volume.md) hérités de la version 0.4 |

``` r

marche.prix_volume("communes", code = c("59350", "59646"), periode = "triennal")
marche.activite("departements", code = c("59", "62"))
marche.accessibilite(code = "001")
marche.valorisation("epci", code = "200093201")
```

Les colonnes de
[`marche.prix_volume()`](https://rcadot.github.io/r.apifoncier/reference/marche.prix_volume.md)
combinent un indicateur et un type de bien : `nbtrans_cod111` (nombre de
ventes de maisons), `pxm2_median_cod121` (prix médian au m² des
appartements), etc. Les codes suivent la typologie `codtypbien` de DV3F
([documentation](https://doc-datafoncier.cerema.fr/dv3f/doc/variable/mutation/codtypbien)).
Un indicateur vaut `NA` sous 11 ventes ; en triennal, `annee` est
l’année centrale. Les dernières années sont incomplètes : une baisse
récente des ventes n’est pas un recul du marché.

## Exemple : prix médian des maisons dans le Nord et le Pas-de-Calais

``` r

prix <- marche.prix_volume("departements", code = c("59", "62"), periode = "triennal") |>
  mutate(annee = as.integer(annee)) |>
  filter(!is.na(pxm2_median_cod111))

dernier <- prix |> filter(annee == max(annee))
ecart <- diff(range(dernier$pxm2_median_cod111))
titre <- sprintf("Maisons : %s €/m² d'écart de prix médian en %d",
                 format(round(ecart), big.mark = " "), dernier$annee[1])

ggplot(prix, aes(annee, pxm2_median_cod111, colour = libelle)) +
  geom_line(linewidth = 1) +
  labs(title = titre, x = "année centrale de la période triennale", y = "€/m²", colour = NULL,
       caption = "Source : Cerema, DV3F, API Données foncières") +
  theme_minimal()
```

![](Indicateurs-de-prix_files/figure-html/unnamed-chunk-4-1.png)
