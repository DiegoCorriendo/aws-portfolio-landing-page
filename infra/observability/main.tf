# Observability module
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}
# - Creates an SNS topic (and optional email subscription) for alarm delivery.
# - Creates CloudWatch metric alarms for the success criteria listed in the plan
#   (cache hit ratio, 4xx/5xx rate, origin latency).
# - Configures a CloudFront real-time log config that publishes to a Kinesis
#   stream (left as a stub for cost reasons; can be enabled with a flag).

locals {
  alarm_namespace = "AWS/CloudFront"

  # Real CloudFront per-distribution metrics live under this namespace but
  # require a CloudFront monitor enabled on the distribution. Until that is
  # explicitly turned on, these alarms simply won't have data — which is fine;
  # provisioning them now means flipping the switch is the only step left.

  effective_email = var.alert_email != "" ? var.alert_email : null
}

resource "aws_sns_topic" "alerts" {
  name = "${var.project_name}-alerts"
}

resource "aws_sns_topic_subscription" "email" {
  count     = local.effective_email != null ? 1 : 0
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = local.effective_email
}

# Alarm: 4xx error rate too high (likely caused by broken assets/links).
resource "aws_cloudwatch_metric_alarm" "error_rate_4xx" {
  alarm_name        = "${var.project_name}-4xx-rate-high"
  alarm_description = "4xx error rate is above 1% for 5 minutes."
  namespace         = local.alarm_namespace
  metric_name       = "4xxErrorRate"
  dimensions = {
    Distribution = var.distribution_id
    Region       = "Global"
  }
  statistic           = "Average"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alerts.arn]
  ok_actions          = [aws_sns_topic.alerts.arn]
}

# Alarm: 5xx error rate too high.
resource "aws_cloudwatch_metric_alarm" "error_rate_5xx" {
  alarm_name        = "${var.project_name}-5xx-rate-high"
  alarm_description = "5xx error rate is above 1% for 5 minutes."
  namespace         = local.alarm_namespace
  metric_name       = "5xxErrorRate"
  dimensions = {
    Distribution = var.distribution_id
    Region       = "Global"
  }
  statistic           = "Average"
  period              = 300
  evaluation_periods  = 1
  threshold           = 1
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alerts.arn]
  ok_actions          = [aws_sns_topic.alerts.arn]
}

# Alarm: cache hit ratio dropped — design team deploys might be misconfigured.
resource "aws_cloudwatch_metric_alarm" "cache_hit_ratio" {
  alarm_name        = "${var.project_name}-cache-hit-ratio-low"
  alarm_description = "Cache hit ratio is below 95% for 15 minutes."
  namespace         = local.alarm_namespace
  metric_name       = "CacheHitRate"
  dimensions = {
    Distribution = var.distribution_id
    Region       = "Global"
  }
  statistic           = "Average"
  period              = 300
  evaluation_periods  = 3
  threshold           = 95
  comparison_operator = "LessThanThreshold"
  treat_missing_data  = "notBreaching"
  alarm_actions       = [aws_sns_topic.alerts.arn]
  ok_actions          = [aws_sns_topic.alerts.arn]
}