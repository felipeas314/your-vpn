# Copie este arquivo para terraform.tfvars e ajuste os valores

aws_region      = "sa-east-1"
project_name    = "your-vpn"
instance_type   = "t3.micro"

# IMPORTANTE: Substitua pelo seu IP para maior segurança
# Para descobrir seu IP: curl ifconfig.me
ssh_allowed_ips = ["0.0.0.0/0"]  # Ex: ["189.40.100.50/32"]
