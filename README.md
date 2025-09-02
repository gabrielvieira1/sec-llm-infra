# sec-llm-infra

## AI-SecOps Hub - Orquestrador Inteligente de Vulnerabilidades

Este projeto implementa uma plataforma completa de segurança baseada em IA que combina Defect Dojo com modelos de linguagem especializados para criar um sistema inteligente de gerenciamento de vulnerabilidades.

## Arquitetura do Projeto

### 1. Coleta e Centralização
- **Semgrep**: Análise SAST leve em pipelines CI/CD
- **Defect Dojo**: Central de gerenciamento de vulnerabilidades
- **Integração com múltiplas ferramentas**: SCA, DAST, IaC scanners

### 2. Enriquecimento com IA
- **Modelo LLM especializado** processa achados do Defect Dojo
- **Correlação inteligente** agrupa vulnerabilidades similares
- **Classificação automática** com sugestões de priorização

### 3. Redução de Falsos Positivos
- **Aprendizado contínuo** baseado em feedback humano
- **Melhoria do signal-to-noise ratio** dos relatórios
- **Automação de classificações** baseada em histórico

### 4. Priorização Inteligente
- **Critérios múltiplos**: CVSS, EPSS, contexto do ativo
- **Lista "Top Fix Now"** com vulnerabilidades críticas
- **Consideração do ambiente** (prod vs dev, exposição externa)

## Estrutura do Projeto

```
sec-llm-infra/
├── terraform/          # Infraestrutura como código
│   ├── modules/        # Módulos reutilizáveis
│   │   ├── s3-backend/ # Backend S3 para states
│   │   ├── security/   # Security Groups
│   │   ├── ec2/        # Instâncias EC2 e Auto Scaling
│   │   └── network/    # Load Balancer
│   └── environments/   # Configurações por ambiente
│       ├── dev/        # Desenvolvimento
│       ├── staging/    # Homologação
│       └── prod/       # Produção
├── ansible/            # Configuração e deployment
│   ├── inventories/    # Inventários por ambiente
│   ├── playbooks/      # Playbooks de configuração
│   └── roles/          # Roles reutilizáveis
├── data-pipeline/      # Pipeline de dados para IA
│   ├── collectors/     # Coletores de vulnerabilidades
│   └── preprocess/     # Pré-processamento para ML
├── models/             # Modelos de IA e treinamento
│   ├── notebooks/      # Jupyter notebooks
│   └── training/       # Scripts de treinamento
└── docs/               # Documentação
```

## Quick Start

### 1. Pré-requisitos
- AWS CLI configurado
- Terraform >= 1.0
- Ansible
- Python 3.8+
- Docker

### 2. Deploy da Infraestrutura

```bash
# Clone o repositório
git clone <repository-url>
cd sec-llm-infra

# Configure as variáveis
cd terraform/environments/dev
cp terraform.tfvars.example terraform.tfvars
# Edite terraform.tfvars com seus valores

# Deploy usando Makefile
cd ../..
make dev-backend  # Cria o backend S3
make dev-apply    # Aplica a infraestrutura
```

### 3. Configuração com Ansible

```bash
cd ansible
ansible-playbook -i inventories/dev playbooks/defectdojo.yml
```

### 4. Acesso ao Defect Dojo

Após o deployment, acesse a URL fornecida no output do Terraform.

## Componentes Principais

### DefectDojo
- **Central de vulnerabilidades** com interface web
- **APIs para integração** com ferramentas de segurança
- **Workflows de aprovação** e gerenciamento de achados
- **Dashboards e relatórios** personalizáveis

### Infraestrutura AWS
- **EC2 Auto Scaling Group** para alta disponibilidade
- **Application Load Balancer** com terminação SSL
- **S3 para armazenamento** de uploads e backups
- **Security Groups** com princípio do menor privilégio

### Pipeline de Dados
- **Coletores automatizados** de diferentes fontes
- **Normalização de dados** para formato comum
- **Armazenamento estruturado** para análise de IA

### Modelos de IA
- **Classificação de vulnerabilidades** por criticidade
- **Detecção de falsos positivos** baseada em padrões
- **Sugestões de correção** automatizadas
- **Análise de tendências** e predição de riscos

## Boas Práticas Implementadas

### Segurança
- ✅ Criptografia em trânsito e repouso
- ✅ Princípio do menor privilégio
- ✅ Segregação de rede
- ✅ Autenticação multi-fator
- ✅ Logs de auditoria

### DevOps
- ✅ Infrastructure as Code
- ✅ Deployment automatizado
- ✅ Monitoramento contínuo
- ✅ Backup automatizado
- ✅ Disaster recovery

### IA/ML
- ✅ Versionamento de modelos
- ✅ Pipeline de treinamento automatizado
- ✅ Validação de modelos
- ✅ Monitoramento de drift
- ✅ Feedback loop contínuo

## Roadmap

### Fase 1 - Infraestrutura Base ✅
- [x] Terraform modules
- [x] AWS deployment
- [x] DefectDojo setup
- [x] Basic security

### Fase 2 - Integração de Ferramentas
- [ ] Semgrep integration
- [ ] Multiple scanner support
- [ ] API endpoints
- [ ] Webhook processing

### Fase 3 - IA/ML Pipeline
- [ ] Data collection pipeline
- [ ] Model training infrastructure
- [ ] Inference endpoints
- [ ] Feedback mechanisms

### Fase 4 - Funcionalidades Avançadas
- [ ] Advanced analytics
- [ ] Custom dashboards
- [ ] Slack/Teams integration
- [ ] JIRA integration

## Contribuição

1. Fork o projeto
2. Crie uma feature branch
3. Commit suas mudanças
4. Push para a branch
5. Abra um Pull Request

## Documentação

- [Terraform Infrastructure](terraform/README.md)
- [Ansible Configuration](ansible/README.md)
- [Data Pipeline](data-pipeline/README.md)
- [AI Models](models/README.md)

## Suporte

Para dúvidas e suporte:
- Abra uma issue no GitHub
- Consulte a documentação específica de cada componente
- Verifique os logs de deployment

## Licença

Este projeto está licenciado sob a MIT License - veja o arquivo LICENSE para detalhes.