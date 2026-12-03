# Prise en main

## Objet du paquet

Le paquet `apifoncier` est un client R de l’API Données foncières du
Cerema. Il interroge six familles de données : les friches de
Cartofriches, les mutations DVF+ et DV3F, les Fichiers fonciers, la
consommation d’espaces naturels, agricoles et forestiers (NAF) et les
indicateurs du marché immobilier. Chaque famille a son préfixe de
fonction (`cartofriches.*`, `dvf.*`, `dv3f.*`, `ff.*`, `conso_enaf.*`,
`prix.*` et `marche.*`).

Une partie des données est en accès libre : Cartofriches, DVF+ et les
indicateurs. Les Fichiers fonciers et DV3F sont en accès restreint et
exigent un jeton (voir la section « Accès restreint »). La fonction
[`metadonnees.versions()`](https://rcadot.github.io/r.apifoncier/reference/metadonnees.versions.md)
indique pour chaque source son millésime et son mode d’accès.

Les fonctions renvoient un `tibble`. Celles dont le nom comprend « geo »
([`dvf.geomutations()`](https://rcadot.github.io/r.apifoncier/reference/dvf.mutations.md),
[`ff.geoparcelles()`](https://rcadot.github.io/r.apifoncier/reference/ff.parcelles.md),
[`cartofriches.geofriches()`](https://rcadot.github.io/r.apifoncier/reference/cartofriches.friches.md)…)
renvoient un objet `sf` en EPSG:4326.

## Installation

Le paquet s’installe depuis GitHub.

``` r

# install.packages("remotes")
remotes::install_github("rcadot/r.apifoncier")

# ou, avec pak
pak::pak("rcadot/r.apifoncier")
```

## Premiers appels en accès libre

Les appels suivants ne demandent aucune configuration. Ils exigent
seulement un accès au réseau.

``` r

library(apifoncier)

# Consommation d'espaces NAF d'une commune
conso <- conso_enaf.communes(code_insee = "59350", annee_max = 2011)
conso[, c("annee", "idcom", "idcomtxt", "naf_arti", "conso_hab", "conso_act")]
#> # A tibble: 3 × 6
#>   annee idcom idcomtxt naf_arti conso_hab conso_act
#>   <int> <chr> <chr>       <int>     <int>     <int>
#> 1  2009 59350 Lille       36395      6397     24439
#> 2  2010 59350 Lille       36395      6397     24440
#> 3  2011 59350 Lille        1506      1178         0
```

Les surfaces sont en mètres carrés. La colonne `naf_arti` donne la
consommation totale de l’année et les colonnes `conso_*` (habitat,
activité, mixte, infrastructures, destination inconnue) en sont le
détail. Les additionner au total compterait deux fois la même surface.

Les indicateurs de prix et de volume des ventes s’obtiennent de deux
manières équivalentes.

``` r

prix.communes(code_insee = "59350", annee = 2020)
marche.prix_volume("communes", code = "59350", annee = 2020)
```

Un indicateur vaut `NA` lorsqu’il repose sur moins de 11 ventes. La
période triennale (`periode = "triennal"`) ou une échelle plus large
réduit ce risque.

Les mutations DVF+ et les friches suivent la même logique.

``` r

mutations <- dvf.mutations(code_insee = "59350", anneemut_min = 2020)
friches <- cartofriches.friches(code_insee = "59350")
contours <- cartofriches.geofriches(in_bbox = c(3, 50, 3.5, 50.5))
```

## Désigner un territoire

Les fonctions de données acceptent plusieurs paramètres de localisation.
Leur disponibilité varie selon la fonction et chaque aide en donne la
liste.

`code_insee` accepte un vecteur de longueur quelconque. Le paquet le
répartit en lots de 10 codes au plus, tous d’un même département, puis
envoie les lots en parallèle. Pour les indicateurs de consommation
d’espaces, qui placent le code dans le chemin de l’URL, chaque code
donne une requête.

`coddep` désigne un ou plusieurs départements. `in_bbox` prend une
emprise `c(lon_min, lat_min, lon_max, lat_max)` en degrés. L’API limite
l’emprise d’une requête à 0,02° de côté, ou à 1° pour Cartofriches. Une
emprise plus grande est découpée automatiquement en tuiles. `lon_lat`
prend un point `c(longitude, latitude)` et renvoie les objets qui le
contiennent.

``` r

dvf.mutations(code_insee = c("59350", "59646"))
cartofriches.friches(coddep = c("59", "62"))
dvf.mutations(in_bbox = c(3, 50, 3.1, 50.1))
dvf.mutations(lon_lat = c(3.005, 50.005))
```

Lorsque plusieurs paramètres sont fournis, un seul est retenu selon
l’ordre de priorité suivant : `lon_lat`, `in_bbox`, `code_insee`, `code`
puis `coddep`. Le paquet émet alors un avertissement qui nomme le
paramètre utilisé.

## Accès restreint

Les Fichiers fonciers et DV3F demandent un jeton, à obtenir sur le
service
[ConsultDF](https://consultdf.cerema.fr/consultdf/services/apidf). Le
plus sûr est de le placer dans le fichier `~/.Renviron`, que
`usethis::edit_r_environ()` ouvre.

    APIFONCIER_TOKEN=votre_jeton

Après un redémarrage de R, le paquet lit cette variable et le jeton
n’apparaît dans aucun script. À défaut,
[`configure()`](https://rcadot.github.io/r.apifoncier/reference/configure.md)
le fixe pour la session.

``` r

configure(TOKEN = Sys.getenv("MON_JETON"))

parcelles <- ff.parcelles(code_insee = "59646", catpro3 = "P")
geoparcelles <- ff.geoparcelles(in_bbox = c(3, 50, 3.01, 50.01))
ventes <- dv3f.mutations(code_insee = "59001")
```

Sans jeton, l’appel échoue avant tout envoi par une erreur de classe
`apifoncier_token_missing`.

## Options par appel

Trois options s’appliquent à toutes les fonctions de données. Avec
`paginate = FALSE`, seule la première page de chaque requête est lue, ce
qui donne un aperçu rapide. Avec `output = "list"`, le résultat est la
liste brute des enregistrements, ou une FeatureCollection pour les
fonctions « geo ». Les arguments nommés supplémentaires passés par `...`
sont transmis à l’API.

``` r

apercu <- dvf.mutations(code_insee = "59350", paginate = FALSE)
brut <- dvf.mutations(code_insee = "59350", output = "list")
dvf.mutations(code_insee = "59350", parametre_api = "valeur")
```

Pour un endpoint sans fonction dédiée,
[`apifoncier_get()`](https://rcadot.github.io/r.apifoncier/reference/apifoncier_get.md)
conserve la pagination parallèle, les nouvelles tentatives et le
découpage des emprises.

``` r

apifoncier_get("/ff/geotups/", code_insee = "59350", geo = TRUE, use_token = TRUE)
metadonnees.versions()
```

## Gestion des erreurs

Toutes les erreurs du paquet héritent de la classe `apifoncier_error`.
Les classes plus précises permettent de réagir selon la cause.

| Classe | Situation |
|----|----|
| `apifoncier_validation_error` | Paramètre invalide, détecté avant tout appel |
| `apifoncier_token_missing` | Endpoint restreint appelé sans jeton |
| `apifoncier_api_error` | Réponse HTTP différente de 200, avec les champs `status` et `detail` |
| `apifoncier_auth_error` | Erreur 401 ou 403 liée aux droits (hérite de `apifoncier_api_error`) |
| `apifoncier_network_error` | Erreur réseau persistante après les nouvelles tentatives |
| `apifoncier_insecure_transport` | Refus d’envoyer le jeton hors HTTPS ou vers un autre hôte |

``` r

res <- tryCatch(
  ff.parcelles(code_insee = "59646"),
  apifoncier_token_missing = function(e) {
    message("Aucun jeton configuré.")
    NULL
  },
  apifoncier_auth_error = function(e) {
    message("Jeton refusé (", e$status, ") : ", e$detail)
    NULL
  },
  apifoncier_api_error = function(e) {
    message("Erreur ", e$status, " de l'API : ", e$detail)
    NULL
  },
  apifoncier_error = function(e) {
    message(conditionMessage(e))
    NULL
  }
)
```

L’ordre des gestionnaires compte, car
[`tryCatch()`](https://rdrr.io/r/base/conditions.html) retient le
premier qui correspond. Les classes spécialisées figurent donc avant
`apifoncier_error`.

## Pour aller plus loin

La vignette
[`vignette("configuration")`](https://rcadot.github.io/r.apifoncier/articles/configuration.md)
détaille les paramètres, le parallélisme, le cache et la sécurité. Le
dictionnaire de données, publié comme article du site du paquet, décrit
les champs renvoyés par chaque fonction. La documentation des données
elles-mêmes se trouve sur
[doc-datafoncier.cerema.fr](https://doc-datafoncier.cerema.fr).
