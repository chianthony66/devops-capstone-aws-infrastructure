terraform {
  backend "s3" {
    bucket         = "novara-capstone-tf-state-chianthony66"
    key            = "terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-state-locks"
    encrypt        = true
  }
}
