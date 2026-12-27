import boto3
import json

endpoint = "http://localhost:14566"

def client(service):
    return boto3.client(
        service,
        endpoint_url=endpoint,
        region_name="us-east-1"
    )

def mostrar(titulo, datos):
    print(f"\n=== {titulo} ===")
    print(json.dumps(datos, indent=2, default=str))

# DynamoDB
ddb = client("dynamodb")

tabla = ddb.describe_table(
    TableName="ea2-prestamos"
)["Table"]

mostrar("DynamoDB", {
    "Nombre": tabla["TableName"],
    "Estado": tabla["TableStatus"],
    "Clave": tabla["KeySchema"]
})

# Lambda
lambda_client = client("lambda")

funcion = lambda_client.get_function_configuration(
    FunctionName="ea2-prestamos-lambda"
)

mostrar("Lambda", {
    "Nombre": funcion["FunctionName"],
    "Runtime": funcion["Runtime"],
    "Handler": funcion["Handler"]
})

# API Gateway
gateway = client("apigateway")

apis = gateway.get_rest_apis()["items"]

api = next(a for a in apis if a["name"] == "ea2-equipos-api")

mostrar("API Gateway", api)

# Stage
stages = gateway.get_stages(restApiId=api["id"])

mostrar("Stages", stages)