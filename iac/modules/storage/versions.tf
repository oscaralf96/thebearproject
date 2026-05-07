terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.2.0" # Match your root version
      # This is the "Bridge" that connects the alias to the module
      configuration_aliases = [ aws.us_east_1 ]
    }
  }
}