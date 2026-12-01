# Values for the Floci emulator. Fake ARNs are fine: nothing reaches real AWS.
region = "us-east-1"

codestar_connection_arn = "arn:aws:codeconnections:us-east-1:000000000000:connection/00000000-0000-0000-0000-000000000000"

environments = {
  # Not "local": Floci's ECR fails to push the tag "latest" to a repository named "local".
  sandbox = {
    github_repo = "example/app"
    branch      = "main"
  }
}
