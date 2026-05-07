# 1. SSL Certificate (Must be in us-east-1)
resource "aws_acm_certificate" "cert" {
  # If you have a provider alias for us-east-1, use it here: 
  provider = aws.us_east_1 
  domain_name       = "the-bear-lab.com"
  subject_alternative_names = ["www.the-bear-lab.com"]
  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }
}

# 2. DNS Record for Certificate Validation
resource "aws_route53_record" "cert_validation" {
  for_each = {
    for dvo in aws_acm_certificate.cert.domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  }

  allow_overwrite = true
  name            = each.value.name
  records         = [each.value.record]
  ttl             = 60
  type            = each.value.type
  zone_id         = data.aws_route53_zone.main.zone_id
}

# 3. CloudFront Distribution (The Full Block)
resource "aws_cloudfront_distribution" "cdn" {
  enabled             = true
  is_ipv6_enabled     = true
  default_root_object = "index.html"
  aliases             = ["the-bear-lab.com", "www.the-bear-lab.com"]
  price_class         = "PriceClass_100"

  # REQUIRED BLOCK: Origin
  origin {
    domain_name              = var.s3_bucket_domain_name  # aws_s3_bucket.frontend.bucket_regional_domain_name
    origin_id                = "S3Origin"
    origin_access_control_id = var.s3_oac_id              # aws_cloudfront_origin_access_control.oac.id
  }

  # REQUIRED BLOCK: Default Cache Behavior
  default_cache_behavior {
    allowed_methods  = ["GET", "HEAD"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "S3Origin"
    
    # Link the function to the "viewer-request" event
    function_association {
      event_type   = "viewer-request"
      function_arn = var.www_redirect_function_arn      #aws_cloudfront_function.www_redirect.arn
    }

    forwarded_values {
      query_string = false
      cookies {
        forward = "none"
      }
    }

    viewer_protocol_policy = "redirect-to-https"
    min_ttl                = 0
    default_ttl            = 3600
    max_ttl                = 86400
  }

  # REQUIRED BLOCK: Restrictions
  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  # REQUIRED BLOCK: Viewer Certificate
  viewer_certificate {
    acm_certificate_arn      = aws_acm_certificate.cert.arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }
}

# 4. Route 53 Alias Record
data "aws_route53_zone" "main" {
  name         = "the-bear-lab.com."
  private_zone = false
}

# Record 1: Root (the-bear-lab.com)
resource "aws_route53_record" "root" {
  zone_id = data.aws_route53_zone.main.zone_id
  name    = "the-bear-lab.com"
  type    = "A"
  alias {
    name                   = aws_cloudfront_distribution.cdn.domain_name
    zone_id                = aws_cloudfront_distribution.cdn.hosted_zone_id
    evaluate_target_health = false
  }
}

# Record 2: WWW (www.the-bear-lab.com)
resource "aws_route53_record" "www" {
  zone_id = data.aws_route53_zone.main.zone_id
  name    = "www.the-bear-lab.com"
  type    = "A"
  alias {
    name                   = aws_cloudfront_distribution.cdn.domain_name
    zone_id                = aws_cloudfront_distribution.cdn.hosted_zone_id
    evaluate_target_health = false
  }
}

resource "aws_ses_domain_identity" "main" {
  domain = "the-bear-lab.com"
}

# Esto crea los registros DNS necesarios en Route 53 automáticamente
resource "aws_route53_record" "ses_verification" {
  zone_id = data.aws_route53_zone.main.zone_id
  name    = "_amazonses.${aws_ses_domain_identity.main.id}"
  type    = "TXT"
  ttl     = "600"
  records = [aws_ses_domain_identity.main.verification_token]
}

output "cloudfront_arn" {
  value = aws_cloudfront_distribution.cdn.arn
}