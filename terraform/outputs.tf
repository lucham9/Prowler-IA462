output "scanner_role_arn" {
  value = aws_iam_role.scanner.arn
}
output "demo_security_group_arn" {
  value = "arn:${data.aws_partition.current.partition}:ec2:${var.aws_region}:${var.expected_account_id}:security-group/${aws_security_group.demo.id}"
}
output "demo_security_group_id" {
  value = aws_security_group.demo.id
}
output "demo_public_ssh" {
  value = var.demo_public_ssh
}
output "aws_region" {
  value = var.aws_region
}
output "aws_account_id" {
  value     = data.aws_caller_identity.current.account_id
  sensitive = true
}
