#!/usr/bin/env bash
# Shared settings for every gcp/*.sh script. Source this file, do not run it.
# Set DRY_RUN=1 to print gcloud commands instead of running them.

export PROJECT_ID="${PROJECT_ID:-$(gcloud config get-value project 2>/dev/null)}"
export REGION="europe-west2"            # London
export ZONE="europe-west2-a"

export NET="honeynet"
export SUBNET="honeynet-sub"
export RANGE="10.10.0.0/24"
export IAP_RANGE="35.235.240.0/20"      # Google's fixed range for IAP tunnels

# Fixed internal addresses so firewall rules, scripts and the pre-registration never change.
export TPOT_IP="10.10.0.10"
export VICTIM_IP="10.10.0.11"
export ATTACKER_IP="10.10.0.20"

# Network tags: "lab" is on every VM, the others pick out one role each.
export TAG_LAB="lab" TAG_TPOT="tpot" TAG_VICTIM="victim" TAG_ATTACKER="attacker"

export ROUTER="honeynet-router"
export NAT="honeynet-nat"
export DENY_RULE="deny-egress-lab"

g() {   # gcloud wrapper that honours DRY_RUN
  if [ "${DRY_RUN:-0}" = "1" ]; then echo "[dry-run] gcloud $*"; else gcloud "$@"; fi
}

exists() {  # true if a gcloud describe command succeeds (always false in dry run)
  if [ "${DRY_RUN:-0}" = "1" ]; then return 1; fi
  gcloud "$@" >/dev/null 2>&1
}

require_project() {
  if [ "${DRY_RUN:-0}" = "1" ]; then PROJECT_ID="${PROJECT_ID:-dry-run-project}"; fi
  if [ -z "${PROJECT_ID:-}" ]; then
    echo "No GCP project set. Run: gcloud config set project YOUR_PROJECT_ID" >&2
    exit 1
  fi
  echo "Project: $PROJECT_ID   Region: $REGION   Zone: $ZONE"
  if [ "${DRY_RUN:-0}" != "1" ]; then gcloud config set project "$PROJECT_ID" >/dev/null; fi
}
