output "aws_region" {
  description = "Configured AWS region"
  value       = var.aws_region
}

output "ecr_repository_url" {
  description = "The Amazon ECR repository URL to push Docker images"
  value       = aws_ecr_repository.app.repository_url
}

output "eks_cluster_name" {
  description = "The name of the Amazon EKS cluster"
  value       = aws_eks_cluster.main.name
}

output "eks_cluster_endpoint" {
  description = "The endpoint for the Amazon EKS Kubernetes API server"
  value       = aws_eks_cluster.main.endpoint
}

output "rds_endpoint" {
  description = "The connection endpoint for the RDS PostgreSQL database"
  value       = aws_db_instance.postgres.endpoint
}

output "rds_address" {
  description = "The hostname of the RDS PostgreSQL database"
  value       = aws_db_instance.postgres.address
}

output "update_kubeconfig_command" {
  description = "Command to configure kubectl to connect to your EKS cluster"
  value       = "aws eks update-kubeconfig --region ${var.aws_region} --name ${aws_eks_cluster.main.name}"
}

output "database_url_template" {
  description = "Template to use when creating the Kubernetes secret DATABASE_URL"
  value       = "postgresql://${var.db_username}:${var.db_password}@${aws_db_instance.postgres.endpoint}/${var.db_name}?sslmode=require"
  sensitive   = true
}

