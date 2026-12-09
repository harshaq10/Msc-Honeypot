#!/usr/bin/env bash
# Step 1: private network and firewall rules. Safe to re-run.
set -euo pipefail
cd "$(dirname "$0")"; source ./config.sh
require_project

g services enable compute.googleapis.com iap.googleapis.com

if ! exists compute networks describe "$NET"; then
  g compute networks create "$NET" --subnet-mode=custom
fi

if ! exists compute networks subnets describe "$SUBNET" --region="$REGION"; then
  # No private Google access on purpose: VMs should not reach even Google APIs.
  g compute networks subnets create "$SUBNET" --network="$NET" --region="$REGION" --range="$RANGE"
fi

mkrule() {  # name, then the rest of the create args
  local name="$1"; shift
  if ! exists compute firewall-rules describe "$name"; then
    g compute firewall-rules create "$name" --network="$NET" "$@"
  else
    echo "rule $name already exists"
  fi
}

# Admin access only through Google IAP tunnels (no public IPs anywhere).
mkrule allow-iap-ssh   --direction=INGRESS --allow=tcp:22,tcp:64295 --source-ranges="$IAP_RANGE" --target-tags="$TAG_LAB"
mkrule allow-iap-tpotui --direction=INGRESS --allow=tcp:64297       --source-ranges="$IAP_RANGE" --target-tags="$TAG_TPOT"

# The attacker may reach the two targets. Nothing may initiate connections to the attacker.
mkrule allow-attacker-to-targets --direction=INGRESS --allow=tcp,udp,icmp \
  --source-tags="$TAG_ATTACKER" --target-tags="$TAG_TPOT,$TAG_VICTIM"

# Egress: allow inside the subnet (priority 900 beats the deny at 1000).
mkrule allow-egress-internal --direction=EGRESS --action=ALLOW --rules=all \
  --destination-ranges="$RANGE" --target-tags="$TAG_LAB" --priority=900

echo "Network ready. Next: bash 02-create-vms.sh"
