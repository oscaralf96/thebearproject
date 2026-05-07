variable "bucket_name" {
    type = string
}

variable "account_id" {
  type = string
}

variable "cloudfront_arn" {
  type        = string
  description = "The ARN of the CloudFront distribution"
}

variable "env_name" {
  type = string
}