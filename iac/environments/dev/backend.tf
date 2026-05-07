terraform {
  backend "s3" {
        bucket         = "oscar-dev-bearlab-terraform-state"
        key            = "bearproject/terraform.tfstate"
        region         = "us-east-1"
        encrypt        = true
    }
  }
