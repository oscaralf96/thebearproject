resource "aws_s3_bucket" "frontend" {
  bucket = var.bucket_name
}

# Fix: Disable "Block Public Access" so we can serve the website
resource "aws_s3_bucket_public_access_block" "example" {
  bucket = aws_s3_bucket.frontend.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

resource "aws_s3_bucket_ownership_controls" "example" {
  bucket = aws_s3_bucket.frontend.id
  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_website_configuration" "config" {
  bucket = aws_s3_bucket.frontend.id
  index_document { suffix = "index.html" }
}

resource "aws_s3_bucket_policy" "combined_policy" {
  bucket = aws_s3_bucket.frontend.id
  
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      # 1. ACCESO PÚBLICO (Para el Website Endpoint directo)
      {
        Sid       = "PublicReadGetObject"
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.frontend.arn}/*"
      },
      # 2. ACCESO CLOUDFRONT (OAC - Crucial para que d288... funcione)
      {
        Sid       = "AllowCloudFrontServicePrincipal"
        Effect    = "Allow"
        Principal = { Service = "cloudfront.amazonaws.com" }
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.frontend.arn}/*"
        Condition = {
          StringEquals = { "AWS:SourceArn" = var.cloudfront_arn }
        }
      },
      # 3. PERMISOS PARA TU USUARIO (oscarAdmin)
      {
        Sid       = "AllowOscarAdminManage"
        Effect    = "Allow"
        Principal = { 
          AWS = "arn:aws:iam::${var.account_id}:user/oscarAdmin" 
        }
        Action    = [
          "s3:ListBucket",
          "s3:PutObject",
          "s3:GetObject",
          "s3:DeleteObject",
          "s3:GetBucketLocation"
        ]
        Resource = [
          aws_s3_bucket.frontend.arn,
          "${aws_s3_bucket.frontend.arn}/*"
        ]
      }
    ]
  })

  # Aseguramos que el bloqueo de acceso público se procese antes
  depends_on = [aws_s3_bucket_public_access_block.example]
}

output "website_endpoint" { value = aws_s3_bucket_website_configuration.config.website_endpoint }

resource "aws_cloudfront_origin_access_control" "oac" {
  name                              = "${var.bucket_name}-oac"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

resource "aws_cloudfront_function" "www_redirect" {
  name    = "${var.env_name}-www-redirect"
  runtime = "cloudfront-js-2.0"
  code    = file("${path.module}/redirect.js") # Make sure redirect.js is in this folder!
  publish = true
}