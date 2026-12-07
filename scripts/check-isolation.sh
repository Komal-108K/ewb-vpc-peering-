#!/usr/bin/env bash
# Test 05 / Isolation: App-A and App-B must have NO public IPv4 (workbook p.11).
# Needs the AWS CLI configured for the lab account and Region.
# Usage: ./check-isolation.sh [region]
set -euo pipefail
REGION="${1:-ap-south-1}"
EVID_DIR="$(cd "$(dirname "$0")/.." && pwd)/evidence"
mkdir -p "$EVID_DIR"

aws ec2 describe-instances --region "$REGION" \
  --filters "Name=tag:Project,Values=EWB-VPC-Peering" "Name=instance-state-name,Values=running" \
  --query 'Reservations[].Instances[].{Name:Tags[?Key==`Name`]|[0].Value,Id:InstanceId,PrivateIp:PrivateIpAddress,PublicIp:PublicIpAddress}' \
  --output table | tee "${EVID_DIR}/05-isolation-$(date +%Y%m%d-%H%M%S).txt"

echo
echo "Pass condition: ewb-app-a and ewb-app-b show PublicIp = None."
