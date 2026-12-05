provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "tero"
      Environment = var.environment
      ManagedBy   = "terraform"
    }
  }
}
