resource "aws_route53_record" "alias" {
  for_each = var.alias_records

  zone_id         = var.zone_id
  name            = each.key
  type            = each.value.type
  allow_overwrite = false

  alias {
    name                   = each.value.target_name
    zone_id                = each.value.target_zone_id
    evaluate_target_health = false
  }
}
