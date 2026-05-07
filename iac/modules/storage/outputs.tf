output "bucket_regional_domain_name" {
  value = aws_s3_bucket.frontend.bucket_regional_domain_name
}

output "oac_id" {
  value = aws_cloudfront_origin_access_control.oac.id
}

output "redirect_function_arn" {
  value = aws_cloudfront_function.www_redirect.arn
}