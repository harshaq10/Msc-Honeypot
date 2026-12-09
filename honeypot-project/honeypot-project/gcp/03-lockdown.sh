#!/usr/bin/env bash
# Seal the lab: deny all egress that is not inside the subnet, and remove internet access (Cloud NAT).
# Run this before ANY attack, and again after every unlock.
set -euo pipefail
cd "$(dirname "$0")"; source ./config.sh
require_project

if ! exists compute firewall-rules describe "$DENY_RULE"; then
  g compute firewall-rules create "$DENY_RULE" --network="$NET" --direction=EGRESS --action=DENY \
    --rules=all --destination-ranges=0.0.0.0/0 --target-tags="$TAG_LAB" --priority=1000
fi

if exists compute routers nats describe "$NAT" --router="$ROUTER" --region="$REGION"; then
  g compute routers nats delete "$NAT" --router="$ROUTER" --region="$REGION" --quiet
fi
if exists compute routers describe "$ROUTER" --region="$REGION"; then
  g compute routers delete "$ROUTER" --region="$REGION" --quiet
fi

echo "LOCKED DOWN. Now run: bash 05-containment-test.sh   (it must pass before any attack)"
