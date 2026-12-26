# A separate state keeps DNS authority out of the cluster and TEM credentials
# out of the DNS job. Only the public dns_records output crosses this boundary.
variable "records" {
  description = "Public records from terraform -chdir=smtp output -json dns_records."
  type = map(map(object({
    name     = string
    type     = string
    value    = string
    priority = optional(number)
  })))
  validation {
    condition = toset(keys(var.records)) == toset(["hollybike", "hollygaming", "hollyweather"]) && alltrue([
      for app, records in var.records :
      toset(keys(records)) == toset(["spf", "dkim", "dmarc", "mx"]) && alltrue([
        for kind, r in records :
        length(trimspace(r.value)) > 0 && r.type == (kind == "mx" ? "MX" : "TXT") &&
        (kind == "dkim" ? can(regex("^[A-Za-z0-9_-]+[.]_domainkey[.]${app}[.]chbrx[.]com$", r.name)) :
        r.name == (kind == "dmarc" ? "_dmarc.${app}.chbrx.com" : "${app}.chbrx.com"))
      ])
    ])
    error_message = "Only the new application's SPF, DKIM, DMARC and MX records are in scope. Never manage the apex or HollyFilms here."
  }
}

resource "namecheap_domain_records" "smtp" {
  domain = "chbrx.com"
  mode   = "MERGE"
  dynamic "record" {
    for_each = merge([for app, records in var.records : { for kind, r in records : "${app}-${kind}" => r }]...)
    content {
      hostname = trimsuffix(record.value.name, ".chbrx.com")
      type     = record.value.type
      address  = record.value.value
      mx_pref  = record.value.priority
      ttl      = 300
    }
  }
  lifecycle { prevent_destroy = true }
}
