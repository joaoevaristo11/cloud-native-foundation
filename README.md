# cloud-native-foundation

## 🎯 Objetivo
Construir uma infraestrutura escalável, automatizada e monitorizada na Cloud, partindo do zero. Este projeto serve como preparação real para desafios técnicos da área de Platform Engineering, focando em automação, resiliência e observabilidade.

## 📜 Regras de Ouro (Metodologia de Estudo)
1. **Zero Copy-Paste de Código AI:** A IA serve para explicar conceitos e ajudar a raciocinar sobre erros, não para escrever os ficheiros.
2. **Documentação Primeiro:** A fonte primária de verdade será sempre a documentação oficial das ferramentas.
3. **Um Passo de Cada Vez:** Garantir que uma fase funciona localmente e está compreendida antes de passar para a seguinte.

## 🛠️ Tech Stack
- **Aplicação:** Python (FastAPI)
- **Containerização:** Docker
- **Infrastructure as Code (IaC):** Terraform
- **Orquestração:** Kubernetes (K8s) no AWS EKS
- **CI/CD:** GitHub Actions (ou GitLab CI)
- **Monitorização:** Prometheus & Grafana
- **Cloud Provider:** AWS

## 📂 Estrutura do Projeto
```
cloud-native-foundation/
├── backend/              # API FastAPI + Dockerfile
│   ├── cloud_native_api.py
│   ├── Dockerfile
│   └── requirements.txt
├── infra/               # Infraestrutura Terraform (AWS EKS)
│   ├── main.tf          # VPC, Subnets, EKS Cluster, Node Groups
│   ├── variables.tf     # Variáveis parametrizáveis
│   ├── outputs.tf       # Outputs úteis (endpoints, ARNs)
│   └── terraform.tfvars.example
└── k8s/                 # Manifestos Kubernetes
    ├── deployment.yaml  # Deploy da API (2 réplicas)
    ├── service.yaml     # LoadBalancer público
    └── README.md        # Guia de deploy
```

## 🚀 Quick Start

### 1. Deploy da Infraestrutura AWS
```bash
cd infra
terraform init
terraform plan
terraform apply
```

### 2. Configurar kubectl para o cluster
```bash
aws eks update-kubeconfig --region eu-north-1 --name cloud-native-cluster
kubectl get nodes
```

### 3. Deploy da API no Kubernetes
```bash
# Primeiro, fazer push da imagem Docker (ver k8s/README.md)
# Depois aplicar os manifestos
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml

# Obter o URL público
kubectl get service cloud-native-api-service
```

Ver instruções detalhadas em [k8s/README.md](k8s/README.md)

---

## 🗺️ Roteiro e Tarefas (Estimativa: 6 a 8 semanas)

### Fase 1: A Aplicação e Containerização (Semana 1)
- [x] Criar uma API simples em Python com pelo menos dois *endpoints* (ex: `/status` e `/metrics`).
- [x] Adicionar um comportamento propositadamente lento ou de alto consumo a um dos *endpoints* para testes futuros.
- [x] Escrever o `Dockerfile` aplicando boas práticas (imagens leves, utilizador não-root).
- [x] Fazer o *build* e correr o contentor localmente para testar.

### Fase 2: Infraestrutura como Código (Semanas 2-3)
- [x] Criar conta *Free Tier* no Cloud Provider escolhido.
- [x] Configurar a autenticação (CLI) localmente.
- [x] Escrever código Terraform para criar a Rede Base (VPC, Subnets, Security Groups/Firewalls).
- [x] Escrever código Terraform para provisionar um cluster Kubernetes gerido (EKS, GKE ou AKS).
- [x] Executar `terraform plan` e `terraform apply` com sucesso.

### Fase 3: Orquestração com Kubernetes (Semanas 4-5)
- [ ] Fazer *push* da imagem Docker criada na Fase 1 para um Container Registry (ECR ou Docker Hub).
- [x] Escrever manifestos K8s: `Deployment` para a API.
- [x] Escrever manifestos K8s: `Service` para expor a API internamente.
- [ ] Escrever manifestos K8s: `Ingress` para aceder à API pelo browser (LoadBalancer criado).
- [ ] Configurar o *Horizontal Pod Autoscaler* (HPA) baseado em CPU/Memória.

### Fase 4: Automação CI/CD (Semana 6)
- [ ] Criar um repositório no GitHub/GitLab.
- [ ] Configurar *Secrets* no repositório com as credenciais da Cloud (de forma segura!).
- [ ] Criar um *Pipeline* que:
  - [ ] Faça o *lint/test* do código Python.
  - [ ] Faça o *build* de uma nova imagem Docker a cada *commit*.
  - [ ] Atualize automaticamente o *Deployment* no Kubernetes.

### Fase 5: Observabilidade e Monitorização (Semanas 7-8)
- [ ] Instalar o Prometheus no cluster (investigar o uso de *Helm*).
- [ ] Instalar o Grafana no cluster.
- [ ] Configurar o Prometheus para recolher as métricas da aplicação Python e do Cluster.
- [ ] Criar um *Dashboard* no Grafana com:
  - [ ] Uso de CPU/Memória dos *Pods*.
  - [ ] Número de *requests* da API.
  - [ ] Estado do Autoscaling (HPA).

---
*Projeto em desenvolvimento ativo.*