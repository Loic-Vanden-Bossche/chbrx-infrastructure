resource "scaleway_iam_application" "postfix" {
  name = "chbrx-postfix"
}

resource "scaleway_iam_policy" "send" {
  name           = "chbrx-smtp-only"
  application_id = scaleway_iam_application.postfix.id
  rule {
    project_ids          = [var.project_id]
    permission_set_names = ["TransactionalEmailEmailSmtpCreate"]
  }
}

resource "scaleway_secret" "smtp" {
  name = "chbrx-postfix-smtp"
}

resource "terraform_data" "rotation" {
  triggers_replace = var.credential_revision
}

resource "scaleway_iam_api_key" "smtp" {
  application_id     = scaleway_iam_application.postfix.id
  default_project_id = var.project_id
  secret_id          = scaleway_secret.smtp.id
  lifecycle {
    create_before_destroy = true
    replace_triggered_by  = [terraform_data.rotation]
  }
}

ephemeral "scaleway_secret_version" "smtp" {
  secret_id  = scaleway_secret.smtp.id
  revision   = "latest"
  depends_on = [scaleway_iam_api_key.smtp]
}

resource "kubernetes_secret_v1" "smtp" {
  metadata {
    name      = "postfix-upstream"
    namespace = var.namespace
  }
  data_wo_revision = var.credential_revision
  data_wo = {
    sasl = "[smtp.tem.scaleway.com]:587 ${var.project_id}:${base64decode(ephemeral.scaleway_secret_version.smtp.data)}"
  }
}
