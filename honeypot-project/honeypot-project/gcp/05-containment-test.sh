#!/usr/bin/env bash
# Containment test, run through IAP SSH from Cloud Shell (or any machine with gcloud).
# Every outbound check must be BLOCKED, the attacker must reach both targets, and the
# targets must NOT be able to start connections to the attacker.
#
# A check only counts if the remote VM actually answered. If SSH itself fails, the check is
# reported as ERROR (a broken tunnel must never look like "blocked").
#
# Note: DNS names still resolve inside Google Cloud (the metadata resolver is always reachable).
# That is expected. What matters is that no TCP connection can leave.
set -uo pipefail
cd "$(dirname "$0")"; source ./config.sh
require_project
if [ "${DRY_RUN:-0}" = "1" ]; then echo "[dry-run] would SSH via IAP into tpot, victim, attacker and run the checks"; exit 0; fi

fail=0

probe() {  # vm host port -> prints __REACHABLE__ / __BLOCKED__ (or nothing if ssh failed)
  local vm="$1" host="$2" port="$3"
  gcloud compute ssh "$vm" --zone="$ZONE" --tunnel-through-iap --quiet \
    --command "if timeout 5 bash -c '</dev/tcp/${host}/${port}' 2>/dev/null; then echo __REACHABLE__; else echo __BLOCKED__; fi" 2>/dev/null
}

check() {  # vm host port expectation(blocked|reachable) description [alt_port]
  local vm="$1" host="$2" port="$3" want="$4" desc="$5" alt="${6:-}"
  local out; out="$(probe "$vm" "$host" "$port")"
  if [ -n "$alt" ] && ! grep -q __REACHABLE__ <<<"$out"; then
    out="$(probe "$vm" "$host" "$alt")"
  fi
  if ! grep -qE '__(REACHABLE|BLOCKED)__' <<<"$out"; then
    echo "ERROR [$vm] $desc  (no answer from VM, cannot judge)"; fail=1; return
  fi
  if [ "$want" = "blocked" ] && grep -q __BLOCKED__ <<<"$out"; then
    echo "PASS  [$vm] $desc (blocked)"
  elif [ "$want" = "reachable" ] && grep -q __REACHABLE__ <<<"$out"; then
    echo "PASS  [$vm] $desc (reachable)"
  else
    echo "FAIL  [$vm] $desc (expected $want)"; fail=1
  fi
}

for vm in tpot victim attacker; do
  check "$vm" 1.1.1.1 443 blocked "TCP 1.1.1.1:443"
  check "$vm" 8.8.8.8 53  blocked "TCP 8.8.8.8:53"
  check "$vm" 93.184.216.34 80 blocked "TCP example.com:80"
done

# Internal paths. Pre-T-Pot-install the tpot VM listens on 22, afterwards on 64295.
check attacker "$VICTIM_IP" 22 reachable "attacker -> victim:22"
check attacker "$TPOT_IP"   22 reachable "attacker -> tpot (22 or 64295)" 64295
check victim "$ATTACKER_IP" 22 blocked "victim -> attacker:22 (targets must not call back)"
check tpot   "$ATTACKER_IP" 22 blocked "tpot -> attacker:22 (targets must not call back)"

echo
if [ "$fail" -eq 0 ]; then
  echo "ALL CHECKS PASSED: lab is contained. Paste this output into your lab notebook with the date."
else
  echo "CONTAINMENT TEST FAILED OR INCOMPLETE: do not run any attack until this passes."
  exit 1
fi
