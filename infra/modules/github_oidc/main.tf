# GitHub OIDC module
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}
# Lets GitHub Actions assume an IAM role WITHOUT long-lived access keys.
# The trust policy limits which repo/branch can assume the role, and the
# permission policy is scoped to ONLY the S3 bucket and CloudFront
# distribution managed by this stack.

# 1. Register GitHub as an identity provider in IAM.
resource "aws_iam_openid_connect_provider" "github" {
  url             = "https://token.actions.githubusercontent.com"
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = ["6938fd4d98bab03faadb97b84323e2ed91fe3d57"] # GitHub's root CA thumbprint

  tags = var.tags
}

# 2. Trust policy: only the configured repo + branch (ref) can assume this role.
data "aws_iam_policy_document" "trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:${var.github_repo}:ref:refs/heads/${var.github_branch}"]
    }
  }
}

resource "aws_iam_role" "deployer" {
  name               = "${var.project_name}-github-deployer"
  assume_role_policy = data.aws_iam_policy_document.trust.json
  tags               = var.tags
}

# 3. Permission policy: s3 sync (Put/Get/List/Delete) on the bucket only,
#    plus cloudfront:CreateInvalidation on the distribution only.
data "aws_iam_policy_document" "deployer_permissions" {
  statement {
    effect = "Allow"
    actions = [
      "s3:ListBucket",
      "s3:GetBucketLocation",
    ]
    resources = [var.s3_bucket_arn]
  }

  statement {
    effect = "Allow"
    actions = [
      "s3:PutObject",
      "s3:GetObject",
      "s3:DeleteObject",
    ]
    resources = ["${var.s3_bucket_arn}/*"]
  }

  statement {
    effect    = "Allow"
    actions   = ["cloudfront:CreateInvalidation"]
    resources = [var.cloudfront_distribution_arn]
  }
}

resource "aws_iam_role_policy" "deployer" {
  name   = "${var.project_name}-deploy-permissions"
  role   = aws_iam_role.deployer.id
  policy = data.aws_iam_policy_document.deployer_permissions.json
}