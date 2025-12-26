#!/bin/bash
#
# Script de configuração inicial da AWS
# Execute este script se é sua primeira vez usando AWS
#

set -e

# Cores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

echo -e "${CYAN}============================================${NC}"
echo -e "${CYAN}   Configuração Inicial da AWS${NC}"
echo -e "${CYAN}============================================${NC}"
echo ""

# Verificar se AWS CLI está instalado
check_aws_cli() {
    echo -e "${YELLOW}[1/5] Verificando AWS CLI...${NC}"

    if command -v aws &> /dev/null; then
        AWS_VERSION=$(aws --version 2>&1 | cut -d/ -f2 | cut -d' ' -f1)
        echo -e "${GREEN}✓ AWS CLI instalado (versão $AWS_VERSION)${NC}"
        return 0
    else
        echo -e "${RED}✗ AWS CLI não encontrado${NC}"
        echo ""
        echo "Instale o AWS CLI:"
        echo ""

        if [[ "$OSTYPE" == "darwin"* ]]; then
            echo "  macOS (Homebrew):"
            echo "    brew install awscli"
            echo ""
            echo "  macOS (pkg):"
            echo "    curl \"https://awscli.amazonaws.com/AWSCLIV2.pkg\" -o \"AWSCLIV2.pkg\""
            echo "    sudo installer -pkg AWSCLIV2.pkg -target /"
        elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
            echo "  Linux:"
            echo "    curl \"https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip\" -o \"awscliv2.zip\""
            echo "    unzip awscliv2.zip"
            echo "    sudo ./aws/install"
        fi
        echo ""
        exit 1
    fi
}

# Verificar se Terraform está instalado
check_terraform() {
    echo -e "${YELLOW}[2/5] Verificando Terraform...${NC}"

    if command -v terraform &> /dev/null; then
        TF_VERSION=$(terraform version -json 2>/dev/null | grep -o '"terraform_version":"[^"]*"' | cut -d'"' -f4 || terraform version | head -1 | cut -d'v' -f2)
        echo -e "${GREEN}✓ Terraform instalado (versão $TF_VERSION)${NC}"
        return 0
    else
        echo -e "${RED}✗ Terraform não encontrado${NC}"
        echo ""
        echo "Instale o Terraform:"
        echo ""

        if [[ "$OSTYPE" == "darwin"* ]]; then
            echo "  macOS (Homebrew):"
            echo "    brew tap hashicorp/tap"
            echo "    brew install hashicorp/tap/terraform"
        elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
            echo "  Linux (Ubuntu/Debian):"
            echo "    wget -O- https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg"
            echo "    echo \"deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com \$(lsb_release -cs) main\" | sudo tee /etc/apt/sources.list.d/hashicorp.list"
            echo "    sudo apt update && sudo apt install terraform"
        fi
        echo ""
        exit 1
    fi
}

# Verificar se Ansible está instalado
check_ansible() {
    echo -e "${YELLOW}[3/5] Verificando Ansible...${NC}"

    if command -v ansible &> /dev/null; then
        ANSIBLE_VERSION=$(ansible --version | head -1 | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1)
        echo -e "${GREEN}✓ Ansible instalado (versão $ANSIBLE_VERSION)${NC}"
        return 0
    else
        echo -e "${RED}✗ Ansible não encontrado${NC}"
        echo ""
        echo "Instale o Ansible:"
        echo ""

        if [[ "$OSTYPE" == "darwin"* ]]; then
            echo "  macOS (Homebrew):"
            echo "    brew install ansible"
            echo ""
            echo "  macOS (pip):"
            echo "    pip3 install ansible"
        elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
            echo "  Linux (Ubuntu/Debian):"
            echo "    sudo apt update"
            echo "    sudo apt install ansible"
            echo ""
            echo "  Linux (pip):"
            echo "    pip3 install ansible"
        fi
        echo ""
        exit 1
    fi
}

# Verificar/Configurar credenciais AWS
check_aws_credentials() {
    echo -e "${YELLOW}[4/5] Verificando credenciais AWS...${NC}"

    # Verificar se já existem credenciais configuradas
    if aws sts get-caller-identity &> /dev/null; then
        ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
        USER_ARN=$(aws sts get-caller-identity --query Arn --output text)
        echo -e "${GREEN}✓ Credenciais AWS configuradas${NC}"
        echo -e "  Conta: ${CYAN}$ACCOUNT_ID${NC}"
        echo -e "  Usuário: ${CYAN}$USER_ARN${NC}"
        return 0
    fi

    echo -e "${RED}✗ Credenciais AWS não configuradas${NC}"
    echo ""
    echo -e "${CYAN}========================================${NC}"
    echo -e "${CYAN}COMO OBTER SUAS CREDENCIAIS AWS:${NC}"
    echo -e "${CYAN}========================================${NC}"
    echo ""
    echo "1. Acesse o Console AWS:"
    echo -e "   ${YELLOW}https://console.aws.amazon.com${NC}"
    echo ""
    echo "2. Faça login ou crie uma conta (se ainda não tiver)"
    echo ""
    echo "3. No canto superior direito, clique no seu nome de usuário"
    echo "   e selecione 'Security credentials' (Credenciais de segurança)"
    echo ""
    echo "4. Role até 'Access keys' (Chaves de acesso)"
    echo ""
    echo "5. Clique em 'Create access key' (Criar chave de acesso)"
    echo "   - Selecione 'Command Line Interface (CLI)'"
    echo "   - Marque a confirmação"
    echo "   - Clique em 'Next' e depois 'Create access key'"
    echo ""
    echo "6. IMPORTANTE: Copie o 'Access key ID' e 'Secret access key'"
    echo "   (O secret só aparece uma vez!)"
    echo ""
    echo -e "${CYAN}========================================${NC}"
    echo ""

    read -p "Você já tem as credenciais? (s/n): " has_creds

    if [[ "$has_creds" != "s" && "$has_creds" != "S" ]]; then
        echo ""
        echo "Siga os passos acima para obter suas credenciais e execute este script novamente."
        exit 1
    fi

    echo ""
    echo "Vamos configurar suas credenciais AWS:"
    echo ""

    read -p "AWS Access Key ID: " aws_key_id
    read -s -p "AWS Secret Access Key: " aws_secret
    echo ""

    # Criar diretório .aws se não existir
    mkdir -p ~/.aws

    # Criar arquivo de credenciais
    cat > ~/.aws/credentials << EOF
[default]
aws_access_key_id = $aws_key_id
aws_secret_access_key = $aws_secret
EOF

    # Criar arquivo de configuração
    cat > ~/.aws/config << EOF
[default]
region = sa-east-1
output = json
EOF

    chmod 600 ~/.aws/credentials
    chmod 600 ~/.aws/config

    # Verificar se as credenciais funcionam
    if aws sts get-caller-identity &> /dev/null; then
        ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
        echo -e "${GREEN}✓ Credenciais configuradas com sucesso!${NC}"
        echo -e "  Conta: ${CYAN}$ACCOUNT_ID${NC}"
    else
        echo -e "${RED}✗ Erro: Credenciais inválidas${NC}"
        echo "Verifique se digitou corretamente e tente novamente."
        rm -f ~/.aws/credentials
        exit 1
    fi
}

# Verificar região
check_region() {
    echo -e "${YELLOW}[5/5] Verificando região AWS...${NC}"

    CURRENT_REGION=$(aws configure get region 2>/dev/null || echo "não definida")

    if [[ "$CURRENT_REGION" == "sa-east-1" ]]; then
        echo -e "${GREEN}✓ Região configurada: sa-east-1 (São Paulo)${NC}"
    else
        echo -e "${YELLOW}! Região atual: $CURRENT_REGION${NC}"
        echo -e "  Alterando para sa-east-1 (São Paulo)..."
        aws configure set region sa-east-1
        echo -e "${GREEN}✓ Região alterada para: sa-east-1 (São Paulo)${NC}"
    fi
}

# Resumo final
show_summary() {
    echo ""
    echo -e "${GREEN}============================================${NC}"
    echo -e "${GREEN}   CONFIGURAÇÃO CONCLUÍDA!${NC}"
    echo -e "${GREEN}============================================${NC}"
    echo ""
    echo "Tudo pronto! Agora você pode criar sua VPN:"
    echo ""
    echo -e "${CYAN}Passo 1 - Criar infraestrutura:${NC}"
    echo "  cd terraform"
    echo "  terraform init"
    echo "  terraform apply"
    echo ""
    echo -e "${CYAN}Passo 2 - Instalar OpenVPN:${NC}"
    echo "  cd ../ansible"
    echo "  ansible-playbook -i inventory/hosts.ini playbook.yml"
    echo ""
    echo -e "${CYAN}Passo 3 - Criar usuários:${NC}"
    echo "  cd .."
    echo "  ./scripts/vpn-user.sh create usuario1"
    echo "  ./scripts/vpn-user.sh create usuario2"
    echo ""
    echo -e "${YELLOW}Custo estimado: ~\$8-10/mês${NC}"
    echo ""
}

# Executar verificações
check_aws_cli
check_terraform
check_ansible
check_aws_credentials
check_region
show_summary
