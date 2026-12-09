#!/bin/bash
# Runs once when target-real (web-01) boots. Installs Docker from
# Docker's OFFICIAL apt repo (Debian default repos do not carry
# docker-compose-plugin, so the old `apt-get install docker.io
# docker-compose-plugin` call failed; that's the "Docker apt repo
# setup was broken" fix).
set -euo pipefail

# --- 1. Install Docker Engine + compose plugin from Docker's repo ----
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y ca-certificates curl gnupg lsb-release

install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/debian/gpg \
  | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
chmod a+r /etc/apt/keyrings/docker.gpg

CODENAME=$(. /etc/os-release && echo "$VERSION_CODENAME")
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
  https://download.docker.com/linux/debian $CODENAME stable" \
  > /etc/apt/sources.list.d/docker.list

apt-get update
apt-get install -y docker-ce docker-ce-cli containerd.io \
  docker-buildx-plugin docker-compose-plugin git

systemctl enable --now docker

# --- 2. Prep lab directory, actual code is scp'd in by the operator ---
mkdir -p /opt/lab /opt/lab/logs
chown -R $(whoami):$(whoami) /opt/lab

# --- 3. Hint for the operator ---
cat > /opt/lab/README.first-boot.txt <<'HINT'
First-boot complete.

To ship the lab onto this VM from Cloud Shell:
  gcloud compute scp --zone=europe-west2-a --recurse \
    target ids docker-compose.yml web-01:/tmp/
  gcloud compute ssh web-01 --zone=europe-west2-a --command '
    sudo mv /tmp/target /tmp/ids /tmp/docker-compose.yml /opt/lab/ && \
    cd /opt/lab && sudo docker compose up -d --build'

Then verify:
  sudo docker ps                                    # target + ids UP
  sudo tail -f /opt/lab/logs/target.jsonl           # app events
  sudo tail -f /opt/lab/logs/suricata-eve.json      # IDS alerts
HINT

echo "startup-target.sh complete at $(date)" >> /var/log/lab-startup.log
