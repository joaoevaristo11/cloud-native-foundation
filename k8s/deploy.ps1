# ========================================
# Script de Deploy Rápido para Kubernetes (PowerShell)
# ========================================
# Este script automatiza o deploy da API no cluster EKS
# 
# Uso: .\deploy.ps1 [-Namespace NAME] [-WithHPA] [-SkipNamespace]
#
# Parâmetros:
#   -Namespace       Deploy num namespace específico (default: default)
#   -WithHPA        Ativa o Horizontal Pod Autoscaler
#   -SkipNamespace  Não cria o namespace
#
# Exemplo: .\deploy.ps1 -Namespace cloud-native -WithHPA

param(
    [string]$Namespace = "default",
    [switch]$WithHPA = $false,
    [switch]$SkipNamespace = $false
)

$ErrorActionPreference = "Stop"

# Funções para output colorido
function Write-Success { Write-Host "✅ $args" -ForegroundColor Green }
function Write-Info { Write-Host "📋 $args" -ForegroundColor Yellow }
function Write-Error { Write-Host "❌ $args" -ForegroundColor Red }
function Write-Title { Write-Host "🚀 $args" -ForegroundColor Cyan }

Write-Title "Deploy da Cloud Native API"
Write-Info "Namespace: $Namespace"
Write-Host ""

# Verificar se kubectl está configurado
Write-Info "A verificar conexão ao cluster..."
try {
    kubectl cluster-info | Out-Null
    Write-Success "Cluster acessível"
} catch {
    Write-Error "kubectl não está configurado ou cluster inacessível"
    Write-Info "Execute: aws eks update-kubeconfig --region eu-north-1 --name cloud-native-cluster"
    exit 1
}
Write-Host ""

# Criar namespace (se não for default)
if (-not $SkipNamespace -and $Namespace -ne "default") {
    Write-Info "A criar namespace '$Namespace'..."
    try {
        kubectl apply -f k8s/namespace.yaml | Out-Null
        Write-Success "Namespace criado"
    } catch {
        Write-Info "⚠️ Namespace já existe ou erro ao criar"
    }
    Write-Host ""
}

# Deploy do Deployment
Write-Info "A fazer deploy da aplicação..."
kubectl apply -f k8s/deployment.yaml -n $Namespace
Write-Success "Deployment criado"
Write-Host ""

# Deploy do Service
Write-Info "A criar LoadBalancer..."
kubectl apply -f k8s/service.yaml -n $Namespace
Write-Success "Service criado"
Write-Host ""

# Deploy do HPA (se solicitado)
if ($WithHPA) {
    Write-Info "A configurar Auto-Scaling (HPA)..."
    
    # Verificar se metrics-server existe
    try {
        kubectl get deployment metrics-server -n kube-system | Out-Null
    } catch {
        Write-Info "⚠️ Metrics Server não encontrado. A instalar..."
        kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
        Write-Info "⏳ A aguardar Metrics Server ficar pronto (30s)..."
        Start-Sleep -Seconds 30
    }
    
    kubectl apply -f k8s/hpa.yaml -n $Namespace
    Write-Success "HPA configurado"
    Write-Host ""
}

# Aguardar pods ficarem prontos
Write-Info "A aguardar pods ficarem prontos..."
kubectl wait --for=condition=ready pod -l app=cloud-native-api -n $Namespace --timeout=120s
Write-Success "Pods prontos!"
Write-Host ""

# Mostrar status
Write-Title "Status do Deploy:"
Write-Host ""

Write-Info "Pods:"
kubectl get pods -n $Namespace -l app=cloud-native-api
Write-Host ""

Write-Info "Service:"
kubectl get service cloud-native-api-service -n $Namespace
Write-Host ""

if ($WithHPA) {
    Write-Info "HPA:"
    kubectl get hpa -n $Namespace
    Write-Host ""
}

# Obter URL do LoadBalancer
Write-Info "A obter URL do LoadBalancer..."
Write-Info "(Isto pode demorar 2-3 minutos...)"

$ExternalIP = ""
while ([string]::IsNullOrEmpty($ExternalIP)) {
    try {
        $ExternalIP = kubectl get service cloud-native-api-service -n $Namespace -o jsonpath='{.status.loadBalancer.ingress[0].hostname}' 2>$null
    } catch {
        $ExternalIP = ""
    }
    
    if ([string]::IsNullOrEmpty($ExternalIP)) {
        Write-Host -NoNewline "." -ForegroundColor Yellow
        Start-Sleep -Seconds 5
    }
}

Write-Host ""
Write-Success "LoadBalancer pronto!"
Write-Host ""
Write-Title "Deploy concluído com sucesso!"
Write-Host ""

Write-Host "═══════════════════════════════════════════" -ForegroundColor Green
Write-Host "URL da API: " -NoNewline -ForegroundColor Green
Write-Host "http://$ExternalIP" -ForegroundColor Cyan
Write-Host "═══════════════════════════════════════════" -ForegroundColor Green
Write-Host ""

Write-Info "Endpoints disponíveis:"
Write-Host "  • http://$ExternalIP/"
Write-Host "  • http://$ExternalIP/status"
Write-Host "  • http://$ExternalIP/stress"
Write-Host ""

Write-Info "Comandos úteis:"
Write-Host "  • Ver logs: kubectl logs -f -l app=cloud-native-api -n $Namespace"
Write-Host "  • Ver pods: kubectl get pods -n $Namespace"
Write-Host "  • Ver métricas: kubectl top pods -n $Namespace"
if ($WithHPA) {
    Write-Host "  • Ver autoscaling: kubectl get hpa -n $Namespace -w"
}
Write-Host ""
