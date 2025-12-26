#!/bin/bash
#
# Script LOCAL para gerenciamento de usuários VPN
# Executa comandos no servidor remoto via SSH
#
# Uso: ./vpn-user.sh create|revoke|list|download <username>
#

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
SSH_KEY="$PROJECT_DIR/your-vpn-key.pem"
CLIENTS_DIR="$PROJECT_DIR/clients"

# Cores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

# Obtém IP do servidor do Terraform
get_server_ip() {
    if [[ -f "$PROJECT_DIR/terraform/terraform.tfstate" ]]; then
        cd "$PROJECT_DIR/terraform"
        terraform output -raw vpn_server_ip 2>/dev/null
    else
        echo ""
    fi
}

VPN_SERVER=$(get_server_ip)

check_requirements() {
    if [[ -z "$VPN_SERVER" ]]; then
        echo -e "${RED}Erro: Não foi possível obter o IP do servidor VPN${NC}"
        echo "Certifique-se de que o Terraform foi executado com sucesso."
        echo ""
        echo "Execute:"
        echo "  cd terraform && terraform apply"
        exit 1
    fi

    if [[ ! -f "$SSH_KEY" ]]; then
        echo -e "${RED}Erro: Chave SSH não encontrada: $SSH_KEY${NC}"
        exit 1
    fi
}

ssh_cmd() {
    ssh -i "$SSH_KEY" -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
        -o LogLevel=ERROR ubuntu@"$VPN_SERVER" "$@"
}

usage() {
    echo -e "${CYAN}============================================${NC}"
    echo -e "${CYAN}   Gerenciador de Usuários VPN${NC}"
    echo -e "${CYAN}============================================${NC}"
    echo ""
    echo "Uso: $0 {create|revoke|list|download} [username]"
    echo ""
    echo "Comandos:"
    echo "  create <username>    - Cria um novo usuário VPN"
    echo "  revoke <username>    - Revoga acesso de um usuário"
    echo "  list                 - Lista todos os usuários"
    echo "  download <username>  - Baixa arquivo .ovpn do usuário"
    echo ""
    echo "Exemplos:"
    echo "  $0 create joao"
    echo "  $0 download joao"
    echo "  $0 list"
    echo ""
    exit 1
}

create_user() {
    local username=$1

    if [[ -z "$username" ]]; then
        echo -e "${RED}Erro: Nome de usuário é obrigatório${NC}"
        usage
    fi

    check_requirements

    echo -e "${GREEN}Criando usuário '$username' no servidor VPN...${NC}"
    echo ""

    ssh_cmd "sudo /usr/local/bin/vpn-user create $username"

    echo ""
    echo -e "${YELLOW}Baixando arquivo de configuração...${NC}"
    download_user "$username"
}

revoke_user() {
    local username=$1

    if [[ -z "$username" ]]; then
        echo -e "${RED}Erro: Nome de usuário é obrigatório${NC}"
        usage
    fi

    check_requirements

    echo -e "${YELLOW}Revogando acesso do usuário '$username'...${NC}"

    ssh_cmd "sudo /usr/local/bin/vpn-user revoke $username"

    # Remover arquivo local
    if [[ -f "$CLIENTS_DIR/${username}.ovpn" ]]; then
        rm -f "$CLIENTS_DIR/${username}.ovpn"
        echo -e "${GREEN}Arquivo local removido: $CLIENTS_DIR/${username}.ovpn${NC}"
    fi
}

list_users() {
    check_requirements

    echo -e "${CYAN}Conectando ao servidor VPN...${NC}"
    echo ""

    ssh_cmd "sudo /usr/local/bin/vpn-user list"

    echo ""
    echo -e "${CYAN}Arquivos locais em $CLIENTS_DIR/:${NC}"
    if [[ -d "$CLIENTS_DIR" ]] && ls "$CLIENTS_DIR"/*.ovpn 1> /dev/null 2>&1; then
        ls -la "$CLIENTS_DIR"/*.ovpn
    else
        echo "  (nenhum arquivo .ovpn local)"
    fi
}

download_user() {
    local username=$1

    if [[ -z "$username" ]]; then
        echo -e "${RED}Erro: Nome de usuário é obrigatório${NC}"
        usage
    fi

    check_requirements

    # Criar diretório de clientes se não existir
    mkdir -p "$CLIENTS_DIR"

    local remote_file="/etc/openvpn/clients/${username}.ovpn"
    local local_file="$CLIENTS_DIR/${username}.ovpn"

    echo -e "${GREEN}Baixando configuração de '$username'...${NC}"

    scp -i "$SSH_KEY" -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null \
        -o LogLevel=ERROR "ubuntu@${VPN_SERVER}:${remote_file}" "$local_file" 2>/dev/null || {
        # Tentar com sudo
        ssh_cmd "sudo cat $remote_file" > "$local_file"
    }

    chmod 600 "$local_file"

    echo ""
    echo -e "${GREEN}========================================${NC}"
    echo -e "${GREEN}Arquivo baixado com sucesso!${NC}"
    echo -e "${GREEN}========================================${NC}"
    echo ""
    echo -e "Arquivo: ${YELLOW}${local_file}${NC}"
    echo ""
    echo -e "${CYAN}Como usar:${NC}"
    echo ""
    echo "  iOS/Android:"
    echo "    1. Instale o app 'OpenVPN Connect'"
    echo "    2. Importe o arquivo .ovpn"
    echo ""
    echo "  Windows:"
    echo "    1. Instale o OpenVPN GUI"
    echo "    2. Copie o arquivo para C:\\Users\\<user>\\OpenVPN\\config\\"
    echo ""
    echo "  macOS:"
    echo "    1. Instale o Tunnelblick"
    echo "    2. Dê duplo clique no arquivo .ovpn"
    echo ""
    echo "  Linux:"
    echo "    sudo openvpn --config ${local_file}"
    echo ""
}

# Verificar se há argumentos
if [[ $# -lt 1 ]]; then
    usage
fi

# Main
case "$1" in
    create)
        create_user "$2"
        ;;
    revoke)
        revoke_user "$2"
        ;;
    list)
        list_users
        ;;
    download)
        download_user "$2"
        ;;
    *)
        usage
        ;;
esac
