#!/usr/bin/env bash
# Step 2: create the three VMs (no public IPs, no service account credentials). Safe to re-run.
set -euo pipefail
cd "$(dirname "$0")"; source ./config.sh
require_project

mkvm() {  # name, machine-type, disk-size, ip, role-tag
  local name="$1" mtype="$2" disk="$3" ip="$4" role="$5"
  if exists compute instances describe "$name" --zone="$ZONE"; then
    echo "VM $name already exists"; return
  fi
  g compute instances create "$name" \
    --zone="$ZONE" --machine-type="$mtype" \
    --image-family=debian-12 --image-project=debian-cloud \
    --boot-disk-size="$disk" --boot-disk-type=pd-balanced \
    --subnet="$SUBNET" --private-network-ip="$ip" --no-address \
    --no-service-account --no-scopes \
    --tags="$TAG_LAB,$role" --labels=project=honeypot,role="$role"
}

#     name      machine type     disk   internal ip     role
mkvm  tpot      e2-standard-4    128GB  "$TPOT_IP"      "$TAG_TPOT"
mkvm  victim    e2-standard-2    40GB   "$VICTIM_IP"    "$TAG_VICTIM"
mkvm  attacker  e2-medium        30GB   "$ATTACKER_IP"  "$TAG_ATTACKER"

echo "VMs created. They have no internet yet. Next: bash 03-lockdown.sh, then 05-containment-test.sh"
echo "(Use 04-unlock.sh only when you need to install packages, then lock down again.)"
