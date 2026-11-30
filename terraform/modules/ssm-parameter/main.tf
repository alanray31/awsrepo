# Standard-tier String parameter for non-sensitive configuration only.
resource "aws_ssm_parameter" "this" {
  name        = var.name
  description = var.description
  type        = "String"
  tier        = "Standard"
  value       = var.value

  lifecycle {
    prevent_destroy = true
  }
}
