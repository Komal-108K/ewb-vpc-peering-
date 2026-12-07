#!/usr/bin/env bash
# Cleanup evidence (workbook p.14 step 3): list anything still tagged Project=EWB-VPC-Peering.
# Run AFTER `terraform destroy` and after deleting the key pair. Everything should be empty.
# Usage: ./verify-cleanup.sh [region]
set -uo pipefail
REGION="${1:-ap-south-1}"
EVID_DIR="$(cd "$(dirname "$0")/.." && pwd)/evidence"
mkdir -p "$EVID_DIR"
OUT="${EVID_DIR}/07-cleanup-$(date +%Y%m%d-%H%M%S).txt"
TAG="Name=tag:Project,Values=EWB-VPC-Peering"

{
  echo "### cleanup check  region: ${REGION}  time: $(date -Is)"
  echo "-- instances (not terminated)"
  aws ec2 describe-instances --region "$REGION" --filters "$TAG" \
    --query 'Reservations[].Instances[?State.Name!=`terminated`].InstanceId' --output text
  echo "-- volumes"
  aws ec2 describe-volumes --region "$REGION" --filters "$TAG" --query 'Volumes[].VolumeId' --output text
  echo "-- snapshots (owned by me)"
  aws ec2 describe-snapshots --region "$REGION" --owner-ids self --filters "$TAG" --query 'Snapshots[].SnapshotId' --output text
  echo "-- elastic IPs"
  aws ec2 describe-addresses --region "$REGION" --filters "$TAG" --query 'Addresses[].AllocationId' --output text
  echo "-- VPCs"
  aws ec2 describe-vpcs --region "$REGION" --filters "$TAG" --query 'Vpcs[].VpcId' --output text
  echo "-- subnets"
  aws ec2 describe-subnets --region "$REGION" --filters "$TAG" --query 'Subnets[].SubnetId' --output text
  echo "-- route tables"
  aws ec2 describe-route-tables --region "$REGION" --filters "$TAG" --query 'RouteTables[].RouteTableId' --output text
  echo "-- internet gateways"
  aws ec2 describe-internet-gateways --region "$REGION" --filters "$TAG" --query 'InternetGateways[].InternetGatewayId' --output text
  echo "-- security groups"
  aws ec2 describe-security-groups --region "$REGION" --filters "$TAG" --query 'SecurityGroups[].GroupId' --output text
  echo "-- peering connections (not deleted)"
  aws ec2 describe-vpc-peering-connections --region "$REGION" --filters "$TAG" \
    --query 'VpcPeeringConnections[?Status.Code!=`deleted`].VpcPeeringConnectionId' --output text
  echo "-- key pair ewb-lab (should say InvalidKeyPair.NotFound)"
  aws ec2 describe-key-pairs --region "$REGION" --key-names ewb-lab --query 'KeyPairs[].KeyName' --output text 2>&1
  echo
  echo "Every section above should be empty. Also check Billing; usage reporting can lag."
} | tee "$OUT"
