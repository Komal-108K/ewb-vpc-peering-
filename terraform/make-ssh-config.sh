#!/usr/bin/env bash
# Prints the ~/.ssh/config block from workbook p.8.
# Usage: ./make-ssh-config.sh <BASTION_PUBLIC_IP>   (append to ~/.ssh/config yourself)
set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Usage: $0 <BASTION_PUBLIC_IP>" >&2
  exit 1
fi
BASTION_PUBLIC_IP="$1"

cat <<EOF
Host ewb-bastion
    HostName ${BASTION_PUBLIC_IP}
    User ec2-user
    IdentityFile ~/.ssh/ewb-lab.pem
    IdentitiesOnly yes

Host ewb-app-a
    HostName 10.10.2.10
    User ec2-user
    IdentityFile ~/.ssh/ewb-lab.pem
    IdentitiesOnly yes
    ProxyJump ewb-bastion

Host ewb-app-b
    HostName 10.20.1.10
    User ec2-user
    IdentityFile ~/.ssh/ewb-lab.pem
    IdentitiesOnly yes
    ProxyJump ewb-bastion
EOF
