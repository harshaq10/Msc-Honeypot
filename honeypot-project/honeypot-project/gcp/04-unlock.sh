#!/usr/bin/env bash
# TEMPORARY internet access so you can install packages (Docker, Suricata, T-Pot).
# Never run attacks while unlocked. Run 03-lockdown.sh and 05-containment-test.sh when done.
set -euo pipefail
cd "$(dirname "$0")"; source ./config.sh
require_project

echo "WARNING: the lab will have outbound internet until you run 03-lockdown.sh"

if exists compute firewall-rules describe "$DENY_RULE"; then
  g compute firewall-rules delete "$DENY_RULE" --quiet
fi
if ! exists compute routers describe "$ROUTER" --region="$REGION"; then
  g compute routers create "$ROUTER" --network="$NET" --region="$REGION"
fi
if ! exists compute routers nats describe "$NAT" --router="$ROUTER" --region="$REGION"; then
  g compute routers nats create "$NAT" --router="$ROUTER" --region="$REGION" \
    --auto-allocate-nat-external-ips --nat-all-subnet-ip-ranges
fi

echo "UNLOCKED. Install what you need, then run: bash 03-lockdown.sh"
