# Paperless-ngx

Single-instance Paperless-ngx with SQLite and a persistent Valkey broker in the
same pod, following the upstream SQLite Compose architecture. OCR defaults to
French and English (both languages are included in the official image).
PostgreSQL, Tika and Gotenberg are not provisioned. PDF and image consumption
works without them; Office document conversion requires Tika/Gotenberg later.

## Defaults

Override these in the ignored infrastructure/env.tfvars as necessary:

```hcl
paperless_version        = "3.3.4"
paperless_valkey_version = "9.1.3-alpine"
paperless_hostname       = "paperless.chbrx.com"
paperless_data_host_path = "/mnt/HDD3/paperless"
paperless_node_hostname  = "serveur-loic"
```

The node label must match kubernetes.io/hostname. Verify HDD3 is mounted before
deployment: DirectoryOrCreate does not check the underlying physical disk.
100Gi is the PV's declared capacity, not an enforced host filesystem quota.

All inputs have defaults. CI needs no new secret or provider. Mirror any local
overrides in CI through corresponding TF_VAR_paperless_* values when required.

## Deploy and create the administrator

1. Point paperless.chbrx.com to the existing public ingress endpoint and verify
   public DNS propagation before applying (to avoid an ACME DNS failure).
2. Review terraform -chdir=infrastructure plan -var-file=env.tfvars.
3. Apply the reviewed configuration when ready.
4. Create the administrator interactively; no default account/password exists:

```sh
kubectl -n paperless exec -it deployment/paperless -c paperless -- /command/with-contenv python3 /usr/src/paperless/src/manage.py createsuperuser
```

5. Open https://paperless.chbrx.com and sign in with that account.
6. Upload a PDF/image and confirm successful OCR in Documents and the task list.

The ingress supports uploads up to 1GiB and long-lived connections. PAPERLESS_URL
sets the allowed host and CSRF/CORS origins. HTTPS terminates at ingress-nginx;
the forwarded protocol header tells Django that the public connection is secure.
Valkey listens only on pod loopback and is not exposed as a Kubernetes service.

## Persistent directories

All of these live below /mnt/HDD3/paperless:

- data: SQLite database, index, classification data and the signing secret-key.
- media: original documents, archived PDFs and thumbnails.
- consume: incoming files watched and consumed by Paperless.
- export: destination for document exports.
- broker: Valkey AOF/snapshots and task/message state.

The initializer creates missing directories and a signing key with cryptographic
randomness only when no key file exists. It never prints the key, puts it in
Terraform state or rotates it at startup. Back up data/secret-key with the rest.
Existing invalid/empty keys cause initialization to fail rather than silently
invalidate signed application data. Application files use UID/GID 1000.

The consume directory is an import queue, not a permanent copy: consumed files
are normally removed after processing. Keep originals/backups separately and
do not point it at an existing document archive expecting files to stay there.

## Backups, recovery and upgrades

PV reclaim policy is Retain, and both PV/PVC use prevent_destroy. These protections
are not backups and do not cover disk failure, manual deletion or removing resource
blocks. One replica with Recreate avoids concurrent SQLite writers. Updates
temporarily stop access and processing.

Use the official exporter for a portable backup (the command runs as the
application user, with the Docker environment loaded):

```sh
kubectl -n paperless exec deployment/paperless -c paperless -- /command/with-contenv /command/s6-setuidgid paperless python3 /usr/src/paperless/src/manage.py document_exporter /usr/src/paperless/export
```

Copy the resulting export off HDD3 and protect it as confidential. The export
contains sensitive document/account data and is not a signing-key backup.
Separately back up data/secret-key. For a full filesystem snapshot including
SQLite and broker state, stop all pod writers and copy the entire directory;
do not copy a live SQLite database as the only backup.

Restore an export into an empty installation using the official document_importer
and compatible Paperless version. Do not change PostgreSQL/SQLite engines merely
by editing an environment variable. Take a verified backup before version changes.

## References

- https://github.com/paperless-ngx/paperless-ngx/releases/tag/v3.3.4
- https://github.com/paperless-ngx/paperless-ngx/blob/v3.3.4/docker/compose/docker-compose.sqlite.yml
- https://docs.paperless-ngx.com/configuration/
- https://docs.paperless-ngx.com/administration/#exporter
