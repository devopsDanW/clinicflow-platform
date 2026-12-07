output "public_alb_sg_id" {
  value = aws_security_group.public_alb.id
  description = "Security group ID for the public ALB"
}

output "web_sg_id" {
  value = aws_security_group.web.id
  description = "Security group ID for the web tier"
}

output "internal_alb_sg_id" {
  value = aws_security_group.internal_alb.id
  description = "Security group ID for the internal ALB"
}

output "api_sg_id" {
  value = aws_security_group.api.id
  description = "Security group ID for the api tier"
}

output "db_sg_id" {
    value = aws_security_group.db.id
    description = "Security group ID for the database tier"
}