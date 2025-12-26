variable "aws_region" {
  description = "Região AWS (São Paulo)"
  type        = string
  default     = "sa-east-1"
}

variable "project_name" {
  description = "Nome do projeto"
  type        = string
  default     = "your-vpn"
}

variable "instance_type" {
  description = "Tipo da instância EC2"
  type        = string
  default     = "t3.micro" # ~$8.50/mês - suficiente para 2-5 usuários
}

variable "ssh_allowed_ips" {
  description = "IPs permitidos para SSH (seu IP)"
  type        = list(string)
  default     = ["0.0.0.0/0"] # IMPORTANTE: Altere para seu IP específico em produção
}

variable "vpn_network" {
  description = "Rede interna da VPN"
  type        = string
  default     = "10.8.0.0"
}

variable "vpn_port" {
  description = "Porta do OpenVPN"
  type        = number
  default     = 1194
}
