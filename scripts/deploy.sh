#!/bin/bash
#
# Script de deploy completo - Faz tudo automaticamente!
# Uso: ./scripts/deploy.sh
#

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

# Cores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

echo -e "${CYAN}============================================${NC}"
echo -e "${CYAN}   Deploy Automático - Your VPN${NC}"
echo -e "${CYAN}============================================${NC}"
echo ""

# Verificar pré-requisitos
check_prerequisites() {
    echo -e "${YELLOW}[1/4] Verificando pré-requisitos...${NC}"

    local missing=0

    if ! command -v aws &> /dev/null; then
        echo -e "${RED}✗ AWS CLI não instalado${NC}"
        missing=1
    else
        echo -e "${GREEN}✓ AWS CLI${NC}"
    fi

    if ! command -v terraform &> /dev/null; then
        echo -e "${RED}✗ Terraform não instalado${NC}"
        missing=1
    else
        echo -e "${GREEN}✓ Terraform${NC}"
    fi

    if ! command -v ansible &> /dev/null; then
        echo -e "${RED}✗ Ansible não instalado${NC}"
        missing=1
    else
        echo -e "${GREEN}✓ Ansible${NC}"
    fi

    if ! aws sts get-caller-identity &> /dev/null; then
        echo -e "${RED}✗ Credenciais AWS não configuradas${NC}"
        echo ""
        echo "Execute primeiro: ./scripts/setup-aws.sh"
        missing=1
    else
        echo -e "${GREEN}✓ Credenciais AWS${NC}"
    fi

    if [[ $missing -eq 1 ]]; then
        echo ""
        echo -e "${RED}Corrija os problemas acima e tente novamente.${NC}"
        echo "Dica: Execute ./scripts/setup-aws.sh para configurar tudo."
        exit 1
    fi

    echo ""
}

# Criar infraestrutura
create_infrastructure() {
    echo -e "${YELLOW}[2/4] Criando infraestrutura na AWS...${NC}"
    echo "Isso pode levar 1-2 minutos..."
    echo ""

    cd "$PROJECT_DIR/terraform"

    # Inicializar se necessário
    if [[ ! -d ".terraform" ]]; then
        terraform init
    fi

    # Aplicar
    terraform apply -auto-approve

    # Pegar IP
    VPN_IP=$(terraform output -raw vpn_server_ip)

    echo ""
    echo -e "${GREEN}✓ Infraestrutura criada!${NC}"
    echo -e "  IP do servidor: ${CYAN}$VPN_IP${NC}"
    echo ""

    cd "$PROJECT_DIR"
}

# Aguardar servidor ficar pronto
wait_for_server() {
    echo -e "${YELLOW}[3/4] Aguardando servidor ficar pronto...${NC}"

    local VPN_IP=$(cd "$PROJECT_DIR/terraform" && terraform output -raw vpn_server_ip)
    local SSH_KEY="$PROJECT_DIR/your-vpn-key.pem"
    local max_attempts=30
    local attempt=1

    while [[ $attempt -le $max_attempts ]]; do
        echo -n "."

        if ssh -i "$SSH_KEY" -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
               -o ConnectTimeout=5 -o BatchMode=yes ubuntu@"$VPN_IP" "echo ok" &> /dev/null; then
            echo ""
            echo -e "${GREEN}✓ Servidor pronto!${NC}"
            echo ""
            return 0
        fi

        sleep 10
        ((attempt++))
    done

    echo ""
    echo -e "${RED}✗ Timeout aguardando servidor${NC}"
    exit 1
}

# Instalar OpenVPN
install_openvpn() {
    echo -e "${YELLOW}[4/4] Instalando OpenVPN...${NC}"
    echo "Isso pode levar 3-5 minutos..."
    echo ""

    cd "$PROJECT_DIR/ansible"

    ANSIBLE_HOST_KEY_CHECKING=False ansible-playbook -i inventory/hosts.ini playbook.yml

    echo ""
    echo -e "${GREEN}✓ OpenVPN instalado!${NC}"
    echo ""

    cd "$PROJECT_DIR"
}

# Resumo final
show_summary() {
    local VPN_IP=$(cd "$PROJECT_DIR/terraform" && terraform output -raw vpn_server_ip)

    echo ""
    echo -e "${GREEN}============================================${NC}"
    echo -e "${GREEN}   DEPLOY CONCLUÍDO COM SUCESSO!${NC}"
    echo -e "${GREEN}============================================${NC}"
    echo ""
    echo -e "IP do servidor VPN: ${CYAN}$VPN_IP${NC}"
    echo ""
    echo -e "${YELLOW}Próximo passo: Criar usuários VPN${NC}"
    echo ""
    echo "  # Criar primeiro usuário"
    echo "  ./scripts/vpn-user.sh create maria"
    echo ""
    echo "  # Criar segundo usuário"
    echo "  ./scripts/vpn-user.sh create joao"
    echo ""
    echo "Os arquivos .ovpn serão salvos na pasta clients/"
    echo ""
    echo -e "${CYAN}Custo estimado: ~\$8-10/mês${NC}"
    echo ""
}

# Executar
check_prerequisites
create_infrastructure
wait_for_server
install_openvpn
show_summary
