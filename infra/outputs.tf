output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.myvpc.id
}

output "vpc_cidr" {
  description = "CIDR block of the VPC"
  value       = aws_vpc.myvpc.cidr_block
}

output "subnet_1_id" {
  description = "ID of subnet 1"
  value       = aws_subnet.subnet_1.id
}

output "subnet_2_id" {
  description = "ID of subnet 2"
  value       = aws_subnet.subnet_2.id
}

output "internet_gateway_id" {
  description = "ID of the Internet Gateway"
  value       = aws_internet_gateway.gw.id
}

output "route_table_id" {
  description = "ID of the public route table"
  value       = aws_route_table.public_rt.id
}

output "region" {
  description = "AWS region"
  value       = var.aws_region
}

# EKS IAM Outputs
output "eks_cluster_role_arn" {
  description = "ARN of the EKS cluster IAM role"
  value       = aws_iam_role.eks_cluster_role.arn
}

output "eks_cluster_role_name" {
  description = "Name of the EKS cluster IAM role"
  value       = aws_iam_role.eks_cluster_role.name
}

output "eks_nodes_role_arn" {
  description = "ARN of the EKS nodes IAM role"
  value       = aws_iam_role.eks_nodes_role.arn
}

# EKS Cluster Outputs
output "eks_cluster_id" {
  description = "ID do cluster EKS"
  value       = aws_eks_cluster.eks_cluster.id
}

output "eks_cluster_endpoint" {
  description = "Endpoint do cluster EKS (para conectar com kubectl)"
  value       = aws_eks_cluster.eks_cluster.endpoint
}

output "eks_cluster_security_group_id" {
  description = "Security group do cluster EKS"
  value       = aws_eks_cluster.eks_cluster.vpc_config[0].cluster_security_group_id
}

output "eks_cluster_certificate_authority" {
  description = "Certificado de autoridade do cluster (para kubectl)"
  value       = aws_eks_cluster.eks_cluster.certificate_authority[0].data
  sensitive   = true
}

# EKS Node Group Outputs
output "eks_node_group_id" {
  description = "ID do node group"
  value       = aws_eks_node_group.worker_nodes.id
}

output "eks_node_group_status" {
  description = "Status do node group"
  value       = aws_eks_node_group.worker_nodes.status
}