# Home Assistant Container

Home Assistant 2026.10.2 with a single replica and persistent SQLite/configuration.
This is Container, without Supervisor or Home Assistant OS apps/add-ons.
MQTT, ESPHome servers, Zigbee2MQTT and other companion services are separate
deployments. No USB, Bluetooth/D-Bus or privileged host access is enabled.

## Defaults

Override in the ignored `infrastructure/env.tfvars` if needed:

```hcl
home_assistant_version         = "2026.10.2"
home_assistant_hostname        = "homeassistant.chbrx.com"
home_assistant_data_host_path  = "/mnt/HDD3/home-assistant/config"
home_assistant_node_hostname   = "serveur-loic"
home_assistant_trusted_proxies = ["10.0.0.0/16", "192.168.8.58/32"]
```

Inputs have defaults so CI requires no additional secrets. Any overrides needed
in CI must also be supplied using the corresponding TF_VAR_home_assistant_* values.

## Network

Host networking enables LAN mDNS/SSDP discovery on the selected node.
The pod uses ClusterFirstWithHostNet for Kubernetes DNS resolution.
Discovery still depends on LAN routing, multicast and device network isolation.
Only one instance may bind port 8123 on that node.

The LAN interface is also reachable at http://192.168.8.58:8123.
Do not forward port 8123 from the Internet; use the HTTPS ingress instead.
Set the public DNS record to your existing ingress endpoint.

The trusted proxy defaults cover this cluster's Cilium PodCIDR and the selected
node's current internal IP (in case source NAT is used). This trusts cluster
workloads to supply forwarded headers. Narrow it to dedicated ingress proxy
addresses/ranges when feasible. Do not use 0.0.0.0/0 or trust the entire LAN.
Changing the node or pod network requires reviewing these proxy addresses.

## First start and HTTP settings

1. Verify HDD3 is mounted on the selected node. DirectoryOrCreate cannot verify
   the physical disk; the declared 10Gi host-path capacity is not a disk quota.
2. Point homeassistant.chbrx.com at the existing ingress endpoint.
3. Review the Terraform plan with env.tfvars, then deploy when ready.
4. Open http://192.168.8.58:8123 on the LAN and create the owner account immediately.
   There are no default credentials. Restrict access during initial registration.
5. Under Settings > System > Network verify the external HTTPS URL and the HTTP
   proxy settings. Confirm the imported HTTP settings within five minutes of
   startup. The initial configuration enables X-Forwarded-For and trusts the
   configured proxies. If the trial expired, use the LAN URL, enable those
   settings in the UI again, save, then confirm them after the restart.
   Verify https://homeassistant.chbrx.com afterwards.
6. Home Assistant 2026.8+ imports legacy HTTP YAML settings into its UI. If a
   repair asks you to remove the http block from configuration.yaml, confirm the
   imported settings in the UI, remove that block, and restart as instructed.

The ingress allows request bodies up to 1GiB for backup uploads and supports
long-lived WebSocket connections.

The bootstrap ConfigMap is copied only if configuration.yaml does not exist.
Terraform does not overwrite subsequent UI/YAML changes. After first start,
change HTTP settings in the UI and other configuration on the persistent volume.
Bootstrap variable changes do not reconfigure an existing installation.

## Data and backups

Everything in /config is stored in /mnt/HDD3/home-assistant/config: configuration,
.storage (including accounts/tokens), SQLite history, custom components and backups.
The PV uses Retain and PV/PVC use prevent_destroy. These do not replace independent
backups or protect against disk failure/manual deletion/removing resource blocks.
Use Home Assistant backups and copy them off HDD3; retain the recovery/encryption
key separately if encrypted backups are enabled.

Recreate prevents concurrent writers, but updates temporarily interrupt automations.
Review Home Assistant release notes and take a backup before changing the version.

## Documentation

- https://www.home-assistant.io/installation/linux/
- https://www.home-assistant.io/integrations/http/
- https://github.com/home-assistant/core/releases/tag/2026.10.2
