output "s3_bucket_name" {
  value = aws_s3_bucket.daily.bucket
}

output "lambda_name" {
  value = aws_lambda_function.daily_uploader.function_name
}

output "event_rule_name" {
  value = aws_cloudwatch_event_rule.daily_rule.name
}
