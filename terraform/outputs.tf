output "vpn_server_ip" {
  description = "IP público do servidor VPN"
  value       = aws_eip.vpn_eip.public_ip
}

output "vpn_instance_id" {
  description = "ID da instância EC2"
  value       = aws_instance.vpn_server.id
}

output "ssh_command" {
  description = "Comando SSH para conectar ao servidor"
  value       = "ssh -i ${var.project_name}-key.pem ubuntu@${aws_eip.vpn_eip.public_ip}"
}

output "next_steps" {
  description = "Próximos passos"
  value       = <<-EOT

    ========================================
    SERVIDOR VPN CRIADO COM SUCESSO!
    ========================================

    IP do servidor: ${aws_eip.vpn_eip.public_ip}

    Próximos passos:

    1. Instalar OpenVPN com Ansible:
       cd ansible && ansible-playbook -i inventory/hosts.ini playbook.yml

    2. Criar usuários VPN:
       ./scripts/vpn-user.sh create usuario1
       ./scripts/vpn-user.sh create usuario2

    3. Os arquivos .ovpn serão salvos em ./clients/

    ========================================
  EOT
}
