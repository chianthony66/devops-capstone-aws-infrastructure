output "node_role_arn" {
  description = "ARN of the node IAM role"
  value       = aws_iam_role.kops_nodes.arn
}

output "instance_profile_name" {
  description = "Name of the instance profile"
  value       = aws_iam_instance_profile.kops_nodes.name
}
