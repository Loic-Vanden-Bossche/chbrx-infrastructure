# Services médias transférés à HollyFilms

Le 18 novembre 2026, les 49 ressources des modules `jellyfin`, `prowlarr`, `radarr`, `sabnzbd`, `seerr` et `wizarr` ont été transférées de `chbrx.tfstate` vers `hollyfilms-v3.tfstate`, sans recréation Kubernetes ni déplacement de données. Leurs sources sont maintenant dans `hollyfilms-v3/apps/infrastructure`.

Conserver les blocs `removed` de `hollyfilms-migration.tf`, avec `destroy = false`. Ne pas réintroduire les anciens modules ni réimporter leurs ressources dans cet état. Le réseau, NGINX, cert-manager et le provisionneur de stockage partagés restent administrés ici et doivent être conservés.

Le workflow GitHub `check-and-deploy.yml` a été désactivé pour empêcher un apply depuis l’ancienne configuration distante. Intégrer et revoir les changements de migration dans les deux dépôts avant de le réactiver. La publication de la migration dans ce dépôt ne réactive pas le workflow.

```powershell
gh workflow enable check-and-deploy.yml --repo Loic-Vanden-Bossche/chbrx-infrastructure
```

Le compte rendu détaillé, les contrôles de données et l’audit des abonnements sont dans `apps/infrastructure/MEDIA-MIGRATION.md` du dépôt HollyFilms. Les sauvegardes privées, plans et états restent hors du dépôt. Ils contiennent des secrets et ne doivent jamais être publiés.
