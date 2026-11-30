# Encrypted Standard-tier parameter. The value is still stored in Terraform state.
resource "aws_ssm_parameter" "this" {
  name        = var.name
  description = var.description
  type        = "SecureString"
  key_id      = var.kms_key_id
  tier        = "Standard"
  value       = var.value

  lifecycle {
    prevent_destroy = true
  }
}
