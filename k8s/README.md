# 🚀 Manifestos Kubernetes

Esta pasta contém os manifestos YAML para fazer deploy da API no cluster EKS.

## 📁 Ficheiros

- **namespace.yaml** - (Opcional) Namespace para organizar recursos
- **deployment.yaml** - Define como criar e gerir os pods da API (2 réplicas)
- **service.yaml** - Cria um LoadBalancer público para expor a API na internet
- **hpa.yaml** - Horizontal Pod Autoscaler (escala automaticamente com base no CPU)
- **deploy.sh** - Script bash para deploy automatizado (Linux/Mac)
- **deploy.ps1** - Script PowerShell para deploy automatizado (Windows)

## 🔧 Pré-requisitos

### 1. Ter a imagem Docker no repositório

Precisas de fazer push da imagem Docker para um registry (ECR ou Docker Hub):

#### Opção A: AWS ECR (Recomendado para produção)
```bash
# Criar repositório no ECR
aws ecr create-repository --repository-name cloud-native-api --region eu-north-1

# Fazer login no ECR
aws ecr get-login-password --region eu-north-1 | docker login --username AWS --password-stdin <ID-DA-CONTA>.dkr.ecr.eu-north-1.amazonaws.com

# Build e push
cd backend
docker build -t cloud-native-api .
docker tag cloud-native-api:latest <ID-DA-CONTA>.dkr.ecr.eu-north-1.amazonaws.com/cloud-native-api:latest
docker push <ID-DA-CONTA>.dkr.ecr.eu-north-1.amazonaws.com/cloud-native-api:latest
```

#### Opção B: Docker Hub (Rápido para testes)
```bash
cd backend
docker build -t teu-username/cloud-native-api:latest .
docker push teu-username/cloud-native-api:latest
```

### 2. Configurar kubectl para o cluster EKS

```bash
# Obter credenciais do cluster
aws eks update-kubeconfig --region eu-north-1 --name cloud-native-cluster

# Testar conexão
kubectl get nodes
```

## 🚀 Deploy

### Opção A: Deploy Automatizado (Recomendado)

#### Windows (PowerShell)
```powershell
# Deploy simples
.\k8s\deploy.ps1

# Deploy com namespace dedicado e auto-scaling
.\k8s\deploy.ps1 -Namespace cloud-native -WithHPA
```

#### Linux/Mac (Bash)
```bash
# Dar permissões de execução
chmod +x k8s/deploy.sh

# Deploy simples
./k8s/deploy.sh

# Deploy com namespace dedicado e auto-scaling
./k8s/deploy.sh --namespace cloud-native --with-hpa
```

O script vai:
1. ✅ Verificar conexão ao cluster
2. ✅ Criar namespace (se especificado)
3. ✅ Fazer deploy da aplicação
4. ✅ Criar LoadBalancer
5. ✅ Configurar HPA (se solicitado)
6. ✅ Aguardar tudo ficar pronto
7. ✅ Mostrar o URL público

---

### Opção B: Deploy Manual

### (Opcional) Criar namespace dedicado

```bash
# Criar o namespace
kubectl apply -f k8s/namespace.yaml

# Para usar o namespace nos comandos seguintes, adiciona: -n cloud-native
# Ou define como default:
kubectl config set-context --current --namespace=cloud-native
```

### 1. Atualizar a imagem no deployment.yaml

Edita o ficheiro `deployment.yaml` e substitui:
```yaml
image: cloud-native-api:latest
```

Por:
```yaml
# ECR
image: 123456789.dkr.ecr.eu-north-1.amazonaws.com/cloud-native-api:latest

# OU Docker Hub
image: teu-username/cloud-native-api:latest
```

### 2. Aplicar os manifestos

```bash
# Criar o Deployment (os pods)
kubectl apply -f k8s/deployment.yaml

# Criar o Service (o LoadBalancer)
kubectl apply -f k8s/service.yaml
```

### 3. Verificar o deploy

```bash
# Ver os pods a correr
kubectl get pods

# Ver o status do deployment
kubectl get deployment cloud-native-api

# Ver o LoadBalancer (espera 2-3 minutos para a AWS criar)
kubectl get service cloud-native-api-service

# Ver logs de um pod
kubectl logs -f <nome-do-pod>
```

### 4. Obter o URL público

```bash
kubectl get service cloud-native-api-service
```

Procura na coluna `EXTERNAL-IP` - vai aparecer algo como:
```
a1b2c3-123456.eu-north-1.elb.amazonaws.com
```

Testa no browser:
- `http://<EXTERNAL-IP>/` → Hello World
- `http://<EXTERNAL-IP>/status` → {"status": "ok"}

## 🔄 Atualizações

Para atualizar a API com uma nova versão:

```bash
# 1. Build e push da nova imagem
docker build -t teu-username/cloud-native-api:v2 backend/
docker push teu-username/cloud-native-api:v2

# 2. Atualizar o deployment
kubectl set image deployment/cloud-native-api api=teu-username/cloud-native-api:v2

# 3. Ver o rollout
kubectl rollout status deployment/cloud-native-api
```

## 📊 Escalar

```bash
# Aumentar para 5 réplicas
kubectl scale deployment cloud-native-api --replicas=5

# Voltar para 2
kubectl scale deployment cloud-native-api --replicas=2
```

## 🎯 Auto-Scaling (HPA)

O Horizontal Pod Autoscaler escala automaticamente baseado no uso de CPU.

### Instalar o Metrics Server (se não existir)

```bash
# Verificar se existe
kubectl get deployment metrics-server -n kube-system

# Se não existir, instalar
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml

# Aguardar 1-2 minutos, depois testar
kubectl top nodes
kubectl top pods
```

### Aplicar o HPA

```bash
kubectl apply -f k8s/hpa.yaml

# Ver status
kubectl get hpa cloud-native-api-hpa

# Ver detalhes
kubectl describe hpa cloud-native-api-hpa
```

### Testar o Auto-Scaling

```bash
# 1. Ver estado inicial (2 pods)
kubectl get pods -w

# 2. Noutra janela, gerar carga com o endpoint /stress
# Substitui <EXTERNAL-IP> pelo IP do LoadBalancer
for i in {1..100}; do curl http://<EXTERNAL-IP>/stress & done

# 3. Ver o CPU a subir
kubectl top pods

# 4. Ver o HPA a criar novos pods automaticamente
kubectl get hpa -w

# O HPA vai escalar de 2 para até 5 pods conforme o CPU aumenta!
```

## 🗑️ Limpar

```bash
# Apagar os recursos do Kubernetes
kubectl delete -f k8s/service.yaml
kubectl delete -f k8s/deployment.yaml

# (Opcional) Apagar o cluster inteiro com Terraform
cd infra
terraform destroy
```

## 🐛 Troubleshooting

```bash
# Ver eventos do cluster
kubectl get events --sort-by=.metadata.creationTimestamp

# Descrever um pod com problemas
kubectl describe pod <nome-do-pod>

# Ver logs
kubectl logs <nome-do-pod>

# Entrar dentro de um pod (debug)
kubectl exec -it <nome-do-pod> -- /bin/bash
```

## 💡 Dicas

- O LoadBalancer AWS (ELB) demora ~2-3 minutos a ficar pronto
- Os health checks (`/status`) garantem que o Kubernetes só envia tráfego para pods saudáveis
- Se um pod crashar, o Kubernetes cria um novo automaticamente
- As 2 réplicas garantem alta disponibilidade (zero downtime)
