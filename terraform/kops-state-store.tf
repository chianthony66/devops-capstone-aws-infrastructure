resource "aws_s3_bucket" "kops_state_store" {
  bucket = "novara-capstone-kops-state-chianthony66"

  tags = {
    Name        = "novara-kops-state-store"
    Environment = "production"
    Project     = "novara-capstone"
  }
}

resource "aws_s3_bucket_versioning" "kops_state_store_versioning" {
  bucket = aws_s3_bucket.kops_state_store.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "kops_state_store_encryption" {
  bucket = aws_s3_bucket.kops_state_store.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "kops_state_store_public_access" {
  bucket = aws_s3_bucket.kops_state_store.id

  block_public_acls       = true
  ignore_public_acls      = true
  block_public_policy     = true
  restrict_public_buckets = true
}
