# memory.md : points à retenir pour reprendre le travail

Dernière mise à jour : 2026-12-03 (refonte 1.0.0 commitée sur
`refonte-httr2`, fusionnée dans master).

## Demande

Refondre le paquet R `apifoncier` (dépôt rcadot/r.apifoncier, version
0.4) sur le modèle de la refonte Python (rcadot/py.apifoncier, branche
`claude/wonderful-tesla-879wks`, version 0.1.0) : code plus performant
et plus propre, documentation reprise.

## Sources de référence

- Schéma OpenAPI de l’API (v1.0.9) :
  `https://apidf.cerema.dev/schema/?format=json`, copie dans
  `_tmp/schema.json`. URL de l’API reprise du serveur MCP
  `../datafoncier-ia/poc-mcp` (`datafoncier_api_url`).
  `https://apidf-preprod.cerema.fr` répond aussi.
- Version Python clonée dans le scratchpad de session (non durable) : la
  recloner au besoin.

## Constats sur l’API réelle (mesurés le 2026-12-03)

1.  Les endpoints `/indicateurs/dv3f/{echelle}/{periode}/{code}/`
    utilisés par `prix.*` (0.4) et `ind_prix` (Python) renvoient 404 :
    ils n’existent plus. Remplacés par
    `/indicateurs/dv3f/prix/{periode}/?echelle=&code=` (10 codes au
    plus).
2.  `code_insee` multiple : 10 au plus ET dans le même département
    (sinon 403 « Toutes les communes demandées doivent être dans… »). La
    version Python regroupe sans tenir compte du département : bogue
    latent. Codes multiples dans le chemin
    (`/conso_espace/communes/59350,59646/`) : 0 résultat, donc une
    requête par code.
3.  Indicateurs DV3F (`code`) : 10 codes au plus, départements mélangés
    acceptés.
4.  `page_size` plafonné à 500 sans message (les liens
    [`next`](https://rdrr.io/r/base/Control.html) gardent la valeur
    demandée).
5.  Liens [`next`](https://rdrr.io/r/base/Control.html) en `http://` :
    on ne les suit pas, on demande `page=k` (pages 2..n en parallèle, le
    total étant connu dès la première page).
6.  Parallélisme (16 pages DVF de 500) : 40 s à 1, 11 s à 4, 6,7 s à 8,
    4,9 s à 16. `MAX_WORKERS = 8` par défaut.
7.  Aucun en-tête de cache HTTP : cache disque maison (clé = URL +
    paramètres, sans jeton).
8.  `echelle=france` : 0 résultat quel que soit le code testé (90010
    selon la doc, FR, 99…).
9.  `coddep` n’existe que pour Cartofriches ; `ff/locaux` et
    `ff/proprios` exigent `code_insee` et n’acceptent ni emprise ni
    point.
10. Erreurs : 401 sans jeton (« Entête invalide : absence de jeton. »),
    403 pour emprise trop grande, codes trop nombreux ou paramètre
    manquant, avec un champ `detail`.

## Décisions de conception

- Noms publics 0.4 conservés (`ff.parcelles`, `dvf.mutations`,
  `prix.communes`…) : compatibilité et parallèle avec les modules
  Python. Ajouts : `marche.*` (prix_volume, activite, accessibilite,
  valorisation),
  [`apifoncier_get()`](https://rcadot.github.io/r.apifoncier/reference/apifoncier_get.md)
  (pas `get`, qui masquerait
  [`base::get`](https://rdrr.io/r/base/get.html)),
  [`get_config()`](https://rcadot.github.io/r.apifoncier/reference/get_config.md),
  [`clear_cache()`](https://rcadot.github.io/r.apifoncier/reference/clear_cache.md),
  [`metadonnees.versions()`](https://rcadot.github.io/r.apifoncier/reference/metadonnees.versions.md).
- `prix.*` conservés, réécrits sur `/indicateurs/dv3f/prix/{periode}/`.
- httr2 (\>= 1.2.0) à la place de httr (voir « Décisions techniques
  complémentaires »).
- Options par appel : `paginate`, `output` (“tibble” ou “list”), `...` =
  paramètres d’API supplémentaires nommés.

## Plan (réalisé)

1.  Socle : config.R, conditions.R, http.R (requête, auth, retry, cache,
    parallèle), query.R (localisation, lots, tuiles, assemblage
    tibble/sf).
2.  Endpoints : cartofriches, dvf, dv3f, ff, conso_enaf, prix, marche,
    apifoncier_get, metadonnees.
3.  Tests testthat hors ligne (réponses simulées httr2) + tests réseau
    optionnels (`APIFONCIER_TESTS_RESEAU=true`).
4.  Documentation : roxygen, README, vignettes (démarrage, configuration
    et performances, thématiques), dictionnaire de données généré, NEWS,
    CONTRIBUTING, SECURITY, pkgdown, CI.

## Environnement

- R 4.6.2 :
  `C:/Users/romain.cadot/AppData/Local/Programs/R/R-4.6.2/bin/Rscript.exe`
  (hors PATH).
- Paquets installés pour la refonte (bibliothèque utilisateur) : httr2
  1.3.0, curl, sf 1.1-3, testthat 3.3.2, rcmdcheck, pkgdown 2.2.1,
  rmarkdown, lintr, dplyr.

## Décisions techniques complémentaires

- Imports : cli, httr2 (\>= 1.2.0), jsonlite, magrittr, rlang, sf,
  tibble, vctrs. Retirés : dplyr, purrr, glue, httr.
- Pages suivantes demandées par numéro (`page=k`) en parallèle ; lots
  `code_insee` par département ; GeoJSON lu par GDAL avec deux
  corrections : FID entier remis en colonne `id`, champs tableaux lus en
  texte JSON par GDAL redécodés en colonnes-listes, seulement si JSON
  valide (Cartofriches sert `unite_fonciere_refcad` = “\[‘…’\]”, texte à
  conserver).
- Dédoublonnage seulement pour les plans en tuiles (par `id` pour les
  sf).
- Chaînes du code R en ASCII : lancer
  `python tools/echapper_non_ascii.py` après chaque édition de R/
  (l’outil d’écriture de Claude convertit les échappements unicode en
  caractères).

## État au 2026-12-03 (fin de session)

- Tests hors ligne : tous passés ; tests réseau
  (`APIFONCIER_TESTS_RESEAU=true`) passés sur les endpoints libres ; FF
  et DV3F jamais testés en réel, faute de jeton.
- `R CMD check --no-manual` : Status OK (lancer R CMD build/check
  directement : rcmdcheck exige Rtools, absent).
- Site pkgdown construit dans `docs/` (pandoc de Quarto :
  `RSTUDIO_PANDOC=C:/Users/romain.cadot/AppData/Local/Programs/Quarto/bin/tools`).
- GitHub Pages sert le dossier `docs/` de master (vérifié : même
  `last_built` que le site en ligne ; `gh-pages` date de juin 2023,
  inutilisé). `docs/` est donc commité et doit être reconstruit en local
  ([`pkgdown::build_site()`](https://pkgdown.r-lib.org/reference/build_site.html))
  avant chaque push ; le workflow pkgdown ne fait que vérifier la
  construction.
- Mesures : DVF Lille (66 969 mutations) 51 s ; 16 pages 40 s en
  séquentiel, 6,7 s à 8 fils ; cache 2,3 s puis 0,4 s ; décodage 0,02 à
  0,1 s par page.

## Reste à faire

1.  Fait le 2026-12-03 : commits sur master et push (branche
    refonte-httr2 fusionnée).
2.  Tester FF et DV3F avec un jeton (`APIFONCIER_TOKEN`, tests réseau).
3.  Signaler au Cerema : `echelle=france` vide ; liens
    [`next`](https://rdrr.io/r/base/Control.html) en http ; page_size
    plafonné sans message. Côté py.apifoncier : lots `code_insee`
    multi-départements refusés par l’API (403), endpoints `ind_prix`
    disparus (404).
