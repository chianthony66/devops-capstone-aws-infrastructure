resource "aws_route53_zone" "kops" {
  name = "k8s.novaracloud.online"

  tags = {
    Name        = "novara-kops-hosted-zone"
    Environment = "production"
    Project     = "novara-capstone"
  }
}
