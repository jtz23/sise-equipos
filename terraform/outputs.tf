output "table_name" {
  value = aws_dynamodb_table.prestamos.name
}

output "lambda_name" {
  value = aws_lambda_function.prestamos.function_name
}

output "api_id" {
  value = aws_api_gateway_rest_api.equipos.id
}

output "stage" {
  value = aws_api_gateway_stage.dev.stage_name
}

output "url_host" {
  value = "http://localhost:${var.host_port}/restapis/${aws_api_gateway_rest_api.equipos.id}/dev/_user_request_"
}

output "url_docker" {
  value = "http://floci:4566/restapis/${aws_api_gateway_rest_api.equipos.id}/dev/_user_request_"
}

output "url_kubernetes" {
  value = "http://host.docker.internal:${var.host_port}/restapis/${aws_api_gateway_rest_api.equipos.id}/dev/_user_request_"
}