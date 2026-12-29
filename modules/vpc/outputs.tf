output "vpc_id" {
  value = aws_vpc.this.id
}

output "public_subnet_ids" {
  value = [for s in aws_subnet.public : s.id]

  # Ensure internet routing exists before anything launches here
  depends_on = [aws_route_table_association.public]
}

output "private_subnet_ids" {
  value = [for s in aws_subnet.private : s.id]
}
