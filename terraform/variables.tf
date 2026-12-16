variable "aws_region" {
  type    = string
  default = "us-east-2"
  validation {
    condition     = var.aws_region == "us-east-2"
    error_message = "This sandbox and its bootstrap policies are restricted to Ohio (us-east-2)."
  }
}

variable "expected_account_id" {
  type        = string
  description = "Account guardrail: must match the account you intend to use."
  validation {
    condition     = can(regex("^[0-9]{12}$", var.expected_account_id))
    error_message = "Supply a 12-digit AWS account ID."
  }
}

variable "trusted_principal_arn" {
  type        = string
  description = "Exact IAM user or IAM role ARN; never an STS session ARN or root."
  validation {
    condition     = can(regex("^arn:aws:iam::[0-9]{12}:(user|role)/.+$", var.trusted_principal_arn))
    error_message = "Use an IAM user or role ARN, not root or an assumed-role session ARN."
  }
}

variable "demo_public_ssh" {
  type        = bool
  default     = false
  description = "Opt-in test rule on an unattached security group. Keep false outside the baseline demo."
}
