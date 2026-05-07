module "network" {
  source   = "../../modules/networking"
  env_name = "dev"
}

module "db" {
  source          = "../../modules/database"
  env_name        = var.env_name
  vpc_id          = module.network.vpc_id
  private_subnets = module.network.private_subnets
  lambda_sg_id    = module.network.lambda_sg_id
  db_user         = var.db_user
  db_password     = var.db_password
}

module "api" {
  source          = "../../modules/compute"
  env_name        = var.env_name
  private_subnets = module.network.private_subnets
  lambda_sg_id    = module.network.lambda_sg_id
  db_endpoint     = module.db.db_endpoint
  db_user         = var.db_user
  db_password     = var.db_password
  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }
}

module "delivery" {
  source                    = "../../modules/delivery"
  env_name                  = var.env_name
  s3_bucket_domain_name     = module.storage.bucket_regional_domain_name
  s3_oac_id                 = module.storage.oac_id
  www_redirect_function_arn = module.storage.redirect_function_arn

  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }
}

# Instantiate the Storage Module
module "storage" {
  source      = "../../modules/storage"
  bucket_name = var.bucket_name # Unique name for your dev bucket
  account_id  = var.account_id

  cloudfront_arn = module.delivery.cloudfront_arn
  env_name       = var.env_name


  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }
}

# Output the URL so you know where to view your React app
output "frontend_url" {
  value       = module.storage.website_endpoint
  description = "The S3 static website endpoint for the React frontend"
}