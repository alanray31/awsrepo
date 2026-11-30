variable "zone_id" {
  description = "Existing hosted zone ID. This module never creates or deletes zones."
  type        = string
}

variable "alias_records" {
  description = "Alias records, keyed by fully qualified name."
  type        = map(object({ type = string, target_name = string, target_zone_id = string }))
}
