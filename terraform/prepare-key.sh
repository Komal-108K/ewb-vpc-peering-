#!/usr/bin/env bash
# Moves your downloaded key to ~/.ssh/ewb-lab.pem and locks permissions (workbook p.8).
# The key stays on YOUR laptop. Never copy it onto an EC2 instance.
# Usage: ./prepare-key.sh ~/Downloads/ewb-lab.pem
set -euo pipefail

if [[ $# -ne 1 || ! -f "$1" ]]; then
  echo "Usage: $0 /path/to/ewb-lab.pem" >&2
  exit 1
fi

mkdir -p ~/.ssh && chmod 700 ~/.ssh
mv "$1" ~/.ssh/ewb-lab.pem
chmod 400 ~/.ssh/ewb-lab.pem
echo "Key ready: ~/.ssh/ewb-lab.pem (mode 400)"
