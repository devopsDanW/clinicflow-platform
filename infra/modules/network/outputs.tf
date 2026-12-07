output "vpc_id" {
  value       = aws_vpc.this.id
  description = "The VPC ID"
}

output "public_subnet_ids" {
  value       = aws_subnet.public[*].id
  description = "IDs of the two public subnets"
}

output "web_subnet_ids" {
  value       = aws_subnet.web[*].id
  description = "IDs of the two web subnets"
}

output "app_subnet_ids" {
  value       = aws_subnet.app[*].id
  description = "IDs of the two app subnets"
}

output "data_subnet_ids" {
  value       = aws_subnet.data[*].id
  description = "IDs of the two data subnets"
}