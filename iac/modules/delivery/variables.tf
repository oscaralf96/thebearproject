variable "env_name" { type = string }
variable "s3_bucket_domain_name" { type = string }
variable "s3_oac_id" { type = string }
# Add this if your redirect function is inside this module or passed in
variable "www_redirect_function_arn" { type = string }