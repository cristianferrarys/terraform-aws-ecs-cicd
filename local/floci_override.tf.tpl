# Copied to the repo root as floci_override.tf by local/tf.sh and removed afterwards.
# Terraform override files replace the S3 backend and point the AWS provider at Floci.

terraform {
  backend "local" {
    path          = "local/.state/terraform.tfstate"
    workspace_dir = "local/.state/workspaces"
  }
}

provider "aws" {
  region     = var.region
  profile    = null
  access_key = "test"
  secret_key = "test"

  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
  s3_use_path_style           = true

  endpoints {
    codebuild    = "http://localhost:4566"
    codepipeline = "http://localhost:4566"
    dynamodb     = "http://localhost:4566"
    ec2          = "http://localhost:4566"
    ecr          = "http://localhost:4566"
    ecs          = "http://localhost:4566"
    elbv2        = "http://localhost:4566"
    iam          = "http://localhost:4566"
    logs         = "http://localhost:4566"
    s3           = "http://localhost:4566"
    sts          = "http://localhost:4566"
  }
}
