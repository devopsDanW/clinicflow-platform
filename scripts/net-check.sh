#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <env>" >&2
  exit 1
fi

ENV="$1"
case "$ENV" in
  dev|staging|prod) ;;
  *)
    echo "ERROR: ENV must be one of dev, staging, prod (got: $ENV)" >&2
    exit 1
    ;;
esac

command -v jq >/dev/null || { echo "ERROR: jq is required" >&2; exit 1; }

REGION="${AWS_REGION:-ap-southeast-2}"

VPC_ID=$(aws ec2 describe-vpcs \
  --region "$REGION" \
  --filters "Name=tag:Name,Values=clinicflow-${ENV}-vpc" \
  --query 'Vpcs[0].VpcId' \
  --output text)

if [[ "$VPC_ID" == "None" || -z "$VPC_ID" ]]; then
  echo "ERROR: no VPC found for environment $ENV" >&2
  exit 1
fi

SUBNETS=$(aws ec2 describe-subnets \
  --region "$REGION" \
  --filters "Name=vpc-id,Values=${VPC_ID}" \
  --query "Subnets[].{Id:SubnetId,Name:Tags[?Key==$(Name)]|[0].Value}" \
  --output json)

ROUTE_TABLES=$(aws ec2 describe-route-tables \
  --region "$REGION" \
  --filters "Name=vpc-id,Values=${VPC_ID}" \
  --output json)

FAILED=0

while read -r subnet; do
  SUBNET_ID=$(jq -r '.Id' <<< "$subnet")
  SUBNET_NAME=$(jq -r '.Name' <<< "$subnet")

  TARGET=$(jq -r --arg sid "$SUBNET_ID" '
    ( [.RouteTables[] | select(any(.Associations[]?; .SubnetId == $sid))]
      | if length > 0 then .
        else [.RouteTables[] | select(any(.Associations[]?; .Main == true))]
        end )
    | .[0].Routes[]?
    | select(.DestinationCidrBlock == "0.0.0.0/0")
    | (.GatewayId // .NatGatewayId // "unknown")
  ' <<< "$ROUTE_TABLES")

  [[ -z "$TARGET" ]] && TARGET="none"

  printf '%-32s -> %s\n' "$SUBNET_NAME" "$TARGET"

  if [[ "$SUBNET_NAME" == *"-data-"* && "$TARGET" != "none" ]]; then
    echo "ERROR: data subnet ${SUBNET_NAME} has a default route (${TARGET})" >&2
    FAILED=1
  fi
done < <(jq -c 'sort_by(.Name) | .[]' <<< "$SUBNETS")

if [[ "$FAILED" -ne 0 ]]; then
  exit 1
fi

echo "OK: no data subnet has a default route"
