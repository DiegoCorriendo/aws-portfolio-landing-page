output "alerts_topic_arn" {
  description = "SNS topic arn where CloudWatch alarms are published."
  value       = aws_sns_topic.alerts.arn
}