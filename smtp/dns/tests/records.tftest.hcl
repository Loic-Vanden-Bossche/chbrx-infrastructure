mock_provider "namecheap" {}

run "merge_only_mail" {
  command = plan
  variables {
    records = { for app in ["hollybike", "hollygaming", "hollyweather"] : app => {
      spf   = { name = "${app}.chbrx.com", type = "TXT", value = "v=spf1 -all" }
      dkim  = { name = "test._domainkey.${app}.chbrx.com", type = "TXT", value = "v=DKIM1; p=test" }
      dmarc = { name = "_dmarc.${app}.chbrx.com", type = "TXT", value = "v=DMARC1; p=none" }
      mx    = { name = "${app}.chbrx.com", type = "MX", value = "mx.example.org", priority = 10 }
    } }
  }
  assert {
    condition     = namecheap_domain_records.smtp.mode == "MERGE" && length(namecheap_domain_records.smtp.record) == 12 && alltrue([for r in namecheap_domain_records.smtp.record : !contains(["@", "hollyfilms"], r.hostname)])
    error_message = "Manage exactly three new sending domains without replacing the existing zone."
  }
}

run "reject_root" {
  command = plan
  variables { records = { apex = { spf = { name = "chbrx.com", type = "TXT", value = "v=spf1 -all" } } } }
  expect_failures = [var.records]
}
