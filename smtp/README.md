# Relais SMTP CHBRX

Les deux racines Terraform de ce dossier sont indépendantes de la plateforme et de ses déploiements automatiques. Chacune a son propre état S3. Le workflow `smtp.yml` valide les plans simulés et les échanges SMTP dans un réseau Docker fermé. Il ne dispose d’aucun accès à la production.

## Routage

Postfix écoute uniquement sur le Service ClusterIP `postfix.chbrx-smtp.svc.cluster.local`. Le serveur exige STARTTLS sur chaque port. La politique réseau combine namespace, label de pod `smtp.chbrx.com/client` et port. Une application peut uniquement utiliser son expéditeur d’enveloppe. Postfix réécrit aussi l’en-tête From. L’unité de confiance est le pod, y compris ses éventuels conteneurs voisins. Réserver la modification des labels de ces pods aux opérateurs.

| Application | Namespace | Port | Expéditeur |
| --- | --- | ---: | --- |
| HollyBike | hollybike | 2525 | noreply@hollybike.chbrx.com |
| HollyFilms | hollyfilms-v3 | 2526 | noreply@hollyfilms.chbrx.com |
| HollyGaming | hollygaming | 2527 | noreply@hollygaming.chbrx.com |
| HollyWeather | hollyweather | 2528 | noreply@hollyweather.chbrx.com |

La sortie utilise le [relais Scaleway TEM](https://www.scaleway.com/en/docs/transactional-email/reference-content/smtp-configuration/) sur le port 587 avec vérification du certificat et authentification. La politique autorise le DNS du cluster et le port TCP 587 vers les IPv4 publiques. Postfix fixe la destination. Le mot de passe reste dans Secret Manager et dans un Secret Kubernetes monté uniquement sur Postfix. Terraform lit les secrets via des ressources éphémères et utilise des arguments en écriture seule. Ne jamais activer les traces détaillées avec de vrais identifiants.

## Validation hors production

Depuis ce dossier, avec Terraform 1.15.8 ou supérieur et Docker Compose, exécuter les contrôles suivants.

```sh
terraform fmt -check -recursive
for root in . dns; do
  terraform -chdir="$root" init -backend=false -lockfile=readonly
  terraform -chdir="$root" validate
  terraform -chdir="$root" test
done
sh tests/run.sh
```

Le test SMTP utilise la même image Postfix et les mêmes règles que le déploiement. Un serveur local remplace Scaleway et répond une première fois avec 451 pour vérifier la remise en file. Les plans simulés remplacent le module de clés, les appels aux domaines et les ressources Kubernetes et Namecheap. Ils ne valident ni les permissions réelles, ni les politiques Cilium.

## Mise en service

Préparer les plans depuis ce dossier. Chaque application possède son namespace et son déploiement. Les plans SMTP ne doivent modifier ni les déploiements applicatifs, ni les volumes existants.

1. Vérifier le contexte Kubernetes, la StorageClass `local-path` et le projet Scaleway de Paris qui détient déjà `hollyfilms.chbrx.com`. Le DNS actuel indique une configuration TEM. La recherche du domaine en lecture seule bloque le plan si celui-ci est absent. Vérifier le quota de quatre domaines et les conditions du service avant de renseigner `TF_VAR_accept_tem_terms`. Utiliser un profil Scaleway autorisé à gérer TEM, IAM et Secret Manager et un accès S3 aux deux états. Fournir `TF_VAR_project_id` et `TF_VAR_kubeconfig_context` au poste de déploiement.
2. Initialiser la racine `smtp` avec le backend et examiner `terraform plan` avec `publish_clients=false`. Cette première étape provisionne les trois nouveaux domaines, les clés, la file et le relais. Les accès applicatifs restent fermés. Après approbation et application de ce plan, le résultat `dns_records` contient uniquement les valeurs DNS publiques.
3. Dans une session réservée au DNS, fournir les variables [Namecheap](https://registry.terraform.io/providers/namecheap/namecheap/latest/docs) via le gestionnaire de secrets et autoriser l’IP du poste auprès de Namecheap. Vérifier la zone, les éventuels doublons SPF et les MX existants avant le plan. Importer les valeurs publiques avec `export TF_VAR_records="$(terraform output -json dns_records)"` ou transmettre uniquement cet objet JSON entre les deux sessions. Exécuter `terraform -chdir=dns init` puis `terraform -chdir=dns plan`. La ressource fonctionne en mode MERGE, sans changement du mode de messagerie de la zone. Vérifier les douze enregistrements et l’absence de modifications concurrentes. Le domaine racine et HollyFilms sont exclus. Les nouveaux MX sont destinés à des sous-domaines sans boîte de réception.
4. Après publication et propagation DNS, préparer un nouveau plan SMTP avec `TF_VAR_publish_clients=true`. Conserver cette valeur pour les plans suivants. La validation TEM précède l’ouverture des ports et la création des ConfigMaps publiques. Revoir chaque plan avant toute application explicite.
5. Déployer ensuite les versions applicatives. Les pods lisent les ConfigMaps au démarrage. Si les applications étaient déjà déployées, renouveler leurs pods dans leurs procédures de livraison respectives. Vérifier les quatre ports depuis les pods autorisés et le refus depuis un autre namespace. Le code HTTP 200 de HollyBike sur `/api/smtp` indique la présence de la configuration. Contrôler séparément la réception sur une boîte de test autorisée et les événements TEM.

## Exploitation

Le PVC protégé conserve les messages en attente pendant les redémarrages. Une seule réplique le monte et la stratégie Recreate interrompt brièvement les nouvelles soumissions pendant une mise à jour. Surveiller la profondeur de la file, les erreurs TLS et les refus du fournisseur. Le délai maximal de reprise est de douze heures. Les journaux de transport contiennent les adresses des correspondants.

Vérifier le plan chaque mois pour renouveler le certificat annuel pendant ses 60 derniers jours. La configuration redémarre Postfix quand le certificat change. Une nouvelle autorité nécessite aussi un renouvellement des pods clients. Incrémenter `credential_revision` pour faire tourner la clé SMTP. Conserver cette valeur après la rotation. Ne pas ajouter de version manuelle au secret utilisé par le relais.
