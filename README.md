# Your VPN - Servidor OpenVPN na AWS

Servidor VPN pessoal na AWS com deploy automatizado. Perfeito para navegação segura e gaming com baixa latência.

## Custo Estimado (Região São Paulo)

| Recurso | Custo Mensal |
|---------|--------------|
| EC2 t3.micro | ~$8.50 |
| Elastic IP | Grátis |
| Transferência (100GB) | Grátis |
| **Total** | **~$8-10/mês** |

---

## Primeira vez usando AWS? Comece aqui!

### Passo 0: Criar conta na AWS (se ainda não tiver)

1. Acesse [https://aws.amazon.com](https://aws.amazon.com)
2. Clique em **"Criar uma conta da AWS"**
3. Preencha seus dados (email, senha, nome)
4. Escolha **"Pessoal"** como tipo de conta
5. Adicione um cartão de crédito (será cobrado ~$1 para verificação, depois estornado)
6. Confirme seu telefone
7. Selecione o plano **"Basic support - Free"**

> **Nota:** A AWS oferece 12 meses de nível gratuito para várias coisas, mas a t3.micro não está inclusa. O custo será aproximadamente $8-10/mês.

---

## Instalação Completa (Passo a Passo)

### 1. Instalar ferramentas necessárias

#### macOS (usando Homebrew)
```bash
# Instalar Homebrew (se não tiver)
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Instalar as ferramentas
brew install awscli
brew tap hashicorp/tap
brew install hashicorp/tap/terraform
brew install ansible
```

#### Linux (Ubuntu/Debian)
```bash
# AWS CLI
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip awscliv2.zip
sudo ./aws/install

# Terraform
wget -O- https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp-archive-keyring.gpg
echo "deb [signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt update && sudo apt install terraform

# Ansible
sudo apt update && sudo apt install ansible
```

#### Windows
Recomendo usar WSL2 (Windows Subsystem for Linux) e seguir as instruções do Linux.

---

### 2. Obter credenciais da AWS

1. Acesse o Console AWS: [https://console.aws.amazon.com](https://console.aws.amazon.com)

2. No canto superior direito, clique no seu **nome de usuário**

3. Clique em **"Security credentials"** (Credenciais de segurança)

4. Role até **"Access keys"** (Chaves de acesso)

5. Clique em **"Create access key"**
   - Selecione **"Command Line Interface (CLI)"**
   - Marque a caixinha de confirmação
   - Clique **"Next"** e depois **"Create access key"**

6. **IMPORTANTE:** Copie e guarde:
   - `Access key ID` (começa com AKIA...)
   - `Secret access key` (só aparece UMA vez!)

---

### 3. Configurar credenciais no seu computador

Execute no terminal:
```bash
aws configure
```

Responda:
```
AWS Access Key ID: AKIA... (cole sua access key)
AWS Secret Access Key: (cole sua secret key)
Default region name: sa-east-1
Default output format: json
```

**Ou use o script de setup automático:**
```bash
./scripts/setup-aws.sh
```

---

### 4. Criar a infraestrutura na AWS

```bash
cd terraform

# Inicializar (baixa os providers)
terraform init

# Ver o que será criado (opcional)
terraform plan

# CRIAR TUDO! (digite "yes" quando perguntar)
terraform apply
```

Aguarde 1-2 minutos. No final, você verá o IP do servidor.

---

### 5. Instalar o OpenVPN no servidor

```bash
cd ../ansible

# Instalar OpenVPN (aguarde ~3-5 minutos)
ansible-playbook -i inventory/hosts.ini playbook.yml
```

---

### 6. Criar usuários da VPN

```bash
cd ..

# Criar primeiro usuário
./scripts/vpn-user.sh create maria

# Criar segundo usuário
./scripts/vpn-user.sh create joao
```

Os arquivos `.ovpn` serão salvos na pasta `clients/`.

---

## Como usar a VPN

### No Celular (iOS / Android)

1. Instale o app **"OpenVPN Connect"** na App Store ou Play Store

2. Transfira o arquivo `.ovpn` para o celular:
   - **iPhone:** Use AirDrop, iCloud Drive, ou envie por email
   - **Android:** Use Google Drive, email, ou cabo USB

3. Abra o arquivo com o app OpenVPN Connect

4. Toque em **"Connect"**

### No Computador

**macOS:**
1. Baixe o [Tunnelblick](https://tunnelblick.net/)
2. Dê duplo clique no arquivo `.ovpn`
3. Clique no ícone na barra de menu e conecte

**Windows:**
1. Baixe o [OpenVPN GUI](https://openvpn.net/community-downloads/)
2. Copie o `.ovpn` para `C:\Users\SEU_USUARIO\OpenVPN\config\`
3. Abra o OpenVPN GUI e conecte

**Linux:**
```bash
sudo apt install openvpn
sudo openvpn --config ~/Downloads/usuario.ovpn
```

---

## Gerenciamento de Usuários

```bash
# Criar novo usuário
./scripts/vpn-user.sh create nome_usuario

# Ver todos os usuários
./scripts/vpn-user.sh list

# Revogar acesso de alguém
./scripts/vpn-user.sh revoke nome_usuario

# Baixar arquivo .ovpn novamente
./scripts/vpn-user.sh download nome_usuario
```

---

## Comandos Úteis

```bash
# Conectar no servidor via SSH
ssh -i your-vpn-key.pem ubuntu@IP_DO_SERVIDOR

# Ver se o OpenVPN está rodando
ssh -i your-vpn-key.pem ubuntu@IP "sudo systemctl status openvpn@server"

# Ver quem está conectado
ssh -i your-vpn-key.pem ubuntu@IP "sudo cat /var/log/openvpn-status.log"

# Ver logs do OpenVPN
ssh -i your-vpn-key.pem ubuntu@IP "sudo tail -50 /var/log/openvpn.log"

# DESTRUIR TUDO (para de cobrar!)
cd terraform && terraform destroy
```

---

## Problemas Comuns

### "Não consigo conectar na VPN"
1. Verifique se o servidor está rodando: vá no Console AWS → EC2 → Instances
2. Verifique se o OpenVPN está ativo:
   ```bash
   ssh -i your-vpn-key.pem ubuntu@IP "sudo systemctl status openvpn@server"
   ```

### "Conexão lenta ou com lag"
- Isso é normal se o servidor está em São Paulo e você está longe
- Para gaming, o ping adicional será de ~20-50ms

### "Quero parar de pagar"
```bash
cd terraform
terraform destroy
```
Digite `yes` e tudo será deletado. Você para de pagar imediatamente.

---

## Sobre o Projeto

### Estrutura de Pastas
```
your-vpn/
├── terraform/     # Cria a máquina na AWS
├── ansible/       # Instala o OpenVPN
├── scripts/       # Scripts de gerenciamento
└── clients/       # Arquivos .ovpn dos usuários
```

### O que é criado na AWS
- 1x VPC (rede virtual)
- 1x Subnet (sub-rede)
- 1x Internet Gateway
- 1x EC2 t3.micro (servidor)
- 1x Elastic IP (IP fixo)
- 1x Security Group (firewall)

### Otimizações para Gaming
- Protocolo UDP (menor latência)
- Buffers otimizados
- Sem compressão (menos processamento)
- Servidor em São Paulo (menor ping para BR)
