provider "aws" {
  region  = var.region
  profile = var.aws_profile

  default_tags {
    tags = {
      Project     = "ecs-cicd"
      Environment = local.env_name
      ManagedBy   = "terraform"
    }
  }
}
