# Configuration et performances

Cette vignette décrit les paramètres de `apifoncier`, la manière dont le
paquet télécharge les données et les particularités de l’API qui
influent sur les requêtes.

## Paramètres de configuration

Treize clés pilotent le paquet.

| Clé | Rôle | Défaut |
|----|----|----|
| `BASE_URL` | URL racine de l’API | `"https://apidf.cerema.dev"` |
| `TOKEN` | Jeton d’accès aux données restreintes | `NULL` |
| `PROXY` | URL du proxy HTTP(S) | `NULL` |
| `PROGRESS_BAR` | Barre de progression des téléchargements | `TRUE` |
| `MAX_ATTEMPTS` | Tentatives par requête, la première comprise | `3` |
| `BACKOFF_FACTOR` | Facteur de l’attente exponentielle (en secondes) | `0.5` |
| `TIMEOUT` | Délai maximal d’une réponse (en secondes) | `60` |
| `PAGE_SIZE` | Enregistrements par page (500 au plus) | `500` |
| `MAX_TILES` | Nombre maximal de tuiles pour une emprise `in_bbox` | `100` |
| `MAX_WORKERS` | Requêtes simultanées | `8` |
| `CACHE` | Cache disque des réponses | `FALSE` |
| `CACHE_EXPIRE` | Durée de validité du cache (en secondes) | `86400` |
| `CACHE_PATH` | Dossier du cache | `NULL` (dossier utilisateur) |

La fonction
[`configure()`](https://rcadot.github.io/r.apifoncier/reference/configure.md)
modifie ces clés. Elle ignore la casse des noms et contrôle chaque
valeur. Une clé inconnue ou une valeur invalide lève une erreur de
classe `apifoncier_validation_error`. Elle renvoie, de façon invisible,
les valeurs précédentes des clés modifiées, ce qui permet de les
rétablir.

``` r

library(apifoncier)

ancien <- configure(TIMEOUT = 120, MAX_WORKERS = 4)
get_config()$TIMEOUT
do.call(configure, ancien)

get_config()  # le jeton, s'il existe, est affiché sous la forme "***"
reset()       # retour aux valeurs par défaut
```

## Variables d’environnement

Deux variables d’environnement alimentent la configuration.
`APIFONCIER_TOKEN` fournit le jeton et `APIFONCIER_BASE_URL` l’URL de
l’API. Le plus simple est de les déclarer dans `~/.Renviron`.

Un jeton fixé par `configure(TOKEN = ...)` l’emporte sur
`APIFONCIER_TOKEN`. La variable n’est lue que si aucun jeton n’est
configuré. L’URL de l’environnement est lue au chargement du paquet et à
chaque appel de
[`reset()`](https://rcadot.github.io/r.apifoncier/reference/reset.md).
Un `configure(BASE_URL = ...)` ultérieur la remplace.

## Principe du téléchargement

Chaque appel de fonction est d’abord traduit en un plan de requêtes. Les
codes de `code_insee` sont répartis en lots, une emprise trop grande est
découpée en tuiles et les codes qui figurent dans le chemin de l’URL
donnent une requête chacun.

Le paquet envoie en parallèle la première page de chaque requête. Le
total d’enregistrements figure dans cette première réponse. Il suffit
donc de demander toutes les pages restantes par leur numéro, elles aussi
en parallèle. La version 0.4 suivait au contraire les liens
[`next`](https://rdrr.io/r/base/Control.html) un à un, ce qui
interdisait tout parallélisme.

Le gain a été mesuré le 3 décembre 2026 sur 16 pages de 500 mutations
DVF.

| Requêtes simultanées | Durée |
|----------------------|-------|
| 1                    | 40 s  |
| 4                    | 11 s  |
| 8                    | 6,7 s |
| 16                   | 4,9 s |

Le téléchargement des 66 969 mutations DVF+ de Lille prend 51 s avec la
configuration par défaut. Une lecture séquentielle en demanderait
environ 5 minutes (estimation à partir de 134 pages à 2,3 s).

Le décodage d’une page prend de 0,02 à 0,1 s. Le temps d’attente est
donc celui de l’API. `MAX_WORKERS` vaut 8 par défaut. La valeur peut
monter à 16, mais l’API est un service public partagé et une charge
soutenue pénalise les autres utilisateurs.

``` r

configure(MAX_WORKERS = 16)
```

## Taille de page

`PAGE_SIZE` fixe le nombre d’enregistrements demandés par page. L’API ne
sert pas plus de 500 enregistrements et plafonne sans le signaler, de
sorte qu’une valeur supérieure fausserait le calcul du nombre de pages.
[`configure()`](https://rcadot.github.io/r.apifoncier/reference/configure.md)
refuse donc toute valeur au-delà de 500.

## Grandes emprises

L’API limite l’emprise d’une requête à 0,02° de côté, ou à 1° pour
Cartofriches. Le paquet découpe une emprise plus grande en tuiles de
cette taille et les interroge en parallèle. `MAX_TILES` borne le nombre
de tuiles. Au-delà, l’appel échoue avant tout envoi, avec un message qui
propose de réduire l’emprise ou de relever la limite.

``` r

configure(MAX_TILES = 400)
```

Un objet situé à cheval sur deux tuiles est renvoyé par chacune. Le
paquet retire ces doublons. Pour les fonctions « geo », il compare
l’identifiant `id` quand la colonne existe et les attributs avec la
géométrie sinon. Pour les fonctions tabulaires, il retire les lignes
strictement identiques.

## Nouvelles tentatives

Une requête est renouvelée après une erreur réseau ou après un code HTTP
429, 500, 502, 503 ou 504. L’attente avant la tentative `i + 1` vaut
`BACKOFF_FACTOR * 2^(i - 1)` secondes. Avec les valeurs par défaut, elle
est de 0,5 s puis de 1 s. Un en-tête `Retry-After` envoyé par le serveur
est respecté.

`MAX_ATTEMPTS` donne le nombre total de tentatives, la première
comprise. Si l’erreur réseau persiste, l’appel échoue avec une erreur de
classe `apifoncier_network_error`. `TIMEOUT` limite la durée d’attente
d’une réponse.

## Cache disque

Le cache est désactivé par défaut. L’API n’envoie aucun en-tête de cache
HTTP, de sorte que le paquet gère lui-même un cache sur disque.

``` r

configure(CACHE = TRUE, CACHE_EXPIRE = 3600)
x <- dvf.mutations(code_insee = "59350")  # appel réseau
y <- dvf.mutations(code_insee = "59350")  # relu depuis le disque
clear_cache()
```

La clé d’une réponse est l’URL complète de la requête, paramètres
compris. Le jeton voyage dans un en-tête et n’est jamais écrit. Seules
les réponses de code 200 sont conservées. Une entrée plus ancienne que
`CACHE_EXPIRE` est ignorée. Le dossier par défaut est
`tools::R_user_dir("apifoncier", "cache")` et `CACHE_PATH` le remplace.
[`clear_cache()`](https://rcadot.github.io/r.apifoncier/reference/clear_cache.md)
supprime les fichiers et renvoie leur nombre.

Sur un appel mesuré, le second passage prend 0,4 s contre 2,3 s pour le
premier. Une réserve s’impose : les données restreintes mises en cache
sont écrites en clair sur le disque local. Sur un poste partagé,
`CACHE_PATH` doit désigner un dossier protégé, ou le cache rester
désactivé.

## Proxy

Derrière un proxy d’entreprise, `PROXY` en indique l’adresse.

``` r

configure(PROXY = "http://proxy.exemple.fr:3128")
```

## Sécurité

Le jeton n’est envoyé qu’aux endpoints restreints. Il n’est transmis
qu’en HTTPS et uniquement à l’hôte de `BASE_URL`. Dans le cas contraire,
l’appel échoue avec une erreur de classe
`apifoncier_insecure_transport`.

Les codes et identifiants fournis par l’utilisateur sont contrôlés avant
tout envoi. Seuls les lettres, les chiffres et les caractères `+`, `*`,
`_` et `-` sont admis. Un identifiant placé dans le chemin de l’URL est
ensuite encodé. Il ne peut donc pas rediriger la requête vers une autre
ressource.

## Particularités de l’API

Plusieurs contraintes de l’API ont été constatées par mesure directe le
3 décembre 2026. Le paquet en tient compte, mais elles expliquent
certains comportements.

Pour `code_insee`, une requête accepte 10 codes au plus et ils doivent
appartenir au même département. Dans le cas contraire, l’API répond par
une erreur 403. Le paquet regroupe donc les codes par département avant
de les découper en lots. Les codes multiples placés dans le chemin de
l’URL ne donnent aucun résultat, d’où une requête par code pour la
consommation d’espaces.

Les fonctions
[`ff.locaux()`](https://rcadot.github.io/r.apifoncier/reference/ff.locaux.md)
et
[`ff.proprios()`](https://rcadot.github.io/r.apifoncier/reference/ff.proprios.md)
exigent `code_insee` et refusent les emprises comme les points. Le
paramètre `coddep` n’existe que pour Cartofriches, pour
[`conso_enaf.departements()`](https://rcadot.github.io/r.apifoncier/reference/conso_enaf.communes.md)
et pour
[`prix.departements()`](https://rcadot.github.io/r.apifoncier/reference/prix.communes.md).

Les indicateurs de marché valent `NA` sous 11 ventes. Pour
[`marche.prix_volume()`](https://rcadot.github.io/r.apifoncier/reference/marche.prix_volume.md),
`echelle = "france"` ne renvoie actuellement aucun résultat, y compris
avec le code 90010 que donne la documentation de l’API.
