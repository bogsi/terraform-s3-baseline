output "bucket_name" {
  description = "Name of the example artifact bucket."
  value       = module.artifact_bucket.bucket_name
}

output "bucket_arn" {
  description = "ARN of the example artifact bucket."
  value       = module.artifact_bucket.bucket_arn
}
