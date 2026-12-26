# The private CA signs only the in-cluster endpoint. The CA key never enters Kubernetes.
ephemeral "tls_private_key" "key" {
  for_each    = toset(["ca", "server"])
  algorithm   = "ECDSA"
  ecdsa_curve = "P256"
}

resource "scaleway_secret" "key" {
  for_each = toset(["ca", "server"])
  name     = "chbrx-postfix-${each.key}"
  lifecycle { prevent_destroy = true }
}

resource "scaleway_secret_version" "key" {
  for_each        = scaleway_secret.key
  secret_id       = each.value.id
  data_wo         = ephemeral.tls_private_key.key[each.key].private_key_pem
  data_wo_version = 1
}

ephemeral "scaleway_secret_version" "key" {
  for_each  = scaleway_secret_version.key
  secret_id = each.value.secret_id
  revision  = tostring(each.value.revision)
}

resource "tls_self_signed_cert" "ca" {
  private_key_pem_wo         = base64decode(ephemeral.scaleway_secret_version.key["ca"].data)
  private_key_pem_wo_version = scaleway_secret_version.key["ca"].revision
  is_ca_certificate          = true
  validity_period_hours      = 87600
  early_renewal_hours        = 2160
  allowed_uses               = ["cert_signing", "crl_signing"]
  subject { common_name = "CHBRX SMTP internal CA" }
}

resource "tls_cert_request" "server" {
  private_key_pem_wo         = base64decode(ephemeral.scaleway_secret_version.key["server"].data)
  private_key_pem_wo_version = scaleway_secret_version.key["server"].revision
  dns_names                  = [var.host]
  subject { common_name = var.host }
}

resource "tls_locally_signed_cert" "server" {
  cert_request_pem              = tls_cert_request.server.cert_request_pem
  ca_private_key_pem_wo         = base64decode(ephemeral.scaleway_secret_version.key["ca"].data)
  ca_private_key_pem_wo_version = scaleway_secret_version.key["ca"].revision
  ca_cert_pem                   = tls_self_signed_cert.ca.cert_pem
  validity_period_hours         = 8760
  early_renewal_hours           = 1440
  allowed_uses                  = ["digital_signature", "server_auth"]
}

resource "kubernetes_secret_v1" "server" {
  metadata {
    name      = "postfix-key"
    namespace = var.namespace
  }
  data_wo          = { "tls.key" = base64decode(ephemeral.scaleway_secret_version.key["server"].data) }
  data_wo_revision = scaleway_secret_version.key["server"].revision
}
