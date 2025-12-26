---
# Variáveis geradas pelo Terraform
vpn_server_ip: "${vpn_ip}"
vpn_network: "${vpn_network}"
vpn_port: ${vpn_port}
vpn_protocol: "udp"  # UDP para menor latência (melhor para gaming)
vpn_dns:
  - "1.1.1.1"        # Cloudflare DNS
  - "8.8.8.8"        # Google DNS
