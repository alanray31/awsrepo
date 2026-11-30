# Add subscriptions separately. Email subscriptions must be confirmed by the recipient.
resource "aws_sns_topic" "this" {
  name              = var.name
  kms_master_key_id = var.kms_key_arn
}
