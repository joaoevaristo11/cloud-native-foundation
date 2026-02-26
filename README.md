# cloud-native-foundation

## 🎯 Objetivo
Construir uma infraestrutura escalável, automatizada e monitorizada na Cloud, partindo do zero. Este projeto serve como preparação real para desafios técnicos da área de Platform Engineering, focando em automação, resiliência e observabilidade.

## 📜 Regras de Ouro (Metodologia de Estudo)
1. **Zero Copy-Paste de Código AI:** A IA serve para explicar conceitos e ajudar a raciocinar sobre erros, não para escrever os ficheiros.
2. **Documentação Primeiro:** A fonte primária de verdade será sempre a documentação oficial das ferramentas.
3. **Um Passo de Cada Vez:** Garantir que uma fase funciona localmente e está compreendida antes de passar para a seguinte.

## 🛠️ Tech Stack
- **Aplicação:** Python (FastAPI ou Flask)
- **Containerização:** Docker
- **Infrastructure as Code (IaC):** Terraform
- **Orquestração:** Kubernetes (K8s)
- **CI/CD:** GitHub Actions (ou GitLab CI)
- **Monitorização:** Prometheus & Grafana
- **Cloud Provider:** [Preencher com AWS, GCP ou Azure]

---

## 🗺️ Roteiro e Tarefas (Estimativa: 6 a 8 semanas)

### Fase 1: A Aplicação e Containerização (Semana 1)
- [ ] Criar uma API simples em Python com pelo menos dois *endpoints* (ex: `/status` e `/metrics`).
- [ ] Adicionar um comportamento propositadamente lento ou de alto consumo a um dos *endpoints* para testes futuros.
- [ ] Escrever o `Dockerfile` aplicando boas práticas (imagens leves, utilizador não-root).
- [ ] Fazer o *build* e correr o contentor localmente para testar.

### Fase 2: Infraestrutura como Código (Semanas 2-3)
- [ ] Criar conta *Free Tier* no Cloud Provider escolhido.
- [ ] Configurar a autenticação (CLI) localmente.
- [ ] Escrever código Terraform para criar a Rede Base (VPC, Subnets, Security Groups/Firewalls).
- [ ] Escrever código Terraform para provisionar um cluster Kubernetes gerido (EKS, GKE ou AKS).
- [ ] Executar `terraform plan` e `terraform apply` com sucesso.

### Fase 3: Orquestração com Kubernetes (Semanas 4-5)
- [ ] Fazer *push* da imagem Docker criada na Fase 1 para um Container Registry.
- [ ] Escrever manifestos K8s: `Deployment` para a API.
- [ ] Escrever manifestos K8s: `Service` para expor a API internamente.
- [ ] Escrever manifestos K8s: `Ingress` para aceder à API pelo browser.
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