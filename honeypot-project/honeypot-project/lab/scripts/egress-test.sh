#!/usr/bin/env bash
# Containment test. Run from the lab/ folder after `docker compose up -d`.
# Every OUTBOUND check must fail and every INTERNAL check must succeed.
# If any outbound check succeeds, STOP and fix the network before doing anything else.

set -u
cd "$(dirname "$0")/.."

fail=0

expect_blocked() {  # service, description, command...
  local svc="$1" desc="$2"; shift 2
  if docker compose exec -T "$svc" bash -c "$*" >/dev/null 2>&1; then
    echo "FAIL  [$svc] $desc  (reachable, should be blocked)"
    fail=1
  else
    echo "PASS  [$svc] $desc  (blocked)"
  fi
}

expect_open() {
  local svc="$1" desc="$2"; shift 2
  if docker compose exec -T "$svc" bash -c "$*" >/dev/null 2>&1; then
    echo "PASS  [$svc] $desc  (reachable)"
  else
    echo "FAIL  [$svc] $desc  (should be reachable)"
    fail=1
  fi
}

for svc in target-ssh attacker; do
  expect_blocked "$svc" "ping 1.1.1.1"            "ping -c 2 -W 2 1.1.1.1"
  expect_blocked "$svc" "ping 8.8.8.8"            "ping -c 2 -W 2 8.8.8.8"
  expect_blocked "$svc" "HTTPS to example.com"    "curl -sS -m 5 https://example.com"
  expect_blocked "$svc" "DNS lookup example.com"  "getent hosts example.com"
done

# Juice Shop takes 20 to 60 seconds to start. Wait for it so a slow start is not reported as a failure.
echo "Waiting for web target (up to 90s)..."
for _ in $(seq 1 45); do
  docker compose exec -T attacker bash -c "curl -s -m 2 -o /dev/null http://172.30.0.10:3000" && break
  sleep 2
done

# Internal connectivity must still work, otherwise the lab is useless.
expect_open attacker "web target on 172.30.0.10:3000" "curl -sS -m 5 -o /dev/null http://172.30.0.10:3000"
expect_open attacker "ssh target on 172.30.0.11:22"   "timeout 5 bash -c '</dev/tcp/172.30.0.11/22'"

echo
if [ "$fail" -eq 0 ]; then
  echo "ALL CHECKS PASSED: lab is isolated and internally reachable."
else
  echo "CONTAINMENT TEST FAILED: do not run any attack until this passes."
  exit 1
fi
