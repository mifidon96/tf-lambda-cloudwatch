# IAM role for Lambda
resource "aws_iam_role" "lambda_role" {
  name = "morgan-lambda-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}

# Attach basic Lambda execution policy
resource "aws_iam_role_policy_attachment" "lambda_policy" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# Lambda function
resource "aws_lambda_function" "morgan_lambda" {
  filename         = "lambda.zip"
  function_name    = "morgan-lambda"
  role             = aws_iam_role.lambda_role.arn
  handler          = "lambda.handler"
  runtime          = "python3.11"
  source_code_hash = filebase64sha256("lambda.zip")

  tags = {
    Name    = "morgan-lambda"
    Project = "tf-lambda-cloudwatch"
  }
}

# CloudWatch alarm - triggers if Lambda errors > 0
resource "aws_cloudwatch_metric_alarm" "lambda_errors" {
  alarm_name          = "morgan-lambda-errors"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "Errors"
  namespace           = "AWS/Lambda"
  period              = 60
  statistic           = "Sum"
  threshold           = 0
  alarm_description   = "Triggers if Lambda function errors exceed 0"

  dimensions = {
    FunctionName = aws_lambda_function.morgan_lambda.function_name
  }

  tags = {
    Name    = "morgan-lambda-alarm"
    Project = "tf-lambda-cloudwatch"
  }
}