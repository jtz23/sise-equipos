terraform {
  required_version = ">= 1.13.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "5.100.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"

  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_region_validation      = true

  endpoints {
    dynamodb   = "http://floci:4566"
    iam        = "http://floci:4566"
    lambda     = "http://floci:4566"
    apigateway = "http://floci:4566"
    sts        = "http://floci:4566"
  }
}