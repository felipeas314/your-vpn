[vpn_servers]
vpn-server ansible_host=${vpn_ip} ansible_user=ubuntu ansible_ssh_private_key_file=${ssh_key_path}

[vpn_servers:vars]
ansible_python_interpreter=/usr/bin/python3
