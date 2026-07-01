# DNS Module
resource "aws_route53_zone" "main" {
  name = var.domain_name

  tags = {
    Name        = "${var.domain_name}-hosted-zone"
    Environment = "production"
    Project     = "novara-capstone"
  }
}
