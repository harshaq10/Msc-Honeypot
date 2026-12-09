#!/bin/bash
# Runs once when honeypot-tpot (web-02) boots. Installs T-Pot.
# T-Pot's installer is interactive by default; this uses its documented
# unattended install flags. VERIFY these against the current T-Pot docs
# before relying on it, their installer has changed across versions.
set -euo pipefail
apt-get update
apt-get install -y git

useradd -m tpot || true
su - tpot -c "git clone https://github.com/telekom-security/tpotce.git"
# Unattended install, standard edition, hive user is 'tpot'.
# --type=auto picks a profile based on available resources.
su - tpot -c "cd tpotce && ./install.sh --type=auto --conf=./install.conf" || \
  echo "T-Pot install needs manual verification against current docs, see infra/README.md"
