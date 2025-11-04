data "aws_availability_zones" "available" {
  state = "available"
}

data "aws_vpc" "default" {
  default = true
}

data "aws_route_table" "main" {
  vpc_id = aws_vpc.main.id # Replace aws_vpc.this.id with the actual ID of your VPC

  filter {
    name   = "association.main"
    values = ["true"]
  }
}