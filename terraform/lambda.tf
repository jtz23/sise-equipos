resource "aws_lambda_function" "prestamos" {
  function_name = "ea2-prestamos-lambda"
  role          = aws_iam_role.lambda_role.arn

  runtime = "python3.12"
  handler = "app.handler"

  filename         = "${path.module}/../dist/lambda.zip"
  source_code_hash = filebase64sha256("${path.module}/../dist/lambda.zip")

  timeout     = 30
  memory_size = 128

  environment {
    variables = {
      TABLE_NAME   = aws_dynamodb_table.prestamos.name
      DDB_ENDPOINT = "http://floci:4566"
    }
  }

  depends_on = [
    aws_iam_role_policy.lambda_policy
  ]
}