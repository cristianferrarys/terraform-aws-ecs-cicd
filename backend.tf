# Partial configuration: bucket, key, region and lock table are supplied at init time.
#   terraform init -backend-config=backend.hcl
# See backend.hcl.example.
terraform {
  backend "s3" {}
}
