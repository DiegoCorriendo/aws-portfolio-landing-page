output "role_arn" {
  description = "ARN of the IAM role GitHub Actions should assume. Put this in the workflow's role-to-assume."
  value       = aws_iam_role.deployer.arn
}