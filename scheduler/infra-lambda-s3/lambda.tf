resource "aws_lambda_function" "daily_uploader" {
  filename         = "${path.module}/lambda_package/${var.lambda_name}.zip"
  function_name    = var.lambda_name
  role             = aws_iam_role.lambda_role.arn
  handler          = "handler.lambda_handler"
  runtime          = "python3.9"
  source_code_hash = filebase64sha256("${path.module}/lambda_package/${var.lambda_name}.zip")
  timeout          = 30
  memory_size      = 128

  environment {
    variables = {
      BUCKET_NAME = aws_s3_bucket.daily.bucket
    }
  }
}
