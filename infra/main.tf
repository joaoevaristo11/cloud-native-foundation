terraform {
  required_version = ">= 1.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  profile = var.aws_profile
  region  = var.aws_region
}

resource "aws_vpc" "myvpc" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name        = "${var.project_name}-vpc"
    Environment = var.environment
    Project     = var.project_name
  }
}

resource "aws_subnet" "subnet_1" {
  vpc_id                  = aws_vpc.myvpc.id
  cidr_block              = var.subnet_1_cidr
  availability_zone       = var.availability_zone_1
  map_public_ip_on_launch = true # Para não pagarmos NAT Gateway

  tags = {
    Name        = "${var.project_name}-subnet-1"
    Environment = var.environment
    Project     = var.project_name
  }
}

resource "aws_subnet" "subnet_2" {
  vpc_id                  = aws_vpc.myvpc.id
  cidr_block              = var.subnet_2_cidr
  availability_zone       = var.availability_zone_2
  map_public_ip_on_launch = true

  tags = {
    Name        = "${var.project_name}-subnet-2"
    Environment = var.environment
    Project     = var.project_name
  }
}

resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.myvpc.id

  tags = {
    Name        = "${var.project_name}-igw"
    Environment = var.environment
    Project     = var.project_name
  }
}

resource "aws_route_table" "public_rt" {
  vpc_id = aws_vpc.myvpc.id

  route {
    cidr_block = "0.0.0.0/0" # Representa toda a internet
    gateway_id = aws_internet_gateway.gw.id
  }

  tags = {
    Name        = "${var.project_name}-public-rt"
    Environment = var.environment
    Project     = var.project_name
  }
}

resource "aws_route_table_association" "a" {
  subnet_id      = aws_subnet.subnet_1.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_route_table_association" "b" {
  subnet_id      = aws_subnet.subnet_2.id
  route_table_id = aws_route_table.public_rt.id
}

resource "aws_iam_role" "eks_cluster_role" {
  name = var.eks_cluster_role_name

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Sid    = ""
        Principal = {
          Service = "eks.amazonaws.com"
        }
      },
    ]
  })

  tags = {
    Name        = var.eks_cluster_role_name
    Environment = var.environment
    Project     = var.project_name
  }
}

resource "aws_iam_role_policy_attachment" "eks_cluster_policy" {
  # 1. Qual é o autocolante? (Usamos o oficial da Amazon)
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"

  # 2. Onde vamos colar? (Na Role que acabámos de criar)
  role = aws_iam_role.eks_cluster_role.name
}

# ========================================
# EKS CLUSTER (O Cérebro do Kubernetes)
# ========================================
# O Control Plane do Kubernetes gerido pela AWS
# Ele coordena todos os worker nodes e gere a API do Kubernetes

resource "aws_eks_cluster" "eks_cluster"{
  name = "${var.project_name}-cluster"
  
  # Modo de autenticação: usamos API para acesso programático
  access_config {
    authentication_mode = "API"
  }
  
  # A role IAM que dá permissões ao cluster para chamar outros serviços AWS
  role_arn = aws_iam_role.eks_cluster_role.arn

  # Configuração de rede: onde o cluster vai viver
  # Usamos 2 subnets em zonas diferentes para alta disponibilidade
  vpc_config {
    subnet_ids = [
      aws_subnet.subnet_1.id,
      aws_subnet.subnet_2.id
    ]
  }

  # Garantir que as permissões IAM existem antes de criar o cluster
  depends_on = [ 
    aws_iam_role_policy_attachment.eks_cluster_policy
  ]

  tags = {
    Name        = "${var.project_name}-eks-cluster"
    Environment = var.environment
    Project     = var.project_name
  }
}

# ========================================
# IAM ROLE PARA WORKER NODES
# ========================================
# Esta role é assumida pelas máquinas EC2 que vão executar os pods

resource "aws_iam_role" "eks_nodes_role" {
  name = var.eks_node_role_name

  # Política que permite que instâncias EC2 assumam esta role
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Sid    = ""
        Principal = {
          Service = "ec2.amazonaws.com"  # As EC2 podem usar esta role
        }
      }]
  })

  tags = {
    Name        = var.eks_node_role_name
    Environment = var.environment
    Project     = var.project_name
  }
}

# Os 3 "Autocolantes" (Políticas AWS) obrigatórios para os worker nodes funcionarem:

# 1. AmazonEKSWorkerNodePolicy: Permite que o node se registe no cluster
resource "aws_iam_role_policy_attachment" "nodes_worker_policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
  role       = aws_iam_role.eks_nodes_role.name
}

# 2. AmazonEKS_CNI_Policy: Gere a rede (IPs) dos pods dentro do Kubernetes
resource "aws_iam_role_policy_attachment" "nodes_cni_policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
  role       = aws_iam_role.eks_nodes_role.name
}

# 3. AmazonEC2ContainerRegistryReadOnly: Permite fazer pull de imagens Docker do ECR
resource "aws_iam_role_policy_attachment" "nodes_ecr_policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
  role       = aws_iam_role.eks_nodes_role.name
}

# ========================================
# EKS NODE GROUP (Os Worker Nodes)
# ========================================
# Este é o "grupo de operários" - as máquinas EC2 que vão executar os nossos containers

resource "aws_eks_node_group" "worker_nodes" {
  cluster_name    = aws_eks_cluster.eks_cluster.name
  node_group_name = "${var.project_name}-node-group"
  node_role_arn   = aws_iam_role.eks_nodes_role.arn
  
  # Em que subnets vamos lançar os workers? (2 zonas para alta disponibilidade)
  subnet_ids = [
    aws_subnet.subnet_1.id,
    aws_subnet.subnet_2.id
  ]

  # Tipo de instância EC2 a usar
  # t3.small: 2 vCPU, 2GB RAM - bom equilíbrio custo/performance para dev/staging
  instance_types = var.eks_node_instance_types

  # Configuração de Auto Scaling
  scaling_config {
    desired_size = var.eks_node_desired_size  # Número ideal de nodes
    max_size     = var.eks_node_max_size      # Máximo de nodes em picos de tráfego
    min_size     = var.eks_node_min_size      # Mínimo de nodes (nunca descer abaixo disto)
  }

  # Durante updates, quantos nodes podem estar indisponíveis simultaneamente
  update_config {
    max_unavailable = 1  # Só 1 de cada vez, para manter a aplicação disponível
  }

  # IMPORTANTE: Garantir que as 3 políticas IAM foram anexadas antes de criar o node group
  # Caso contrário, o EKS não consegue gerir as instâncias EC2 corretamente
  depends_on = [
    aws_iam_role_policy_attachment.nodes_worker_policy,
    aws_iam_role_policy_attachment.nodes_cni_policy,
    aws_iam_role_policy_attachment.nodes_ecr_policy,
  ]

  tags = {
    Name        = "${var.project_name}-node-group"
    Environment = var.environment
    Project     = var.project_name
  }
}

# 1. Colocar o teu utilizador na Lista VIP do Kubernetes
resource "aws_eks_access_entry" "admin_access" {
  cluster_name  = aws_eks_cluster.eks_cluster.name
  principal_arn = "arn:aws:iam::398172284440:user/terraform-admin" # O teu utilizador exato
  type          = "STANDARD"
}

# 2. Dar a coroa de Administrador a esse utilizador
resource "aws_eks_access_policy_association" "admin_policy" {
  cluster_name  = aws_eks_cluster.eks_cluster.name
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
  principal_arn = aws_eks_access_entry.admin_access.principal_arn

  access_scope {
    type = "cluster"
  }
}
