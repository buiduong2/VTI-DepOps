output "networking_context" {
  description = "Existing AWS networking resources used by the application"

  value = {
    hosted_zone_id   = data.aws_route53_zone.shared.zone_id
    hosted_zone_name = data.aws_route53_zone.shared.name
    alb_name         = data.aws_lb.shared.name
    alb_dns_name     = data.aws_lb.shared.dns_name
    alb_zone_id      = data.aws_lb.shared.zone_id
  }
}

output "application_domains" {
  description = "Application DNS records"

  value = {
    for key, record in aws_route53_record.application :
    key => record.fqdn
  }
}

output "application_urls" {
  description = "Expected public HTTPS application URLs"

  value = {
    for key, record in aws_route53_record.application :
    key => "https://${trimsuffix(record.fqdn, ".")}"
  }
}
