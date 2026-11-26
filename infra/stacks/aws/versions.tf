terraform {
  required_version = ">= 1.10.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
  # Configuración parcial: `tofu init -backend-config=envs/<env>.s3.hcl`.
  # S3 con bloqueo nativo (use_lockfile), sin DynamoDB.
  backend "s3" {}
}

provider "aws" {
  region = var.region
  default_tags {
    tags = {
      project     = "cloud-starter"
      environment = var.environment
      repository  = var.repository
    }
  }
}
