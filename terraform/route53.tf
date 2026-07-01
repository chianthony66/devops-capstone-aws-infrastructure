resource "aws_route53_zone" "novaracloud" {
  name = "novaracloud.online"

  tags = {
    Name        = "novaracloud-hosted-zone"
    Environment = "production"
    Project     = "novara-capstone"
  }
}
