terraform {
  required_version = "~> 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.2.0"
    }
  }
}

provider "aws" {
  region  = var.aws_region
  profile = var.aws_profile # This links to your local credentials
}
provider "aws" {
  alias   = "us_east_1"
  region  = "us-east-1"
  profile = "bearlab-dev"
}