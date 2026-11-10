terraform {
  required_version = ">= 1.5, < 2.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region              = "us-east-1"
  profile             = "keytouch-terraform"
  shared_config_files = ["${path.module}/../aws-config"]
  allowed_account_ids = ["856551316572"]
}
