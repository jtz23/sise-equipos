resource "aws_dynamodb_table" "prestamos" {
  name         = "ea2-prestamos"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "id"

  attribute {
    name = "id"
    type = "S"
  }
}