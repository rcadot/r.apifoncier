# Politique de sécurité

## Signaler une vulnérabilité

Une vulnérabilité ne doit pas être décrite dans une issue publique. Le
signalement se fait de façon privée, au moyen des « Security advisories
» GitHub du dépôt
[rcadot/r.apifoncier](https://github.com/rcadot/r.apifoncier) (onglet «
Security », puis « Report a vulnerability »), en indiquant la version
concernée, les conditions de reproduction et l’impact estimé.

## Bonnes pratiques sur le jeton

Le jeton donne accès aux données restreintes (Fichiers fonciers, DV3F)
au nom de son titulaire : il se traite comme un mot de passe. On évitera
de l’écrire en clair dans un script, un document Quarto ou R Markdown
versionné, y compris dans un dépôt privé. La variable d’environnement
`APIFONCIER_TOKEN`, définie dans `~/.Renviron`, convient à la plupart
des usages.
[`get_config()`](https://rcadot.github.io/r.apifoncier/reference/get_config.md)
masque le jeton et peut être affiché sans risque. Un jeton exposé doit
être considéré comme compromis ; les modalités d’obtention d’un nouveau
jeton figurent sur
[ConsultDF](https://consultdf.cerema.fr/consultdf/services/apidf).

## Garanties offertes par le paquet

Le jeton n’est envoyé qu’aux endpoints à accès restreint, uniquement en
HTTPS et uniquement vers l’hôte configuré dans `BASE_URL` ; à défaut,
une erreur `apifoncier_insecure_transport` est levée sans émettre la
requête. Les liens de pagination renvoyés par l’API ne sont pas suivis :
les pages sont redemandées à l’URL configurée. Les identifiants insérés
dans les chemins d’URL (`idpar`, `idmutation`, `site_id`, codes des
indicateurs…) sont contrôlés, seuls les lettres, les chiffres et les
caractères `+ * _ -` étant admis, puis encodés.

Le cache disque, désactivé par défaut, enregistre le corps des réponses
sans le jeton, qui voyage en en-tête. Les données restreintes mises en
cache sont en revanche écrites en clair dans le dossier de cache : à
n’activer que sur un poste dont le disque est protégé.

Ces garanties portent sur le comportement du client. Elles ne couvrent
ni la sécurité de l’API distante, ni celle de l’environnement
d’exécution.
