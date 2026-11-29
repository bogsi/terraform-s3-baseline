variable "aws_region" {
  description = "AWS Region in which to create the example bucket."
  type        = string
  default     = "eu-central-1"
}

variable "bucket_name" {
  description = "Globally unique bucket name. Change the example value before planning."
  type        = string
}
