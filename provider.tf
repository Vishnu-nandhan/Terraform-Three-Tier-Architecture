terraform {

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

# Configure the AWS Provider
provider "aws" {
  alias = "ap_south_1"
  region = "ap-south-1"
}

provider "aws" {
  alias = "us_east_1"
  region = "us-east-1"
}   