data "aws_route53_zone" "shared" {
  zone_id = var.hosted_zone_id
}

data "aws_lb" "shared" {
  name = var.shared_alb_name
}
