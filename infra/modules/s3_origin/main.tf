# S3 origin module
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}
# Creates a PRIVATE bucket (never public) that hosts the static website assets.
# Access is granted exclusively to CloudFront via Origin Access Control (OAC)
# in the cloudfront module. Versioning is enabled to allow bucket-level rollbacks.

resource "aws_s3_bucket" "website" {
  bucket = var.bucket_name

  # Don't destroy the bucket accidentally; flip this only in test/scratch stacks.
  force_destroy = var.force_destroy

  tags = var.tags
}

# Enable versioning so every deploy keeps history → bucket-level rollback
# (aws s3api copy-object ... --version-id <id>) is always possible.
resource "aws_s3_bucket_versioning" "website" {
  bucket = aws_s3_bucket.website.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Block ALL public access. This is non-negotiable for a private origin.
resource "aws_s3_bucket_public_access_block" "website" {
  bucket                  = aws_s3_bucket.website.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Use BucketOwnerEnforced so all objects are owned by the bucket owner
# (removes the legacy acl = "public-read" footgun).
resource "aws_s3_bucket_ownership_controls" "website" {
  bucket = aws_s3_bucket.website.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

# Disable ACLs entirely (BucketOwnerEnforced already does this; we set it
# explicitly for defense in depth and to make the intent loud).
resource "aws_s3_bucket_acl" "website" {
  depends_on = [aws_s3_bucket_ownership_controls.website]

  bucket = aws_s3_bucket.website.id
  acl    = "private"
}

# Server-side encryption by default.
resource "aws_s3_bucket_server_side_encryption_configuration" "website" {
  bucket = aws_s3_bucket.website.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Lifecycle: move old object versions to cheaper storage and eventually expire.
# Useful when the design team pushes many times a day across a long campaign.
resource "aws_s3_bucket_lifecycle_configuration" "website" {
  bucket = aws_s3_bucket.website.id

  rule {
    id     = "versioning-cleanup"
    status = "Enabled"

    filter {
      prefix = ""
    }

    noncurrent_version_transition {
      noncurrent_days = 30
      storage_class   = "STANDARD_IA"
    }

    noncurrent_version_expiration {
      noncurrent_days = 90
    }
  }
}

# Bucket policy: allow CloudFront (via OAC) to read objects.
# The arn of the distribution and the OAC id are passed in; this keeps
# the s3_origin module decoupled from the cloudfront module.
data "aws_iam_policy_document" "allow_cloudfront_oac" {
  statement {
    sid     = "AllowCloudFrontServicePrincipalReadOnly"
    effect  = "Allow"
    actions = ["s3:GetObject"]

    resources = ["${aws_s3_bucket.website.arn}/*"]

    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = [var.cloudfront_distribution_arn]
    }
  }
}

resource "aws_s3_bucket_policy" "website" {
  bucket = aws_s3_bucket.website.id
  policy = data.aws_iam_policy_document.allow_cloudfront_oac.json

  # Wait until the public access block is in place; otherwise AWS rejects the
  # policy because it would (counter-intuitively) be treated as "public".
  depends_on = [aws_s3_bucket_public_access_block.website]
}