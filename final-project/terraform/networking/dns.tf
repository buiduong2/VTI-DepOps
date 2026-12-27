locals {
  applications = {
    dashboard = "dashboard"
    auth      = "auth"
    backend   = "api"
  }

  domain_name = trimsuffix(data.aws_route53_zone.shared.name, ".")
}

resource "aws_route53_record" "application" {
  for_each = local.applications

  zone_id = data.aws_route53_zone.shared.zone_id
  name    = "${var.owner}-${var.project_name}-${each.value}.${local.domain_name}"
  type    = "A"

  allow_overwrite = false

  alias {
    name                   = "dualstack.${data.aws_lb.shared.dns_name}"
    zone_id                = data.aws_lb.shared.zone_id
    evaluate_target_health = true
  }
}
