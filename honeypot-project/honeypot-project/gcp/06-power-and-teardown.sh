#!/usr/bin/env bash
# Cost control. Usage:  bash 06-power-and-teardown.sh stop|start|status|teardown
# Stopped VMs cost only for their disks. Stop the lab whenever you are not running experiments.
set -euo pipefail
cd "$(dirname "$0")"; source ./config.sh
require_project

case "${1:-}" in
  stop)   g compute instances stop  tpot victim attacker --zone="$ZONE" ;;
  start)  g compute instances start tpot victim attacker --zone="$ZONE"
          echo "Started. Wait about a minute before running tests." ;;
  status) g compute instances list --filter="labels.project=honeypot" \
            --format="table(name,status,machineType.basename(),networkInterfaces[0].networkIP)" ;;
  teardown)
    echo "This DELETES all three VMs, firewall rules, NAT, subnet and network in $PROJECT_ID."
    read -r -p "Type the project id to confirm: " ans
    [ "$ans" = "$PROJECT_ID" ] || { echo "Not confirmed. Nothing deleted."; exit 1; }
    g compute instances delete tpot victim attacker --zone="$ZONE" --quiet
    for r in allow-iap-ssh allow-iap-tpotui allow-attacker-to-targets allow-egress-internal "$DENY_RULE"; do
      exists compute firewall-rules describe "$r" && g compute firewall-rules delete "$r" --quiet || true
    done
    exists compute routers nats describe "$NAT" --router="$ROUTER" --region="$REGION" && \
      g compute routers nats delete "$NAT" --router="$ROUTER" --region="$REGION" --quiet || true
    exists compute routers describe "$ROUTER" --region="$REGION" && \
      g compute routers delete "$ROUTER" --region="$REGION" --quiet || true
    g compute networks subnets delete "$SUBNET" --region="$REGION" --quiet || true
    g compute networks delete "$NET" --quiet || true
    ;;
  *) echo "Usage: $0 stop|start|status|teardown"; exit 1 ;;
esac
