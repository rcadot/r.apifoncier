# Millésimes des données servies par l'API

Renvoie, pour chaque source (Fichiers fonciers, DV3F, DVF+,
Cartofriches, consommation d'espaces...), la version des données servie
par l'API et son mode d'accès.

## Utilisation

``` r
metadonnees.versions()
```

## Valeur de retour

Un tibble avec les colonnes `data`, `version`, `doc_url`,
`api_url_endpoint` et `access`.

## Exemples

``` r
if (FALSE) { # \dontrun{
metadonnees.versions()
} # }
```
