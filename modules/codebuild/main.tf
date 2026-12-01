resource "aws_codebuild_project" "this" {
  name         = var.project_name
  service_role = aws_iam_role.codebuild.arn

  artifacts {
    type = "NO_ARTIFACTS"
  }

  environment {
    compute_type    = var.compute_type
    image           = var.build_image
    type            = "LINUX_CONTAINER"
    privileged_mode = true # Required to run Docker inside the build.

    environment_variable {
      name  = "REPOSITORY_URI"
      value = var.ecr_repository
    }
  }

  source {
    type            = "GITHUB"
    location        = "https://github.com/${var.github_repo}"
    buildspec       = var.buildspec_file
    git_clone_depth = 1
  }

  source_version = var.branch

  logs_config {
    cloudwatch_logs {
      group_name  = "/aws/codebuild/${var.project_name}"
      stream_name = "${var.project_name}-log"
    }
  }
}

resource "aws_iam_role" "codebuild" {
  name = "${var.project_name}-codebuild-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Effect    = "Allow"
      Principal = { Service = "codebuild.amazonaws.com" }
    }]
  })
}
