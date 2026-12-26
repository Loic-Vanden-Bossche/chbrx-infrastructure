mock_provider "kubernetes" {}

variables {
  project_id         = "00000000-0000-4000-8000-000000000001"
  kubeconfig_context = "offline"
  accept_tem_terms   = true
}

run "before_dns" {
  command = plan
  assert {
    condition     = length(scaleway_tem_domain.sender) == 3 && !contains(keys(scaleway_tem_domain.sender), "hollyfilms") && length(kubernetes_config_map_v1.client) == 0 && length(kubernetes_network_policy_v1.postfix.spec[0].ingress) == 0
    error_message = "Do not grant SMTP access until DNS validation is requested."
  }
}

run "active" {
  command = plan
  variables { publish_clients = true }
  assert {
    condition     = length(scaleway_tem_domain_validation.sender) == 4 && length(kubernetes_config_map_v1.client) == 4 && kubernetes_service_v1.smtp.spec[0].type == "ClusterIP"
    error_message = "Expected four verified clients behind a private service."
  }
  assert {
    condition = length(kubernetes_network_policy_v1.postfix.spec[0].ingress) == 4 && alltrue([
      for rule in kubernetes_network_policy_v1.postfix.spec[0].ingress :
      anytrue([for app, client in local.clients :
        one(rule.from).namespace_selector[0].match_labels["kubernetes.io/metadata.name"] == client.namespace &&
        one(rule.from).pod_selector[0].match_labels["smtp.chbrx.com/client"] == app &&
        tonumber(one(rule.ports).port) == client.port
      ])
    ])
    error_message = "Each namespace and workload must only access its own port."
  }
  assert {
    condition     = length(distinct([for client in local.clients : client.port])) == 4 && kubernetes_deployment_v1.postfix.spec[0].strategy[0].type == "Recreate" && kubernetes_persistent_volume_claim_v1.queue.spec[0].storage_class_name == "local-path"
    error_message = "Require unique listeners and one writer for the durable queue."
  }
}

# Terraform's mock providers do not yet support ephemeral resources.
override_module {
  target          = module.keys
  override_during = plan
  outputs = {
    server_secret   = "postfix-key"
    upstream_secret = "postfix-upstream"
    certificate     = "fixture"
    ca              = "fixture"
  }
}

provider "scaleway" {
  access_key = "SCWXXXXXXXXXXXXXXXXX"
  secret_key = "00000000-0000-4000-8000-000000000000"
  project_id = var.project_id
  region     = "fr-par"
}

override_resource { target = scaleway_tem_domain.sender }
override_resource { target = scaleway_tem_domain_validation.sender }

override_data { target = data.scaleway_tem_domain.hollyfilms }
