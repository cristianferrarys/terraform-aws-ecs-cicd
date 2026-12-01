# One-time setup of the remote state backend. Run with local state:
#   cd bootstrap && terraform init && terraform apply
terraform {
  required_version = ">= 1.5.7"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.66"
    }
  }
}

variable "region" {
  description = "AWS region for the state bucket."
  type        = string
  default     = "us-west-2"
}

variable "aws_profile" {
  description = "AWS CLI profile. Leave null to use environment credentials."
  type        = string
  default     = null
}

variable "bucket_name" {
  description = "Globally unique name for the state bucket."
  type        = string
}

variable "table_name" {
  description = "DynamoDB table name for state locking."
  type        = string
  default     = "terraform-locks"
}

provider "aws" {
  region  = var.region
  profile = var.aws_profile
}

module "tf_state" {
  source      = "../modules/tf-state"
  bucket_name = var.bucket_name
  table_name  = var.table_name
}

output "backend_config" {
  description = "Values to copy into backend.hcl."
  value = {
    bucket         = module.tf_state.bucket_name
    dynamodb_table = module.tf_state.lock_table_name
    region         = var.region
  }
}
