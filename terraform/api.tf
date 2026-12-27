resource "aws_api_gateway_rest_api" "equipos" {
  name        = "ea2-equipos-api"
  description = "API REST de prestamos SISE"

  endpoint_configuration {
    types = ["REGIONAL"]
  }
}

resource "aws_api_gateway_resource" "health" {
  rest_api_id = aws_api_gateway_rest_api.equipos.id
  parent_id   = aws_api_gateway_rest_api.equipos.root_resource_id
  path_part   = "health"
}

resource "aws_api_gateway_resource" "prestamos" {
  rest_api_id = aws_api_gateway_rest_api.equipos.id
  parent_id   = aws_api_gateway_rest_api.equipos.root_resource_id
  path_part   = "prestamos"
}

resource "aws_api_gateway_resource" "prestamo_id" {
  rest_api_id = aws_api_gateway_rest_api.equipos.id
  parent_id   = aws_api_gateway_resource.prestamos.id
  path_part   = "{id}"
}

locals {
  routes = {
    health = {
      resource_id = aws_api_gateway_resource.health.id
      method      = "GET"
    }

    create_prestamo = {
      resource_id = aws_api_gateway_resource.prestamos.id
      method      = "POST"
    }

    get_prestamo = {
      resource_id = aws_api_gateway_resource.prestamo_id.id
      method      = "GET"
    }
  }
}

resource "aws_api_gateway_method" "routes" {
  for_each = local.routes

  rest_api_id   = aws_api_gateway_rest_api.equipos.id
  resource_id   = each.value.resource_id
  http_method   = each.value.method
  authorization = "NONE"

  request_parameters = each.key == "get_prestamo" ? {
    "method.request.path.id" = true
  } : {}
}

resource "aws_api_gateway_integration" "routes" {
  for_each = local.routes

  rest_api_id = aws_api_gateway_rest_api.equipos.id
  resource_id = each.value.resource_id
  http_method = aws_api_gateway_method.routes[each.key].http_method

  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.prestamos.invoke_arn
}

resource "aws_lambda_permission" "api_gateway" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.prestamos.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.equipos.execution_arn}/dev/*/*"
}

resource "aws_api_gateway_deployment" "equipos" {
  rest_api_id = aws_api_gateway_rest_api.equipos.id

  triggers = {
    redeployment = sha1(jsonencode([
      aws_api_gateway_method.routes,
      aws_api_gateway_integration.routes
    ]))
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_api_gateway_stage" "dev" {
  rest_api_id   = aws_api_gateway_rest_api.equipos.id
  deployment_id = aws_api_gateway_deployment.equipos.id
  stage_name    = "dev"
}