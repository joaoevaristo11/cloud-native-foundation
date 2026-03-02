#!/bin/bash

# ========================================
# Script de Deploy Rápido para Kubernetes
# ========================================
# Este script automatiza o deploy da API no cluster EKS
# 
# Uso: ./deploy.sh [opções]
#
# Opções:
#   --namespace NAME    Deploy num namespace específico (default: default)
#   --with-hpa         Ativa o Horizontal Pod Autoscaler
#   --skip-namespace   Não cria o namespace
#
# Exemplo: ./deploy.sh --namespace cloud-native --with-hpa

set -e  # Parar em caso de erro

# Cores para output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Variáveis default
NAMESPACE="default"
USE_HPA=false
CREATE_NAMESPACE=true

# Parse argumentos
while [[ $# -gt 0 ]]; do
  case $1 in
    --namespace)
      NAMESPACE="$2"
      shift 2
      ;;
    --with-hpa)
      USE_HPA=true
      shift
      ;;
    --skip-namespace)
      CREATE_NAMESPACE=false
      shift
      ;;
    *)
      echo -e "${RED}Argumento desconhecido: $1${NC}"
      exit 1
      ;;
  esac
done

echo -e "${GREEN}🚀 Deploy da Cloud Native API${NC}"
echo -e "${YELLOW}Namespace: ${NAMESPACE}${NC}"
echo ""

# Verificar se kubectl está configurado
echo -e "${YELLOW}📋 A verificar conexão ao cluster...${NC}"
if ! kubectl cluster-info &> /dev/null; then
    echo -e "${RED}❌ Erro: kubectl não está configurado ou cluster inacessível${NC}"
    echo -e "${YELLOW}Execute: aws eks update-kubeconfig --region eu-north-1 --name cloud-native-cluster${NC}"
    exit 1
fi
echo -e "${GREEN}✅ Cluster acessível${NC}"
echo ""

# Criar namespace (se não for default)
if [ "$CREATE_NAMESPACE" = true ] && [ "$NAMESPACE" != "default" ]; then
    echo -e "${YELLOW}📦 A criar namespace '${NAMESPACE}'...${NC}"
    if kubectl apply -f k8s/namespace.yaml; then
        echo -e "${GREEN}✅ Namespace criado${NC}"
    else
        echo -e "${YELLOW}⚠️  Namespace já existe ou erro ao criar${NC}"
    fi
    echo ""
fi

# Deploy do Deployment
echo -e "${YELLOW}🚢 A fazer deploy da aplicação...${NC}"
kubectl apply -f k8s/deployment.yaml -n "$NAMESPACE"
echo -e "${GREEN}✅ Deployment criado${NC}"
echo ""

# Deploy do Service
echo -e "${YELLOW}🌐 A criar LoadBalancer...${NC}"
kubectl apply -f k8s/service.yaml -n "$NAMESPACE"
echo -e "${GREEN}✅ Service criado${NC}"
echo ""

# Deploy do HPA (se solicitado)
if [ "$USE_HPA" = true ]; then
    echo -e "${YELLOW}📊 A configurar Auto-Scaling (HPA)...${NC}"
    
    # Verificar se metrics-server existe
    if ! kubectl get deployment metrics-server -n kube-system &> /dev/null; then
        echo -e "${YELLOW}⚠️  Metrics Server não encontrado. A instalar...${NC}"
        kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
        echo -e "${YELLOW}⏳ A aguardar Metrics Server ficar pronto (30s)...${NC}"
        sleep 30
    fi
    
    kubectl apply -f k8s/hpa.yaml -n "$NAMESPACE"
    echo -e "${GREEN}✅ HPA configurado${NC}"
    echo ""
fi

# Aguardar pods ficarem prontos
echo -e "${YELLOW}⏳ A aguardar pods ficarem prontos...${NC}"
kubectl wait --for=condition=ready pod -l app=cloud-native-api -n "$NAMESPACE" --timeout=120s
echo -e "${GREEN}✅ Pods prontos!${NC}"
echo ""

# Mostrar status
echo -e "${GREEN}📊 Status do Deploy:${NC}"
echo ""
echo -e "${YELLOW}Pods:${NC}"
kubectl get pods -n "$NAMESPACE" -l app=cloud-native-api
echo ""

echo -e "${YELLOW}Service:${NC}"
kubectl get service cloud-native-api-service -n "$NAMESPACE"
echo ""

if [ "$USE_HPA" = true ]; then
    echo -e "${YELLOW}HPA:${NC}"
    kubectl get hpa -n "$NAMESPACE"
    echo ""
fi

# Obter URL do LoadBalancer
echo -e "${YELLOW}🔗 A obter URL do LoadBalancer...${NC}"
echo -e "${YELLOW}(Isto pode demorar 2-3 minutos...)${NC}"

EXTERNAL_IP=""
while [ -z "$EXTERNAL_IP" ]; do
    EXTERNAL_IP=$(kubectl get service cloud-native-api-service -n "$NAMESPACE" -o jsonpath='{.status.loadBalancer.ingress[0].hostname}' 2>/dev/null || echo "")
    if [ -z "$EXTERNAL_IP" ]; then
        echo -ne "${YELLOW}.${NC}"
        sleep 5
    fi
done

echo ""
echo -e "${GREEN}✅ LoadBalancer pronto!${NC}"
echo ""
echo -e "${GREEN}🎉 Deploy concluído com sucesso!${NC}"
echo ""
echo -e "${GREEN}═══════════════════════════════════════════${NC}"
echo -e "${GREEN}URL da API:${NC} http://$EXTERNAL_IP"
echo -e "${GREEN}═══════════════════════════════════════════${NC}"
echo ""
echo -e "${YELLOW}Endpoints disponíveis:${NC}"
echo "  • http://$EXTERNAL_IP/"
echo "  • http://$EXTERNAL_IP/status"
echo "  • http://$EXTERNAL_IP/stress"
echo ""
echo -e "${YELLOW}Comandos úteis:${NC}"
echo "  • Ver logs: kubectl logs -f -l app=cloud-native-api -n $NAMESPACE"
echo "  • Ver pods: kubectl get pods -n $NAMESPACE"
echo "  • Ver métricas: kubectl top pods -n $NAMESPACE"
if [ "$USE_HPA" = true ]; then
    echo "  • Ver autoscaling: kubectl get hpa -n $NAMESPACE -w"
fi
echo ""
