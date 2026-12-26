locals {
  clients = {
    hollybike    = { namespace = "hollybike", port = 2525 }
    hollyfilms   = { namespace = "hollyfilms-v3", port = 2526 }
    hollygaming  = { namespace = "hollygaming", port = 2527 }
    hollyweather = { namespace = "hollyweather", port = 2528 }
  }
  senders   = { for app, client in local.clients : app => "noreply@${app}.chbrx.com" }
  published = var.publish_clients ? local.clients : {}
}

# HollyFilms already advertises Scaleway MX and SPF records. Look up the
# existing domain in the selected project instead of taking ownership of it.
data "scaleway_tem_domain" "hollyfilms" {
  name       = "hollyfilms.chbrx.com"
  project_id = var.project_id
}

resource "scaleway_tem_domain" "sender" {
  for_each   = { for app, client in local.clients : app => client if app != "hollyfilms" }
  name       = "${each.key}.chbrx.com"
  accept_tos = var.accept_tem_terms
  autoconfig = false
  lifecycle { prevent_destroy = true }
}

# Namecheap owns the existing public zone. Never replace its whole record set.
output "dns_records" {
  description = "Merge these public TEM records with the authoritative zone. Review existing SPF, DMARC and MX records first."
  value = { for app, domain in scaleway_tem_domain.sender : app => {
    spf   = { name = domain.name, type = "TXT", value = domain.spf_value }
    dkim  = { name = "${trimsuffix(trimsuffix(domain.dkim_name, "."), ".${domain.name}")}.${domain.name}", type = "TXT", value = domain.dkim_config }
    dmarc = { name = "_dmarc.${domain.name}", type = "TXT", value = domain.dmarc_config }
    mx    = { name = domain.name, type = "MX", value = domain.mx_config, priority = domain.mx_priority }
  } }
}

resource "scaleway_tem_domain_validation" "sender" {
  for_each  = local.published
  domain_id = each.key == "hollyfilms" ? data.scaleway_tem_domain.hollyfilms.id : scaleway_tem_domain.sender[each.key].id
  lifecycle {
    postcondition {
      condition     = self.validated
      error_message = "Scaleway did not validate the sending domain."
    }
  }
}
