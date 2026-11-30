# Educational lab server. RDP stays closed; use Session Manager port forwarding.
data "aws_ssm_parameter" "ami" {
  name = "/aws/service/ami-windows-latest/Windows_Server-${var.windows_version}-English-Full-Base"
}

module "instance" {
  source = "../ec2-instance"

  name                  = var.name
  ami_id                = nonsensitive(data.aws_ssm_parameter.ami.value)
  instance_type         = var.instance_type
  subnet_id             = var.subnet_id
  vpc_id                = var.vpc_id
  instance_profile_name = var.instance_profile_name
  kms_key_arn           = var.kms_key_arn
  root_volume_size      = var.root_volume_size
  egress_cidr_blocks    = var.egress_cidr_blocks
}
