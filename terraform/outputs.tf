output "route53_name_servers" {
  description = "Route53 name servers for GoDaddy delegation"

  value = aws_route53_zone.novaracloud.name_servers
}

output "kops_state_store_bucket" {
  description = "Kops state store bucket"

  value = aws_s3_bucket.kops_state_store.bucket
}

output "terraform_backend_bucket" {
  description = "Terraform backend bucket"

  value = aws_s3_bucket.terraform_state.bucket
}
