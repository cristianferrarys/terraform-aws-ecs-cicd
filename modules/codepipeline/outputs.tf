output "pipeline_name" {
  description = "CodePipeline name."
  value       = aws_codepipeline.this.name
}

output "artifact_bucket" {
  description = "S3 bucket used for pipeline artifacts."
  value       = aws_s3_bucket.artifact_store.bucket
}
